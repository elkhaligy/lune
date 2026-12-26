#ifndef RUNNER_SPOTIFY_BRIDGE_H_
#define RUNNER_SPOTIFY_BRIDGE_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <condition_variable>
#include <cstdint>
#include <deque>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

// Lets Dart see and control the Spotify desktop app, through the media controls
// Windows keeps for every player and the volume it keeps for every program.
//
// Windows answers slowly and only off the window's thread, so a worker thread
// keeps the latest state. Calls from Dart read that state or queue a command.
class SpotifyBridge {
 public:
  explicit SpotifyBridge(flutter::BinaryMessenger* messenger);
  ~SpotifyBridge();

 private:
  struct State {
    bool is_running = false;
    bool is_playing = false;
    std::string title;
    std::string artist;
    std::string album;
    double duration_seconds = 0;
    double position_seconds = 0;
    int64_t updated_ticks = 0;  // when Spotify last reported the position
    double volume = -1;         // negative while Spotify has made no sound
    int cover_version = 0;
  };

  struct Command {
    std::string name;
    double value = 0;
  };

  // Everything that talks to Windows, on the worker thread.
  class Session;

  void Run();
  void HandleCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
  flutter::EncodableValue ReadState();

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;

  std::mutex mutex_;  // guards everything below, up to the thread
  std::condition_variable wake_;
  std::deque<Command> commands_;
  State state_;
  std::vector<uint8_t> cover_;
  bool is_stopping_ = false;

  std::thread worker_;
};

#endif  // RUNNER_SPOTIFY_BRIDGE_H_
