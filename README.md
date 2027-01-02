# ImmortalWrt 固件云编译

基于 GitHub Actions 的个人 ImmortalWrt 固件构建仓库，面向 MediaTek 与 Qualcomm 路由器。按机型定制软件包、自动跟踪指定源码分支，并在构建成功后发布固件。

[**下载固件 Releases**](https://github.com/FmikGy/build_immortalwrt/releases) · [**开始构建 Actions**](https://github.com/FmikGy/build_immortalwrt/actions)

## 支持设备

| 机型 | 平台 | 上游源码 / 分支 | 构建入口 |
| --- | --- | --- | --- |
| Redmi AX6000 | MT7986 | [padavanonly/immortalwrt-mt798x](https://github.com/padavanonly/immortalwrt-mt798x) · `openwrt-21.02` | MTK-ALL · Redmi AX6000 - padavanonly (21.02) |
| Redmi AX6000 | MT7986 | [hanwckf/immortalwrt-mt798x](https://github.com/hanwckf/immortalwrt-mt798x) · `openwrt-21.02` | MTK-ALL · Redmi AX6000 - hanwckf (21.02) |
| Super Gateway S20P | MT7986A / Filogic | [padavanonly/immortalwrt-mt798x-6.6](https://github.com/padavanonly/immortalwrt-mt798x-6.6) · `openwrt-24.10-6.6` | MTK-ALL · Super Gateway S20P - padavanonly (6.6) |
| 小米 AC2100（黑色圆筒） | MT7621 | [FmikGy/immortalwrt-24.10](https://github.com/FmikGy/immortalwrt-24.10/tree/ac2100-vendor-wifi-hnat) · `ac2100-vendor-wifi-hnat` | MTK-ALL · 小米 AC2100（黑色圆筒）- FmikGy (24.10 Vendor Wi-Fi/HNAT) |
| Link NN6000 V2 | IPQ60XX | [VIKINGYFY/immortalwrt](https://github.com/VIKINGYFY/immortalwrt) · `main` | QCA-ALL · `nn6000v2` 分支 |

仓库的 `main` 分支负责编译前三种 MTK 机型；[nn6000v2](https://github.com/FmikGy/build_immortalwrt/tree/nn6000v2) 分支专用于 NN6000 V2。每次构建浅克隆指定源码分支当时的最新提交。使用个人 fork 的构建跟踪 fork 的最新状态，不会自动将官方上游未同步的变更合并进 fork。

## 快速开始

### MediaTek：AX6000 / S20P / AC2100

打开 [Actions → MTK-ALL](https://github.com/FmikGy/build_immortalwrt/actions/workflows/MTK-ALL.yml)，点击 **Run workflow**，选择 `main` 分支及以下构建目标：

- **Redmi AX6000 - padavanonly (21.02)**：AX6000，padavanonly 上游。
- **Redmi AX6000 - hanwckf (21.02)**：AX6000，hanwckf 上游。
- **Super Gateway S20P - padavanonly (6.6)**：S20P。
- **小米 AC2100（黑色圆筒）- FmikGy (24.10 Vendor Wi-Fi/HNAT)**：小米 AC2100（24.10 厂商无线 / HNAT）。
- **全部 MTK 设备（4 个构建任务）**：并行执行上述四个 MTK 构建任务，不包含 NN6000 V2。
- `WRT_SSH`：可选的编译前 SSH 调试开关。

### Qualcomm：NN6000 V2

打开 [Actions → QCA-ALL](https://github.com/FmikGy/build_immortalwrt/actions/workflows/QCA-ALL.yml)，点击 **Run workflow**。

1. **将 Use workflow from 切换为 `nn6000v2`**。默认 `main` 上的 QCA-ALL 仅提示选择分支，不执行固件构建。
2. 选择固件版本：**Wi-Fi + 无 Wi-Fi（两版）**（默认）、**仅 Wi-Fi 版** 或 **仅无 Wi-Fi 版**。
3. 勾选 `TEST` 只生成配置文件，不编译或发布固件；可在 Artifacts 下载。
4. 可通过 `PACKAGE` 追加自定义 Kconfig 选项，多个选项用字面量 `\n` 隔开。

自建仓库如需发布 NN6000 V2 固件，请在 Settings → Secrets and variables → Actions 添加仓库 Secret `WRT_RELEASE_TOKEN`。使用仅授权该仓库的 fine-grained PAT，授予 Contents 和 Workflows 读写权限。不要把 Token 写进配置或日志。编译产物会先保存为 Artifact，再单独发布。

## 个性化固件

各机型以对应上游的软件包和设备配置为基础，以下列出本仓库主动设置的主要功能；完整软件包以实际构建的 `.config` 与 manifest 为准。

### Redmi AX6000

- 分别采用 padavanonly 与 hanwckf 源码，继承各自的 MT7986 defconfig（闭源 Wi-Fi、WED/WARP/HNAT 等上游配置）。
- 同时选中普通布局 `xiaomi_redmi-router-ax6000` 和原厂 stock 布局 `xiaomi_redmi-router-ax6000-stock`。
- OpenClash、DDNS、TTYD、uHTTPd 服务及设置页、OpenSSH/SFTP。

### Super Gateway S20P

- 设备：`supergateway_s20p`，内核系列 Linux 6.6，独立设备配置。
- 界面：Aurora 主题及设置页，LuCI 简体中文，默认 LAN 地址 `192.168.1.1`。
- 网络：OpenClash、UA3F、SmartDNS、WireGuard、UPnP、DDNS、防火墙。
- 文件与存储：DiskMan、Dockerman、FileBrowser Go、Samba 4、VSFTPD；eMMC/NVMe、USB 存储、ext4/FAT/exFAT/NTFS3/Btrfs/F2FS。
- 外设：USB 网卡（ASIX、RTL8152/8153/8156、AQC111）、Android/iPhone 网络共享、QMI/MBIM modem、常见 USB 转串口驱动。
- 系统：OpenSSH/SFTP、TTYD、root 默认交互 Shell 为 Bash；保留 BusyBox ash 作为 `/bin/sh`。
- 工具：iperf3、四线程 CoreMark（O3）、mmc-utils、nvme-cli、usbutils、parted、smartmontools。

### 小米 AC2100（黑色圆筒）

- 设备：`xiaomi_mi-router-ac2100`（`ramips/mt7621`），**不是红米 AC2100**。
- 源码：个人 24.10 fork 的 `ac2100-vendor-wifi-hnat` 分支，Linux 6.6。继承上游 `configs/ac2100-vendor.config`，预装 MT7603E/MT7615D 厂商无线驱动、`ac2100-wifi`、`ac2100-bndstrg` 和 SDK HNAT，排除冲突的 mt76/wpad 无线栈。
- 厂商无线与 SDK HNAT 默认关闭；首次使用建议通过有线 LuCI 配置 Wi-Fi。启用 SDK HNAT 前需关闭 firewall4 的流卸载，SDK 内核不自动回退到原生硬件卸载。详见 [上游移植说明](https://github.com/FmikGy/immortalwrt-24.10/blob/ac2100-vendor-wifi-hnat/docs/ac2100-vendor-port.md)。
- 默认 LuCI 主题为 Aurora（`luci-theme-aurora`），保留 LuCI 依赖的 Bootstrap 作为备用，不安装 Argon；保留 OpenSSH/SFTP、`uhttpd`、`uhttpd-mod-ubus`。
- 不安装 OpenClash、TTYD、DDNS、MWAN3 Helper，也不安装 uHTTPd 专用 LuCI 设置页（`luci-app-uhttpd`）。
- 当前 fork 含 [AC2100 1100 MHz 超频补丁](https://github.com/FmikGy/immortalwrt-24.10/commit/5fef5e3697deef5012b3fc479f617e8a2e76545b)，相较原厂 880 MHz 提高 25%。仅在满足时钟条件时设置 CPU PLL，否则保留 bootloader 频率；实际稳定性尚需实机验证。
- 厂商版 Release 标识为 `fmikgy-24.10-vendor-wifi-hnat`；原 24.10 mt76 版（`fmikgy-24.10`）及旧 Linux 5.10 版（`fmikgy`）分别保留。不能假定跨无线驱动、内核或 HNAT 实现的配置兼容。

### Link NN6000 V2

- 设备：`link_nn6000-v2`（`qualcommax/ipq60xx`）；Wi-Fi 与无 Wi-Fi 两版分别独立发布。
- 界面：Aurora 主题及设置页，简体中文。默认管理地址 `192.168.1.1`。
- 网络：OpenClash、UA3F、WireGuard、UPnP、DDNS；不预装 SmartDNS 及其 LuCI 管理插件。
- 频率控制：`cpufreq`、`luci-app-cpufreq`。
- 存储：Dockerman、DiskMan、FileBrowser Go、Samba 4、VSFTPD，USB 存储及常用文件系统驱动。
- 外设：USB 网卡、手机网络共享、蜂窝 modem 等。
- 系统：OpenSSH/SFTP、TTYD、uHTTPd、Node.js 22 + npm、iperf3、htop、nano，root 默认登录 Shell 为 Bash（保留 `/bin/sh` 的 BusyBox ash）。
- 显式排除 HomeProxy、自动重启、GECOOS AC、Mini Disk Manager、Partexp、WolUltra 和 Dropbear。

## 软件包与版本策略

- **OpenClash**：AX6000 和 S20P 跟踪 [官方 dev 分支](https://github.com/vernesong/OpenClash)，NN6000 V2 跟踪 [最新正式版](https://github.com/vernesong/OpenClash/releases/latest) 的标签，均重新获取源码。
- **Mihomo**：S20P 与 NN6000 V2 从 [MetaCubeX/Mihomo](https://github.com/MetaCubeX/mihomo/releases/latest) 获取最新正式版 ARM64 内核，验证 SHA-256 后预装至 OpenClash；下载或校验失败时停止构建。
- **UA3F**：S20P 与 NN6000 V2 跟踪 [SunBK201/UA3F 最新正式版](https://github.com/SunBK201/UA3F/releases/latest)，不使用预发布版或固定旧版本；官方包 `ua3f` 自带 LuCI 页面。
- **Aurora**：AC2100 从 [openwrt-aurora](https://github.com/eamonxg/openwrt-aurora/tree/main/themes/luci-theme-aurora) 的 `main` 获取主题源码（仅主题包）；S20P 另外安装 [luci-app-aurora-config](https://github.com/eamonxg/luci-app-aurora-config) 设置页。
- MTK 固件首次启动尝试将 opkg 软件源的 ImmortalWrt 官方或 vsean 地址替换为北大 ImmortalWrt 镜像；NN6000 V2 两版同样将 APK 默认软件源切换到该镜像，均保留备份和原仓库子路径。

## Release 与缓存管理

- MTK 按 **设备配置 + 上游标识** 独立管理；NN6000 V2 的 Wi-Fi 与无 Wi-Fi 各自独立。
- 同一组只保留最新正式 Release。必须先完成新固件上传、发布和 Git tag 校验，才会清理该组更早的正式 Release 及附件；不删除 Git tags，也不清理别组固件。
- Release 记录构建配置提交、实际源码提交与构建记录，附固件、完整配置和可用的 manifest。
- 构建产物也会保存为 Actions Artifact，即使 Release 发布失败也可从对应运行记录查找。
- `Auto-Clean` 只清理过期 Actions 运行记录；`Cache-Clean` 定期清理构建缓存，不删除 Release。

## 配置结构

| 文件 / 目录 | 说明 |
| --- | --- |
| [Config/GENERAL.txt](Config/GENERAL.txt) | MTK 通用配置 |
| [Config/PRIVATE.txt](Config/PRIVATE.txt) | MTK 私人插件配置 |
| [Config/Redmi-AX6000.txt](Config/Redmi-AX6000.txt) | AX6000 双布局 |
| [Config/Super-Gateway-S20P.txt](Config/Super-Gateway-S20P.txt) | S20P 机型与功能配置 |
| [Config/Xiaomi-AC2100.txt](Config/Xiaomi-AC2100.txt) | AC2100 机型配置 |
| [nn6000v2/Config](https://github.com/FmikGy/build_immortalwrt/tree/nn6000v2/Config) | NN6000 V2 通用、私人及 Wi-Fi / 无 Wi-Fi 配置 |
| [Scripts/](Scripts/) | 软件包获取、适配与首启设置 |
| [.github/workflows/](.github/workflows/) | 构建、发布及清理工作流 |

## 刷写前注意事项

- 下载对应机型、上游和分区布局的固件，不混用 Redmi AX6000 普通/stock、Xiaomi/Redmi AC2100 或 NN6000 的不同设备固件。
- 跨源码、跨内核升级前核对 U-Boot/Breed、分区布局和恢复方式，备份原配置及可恢复固件；不要默认保留旧设置。
- 超频、硬件 NAT、流量卸载及外设支持需在实机上验证，构建成功并不代表实际稳定运行。
- 固件允许 OpenSSH root 密码登录。首次启动请设置强密码并修改默认无线密码，不要将 SSH 密码登录直接暴露给公网。
- 本仓库为个人定制构建，刷写及使用风险自行承担。

## 致谢

感谢 [ImmortalWrt](https://github.com/immortalwrt/immortalwrt)、[padavanonly](https://github.com/padavanonly)、[hanwckf](https://github.com/hanwckf)、[VIKINGYFY/OpenWRT-CI](https://github.com/VIKINGYFY/OpenWRT-CI) 及各软件包作者。

MT798x U-Boot 参考：[hanwckf/bl-mt798x](https://github.com/hanwckf/bl-mt798x)。

