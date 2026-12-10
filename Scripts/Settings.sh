#!/bin/bash
set -e

# MT7986 设备编译设置扩展入口。
# AX6000 与 S20P 均继承所选上游的 defconfig/mt7986-ax6000.config，
# 再依次叠加各自设备配置、GENERAL.txt 与 PRIVATE.txt。

# OpenSSH：首启时直接修改 sshd_config，允许 root 登录并开启密码认证。
mkdir -p ./package/base-files/files/etc/uci-defaults
cat > ./package/base-files/files/etc/uci-defaults/99-openssh-root <<'EOF'
#!/bin/sh

SSHD_CONFIG="/etc/ssh/sshd_config"
[ -f "$SSHD_CONFIG" ] || exit 0

if grep -qE '^[#[:space:]]*PermitRootLogin[[:space:]]+' "$SSHD_CONFIG"; then
    sed -i -E 's|^[#[:space:]]*PermitRootLogin[[:space:]].*|PermitRootLogin yes|' "$SSHD_CONFIG"
else
    echo 'PermitRootLogin yes' >> "$SSHD_CONFIG"
fi

if grep -qE '^[#[:space:]]*PasswordAuthentication[[:space:]]+' "$SSHD_CONFIG"; then
    sed -i -E 's|^[#[:space:]]*PasswordAuthentication[[:space:]].*|PasswordAuthentication yes|' "$SSHD_CONFIG"
else
    echo 'PasswordAuthentication yes' >> "$SSHD_CONFIG"
fi

# Ensure the OpenSSH daemon starts automatically after first boot.
[ -x /etc/init.d/sshd ] && /etc/init.d/sshd enable

exit 0
EOF
chmod +x ./package/base-files/files/etc/uci-defaults/99-openssh-root

# S20P：首启时将 LuCI 默认语言设置为简体中文（翻译包在设备配置中选择）。
if [[ "${WRT_CONFIG:-}" == "Super-Gateway-S20P" ]]; then
    # 仅 S20P 将 root 的交互登录 Shell 改为 GNU Bash。
    # /bin/sh 仍保持 BusyBox ash，避免影响 OpenWrt 启动脚本。
    ROOT_PASSWD_FILE="./package/base-files/files/etc/passwd"
    if [ ! -f "$ROOT_PASSWD_FILE" ]; then
        echo "Root passwd file not found: $ROOT_PASSWD_FILE"
        exit 1
    fi
    if grep -q '^root:[^:]*:0:0:root:/root:/bin/ash
    # uci-defaults 成功执行后会被系统移除，不会在后续重启时覆盖用户修改。
    cat > ./package/base-files/files/etc/uci-defaults/99-s20p-lan-ip <<'EOF'
#!/bin/sh

uci -q set network.lan.ipaddr='192.168.1.1'
uci -q commit network

exit 0
EOF
    chmod +x ./package/base-files/files/etc/uci-defaults/99-s20p-lan-ip

    cat > ./package/base-files/files/etc/uci-defaults/99-luci-language-zh-cn <<'EOF'
#!/bin/sh

uci -q set luci.main.lang='zh_cn'
uci -q commit luci

exit 0
EOF
    chmod +x ./package/base-files/files/etc/uci-defaults/99-luci-language-zh-cn
fi

# opkg：首启后统一切换为北京大学 ImmortalWrt 镜像。
# 同时兼容上游默认 downloads.immortalwrt.org 与其首次启动后使用的 vsean 镜像。
cat > ./package/base-files/files/etc/uci-defaults/99-opkg-pku-mirror <<'EOF'
#!/bin/sh

DISTFEEDS="/etc/opkg/distfeeds.conf"
[ -f "$DISTFEEDS" ] || exit 0

sed -e 's,https://downloads.immortalwrt.org,https://mirrors.pku.edu.cn/immortalwrt,g' \
    -e 's,https://mirrors.vsean.net/openwrt,https://mirrors.pku.edu.cn/immortalwrt,g' \
    -i.bak "$DISTFEEDS"

