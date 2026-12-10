#!/bin/bash
set -e

# MT7986 设备软件包扩展入口。
# OpenClash 每次构建均拉取官方 dev 分支最新提交；S20P 额外加入 UA3F 与 Aurora。

UPDATE_PACKAGE() {
    local PKG_NAME="$1"
    local PKG_REPO="$2"
    local PKG_BRANCH="$3"
    local PKG_SPECIAL="$4"
    local REPO_NAME="${PKG_REPO#*/}"

    find ../feeds/luci/ ../feeds/packages/ -maxdepth 3 -type d -iname "*${PKG_NAME}*" -prune -exec rm -rf {} + 2>/dev/null || true

    rm -rf "$REPO_NAME"
    git clone --depth=1 --single-branch --branch "$PKG_BRANCH" "https://github.com/${PKG_REPO}.git"

    local PKG_COMMIT
    PKG_COMMIT="$(git -C "$REPO_NAME" rev-parse HEAD)"
    echo "[Packages] ${PKG_NAME} (${PKG_BRANCH}) commit: ${PKG_COMMIT}"
    if [[ "$PKG_NAME" == "openclash" && -n "${GITHUB_ENV:-}" ]]; then
        echo "OPENCLASH_COMMIT=${PKG_COMMIT}" >> "$GITHUB_ENV"
    fi

    if [[ "$PKG_SPECIAL" == "pkg" ]]; then
        find "./$REPO_NAME" -mindepth 1 -maxdepth 4 -type d -iname "*${PKG_NAME}*" -prune -exec cp -rf {} ./ \;
        rm -rf "$REPO_NAME"
    fi
}

UPDATE_PACKAGE "openclash" "vernesong/OpenClash" "dev" "pkg"

if [[ "${WRT_CONFIG:-}" == "Super-Gateway-S20P" ]]; then
    # UA3F v3.7.0：官方源码包自带 LuCI 页面与简体中文翻译。
    UA3F_TAG="v3.7.0"
    rm -rf ./UA3F
    git clone --depth=1 --single-branch --branch "$UA3F_TAG" \
        https://github.com/SunBK201/UA3F.git ./UA3F
    UA3F_COMMIT="$(git -C ./UA3F rev-parse HEAD)"
    echo "[Packages] UA3F ${UA3F_TAG} commit: ${UA3F_COMMIT}"
    if [[ -n "${GITHUB_ENV:-}" ]]; then
        {
            echo "UA3F_VERSION=${UA3F_TAG}"
            echo "UA3F_COMMIT=${UA3F_COMMIT}"
        } >> "$GITHUB_ENV"
    fi

    UPDATE_PACKAGE "luci-app-aurora-config" "eamonxg/luci-app-aurora-config" "master" ""
    UPDATE_PACKAGE "luci-theme-aurora" "eamonxg/luci-theme-aurora" "master" ""
fi
