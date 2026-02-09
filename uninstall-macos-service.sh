#!/bin/bash

# new-api macOS 开机自启卸载脚本

set -e

SERVICE_NAME="com.newapi.server"
LAUNCH_DAEMON_DIR="/Library/LaunchDaemons"
PLIST_PATH="$LAUNCH_DAEMON_DIR/$SERVICE_NAME.plist"

echo "==> 开始卸载 new-api 开机自启服务..."

# 1. 检查服务是否已加载
if sudo launchctl list | grep -q "$SERVICE_NAME"; then
    echo "==> 停止并卸载服务..."
    sudo launchctl unload -w "$PLIST_PATH"
else
    echo "==> 服务未加载"
fi

# 2. 删除 plist 文件
if [ -f "$PLIST_PATH" ]; then
    echo "==> 删除服务配置文件..."
    sudo rm -f "$PLIST_PATH"
else
    echo "==> 配置文件不存在"
fi

echo ""
echo "==> 卸载完成！"
echo "日志文件仍保留在: /Users/d5v/codes/new-api/logs/"
echo "如需删除可执行文件和日志，请手动删除。"
