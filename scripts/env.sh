#!/usr/bin/env bash
# Shared environment for building TaskFlow and running Appium.
# xcode-select on this machine currently points at Command Line Tools,
# so we pin the full Xcode developer directory without requiring sudo.

if [[ -d "/Applications/Xcode.app/Contents/Developer" ]]; then
  export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
  export PATH="${DEVELOPER_DIR}/usr/bin:${PATH}"
fi

# bash uses BASH_SOURCE; zsh uses $0 when this file is sourced.
_TASKFLOW_ENV_SOURCE="${BASH_SOURCE[0]:-$0}"
_TASKFLOW_ENV_DIR="$(cd "$(dirname "${_TASKFLOW_ENV_SOURCE}")" && pwd)"

export TASKFLOW_ROOT="$(cd "${_TASKFLOW_ENV_DIR}/.." && pwd)"
export TASKFLOW_PROJECT="${TASKFLOW_ROOT}/TaskFlow/TaskFlow.xcodeproj"
export TASKFLOW_SCHEME="TaskFlow"
export TASKFLOW_BUNDLE_ID="com.samueljiang.TaskFlow"
export TASKFLOW_DERIVED_DATA="${TASKFLOW_ROOT}/build"
export TASKFLOW_APP="${TASKFLOW_DERIVED_DATA}/Build/Products/Debug-iphonesimulator/TaskFlow.app"
export TASKFLOW_SIMULATOR_NAME="${TASKFLOW_SIMULATOR_NAME:-iPhone 17}"
export TASKFLOW_SIMULATOR_OS="${TASKFLOW_SIMULATOR_OS:-26.2}"

unset _TASKFLOW_ENV_SOURCE
unset _TASKFLOW_ENV_DIR
