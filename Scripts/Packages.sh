#!/bin/bash
set -e

# 设备软件包扩展入口。
# 除小米 AC2100 外，OpenClash 每次构建均拉取官方 dev 分支最新提交。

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

INSTALL_UA3F_STABLE() {
    local release tag commit
    release="$(curl -fsSL --retry 3 --connect-timeout 10 --max-time 30 \
        https://api.github.com/repos/SunBK201/UA3F/releases/latest)" || {
        echo "[Packages] Could not fetch the latest official UA3F release." >&2
        return 1
    }
    tag="$(jq -er 'select(.draft == false and .prerelease == false) | .tag_name | strings | select(length > 0)' \
        <<< "$release")" || {
        echo "[Packages] No stable UA3F release tag was returned." >&2
        return 1
    }
    git check-ref-format "refs/tags/$tag" || return 1

    rm -rf ./UA3F || return 1
    git init -q ./UA3F || return 1
    git -C ./UA3F fetch --quiet --depth=1 --no-tags \
        https://github.com/SunBK201/UA3F.git "refs/tags/$tag" || return 1
    git -C ./UA3F checkout --quiet --detach FETCH_HEAD || return 1
    test -f ./UA3F/openwrt/Makefile || {
        echo "[Packages] UA3F release does not contain the expected package Makefile." >&2
        return 1
    }
    commit="$(git -C ./UA3F rev-parse HEAD)" || return 1
    echo "[Packages] UA3F ${tag} commit: ${commit}"
    if [[ -n "${GITHUB_ENV:-}" ]]; then
        printf 'UA3F_VERSION=%s\nUA3F_COMMIT=%s\n' "$tag" "$commit" >> "$GITHUB_ENV" || return 1
    fi
}

if [[ "${WRT_CONFIG:-}" != "Xiaomi-AC2100" ]]; then
    UPDATE_PACKAGE "openclash" "vernesong/OpenClash" "dev" "pkg"
fi

if [[ "${WRT_CONFIG:-}" == "Super-Gateway-S20P" ]]; then
    INSTALL_UA3F_STABLE || exit 1

    UPDATE_PACKAGE "luci-app-aurora-config" "eamonxg/luci-app-aurora-config" "master" ""
    UPDATE_PACKAGE "luci-theme-aurora" "eamonxg/luci-theme-aurora" "master" ""
fi

# Aurora moved to the openwrt-aurora monorepo; install only the theme for AC2100.
if [[ "${WRT_CONFIG:-}" == "Xiaomi-AC2100" ]]; then
    UPDATE_PACKAGE "luci-theme-aurora" "eamonxg/openwrt-aurora" "main" "pkg"
    test -f ./luci-theme-aurora/Makefile || {
        echo "[Packages] Aurora theme package missing from upstream." >&2
        exit 1
    }
fi
