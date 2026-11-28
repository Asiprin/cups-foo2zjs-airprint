# cups-foo2zjs-airprint

HP LaserJet CP1025/CP1025nw 的 CUPS + AirPrint Docker 镜像。支持 HP CP1025 的 `foo2zjs-z3` 驱动，可由 iOS、macOS、Android 和 Windows 通过同一个 CUPS 队列打印。

GitHub Actions 会自动构建并发布多架构镜像：

```text
ghcr.io/asiprin/cups-foo2zjs-airprint:latest
```

支持架构：

- `linux/amd64`
- `linux/arm64/v8`

## NAS 部署要求

- Docker 20+ 或 Docker Compose v2。
- 支持 `network_mode: host`。
- 支持 `privileged: true`。
- 已连接 HP CP1025 USB 打印机。
- 最好提供 `/dev/usb/lp0`；镜像默认使用 `parallel:/dev/usb/lp0`。

## 快速部署

上传 `docker-compose.yml` 和 `.env.example` 到 NAS，例如：

```text
/volume1/docker/cups-airprint/
```

进入目录并创建配置：

```bash
cd /volume1/docker/cups-airprint
cp .env.example .env
vi .env
```

至少修改：

```text
CUPSPASSWORD=你的强密码
```

如果 GHCR 镜像设置为私有，先登录：

```bash
echo '你的 GitHub Personal Access Token' | docker login ghcr.io -u Asiprin --password-stdin
```

拉取并启动：

```bash
docker compose pull
docker compose up -d
docker compose ps
```

检查打印队列：

```bash
curl http://127.0.0.1:631/printers/
```

CUPS 管理页面：

```text
http://NAS的IP:631/admin
```

队列名称：

```text
HP_LaserJet_CP_1025
```

## USB 检查

```bash
lsusb
ls -l /dev/usb/lp* /dev/bus/usb/*/* 2>/dev/null
```

如果没有 `/dev/usb/lp0`，尝试：

```bash
modprobe usblp
```

确实无法使用 `usblp` 时，修改 `data/config/printers.conf`：

```text
DeviceURI usb://HP/LaserJet%20CP%201025?serial=你的打印机序列号
```

## 关闭 USB 自动挂起

```bash
echo -1 > /sys/module/usbcore/parameters/autosuspend
for f in /sys/bus/usb/devices/*/power/control; do
  [ -w "$f" ] && echo on > "$f"
done
```

建议加入 NAS 开机任务。

## 客户端连接

### Windows 10/11

启用 `Internet Printing Client`，使用 URL 添加：

```text
http://NAS的IP:631/printers/HP_LaserJet_CP_1025
```

驱动选择 Microsoft IPP Class Driver，不要安装 HP 厂商驱动。

### Android

安装并启用 Mopria Print Service，选择：

```text
HP_LaserJet_CP_1025
```

### iOS/macOS

使用 AirPrint 自动发现，或手动添加：

```text
ipp://NAS的IP:631/printers/HP_LaserJet_CP_1025
```

## 更新镜像

推送新提交到 GitHub 的 `main` 分支后，GitHub Actions 会自动更新 `latest`。

NAS 上执行：

```bash
docker compose pull
docker compose up -d
```

## 发布版本

创建 Git tag：

```bash
git tag v1.0.0
git push origin v1.0.0
```

GHCR 会同时生成：

```text
ghcr.io/asiprin/cups-foo2zjs-airprint:1.0.0
ghcr.io/asiprin/cups-foo2zjs-airprint:1.0
```

## 本地构建

```bash
docker build --platform linux/amd64 -t cups-foo2zjs-airprint:local .
```

多架构构建由 GitHub Actions 完成，无需在 NAS 上编译。

## 数据持久化

Docker Compose 将配置写入：

```text
./data/config
./data/services
```

`.env` 和 `data/` 已被 `.gitignore` 排除，不会提交密码或 TLS 私钥。

