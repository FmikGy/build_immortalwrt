# Link NN6000 V2 固件

仅构建 Link NN6000 V2（Qualcomm IPQ60XX），保留 Wi-Fi 与无 Wi-Fi 两种配置。每次构建拉取 [VIKINGYFY/immortalwrt](https://github.com/VIKINGYFY/immortalwrt) 的 `main` 分支最新提交。

## 软件包版本与 Shell

- OpenClash 每次按 [官方最新正式 Release](https://github.com/vernesong/OpenClash/releases/latest) 的标签检出源码，不再使用 dev 分支。
- 两个版本均预装 [Mihomo 最新正式版 ARM64](https://github.com/MetaCubeX/mihomo/releases/latest) 至 `/etc/openclash/core/clash_meta`，校验官方 SHA-256 和 AArch64 ELF；只生成配置的 TEST 不下载二进制。
- 两版首次启动后将默认 APK 软件源切换至 [北京大学 ImmortalWrt 镜像](https://mirrors.pku.edu.cn/immortalwrt/)，保留原有仓库子路径及 `.pku.bak` 备份，不修改自定义源。
- 不预装 SmartDNS 及其 LuCI 管理插件（Wi-Fi 与无 Wi-Fi 两版）。
- UA3F 继续跟踪 [官方最新正式版](https://github.com/SunBK201/UA3F/releases/latest)，不固定旧版本。
- 预装 Bash，root 默认登录 Shell 为 `/bin/bash`，系统 `/bin/sh` 仍保留 BusyBox ash。
- 正式 Release 记录实际 OpenClash / UA3F 标签、源码提交及 Mihomo 版本与校验值。获取失败时停止构建。

## 使用方法

1. 在 GitHub Actions 打开 **QCA-ALL | NN6000 V2**，点击 **Run workflow**。
2. 选择 `nn6000v2` 分支。
3. 选择 **Wi-Fi + 无 Wi-Fi（两版）**（默认）、**仅 Wi-Fi 版** 或 **仅无 Wi-Fi 版**。
4. 勾选 **TEST** 只生成配置，结果在 Actions Artifacts，不创建 Release。正常构建分别保留 Wi-Fi 与无 Wi-Fi 的最新正式发布；新固件和标签校验成功后才会清除同组旧发布，不删 Git 标签。

- `Config/IPQ60XX-WIFI-YES.txt`：Wi-Fi 版。
- `Config/IPQ60XX-WIFI-NO.txt`：无 Wi-Fi 版。
- `Config/GENERAL.txt`、`Config/PRIVATE.txt`：原有通用与机型配置。

源项目：[VIKINGYFY/OpenWRT-CI](https://github.com/VIKINGYFY/OpenWRT-CI)，保留原项目许可。
