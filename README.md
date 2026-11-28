# cups-foo2zjs-airprint

## 项目简介

`cups-foo2zjs-airprint` 是面向 **HP LaserJet CP1025/CP1025nw** 的 USB 打印服务器项目。它把 CUPS、AirPrint/Avahi 和 `foo2zjs-z3` 打印驱动封装成 Docker 镜像，让一台 NAS、N1 盒子或 Linux 主机成为家庭局域网打印服务器。

部署完成后，iOS、macOS、Android 和 Windows 都连接同一个 CUPS 队列，不需要在每台设备上安装 HP 厂商驱动。

## 功能特点

- 支持 HP CP1025/CP1025nw 的 `foo2zjs-z3` 驱动。
- 支持 AirPrint 自动发现，iPhone、iPad 和 Mac 可直接打印。
- Windows 可通过 IPP/HTTP URL 接入，Android 可通过 Mopria 打印。
- GitHub Actions 自动构建 `linux/amd64` 和 `linux/arm64/v8` 镜像。
- Docker Compose 一键部署，CUPS 配置持久化到 `data/`。
- 默认使用 `/dev/usb/lp0`，并关闭 USB 自动挂起，降低长时间空闲后失效的概率。

## 项目地址

```text
https://github.com/Asiprin/cups-foo2zjs-airprint
```

镜像地址：

```text
ghcr.io/asiprin/cups-foo2zjs-airprint:latest
```

## 支持架构

- `linux/amd64`
- `linux/arm64/v8`

GHCR 上的同一个 `latest` 标签是**多架构镜像清单**，同时包含 x86_64 和 ARM64 版本：

- x86_64 NAS/主机：Docker 自动拉取 `linux/amd64`。
- ARM64 NAS/N1/树莓派：Docker 自动拉取 `linux/arm64/v8`。
- 部署时不需要手动选择架构，也不需要在 NAS 上重新编译。

拉取后可确认当前 NAS 使用的架构：

```bash
docker image inspect \
  ghcr.io/asiprin/cups-foo2zjs-airprint:latest \
  --format '{{.Os}}/{{.Architecture}}'
```

## NAS 部署要求

- Docker 20+ 或 Docker Compose v2。
- 支持 `network_mode: host`。
- 支持 `privileged: true`。
- 已连接 HP CP1025 USB 打印机。
- 最好提供 `/dev/usb/lp0`；镜像默认使用 `parallel:/dev/usb/lp0`。

## 部署教程

### 直接拉取 GHCR 镜像部署（推荐）

以下配置直接从 GitHub Container Registry 拉取镜像，**不需要下载、导出或上传 Docker 镜像包**。x86_64 和 ARM64 NAS 使用相同配置。

创建 `docker-compose.yml`，内容如下：

```yaml
services:
  airprint:
    image: ghcr.io/asiprin/cups-foo2zjs-airprint:latest
    container_name: airprint
    restart: always
    network_mode: host
    privileged: true
    environment:
      - TZ=${TZ:-Asia/Shanghai}
      - CUPSADMIN=${CUPSADMIN:-admin}
      - CUPSPASSWORD=${CUPSPASSWORD:?请在 .env 中设置 CUPSPASSWORD}
      - AVAHI_HOSTNAME=${AVAHI_HOSTNAME:-cups-airprint}
    volumes:
      - ./data/config:/config
      - ./data/services:/services
      - /dev/bus/usb:/dev/bus/usb
      - /var/run/dbus:/var/run/dbus
```

创建 `.env`，内容如下，并修改密码：

```dotenv
TZ=Asia/Shanghai
CUPSADMIN=admin
CUPSPASSWORD=请改成强密码
AVAHI_HOSTNAME=cups-airprint
```

然后执行：

```bash
mkdir -p /volume1/docker/cups-airprint
cd /volume1/docker/cups-airprint
vi docker-compose.yml
vi .env

docker compose pull
docker compose up -d
docker compose ps
docker compose logs -f --tail 100 airprint
```

按 `Ctrl+C` 可退出日志显示，容器会继续在后台运行。

如果不是 NAS，可将 `/volume1/docker` 替换为其他普通 Linux 目录，例如 `/opt/docker`。

旧版 Docker Compose 可将 `docker compose` 替换为 `docker-compose`。

如果使用 NAS 的 Container Manager/Docker 图形界面，可直接把上面的 YAML 粘贴到项目的 Docker Compose 配置中，并在环境变量中设置 `CUPSPASSWORD`。

本项目没有 `ports` 映射，是因为使用了 `network_mode: host`。CUPS 的 `631` 端口和 AirPrint 的 mDNS 服务直接使用 NAS 主机网络，这样才能被 iOS/macOS 自动发现。

上述命令会直接拉取：

```text
ghcr.io/asiprin/cups-foo2zjs-airprint:latest
```

不需要执行 `docker load`，也不需要上传 `cups-foo2zjs-image.tar.gz` 或其他镜像归档。

GitHub 仓库保存源码和 Compose 配置；实际镜像保存在 GitHub Container Registry（GHCR）中。

### 1. 获取源码（可选）

只有需要修改源码、Dockerfile 或自行构建时才需要克隆仓库：

```bash
git clone https://github.com/Asiprin/cups-foo2zjs-airprint.git
cd cups-foo2zjs-airprint
```

### 2. 创建环境变量

```bash
cd /volume1/docker/cups-airprint
cp .env.example .env
vi .env
```

至少修改：

```text
CUPSPASSWORD=你的强密码
```

### 3. 登录 GHCR（私有镜像）

如果 GitHub Container Registry 镜像设置为私有，先登录：

```bash
echo '你的 GitHub Personal Access Token' | docker login ghcr.io -u Asiprin --password-stdin
```

建议使用有效期较短、只具备 `read:packages` 权限的 PAT。

### 4. 拉取并启动容器

```bash
docker compose pull
docker compose up -d
docker compose ps
```

`docker compose pull` 会根据 NAS 架构自动选择 amd64 或 arm64 镜像，不需要在 NAS 上编译。

### 5. 验证打印服务

```bash
curl http://127.0.0.1:631/printers/
```

也可以打开 CUPS 管理页面：

```text
http://NAS的IP:631/admin
```

队列名称：

```text
HP_LaserJet_CP_1025
```

### 6. 检查 USB 打印机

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

