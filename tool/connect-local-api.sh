#!/usr/bin/env bash
set -euo pipefail

workspace="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
backend="$workspace/backend/medblocks.appsowk.org"
sdk="${ANDROID_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/medblocks/android-sdk}"
adb="$sdk/platform-tools/adb"
port="${MEDBLOCKS_DEMO_PORT:-8000}"
require_fabric="${MEDBLOCKS_REQUIRE_FABRIC:-0}"
device=(-d)
if [[ -n "${MEDBLOCKS_ANDROID_SERIAL:-}" ]]; then
    device=(-s "$MEDBLOCKS_ANDROID_SERIAL")
fi

if [[ ! "$port" =~ ^[1-9][0-9]{0,4}$ ]] || ((port > 65535)); then
    printf '%s\n' 'Set MEDBLOCKS_DEMO_PORT to a valid TCP port.' >&2
    exit 1
fi

if ! "$adb" "${device[@]}" get-state >/dev/null; then
    printf '%s\n' 'Connect and unlock one Android phone, then allow USB debugging.' >&2
    exit 1
fi

api_ready() {
    curl --noproxy '*' --fail --silent --max-time 6 \
        -H 'Accept: application/json' -H 'Content-Type: application/json' \
        --data '{"format":"data_matrix","code":"(01)01234567890128(17)300300(10)A12W123(21)X12345678"}' \
        "http://127.0.0.1:$port/api/medicine/verify" |
        php -r '
            $reply = json_decode(stream_get_contents(STDIN), true);
            $batch = $reply["batch"] ?? [];
            $valid = ($reply["status"] ?? null) === "demo" && ($batch["lot"] ?? null) === "A12W123";
            $hasFabricRecord = preg_match("/^[a-f0-9]{64}$/Di", $batch["registry_id"] ?? "");
            exit($valid && ($argv[1] !== "1" || $hasFabricRecord) ? 0 : 1);
        ' "$require_fabric"
}

if ! api_ready; then
    if [[ "$require_fabric" == 1 ]]; then
        printf 'No Fabric demo API on port %s. Start it with scripts/serve-fabric-demo.sh in the backend.\n' "$port" >&2
        exit 1
    fi
    log="$backend/storage/logs/medblocks-local-server-$port.log"
    printf 'Starting the MEDBLOCKS demo API on port %s…\n' "$port"
    (
        umask 077
        MEDBLOCKS_DEMO_PORT="$port" exec nohup bash "$backend/scripts/serve-demo.sh" \
            < /dev/null > "$log" 2>&1
    ) &
    server_pid=$!
    ready=false
    for ((attempt = 0; attempt < 20; attempt++)); do
        if api_ready; then
            ready=true
            break
        fi
        if ! kill -0 "$server_pid" 2>/dev/null; then
            break
        fi
        sleep 1
    done
    if [[ "$ready" != true ]]; then
        printf 'The demo API did not start on port %s. See %s\n' "$port" "$log" >&2
        exit 1
    fi
fi

"$adb" "${device[@]}" reverse tcp:8000 "tcp:$port"
printf 'MEDBLOCKS API ready. USB forwarding: phone 8000 → computer %s.\n' "$port"
printf 'Local verification codes: %s/storage/logs/medblocks-demo-mail.log\n' "$backend"
