#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

#移除luci-app-attendedsysupgrade
sed -i "/attendedsysupgrade/d" $(find ./feeds/luci/collections/ -type f -name "Makefile")
#修改默认主题
sed -i "s/luci-theme-bootstrap/luci-theme-$WRT_THEME/g" $(find ./feeds/luci/collections/ -type f -name "Makefile")
#修改immortalwrt.lan关联IP
sed -i "s/192\.168\.[0-9]*\.[0-9]*/$WRT_IP/g" $(find ./feeds/luci/modules/luci-mod-system/ -type f -name "flash.js")
#添加编译日期标识
sed -i "s/(\(luciversion || ''\))/(\1) + (' \/ $WRT_MARK-$WRT_DATE')/g" $(find ./feeds/luci/modules/luci-mod-status/ -type f -name "10_system.js")

WIFI_SH=$(find ./target/linux/qualcommax/base-files/etc/uci-defaults/ -type f -name "*set-wireless.sh" 2>/dev/null)
WIFI_UC="./package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc"
if [ -f "$WIFI_SH" ]; then
	#修改WIFI名称
	sed -i "s/BASE_SSID='.*'/BASE_SSID='$WRT_SSID'/g" $WIFI_SH
	#修改WIFI密码
	sed -i "s/BASE_WORD='.*'/BASE_WORD='$WRT_WORD'/g" $WIFI_SH
elif [ -f "$WIFI_UC" ]; then
	if grep -q "ssid: defaults?" "$WIFI_UC"; then
		#适配新版 ucode 无线配置
		sed -i "s|ssid: defaults?.*|ssid: '$WRT_SSID',|; s|key: defaults?.*|key: '$WRT_WORD',|" "$WIFI_UC"
	else
		#兼容原有无线配置格式（NN6000 V2）
		sed -i "s/ssid='.*'/ssid='$WRT_SSID'/g" "$WIFI_UC"
		sed -i "s/key='.*'/key='$WRT_WORD'/g" "$WIFI_UC"
	fi
fi

CFG_FILE="./package/base-files/files/bin/config_generate"
#修改默认IP地址
sed -i "s/192\.168\.[0-9]*\.[0-9]*/$WRT_IP/g" $CFG_FILE
#修改默认主机名
sed -i "s/hostname='.*'/hostname='$WRT_NAME'/g" $CFG_FILE

#配置文件修改
echo "CONFIG_PACKAGE_luci=y" >> ./.config
echo "CONFIG_LUCI_LANG_zh_Hans=y" >> ./.config
echo "CONFIG_PACKAGE_luci-theme-$WRT_THEME=y" >> ./.config
echo "CONFIG_PACKAGE_luci-app-$WRT_THEME-config=y" >> ./.config

#引入私有扩展配置
if [ -f "$GITHUB_WORKSPACE/Config/PRIVATE.txt" ]; then
	echo "Applying private configurations from PRIVATE.txt..."
	cat $GITHUB_WORKSPACE/Config/PRIVATE.txt >> ./.config
fi

#手动调整的插件
if [ -n "$WRT_PACKAGE" ]; then
	echo -e "$WRT_PACKAGE" >> ./.config
fi

#无WIFI配置标志
if [[ "${WRT_CONFIG,,}" == *"wifi"* && "${WRT_CONFIG,,}" == *"no"* ]]; then
	echo "WRT_WIFI=wifi-no" >> $GITHUB_ENV
fi

#高通平台调整
DTS_PATH="./target/linux/qualcommax/dts/"
if [[ "${WRT_TARGET^^}" == *"QUALCOMMAX"* ]]; then
	#无WIFI配置调整Q6大小
	if [[ "${WRT_CONFIG,,}" == *"wifi"* && "${WRT_CONFIG,,}" == *"no"* ]]; then
		find $DTS_PATH -type f ! -iname '*nowifi*' -exec sed -i 's/ipq\(6018\|8074\).dtsi/ipq\1-nowifi.dtsi/g' {} +
		echo "qualcommax set up nowifi successfully!"
	fi
fi

# OpenSSH：允许 root 使用密码登录
mkdir -p ./package/base-files/files/etc/ssh/sshd_config.d

cat > ./package/base-files/files/etc/ssh/sshd_config.d/99-openwrt.conf <<'EOF'
PermitRootLogin yes
PasswordAuthentication yes
EOF

# GNU Bash is the default interactive login shell for root.
# Do not alter /bin/sh or the BusyBox ash used by system scripts.
ROOT_PASSWD_FILE="./package/base-files/files/etc/passwd"
if [ ! -f "$ROOT_PASSWD_FILE" ]; then
    echo "Root passwd file not found: $ROOT_PASSWD_FILE" >&2
    exit 1
fi
ROOT_SHELL="$(awk -F: '$1 == "root" { print $7; exit }' "$ROOT_PASSWD_FILE")"
if [ "$ROOT_SHELL" = "/bin/ash" ]; then
    awk -F: 'BEGIN { OFS = ":" } $1 == "root" { $7 = "/bin/bash" } { print }' "$ROOT_PASSWD_FILE" > "${ROOT_PASSWD_FILE}.tmp" || exit 1
    mv "${ROOT_PASSWD_FILE}.tmp" "$ROOT_PASSWD_FILE" || exit 1
elif [ "$ROOT_SHELL" != "/bin/bash" ]; then
    echo "Unexpected root login shell: ${ROOT_SHELL:-missing}" >&2
    exit 1
fi
grep -q '^root:[^:]*:0:0:root:/root:/bin/bash$' "$ROOT_PASSWD_FILE" || {
    echo "Unable to set root login shell to /bin/bash" >&2
    exit 1
}

# APK：与 MTK 机型保持一致，首启后切换为北京大学 ImmortalWrt 镜像。
# 排在上游中文初始化脚本之后，仅调整官方/vsean 的默认软件源。
mkdir -p ./package/base-files/files/etc/uci-defaults || exit 1
cat > ./package/base-files/files/etc/uci-defaults/99-z-apk-pku-mirror <<'EOF' || exit 1
#!/bin/sh

DISTFEEDS="/etc/apk/repositories.d/distfeeds.list"
[ -f "$DISTFEEDS" ] || exit 0

# 保留 snapshots、targets、架构及 feeds 子路径，不修改自定义源。
if grep -Eq 'https://(downloads\.immortalwrt\.org|mirrors\.vsean\.net/openwrt)/' "$DISTFEEDS"; then
    sed -i.pku.bak \
        -e 's,https://downloads\.immortalwrt\.org/,https://mirrors.pku.edu.cn/immortalwrt/,g' \
        -e 's,https://mirrors\.vsean\.net/openwrt/,https://mirrors.pku.edu.cn/immortalwrt/,g' \
        "$DISTFEEDS" || exit 1
fi

exit 0
EOF
chmod +x ./package/base-files/files/etc/uci-defaults/99-z-apk-pku-mirror || exit 1
