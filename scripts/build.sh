#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "$0")" && pwd)/env.sh"

DESTINATION="platform=iOS Simulator,name=${TASKFLOW_SIMULATOR_NAME},OS=${TASKFLOW_SIMULATOR_OS}"

echo "Building ${TASKFLOW_SCHEME} for ${DESTINATION}"
xcodebuild \
  -project "${TASKFLOW_PROJECT}" \
  -scheme "${TASKFLOW_SCHEME}" \
  -configuration Debug \
  -destination "${DESTINATION}" \
  -derivedDataPath "${TASKFLOW_DERIVED_DATA}" \
  -quiet \
  build

if [[ ! -d "${TASKFLOW_APP}" ]]; then
  echo "Build succeeded but app bundle was not found at ${TASKFLOW_APP}" >&2
  exit 1
fi

echo "Built ${TASKFLOW_APP}"
