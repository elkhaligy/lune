#include "spotify_bridge.h"

#include <audiopolicy.h>
#include <flutter/standard_method_codec.h>
#include <mmdeviceapi.h>
#include <unknwn.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Media.Control.h>
#include <winrt/Windows.Storage.Streams.h>

#include <chrono>
#include <cwchar>

namespace {

using winrt::Windows::Media::Control::
    GlobalSystemMediaTransportControlsSession;
using winrt::Windows::Media::Control::
    GlobalSystemMediaTransportControlsSessionManager;
using winrt::Windows::Media::Control::
    GlobalSystemMediaTransportControlsSessionPlaybackStatus;

constexpr auto kPollEvery = std::chrono::milliseconds(200);
// The cover is a picture to copy, so it is looked at less often.
constexpr int kPollsPerCoverRead = 5;
constexpr double kTicksPerSecond = 10000000.0;

double Seconds(winrt::Windows::Foundation::TimeSpan span) {
  return static_cast<double>(span.count()) / kTicksPerSecond;
}

// Both the installer's and the Store's Spotify have the name in their id.
bool IsSpotify(winrt::hstring const& app_id) {
  std::wstring id(app_id);
  for (auto& letter : id) letter = static_cast<wchar_t>(towlower(letter));
  return id.find(L"spotify") != std::wstring::npos;
}

bool IsSpotifyProcess(DWORD process_id) {
  HANDLE process =
      OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, process_id);
  if (process == nullptr) return false;
  wchar_t path[MAX_PATH];
  DWORD length = MAX_PATH;
  const BOOL found = QueryFullProcessImageNameW(process, 0, path, &length);
  CloseHandle(process);
  if (!found) return false;
  const wchar_t* name = wcsrchr(path, L'\\');
  return _wcsicmp(name == nullptr ? path : name + 1, L"Spotify.exe") == 0;
}

// Spotify's sliders in the Windows volume mixer.
std::vector<winrt::com_ptr<ISimpleAudioVolume>> SpotifyVolumes() {
  std::vector<winrt::com_ptr<ISimpleAudioVolume>> volumes;
  auto devices = winrt::create_instance<IMMDeviceEnumerator>(
      __uuidof(MMDeviceEnumerator));
  winrt::com_ptr<IMMDevice> speakers;
  if (FAILED(devices->GetDefaultAudioEndpoint(eRender, eMultimedia,
                                              speakers.put()))) {
    return volumes;
  }
  winrt::com_ptr<IAudioSessionManager2> manager;
  winrt::check_hresult(speakers->Activate(__uuidof(IAudioSessionManager2),
                                          CLSCTX_ALL, nullptr,
                                          manager.put_void()));
  winrt::com_ptr<IAudioSessionEnumerator> sessions;
  winrt::check_hresult(manager->GetSessionEnumerator(sessions.put()));
  int count = 0;
  winrt::check_hresult(sessions->GetCount(&count));
  for (int index = 0; index < count; index++) {
    winrt::com_ptr<IAudioSessionControl> control;
    if (FAILED(sessions->GetSession(index, control.put()))) continue;
    auto details = control.try_as<IAudioSessionControl2>();
    DWORD process_id = 0;
    if (!details || FAILED(details->GetProcessId(&process_id))) continue;
    if (!IsSpotifyProcess(process_id)) continue;
    if (auto volume = control.try_as<ISimpleAudioVolume>()) {
      volumes.push_back(volume);
    }
  }
  return volumes;
}

std::vector<uint8_t> ReadPicture(
    winrt::Windows::Storage::Streams::IRandomAccessStreamReference const&
        picture) {
  auto stream = picture.OpenReadAsync().get();
  const auto size = static_cast<uint32_t>(stream.Size());
  winrt::Windows::Storage::Streams::DataReader reader(stream);
  reader.LoadAsync(size).get();
  std::vector<uint8_t> bytes(size);
  reader.ReadBytes(bytes);
  return bytes;
}

}  // namespace

class SpotifyBridge::Session {
 public:
  Session()
      : manager_(GlobalSystemMediaTransportControlsSessionManager::RequestAsync()
                     .get()) {}

  void Send(Command const& command) {
    if (command.name == "volume") {
      for (auto const& volume : SpotifyVolumes()) {
        volume->SetMasterVolume(static_cast<float>(command.value), nullptr);
      }
      return;
    }
    auto session = Find();
    if (!session) return;
    if (command.name == "toggle") {
      session.TryTogglePlayPauseAsync().get();
    } else if (command.name == "play") {
      session.TryPlayAsync().get();
    } else if (command.name == "next") {
      session.TrySkipNextAsync().get();
    } else if (command.name == "previous") {
      session.TrySkipPreviousAsync().get();
    } else if (command.name == "seek") {
      session
          .TryChangePlaybackPositionAsync(
              static_cast<int64_t>(command.value * kTicksPerSecond))
          .get();
    }
  }

