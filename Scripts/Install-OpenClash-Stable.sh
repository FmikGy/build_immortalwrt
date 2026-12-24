#!/usr/bin/env bash
set -euo pipefail

: "${GITHUB_WORKSPACE:?GITHUB_WORKSPACE is required}"
: "${GITHUB_ENV:?GITHUB_ENV is required}"
cd "$GITHUB_WORKSPACE/wrt/package"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# Query the official latest formal release. Never fall back to dev.
API_URL="https://api.github.com/repos/vernesong/OpenClash/releases/latest"
CURL_ARGS=(--fail --silent --show-error --location --retry 3
  --retry-delay 2 --connect-timeout 20 --max-time 120)
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  CURL_ARGS+=(--header "Authorization: Bearer ${GITHUB_TOKEN}")
  echo "Querying the latest stable OpenClash release with GitHub Actions token."
fi
curl "${CURL_ARGS[@]}" --header "Accept: application/vnd.github+json" \
  --header "X-GitHub-Api-Version: 2022-11-28" "$API_URL" --output "$TMP_DIR/release.json" || {
  echo "Unable to query the official latest OpenClash release; refusing to fall back to dev." >&2
  exit 1
}

TAG="$(jq -er 'select(.draft == false and .prerelease == false) | .tag_name | strings | select(length > 0)' \
  "$TMP_DIR/release.json")"
git check-ref-format "refs/tags/$TAG"

CHECKOUT="$TMP_DIR/OpenClash"
git init -q "$CHECKOUT"
git -C "$CHECKOUT" fetch --quiet --depth=1 --no-tags \
  https://github.com/vernesong/OpenClash.git "refs/tags/$TAG"
git -C "$CHECKOUT" checkout --quiet --detach FETCH_HEAD
COMMIT="$(git -C "$CHECKOUT" rev-parse HEAD)"
PKG_DIR="$CHECKOUT/luci-app-openclash"
test -f "$PKG_DIR/Makefile"
test -f "$PKG_DIR/root/etc/init.d/openclash"

# Install the selected release source, avoiding a duplicate feed definition.
find ../feeds/luci/ ../feeds/packages/ -maxdepth 3 -type d -iname '*openclash*' -prune -exec rm -rf {} +
rm -rf ./luci-app-openclash
cp -a "$PKG_DIR" ./luci-app-openclash

printf 'OPENCLASH_VERSION=%s\nOPENCLASH_COMMIT=%s\n' "$TAG" "$COMMIT" >> "$GITHUB_ENV"
echo "OpenClash stable release: $TAG ($COMMIT)"
