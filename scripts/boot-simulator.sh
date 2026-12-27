#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "$0")" && pwd)/env.sh"

UDID="$(
  xcrun simctl list devices available |
    awk -v name="${TASKFLOW_SIMULATOR_NAME}" -v os="${TASKFLOW_SIMULATOR_OS}" '
      $0 ~ "^-- iOS " os " --" { in_os=1; next }
      $0 ~ "^-- " { in_os=0 }
      in_os {
        line=$0
        sub(/^[[:space:]]+/, "", line)
        if (index(line, name " (") == 1) {
          if (match(line, /\(([A-F0-9-]+)\)/)) {
            print substr(line, RSTART+1, RLENGTH-2)
            exit
          }
        }
      }
    '
)"

if [[ -z "${UDID}" ]]; then
  echo "Could not find simulator ${TASKFLOW_SIMULATOR_NAME} on iOS ${TASKFLOW_SIMULATOR_OS}" >&2
  xcrun simctl list devices available >&2
  exit 1
fi

STATE="$(xcrun simctl list devices | awk -v udid="${UDID}" '$0 ~ udid { print }')"
if [[ "${STATE}" != *"Booted"* ]]; then
  echo "Booting ${TASKFLOW_SIMULATOR_NAME} (${UDID})"
  xcrun simctl boot "${UDID}" || true
fi

xcrun simctl bootstatus "${UDID}" -b
echo "${UDID}"
