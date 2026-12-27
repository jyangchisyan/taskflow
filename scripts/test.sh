#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "${ROOT}/scripts/env.sh"

"${ROOT}/scripts/build.sh"
UDID="$("${ROOT}/scripts/boot-simulator.sh" | tail -n 1)"

export TASKFLOW_SIMULATOR_UDID="${UDID}"
export TASKFLOW_APP
export DEVELOPER_DIR
export PATH

cd "${ROOT}/appium-tests"
npx wdio run ./wdio.conf.js
