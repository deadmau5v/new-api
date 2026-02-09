#!/bin/bash

# new-api macOS 开机自启安装脚本

set -e

PROJECT_DIR="/Users/d5v/codes/new-api"
SERVICE_NAME="com.newapi.server"
PLIST_FILE="$PROJECT_DIR/$SERVICE_NAME.plist"
LAUNCH_DAEMON_DIR="/Library/LaunchDaemons"
EXECUTABLE="$PROJECT_DIR/new-api"
LOG_DIR="$PROJECT_DIR/logs"

echo "==> 开始配置 new-api 开机自启服务..."

# 1. 检查并创建可执行文件
if [ ! -f "$EXECUTABLE" ]; then
    echo "==> 编译 new-api..."
    cd "$PROJECT_DIR"
    go build -o "$EXECUTABLE" main.go
    echo "==> 编译完成: $EXECUTABLE"
else
    echo "==> 可执行文件已存在: $EXECUTABLE"
fi

# 2. 创建日志目录
if [ ! -d "$LOG_DIR" ]; then
    echo "==> 创建日志目录: $LOG_DIR"
    mkdir -p "$LOG_DIR"
fi

# 3. 检查 plist 文件
if [ ! -f "$PLIST_FILE" ]; then
    echo "错误: plist 文件不存在: $PLIST_FILE"
    exit 1
fi

# 4. 复制 plist 到系统目录（需要 sudo）
echo "==> 安装 launchd 服务配置..."
sudo cp "$PLIST_FILE" "$LAUNCH_DAEMON_DIR/$SERVICE_NAME.plist"
sudo chown root:wheel "$LAUNCH_DAEMON_DIR/$SERVICE_NAME.plist"
sudo chmod 644 "$LAUNCH_DAEMON_DIR/$SERVICE_NAME.plist"

# 5. 加载服务
echo "==> 加载服务..."
sudo launchctl load -w "$LAUNCH_DAEMON_DIR/$SERVICE_NAME.plist"

# 6. 启动服务
echo "==> 启动服务..."
sudo launchctl start "$SERVICE_NAME"

echo ""
echo "==> 安装完成！"
echo ""
echo "常用命令："
echo "  查看服务状态: sudo launchctl list | grep $SERVICE_NAME"
echo "  停止服务: sudo launchctl stop $SERVICE_NAME"
echo "  重启服务: sudo launchctl kickstart -k gui/$(id -u) $SERVICE_NAME"
echo "  卸载服务: sudo launchctl unload -w $LAUNCH_DAEMON_DIR/$SERVICE_NAME.plist"
echo "  查看日志: tail -f $LOG_DIR/new-api.stdout.log"
echo ""
