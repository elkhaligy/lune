# Builds the Windows app and zips it into dist/.
param([string]$Version = 'test')
$ErrorActionPreference = 'Stop'

# The whole icon font, as on Linux: a stale subset shows newer icons as nothing.
flutter build windows --release --no-tree-shake-icons
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$bundle = 'build/windows/x64/runner/Release'
# Not every computer has the C++ runtime, so it travels with the app.
foreach ($library in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
    Copy-Item "$env:SystemRoot/System32/$library" $bundle
}
New-Item -ItemType Directory -Force dist | Out-Null
Compress-Archive -Force -Path "$bundle/*" -DestinationPath "dist/lune-$Version-windows-x64.zip"