  // Fills |state|, and |cover| when the picture is looked at.
  void Read(State& state, std::vector<uint8_t>& cover, bool reads_cover) {
    auto session = Find();
    if (!session) return;
    state.is_running = true;
    state.is_playing =
        session.GetPlaybackInfo().PlaybackStatus() ==
        GlobalSystemMediaTransportControlsSessionPlaybackStatus::Playing;

    auto song = session.TryGetMediaPropertiesAsync().get();
    state.title = winrt::to_string(song.Title());
    state.artist = winrt::to_string(song.Artist());
    state.album = winrt::to_string(song.AlbumTitle());

    auto timeline = session.GetTimelineProperties();
    state.duration_seconds = Seconds(timeline.EndTime() - timeline.StartTime());
    state.position_seconds =
        Seconds(timeline.Position() - timeline.StartTime());
    state.updated_ticks = timeline.LastUpdatedTime().time_since_epoch().count();

    auto volumes = SpotifyVolumes();
    float volume = 0;
    if (!volumes.empty() &&
        SUCCEEDED(volumes.front()->GetMasterVolume(&volume))) {
      state.volume = volume;
    }

    if (reads_cover && song.Thumbnail()) cover = ReadPicture(song.Thumbnail());
  }

 private:
  GlobalSystemMediaTransportControlsSession Find() {
    for (auto const& session : manager_.GetSessions()) {
      if (IsSpotify(session.SourceAppUserModelId())) return session;
    }
    return nullptr;
  }

  GlobalSystemMediaTransportControlsSessionManager manager_;
};

SpotifyBridge::SpotifyBridge(flutter::BinaryMessenger* messenger)
    : channel_(std::make_unique<
               flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "lune/spotify",
          &flutter::StandardMethodCodec::GetInstance())) {
  channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) {
        HandleCall(call, std::move(result));
      });
  worker_ = std::thread([this] { Run(); });
}

SpotifyBridge::~SpotifyBridge() {
  channel_->SetMethodCallHandler(nullptr);
  {
    std::lock_guard<std::mutex> lock(mutex_);
    is_stopping_ = true;
  }
  wake_.notify_one();
  worker_.join();
}

void SpotifyBridge::Run() {
  winrt::init_apartment(winrt::apartment_type::multi_threaded);
  {
    std::unique_ptr<Session> session;
    int polls = 0;
    std::string title;
    std::unique_lock<std::mutex> lock(mutex_);
    while (!is_stopping_) {
      std::deque<Command> commands;
      commands.swap(commands_);
      State state;
      state.cover_version = state_.cover_version;
      std::vector<uint8_t> cover = cover_;
      lock.unlock();

      try {
        if (!session) session = std::make_unique<Session>();
        for (auto const& command : commands) session->Send(command);
        session->Read(state, cover, polls % kPollsPerCoverRead == 0);
        // A new song's cover is wanted at once.
        polls = state.title == title ? polls + 1 : 0;
        title = state.title;
      } catch (winrt::hresult_error const&) {
        // Spotify closing mid-read is normal. The next read starts again.
        session = nullptr;
      }

      lock.lock();
      if (cover != cover_) {
        cover_ = std::move(cover);
        state.cover_version++;
      }
      state_ = std::move(state);
      wake_.wait_for(lock, kPollEvery,
                     [this] { return is_stopping_ || !commands_.empty(); });
    }
  }
  winrt::uninit_apartment();
}

void SpotifyBridge::HandleCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string& name = call.method_name();
  if (name == "read") {
    result->Success(ReadState());
    return;
  }
  if (name == "cover") {
    std::lock_guard<std::mutex> lock(mutex_);
    result->Success(flutter::EncodableValue(cover_));
    return;
  }
  Command command;
  command.name = name;
  if (const auto* value = std::get_if<double>(call.arguments())) {
    command.value = *value;
  }
  {
    std::lock_guard<std::mutex> lock(mutex_);
    commands_.push_back(command);
  }
  wake_.notify_one();
  result->Success();
}

flutter::EncodableValue SpotifyBridge::ReadState() {
  using flutter::EncodableValue;
  std::lock_guard<std::mutex> lock(mutex_);
  if (!state_.is_running) return EncodableValue();

  double age_seconds = 0;
  if (state_.updated_ticks > 0) {
    const auto now = winrt::clock::now().time_since_epoch().count();
    age_seconds =
        static_cast<double>(now - state_.updated_ticks) / kTicksPerSecond;
  }
  flutter::EncodableMap map{
      {EncodableValue("title"), EncodableValue(state_.title)},
      {EncodableValue("artist"), EncodableValue(state_.artist)},
      {EncodableValue("album"), EncodableValue(state_.album)},
      {EncodableValue("isPlaying"), EncodableValue(state_.is_playing)},
      {EncodableValue("durationSeconds"),
       EncodableValue(state_.duration_seconds)},
      {EncodableValue("positionSeconds"),
       EncodableValue(state_.position_seconds)},
      {EncodableValue("positionAgeSeconds"), EncodableValue(age_seconds)},
      {EncodableValue("reportStamp"), EncodableValue(state_.updated_ticks)},
      {EncodableValue("coverVersion"), EncodableValue(state_.cover_version)},
  };
  if (state_.volume >= 0) {
    map[EncodableValue("volume")] = EncodableValue(state_.volume);
  }
  return EncodableValue(map);
}
