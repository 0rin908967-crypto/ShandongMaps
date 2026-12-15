#!/bin/zsh
set -euo pipefail

SERVICE_LABEL="com.wangscript.threemaps.local"
SERVICE_TARGET="gui/$(id -u)/${SERVICE_LABEL}"
PLIST_PATH="${HOME}/Library/LaunchAgents/${SERVICE_LABEL}.plist"
PROJECT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
DEPLOY_DIR="${HOME}/Library/Application Support/ThreeMaps/site"
SERVER_URL="http://127.0.0.1:4173/"
PROJECT_TITLE="Three.js地球地图数据可视化"

project_server_ready() {
  curl -fsS --max-time 1 "$SERVER_URL" 2>/dev/null |
    grep -Fq "$PROJECT_TITLE"
}

mkdir -p "$DEPLOY_DIR"
rsync -a --delete "$PROJECT_DIR/docs/" "$DEPLOY_DIR/"

if ! project_server_ready; then
  if launchctl print "$SERVICE_TARGET" >/dev/null 2>&1; then
    launchctl kickstart -k "$SERVICE_TARGET" >/dev/null
  else
    launchctl bootstrap "gui/$(id -u)" "$PLIST_PATH"
  fi
fi

for attempt in {1..20}; do
  if project_server_ready; then
    open "$SERVER_URL"
    echo "ThreeMaps 已启动：$SERVER_URL"
    exit 0
  fi
  sleep 0.25
done

echo "ThreeMaps 启动失败。请检查 4173 端口是否被其他程序占用。"
exit 1