exit 0
EOF
chmod +x ./package/base-files/files/etc/uci-defaults/99-opkg-pku-mirror
 "$ROOT_PASSWD_FILE"; then
        sed -i -E 's#^(root:[^:]*:0:0:root:/root):/bin/ash$#\\1:/bin/bash#' "$ROOT_PASSWD_FILE"
    fi
    if ! grep -q '^root:[^:]*:0:0:root:/root:/bin/bash
    # uci-defaults 成功执行后会被系统移除，不会在后续重启时覆盖用户修改。
    cat > ./package/base-files/files/etc/uci-defaults/99-s20p-lan-ip <<'EOF'
#!/bin/sh

uci -q set network.lan.ipaddr='192.168.1.1'
uci -q commit network

exit 0
EOF
    chmod +x ./package/base-files/files/etc/uci-defaults/99-s20p-lan-ip

    cat > ./package/base-files/files/etc/uci-defaults/99-luci-language-zh-cn <<'EOF'
#!/bin/sh

uci -q set luci.main.lang='zh_cn'
uci -q commit luci

exit 0
EOF
    chmod +x ./package/base-files/files/etc/uci-defaults/99-luci-language-zh-cn
fi

# opkg：首启后统一切换为北京大学 ImmortalWrt 镜像。
# 同时兼容上游默认 downloads.immortalwrt.org 与其首次启动后使用的 vsean 镜像。
cat > ./package/base-files/files/etc/uci-defaults/99-opkg-pku-mirror <<'EOF'
#!/bin/sh

DISTFEEDS="/etc/opkg/distfeeds.conf"
[ -f "$DISTFEEDS" ] || exit 0

sed -e 's,https://downloads.immortalwrt.org,https://mirrors.pku.edu.cn/immortalwrt,g' \
    -e 's,https://mirrors.vsean.net/openwrt,https://mirrors.pku.edu.cn/immortalwrt,g' \
    -i.bak "$DISTFEEDS"

exit 0
EOF
chmod +x ./package/base-files/files/etc/uci-defaults/99-opkg-pku-mirror
 "$ROOT_PASSWD_FILE"; then
        echo "Unable to set S20P root login shell to /bin/bash"
        exit 1
    fi

    # S20P：首次启动时将 LAN 默认地址设为 192.168.1.1。
    # uci-defaults 成功执行后会被系统移除，不会在后续重启时覆盖用户修改。
    cat > ./package/base-files/files/etc/uci-defaults/99-s20p-lan-ip <<'EOF'
#!/bin/sh

uci -q set network.lan.ipaddr='192.168.1.1'
uci -q commit network

exit 0
EOF
    chmod +x ./package/base-files/files/etc/uci-defaults/99-s20p-lan-ip

    cat > ./package/base-files/files/etc/uci-defaults/99-luci-language-zh-cn <<'EOF'
#!/bin/sh

uci -q set luci.main.lang='zh_cn'
uci -q commit luci

exit 0
EOF
    chmod +x ./package/base-files/files/etc/uci-defaults/99-luci-language-zh-cn
fi

# opkg：首启后统一切换为北京大学 ImmortalWrt 镜像。
# 同时兼容上游默认 downloads.immortalwrt.org 与其首次启动后使用的 vsean 镜像。
cat > ./package/base-files/files/etc/uci-defaults/99-opkg-pku-mirror <<'EOF'
#!/bin/sh

DISTFEEDS="/etc/opkg/distfeeds.conf"
[ -f "$DISTFEEDS" ] || exit 0

sed -e 's,https://downloads.immortalwrt.org,https://mirrors.pku.edu.cn/immortalwrt,g' \
    -e 's,https://mirrors.vsean.net/openwrt,https://mirrors.pku.edu.cn/immortalwrt,g' \
    -i.bak "$DISTFEEDS"

exit 0
EOF
chmod +x ./package/base-files/files/etc/uci-defaults/99-opkg-pku-mirror
