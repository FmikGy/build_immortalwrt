#!/usr/bin/env bash
set -euo pipefail

: "${GITHUB_WORKSPACE:?GITHUB_WORKSPACE is required}"

API_URL="https://api.github.com/repos/MetaCubeX/mihomo/releases/latest"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

CURL_ARGS=(
  --fail
  --silent
  --show-error
  --location
  --retry 5
  --retry-all-errors
  --retry-delay 2
  --connect-timeout 20
  --max-time 180
)

if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  CURL_ARGS+=(--header "Authorization: Bearer ${GITHUB_TOKEN}")
fi

echo "Querying the latest stable Mihomo release..."
curl "${CURL_ARGS[@]}" \
  --header "Accept: application/vnd.github+json" \
  --header "X-GitHub-Api-Version: 2022-11-28" \
  "$API_URL" \
  --output "$TMP_DIR/release.json"

mapfile -t RELEASE_INFO < <(python3 - "$TMP_DIR/release.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as f:
    release = json.load(f)

if release.get("draft") or release.get("prerelease"):
    print("Latest Mihomo release is marked as draft/prerelease.", file=sys.stderr)
    raise SystemExit(1)

tag = release.get("tag_name", "")
if not tag:
    print("Latest Mihomo release has no tag_name.", file=sys.stderr)
    raise SystemExit(1)

asset_name = f"mihomo-linux-arm64-{tag}.gz"
matches = [a for a in release.get("assets", []) if a.get("name") == asset_name]
if len(matches) != 1:
    print(f"Expected exactly one ARM64 asset named {asset_name}; found {len(matches)}.", file=sys.stderr)
    raise SystemExit(1)

asset = matches[0]
url = asset.get("browser_download_url", "")
digest = asset.get("digest") or ""
if not url.startswith("https://github.com/MetaCubeX/mihomo/releases/download/"):
    print("Unexpected Mihomo asset download URL.", file=sys.stderr)
    raise SystemExit(1)

print(tag)
print(asset_name)
print(url)
print(digest)
PY
)

if [[ "${#RELEASE_INFO[@]}" -ne 4 ]]; then
  echo "Failed to parse Mihomo release metadata." >&2
  exit 1
fi

MIHOMO_TAG="${RELEASE_INFO[0]}"
ASSET_NAME="${RELEASE_INFO[1]}"
ASSET_URL="${RELEASE_INFO[2]}"
ASSET_DIGEST="${RELEASE_INFO[3]}"

echo "Latest stable Mihomo: $MIHOMO_TAG"
echo "Downloading $ASSET_NAME ..."
curl --fail --silent --show-error --location \
  --retry 5 --retry-all-errors --retry-delay 2 \
  --connect-timeout 20 --max-time 600 \
  "$ASSET_URL" \
  --output "$TMP_DIR/mihomo-linux-arm64.gz"

if [[ "$ASSET_DIGEST" == sha256:* ]]; then
  EXPECTED_SHA256="${ASSET_DIGEST#sha256:}"
  if [[ ! "$EXPECTED_SHA256" =~ ^[[:xdigit:]]{64}$ ]]; then
    echo "Invalid SHA-256 digest in Mihomo release metadata." >&2
    exit 1
  fi
  printf '%s  %s\n' "$EXPECTED_SHA256" "$TMP_DIR/mihomo-linux-arm64.gz" | sha256sum --check -
else
  echo "::warning::GitHub did not provide a SHA-256 digest for this asset; skipping digest verification."
fi

gzip --test "$TMP_DIR/mihomo-linux-arm64.gz"

CORE_DIR="$GITHUB_WORKSPACE/wrt/files/etc/openclash/core"
CORE_PATH="$CORE_DIR/clash_meta"
mkdir -p "$CORE_DIR"

gzip --decompress --stdout "$TMP_DIR/mihomo-linux-arm64.gz" > "$CORE_PATH.tmp"
if [[ ! -s "$CORE_PATH.tmp" ]]; then
  echo "Downloaded Mihomo core is empty." >&2
  exit 1
fi

chmod 0755 "$CORE_PATH.tmp"
mv -f "$CORE_PATH.tmp" "$CORE_PATH"

echo "MIHOMO_VERSION=$MIHOMO_TAG" >> "$GITHUB_ENV"
echo "Installed Mihomo $MIHOMO_TAG to $CORE_PATH"
ls -lh "$CORE_PATH"
