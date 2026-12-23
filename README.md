# Link NN6000 V2 固件

仅构建 Link NN6000 V2（Qualcomm IPQ60XX），保留 Wi-Fi 与无 Wi-Fi 两种配置。每次构建拉取 [VIKINGYFY/immortalwrt](https://github.com/VIKINGYFY/immortalwrt) 的 `main` 分支最新提交。

## 使用方法

1. 在 GitHub Actions 打开 **QCA-ALL | NN6000 V2**，点击 **Run workflow**。
2. 选择 `nn6000v2` 分支。
3. 选择 **Wi-Fi + 无 Wi-Fi（两版）**（默认）、**仅 Wi-Fi 版** 或 **仅无 Wi-Fi 版**。
4. 勾选 **TEST** 只生成配置，结果在 Actions Artifacts，不创建 Release。正常构建分别保留 Wi-Fi 与无 Wi-Fi 的最新正式发布；新固件和标签校验成功后才会清除同组旧发布，不删 Git 标签。

- `Config/IPQ60XX-WIFI-YES.txt`：Wi-Fi 版。
- `Config/IPQ60XX-WIFI-NO.txt`：无 Wi-Fi 版。
- `Config/GENERAL.txt`、`Config/PRIVATE.txt`：原有通用与机型配置。

源项目：[VIKINGYFY/OpenWRT-CI](https://github.com/VIKINGYFY/OpenWRT-CI)，保留原项目许可。
