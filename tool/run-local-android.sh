#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

tools_dir="${XDG_DATA_HOME:-$HOME/.local/share}/medblocks"
flutter_dir="$tools_dir/flutter-3.27.2"
sdk_dir="$tools_dir/android-sdk"
jdk_dir=/usr/lib/jvm/java-21-openjdk
ndk_version=27.0.12077973

packages=()
[[ -x "$jdk_dir/bin/javac" ]] || packages+=(jdk21-openjdk)
pacman -Q android-udev >/dev/null 2>&1 || packages+=(android-udev)
for utility in curl git unzip; do
    command -v "$utility" >/dev/null || packages+=("$utility")
done
if ! command -v php >/dev/null; then
    packages+=(php php-sqlite)
elif ! php -r 'exit(extension_loaded("pdo_sqlite") || is_file(ini_get("extension_dir")."/pdo_sqlite.so") ? 0 : 1);'; then
    packages+=(php-sqlite)
fi
if (("${#packages[@]}" > 0)); then
    sudo pacman -S --needed "${packages[@]}"
fi

mkdir -p "$tools_dir" "$sdk_dir/cmdline-tools"
if [[ ! -x "$flutter_dir/bin/flutter" ]]; then
    git clone --depth 1 --branch 3.27.2 https://github.com/flutter/flutter.git "$flutter_dir"
fi

sdkmanager="$sdk_dir/cmdline-tools/latest/bin/sdkmanager"
if [[ ! -x "$sdkmanager" ]]; then
    download_dir="$(mktemp -d)"
    trap 'rm -rf -- "$download_dir"' EXIT
    archive=commandlinetools-linux-15859902_latest.zip
    curl --fail --location --retry 2 --output "$download_dir/$archive"         "https://dl.google.com/android/repository/$archive"
    printf '%s  %s\n' 4e4c464f145a7512b57d088ac6c278c03c9eea610886b35a5e0804e74eedf583 "$download_dir/$archive" |
        sha256sum --check
    unzip -q "$download_dir/$archive" -d "$download_dir"
    mv -- "$download_dir/cmdline-tools" "$sdk_dir/cmdline-tools/latest"
fi

export JAVA_HOME="$jdk_dir"
export ANDROID_HOME="$sdk_dir"
export ANDROID_SDK_ROOT="$sdk_dir"
export PATH="$jdk_dir/bin:$sdk_dir/platform-tools:$PATH"
if [[ ! -x "$sdk_dir/platform-tools/adb" ||
      ! -f "$sdk_dir/platforms/android-36/android.jar" ||
      ! -x "$sdk_dir/build-tools/35.0.0/aapt2" ||
      ! -f "$sdk_dir/ndk/$ndk_version/source.properties" ]]; then
    "$sdkmanager" --sdk_root="$sdk_dir" --licenses
    "$sdkmanager" --sdk_root="$sdk_dir"         platform-tools 'platforms;android-36' 'build-tools;35.0.0' "ndk;$ndk_version"
fi

flutter="$flutter_dir/bin/flutter"
"$flutter" pub get

bash tool/connect-local-api.sh

device_id="${MEDBLOCKS_ANDROID_SERIAL:-$(adb -d get-serialno)}"
exec "$flutter" run -d "$device_id" --dart-define=MEDBLOCKS_API_URL=http://127.0.0.1:8000/api "$@"
