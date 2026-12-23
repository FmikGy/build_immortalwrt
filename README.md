# ImmortalWrt CI：Redmi AX6000 + Super Gateway S20P + Xiaomi AC2100

用于 Redmi AX6000（MT7986）、Super Gateway S20P（MT7986A）与小米 AC2100 黑色圆筒版（MT7621）的 ImmortalWrt 云编译。

## 上游源码

当前支持在 Actions 中选择：

- [`padavanonly/immortalwrt-mt798x`](https://github.com/padavanonly/immortalwrt-mt798x)，分支 `openwrt-21.02`（Redmi AX6000）
- [`hanwckf/immortalwrt-mt798x`](https://github.com/hanwckf/immortalwrt-mt798x)，分支 `openwrt-21.02`（Redmi AX6000）
- [`padavanonly/immortalwrt-mt798x-6.6`](https://github.com/padavanonly/immortalwrt-mt798x-6.6)，分支 `openwrt-24.10-6.6`（Super Gateway S20P）
- [`FmikGy/immortalwrt-24.10`](https://github.com/FmikGy/immortalwrt-24.10)，分支 `openwrt-24.10`（Xiaomi AC2100）
- `all`：同时编译两个 AX6000 上游、S20P 和小米 AC2100

AX6000 与 S20P 编译都会先读取所选上游的 `defconfig/mt7986-ax6000.config`，继承相应的 MT7986 闭源 Wi-Fi、WED、WARP、HNAT 等配置，再清除上游预选设备并叠加本仓库对应的设备配置。S20P 使用独立的 `openwrt-24.10-6.6` 源码分支，不会套用 AX6000 的设备 profile。

小米 AC2100 从 `FmikGy/immortalwrt-24.10` 的 `openwrt-24.10` 最新提交构建 `ramips/mt7621`（Linux 6.6），不加载 AX6000 的 MT7986 defconfig。沿用 OpenSSH、SFTP 和 uHTTPd 服务，使用 Bootstrap，不安装 uHTTPd 专用设置页、MWAN3 Helper、OpenClash、TTYD 或 DDNS。

新上游使用 firewall4/nftables 与 mt76 Wi-Fi 驱动，原 5.10 上游的 HNAT 及超频方案不直接继承；不代表硬件加速已实机验证。24.10 固件使用独立 `fmikgy-24.10` Release 标识，不清理旧 `fmikgy`（5.10）固件。跨版本刷写前须确认当前系统、分区布局和可用的恢复方法。

选择 `all` 时四个构建任务分别在独立 GitHub Actions Job 中运行，各自使用独立源码、缓存、Artifact 与 Release，不会互相覆盖。

## 固件布局

Redmi AX6000 上游同时编译：

- `xiaomi_redmi-router-ax6000`：普通布局
- `xiaomi_redmi-router-ax6000-stock`：stock 原厂分区布局

S20P 单独编译：

- `supergateway_s20p`：Super Gateway S20P，生成该设备对应的 sysupgrade 固件

小米 AC2100 仅编译 `xiaomi_mi-router-ac2100`（黑色圆筒版），不适用于红米 AC2100（白色六天线）。

不同设备、不同分区布局的固件不要混用。刷写前请核对设备型号、U-Boot 与分区布局。

## LuCI 插件与主题

仅 Redmi AX6000 与 S20P 继续加入：

- `luci-app-openclash`

OpenClash 源码来自 [`vernesong/OpenClash`](https://github.com/vernesong/OpenClash) 的 `dev` 分支。每次编译都会重新浅克隆该分支最新提交，不使用 feeds 中的旧副本；Actions 日志与 Release 会记录实际提交号。

S20P 每次编译都会查询 [MetaCubeX/Mihomo](https://github.com/MetaCubeX/mihomo) 的 GitHub Latest Release（仅正式稳定版），自动下载对应版本的 `mihomo-linux-arm64-<版本号>.gz`，校验 GitHub Release API 提供的 SHA-256，解压并预装为 `/etc/openclash/core/clash_meta`。Actions / Release 说明会记录实际打包的 Mihomo 版本；无需手动更新版本号。此方案关闭 OpenClash 自带的旧核心下载选项，避免覆盖官方最新内核。构建服务器需要能够访问 `api.github.com` 和 `github.com`；若官方 Release 或下载不可用，构建会报错，不会静默退回旧内核。

S20P 额外加入：

- `luci-app-aurora-config`
- `luci-theme-aurora`
- `luci-app-ddns`
- `luci-app-diskman`
- `luci-app-dockerman`
- `luci-app-filebrowser-go`
- `luci-app-firewall`
- `luci-app-package-manager`
- `luci-app-samba4`
- `luci-app-smartdns`
- `luci-app-ttyd`
- `luci-app-uhttpd`
- `luci-app-upnp`
- `luci-app-vsftpd`
- `ua3f`：官方最新正式版 UA3F，包含 LuCI 管理页面及简体中文翻译
- `kmod-nft-queue`、`kmod-nft-tproxy`：UA3F 在 nftables 下使用的内核模块
- `kmod-wireguard`、`wireguard-tools`、`luci-proto-wireguard`：WireGuard 内核、工具及 LuCI 网络协议支持

UA3F 官方仓库将 LuCI 页面集成在 `ua3f` 包中，不需要额外的 `luci-app-ua3f`。每次构建通过 GitHub Latest Release 获取官方正式版并检出实际标签；查询或下载失败时停止构建，不回退到开发分支。WireGuard 通过 LuCI「网络 → 接口」添加 WireGuard 接口。

Aurora 两个软件包分别来自 [`eamonxg/luci-app-aurora-config`](https://github.com/eamonxg/luci-app-aurora-config) 与 [`eamonxg/luci-theme-aurora`](https://github.com/eamonxg/luci-theme-aurora) 的 `master` 分支。它们只在 S20P 构建时克隆，不会改变现有 AX6000 固件的软件包集合。

S20P 默认 LuCI 语言设为简体中文，并选择 Aurora 主题；各个已提供简体中文翻译的 LuCI 应用也会一并安装翻译包。 S20P 首次启动时会将 LAN 默认地址设为 `192.168.1.1`，子网掩码、DHCP 与 WAN 设置保持上游默认；该 UCI 默认脚本只执行一次。

## S20P USB 与存储支持

S20P 上游设备定义已经启用 USB 3.0，并包含 eMMC、NVMe 与基础文件系统支持。本仓库在此基础上额外选择常用 USB 外设驱动：

- USB 存储：USB Mass Storage、UAS
- 文件系统：ext4、FAT/VFAT、exFAT、NTFS3、Btrfs、F2FS
- USB 网卡 / 网络共享：CDC Ethernet、CDC-NCM、RNDIS、QMI、MBIM、iPhone tethering、ASIX、RTL8152/8153/8156、AQC111
- USB 蜂窝 modem / 串口：Option、WWAN、Qualcomm、Sierra Wireless、CH341、FTDI、CP210x
- 存储工具：block-mount、usbutils、parted、smartmontools、e2fsprogs、dosfstools

实际可用性仍取决于 USB 设备芯片、USB 线材、供电与驱动支持；驱动预装不代表每一种外设都经过实机验证。

## 系统与 SSH

所有构建统一使用 OpenSSH 替代 Dropbear：

- 安装 `openssh-server`、`openssh-keygen`、`openssh-sftp-server`
- 禁用 `dropbear`
- OpenSSH 配置允许 root 登录
- 开启 SSH 密码认证

所有设备保留 `uhttpd` 和 `uhttpd-mod-ubus` 供 LuCI 使用。小米 AC2100 不安装 uHTTPd 专用设置页（`luci-app-uhttpd`）、MWAN3 Helper、TTYD 或 DDNS，其它设备不变。

**注意：** OpenSSH 的 root 密码登录要求设备上的 root 已设置非空密码。请首次登录后立即设置强密码；不要将 SSH 密码登录直接暴露到公网。

## M.2 PCIe NVMe SSD

S20P 上游 `supergateway_s20-common` 设备 profile 已包含 `kmod-nvme`，设备树也启用了 PCIe 控制器。S20P 固件显式选择 `kmod-nvme` 并增加 `nvme-cli` 用户空间工具；其依赖的 `libnvme` / `libjson-c` 由软件包依赖自动带入。

常用命令：
```sh
nvme list
nvme id-ctrl /dev/nvme0
nvme smart-log /dev/nvme0
```

NVMe 分区可通过现有的 `parted` 管理，文件系统和挂载由已有的 ext4 / F2FS / FAT / NTFS3 / Btrfs 驱动及 `block-mount` 处理。注意：NVMe 驱动只能支持 PCIe/NVMe 模式的 M.2 SSD；若安装的是 SATA 协议 M.2 SSD，则需要 SATA/AHCI 控制器支持，不能由 `kmod-nvme` 驱动。

## MMC / eMMC / SD 卡管理

S20P 加入 ImmortalWrt 24.10 feed 中的 `mmc-utils`，安装命令为 `/sbin/mmc`。它是 MMC 子系统的用户空间管理工具，不是 LuCI 图形插件；用于读取 eMMC EXT_CSD 信息、查看设备能力，以及执行受支持的 MMC/SD 管理操作。S20P 设备配置已由上游提供 MMC 内核支持。

例如查看 eMMC 的 EXT_CSD：
```sh
mmc extcsd read /dev/mmcblk0
```

注意：`mmc-utils` 中部分写入、擦除、sanitize、boot 分区配置和写保护命令会直接修改存储设备，可能造成数据丢失或设备无法启动。执行前必须确认设备节点和命令参数；不要对不确定的设备运行破坏性操作。

## Shell 与性能测试

S20P 单独安装 GNU Bash 5.2.37，并将 root 在 `/etc/passwd` 中的登录 Shell 设为 `/bin/bash`。因此 OpenSSH 登录以及 TTYD 默认的 `/bin/login` 都会进入 Bash。BusyBox ash 仍保留，`/bin/sh` 不变，OpenWrt 的启动脚本继续使用 ash；Redmi AX6000 不受影响。

同时加入：

- `iperf3`：标准版网络吞吐量测试工具。服务端运行 `iperf3 -s`；客户端运行 `iperf3 -c <服务端IP>`。
- `coremark`：CPU 整数性能基准，启用 `-O3` 和 4 线程（对应 MT7986A 四核）。可运行 `/bin/coremark` 直接测试，或运行 `/etc/coremark.sh` 将结果写入 `/etc/bench.log`。

CoreMark 上游包带有一次性首启任务：首次启动会安排在凌晨 4 点执行一次测试，记录结果后移除该 cron 任务；不会每天持续占用 CPU。需要立即测试时可手动运行上述命令。

## opkg 软件源

固件首次启动时会自动把 `/etc/opkg/distfeeds.conf` 中的：

- `https://downloads.immortalwrt.org`
- `https://mirrors.vsean.net/openwrt`

统一替换为：

- `https://mirrors.pku.edu.cn/immortalwrt`

修改时使用 `sed -i.bak`，原始配置会保留为备份文件。

## 使用

进入 `Actions -> MTK-ALL -> Run workflow`：

- 选择 `padavanonly` 或 `hanwckf` 编译 Redmi AX6000
- 选择 `s20p` 编译 Super Gateway S20P
- 选择 `ac2100` 只编译小米 AC2100（黑色圆筒版）
- 选择 `all` 编译全部四个目标

需要调试时可开启 SSH。

## 配置结构

- `Config/Redmi-AX6000.txt`：Redmi AX6000 双布局设备选择
- `Config/Super-Gateway-S20P.txt`：Super Gateway S20P / Filogic 设备、LuCI 插件、UA3F、WireGuard、Bash、iperf3、CoreMark、mmc-utils、NVMe、简体中文与 USB 驱动配置
- `Config/GENERAL.txt`：通用构建配置，包括 OpenSSH、uHTTPd、TTYD、DDNS 等
- `Config/Xiaomi-AC2100.txt`：小米 AC2100 的 MT7621 设备选择
- `Config/PRIVATE.txt`：通用私人插件选择，AC2100 排除 OpenClash
- `Scripts/Packages.sh`：AX6000 与 S20P 每次拉取最新 OpenClash dev；S20P 额外获取 UA3F 最新正式版与 Aurora app/theme
- `Scripts/Download-Mihomo.sh`：S20P 每次构建时下载、校验并预装官方最新稳定版 Mihomo ARM64 内核
- `Scripts/Handles.sh`：源码修正扩展
- `Scripts/Settings.sh`：OpenSSH root 登录、S20P Bash 默认登录 Shell、简体中文默认语言与 opkg 北大镜像设置
- `.github/workflows/MTK-ALL.yml`：编译入口与设备 / 上游选择
- `.github/workflows/WRT-CORE.yml`：公共编译核心

最终完整 `.config` 会在每次编译后随固件一起上传，Release 页面同时显示实际进入固件的 LuCI 插件与主题列表。

## U-Boot

参考：[`hanwckf/bl-mt798x`](https://github.com/hanwckf/bl-mt798x)
