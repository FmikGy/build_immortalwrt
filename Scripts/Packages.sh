#!/bin/bash
set -e

# MT7986 设备软件包扩展入口。
# OpenClash 对所有现有构建保留；Aurora 仅加入 Super Gateway S20P。

UPDATE_PACKAGE() {
    local PKG_NAME="$1"
    local PKG_REPO="$2"
    local PKG_BRANCH="$3"
    local PKG_SPECIAL="$4"
    local REPO_NAME="${PKG_REPO#*/}"

    find ../feeds/luci/ ../feeds/packages/ -maxdepth 3 -type d -iname "*${PKG_NAME}*" -prune -exec rm -rf {} + 2>/dev/null || true

    rm -rf "$REPO_NAME"
    git clone --depth=1 --single-branch --branch "$PKG_BRANCH" "https://github.com/${PKG_REPO}.git"

    if [[ "$PKG_SPECIAL" == "pkg" ]]; then
        find "./$REPO_NAME" -mindepth 1 -maxdepth 4 -type d -iname "*${PKG_NAME}*" -prune -exec cp -rf {} ./ \;
        rm -rf "$REPO_NAME"
    fi
}

UPDATE_PACKAGE "openclash" "vernesong/OpenClash" "dev" "pkg"

if [[ "${WRT_CONFIG:-}" == "Super-Gateway-S20P" ]]; then
    UPDATE_PACKAGE "luci-app-aurora-config" "eamonxg/luci-app-aurora-config" "master" ""
    UPDATE_PACKAGE "luci-theme-aurora" "eamonxg/luci-theme-aurora" "master" ""
fi
