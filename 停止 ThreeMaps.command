#!/bin/zsh
set -euo pipefail

SERVICE_LABEL="com.wangscript.threemaps.local"
SERVICE_TARGET="gui/$(id -u)/${SERVICE_LABEL}"

if launchctl print "$SERVICE_TARGET" >/dev/null 2>&1; then
  launchctl bootout "$SERVICE_TARGET"
  echo "ThreeMaps 本地服务已停止。"
else
  echo "ThreeMaps 本地服务当前没有运行。"
fi
