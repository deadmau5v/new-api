# new-api macOS 开机自启配置指南

本目录包含将 new-api 项目配置为 macOS 服务器开机自启服务的脚本和配置文件。

## 文件说明

- `com.newapi.server.plist` - launchd 服务配置文件
- `install-macos-service.sh` - 一键安装脚本
- `uninstall-macos-service.sh` - 一键卸载脚本

## 快速安装

### 方法一：使用自动安装脚本（推荐）

```bash
cd /Users/d5v/codes/new-api
./install-macos-service.sh
```

脚本会自动完成以下操作：
1. 编译 new-api 可执行文件
2. 创建日志目录
3. 安装 launchd 服务配置
4. 启动服务

### 方法二：手动配置

#### 1. 编译项目

```bash
cd /Users/d5v/codes/new-api
go build -o new-api main.go
```

#### 2. 创建日志目录

```bash
mkdir -p /Users/d5v/codes/new-api/logs
```

#### 3. 复制服务配置文件

```bash
sudo cp com.newapi.server.plist /Library/LaunchDaemons/
sudo chown root:wheel /Library/LaunchDaemons/com.newapi.server.plist
sudo chmod 644 /Library/LaunchDaemons/com.newapi.server.plist
```

#### 4. 加载并启动服务

```bash
sudo launchctl load -w /Library/LaunchDaemons/com.newapi.server.plist
sudo launchctl start com.newapi.server
```

## 服务管理命令

### 查看服务状态

```bash
sudo launchctl list | grep com.newapi.server
```

### 启动服务

```bash
sudo launchctl start com.newapi.server
```

### 停止服务

```bash
sudo launchctl stop com.newapi.server
```

### 重启服务

```bash
sudo launchctl kickstart -k gui/$(id -u) com.newapi.server
```

### 重新加载配置

```bash
sudo launchctl unload -w /Library/LaunchDaemons/com.newapi.server.plist
sudo launchctl load -w /Library/LaunchDaemons/com.newapi.server.plist
```

## 查看日志

### 标准输出日志

```bash
tail -f /Users/d5v/codes/new-api/logs/new-api.stdout.log
```

### 错误日志

```bash
tail -f /Users/d5v/codes/new-api/logs/new-api.stderr.log
```

### 实时监控

```bash
tail -f /Users/d5v/codes/new-api/logs/new-api.*.log
```

## 卸载服务

### 使用卸载脚本（推荐）

```bash
cd /Users/d5v/codes/new-api
./uninstall-macos-service.sh
```

### 手动卸载

```bash
# 停止并卸载服务
sudo launchctl unload -w /Library/LaunchDaemons/com.newapi.server.plist

# 删除配置文件
sudo rm -f /Library/LaunchDaemons/com.newapi.server.plist
```

## 自定义配置

如需修改端口或其他配置，编辑 plist 文件：

```bash
vim /Users/d5v/codes/new-api/com.newapi.server.plist
```

修改后需要重新加载：

```bash
sudo launchctl unload -w /Library/LaunchDaemons/com.newapi.server.plist
sudo launchctl load -w /Library/LaunchDaemons/com.newapi.server.plist
sudo launchctl start com.newapi.server
```

## 故障排查

### 服务无法启动

1. 检查日志文件：
   ```bash
   cat /Users/d5v/codes/new-api/logs/new-api.stderr.log
   ```

2. 检查可执行文件权限：
   ```bash
   ls -l /Users/d5v/codes/new-api/new-api
   ```

3. 检查端口是否被占用：
   ```bash
   lsof -i :3000
   ```

### 服务意外停止

服务配置了自动重启，如果服务崩溃会自动重启。检查日志查看崩溃原因。

## 注意事项

1. **端口配置**：默认使用 3000 端口，如需修改请编辑 plist 文件
2. **权限要求**：安装和卸载服务需要 sudo 权限
3. **日志管理**：建议定期清理日志文件，避免占用过多磁盘空间
4. **环境变量**：如需添加环境变量，编辑 plist 文件中的 `EnvironmentVariables` 部分
