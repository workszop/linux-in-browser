#!/usr/bin/env bash
# Downloads the pinned runtime into vendor/ (not committed):
#   unkernel (kernel + JS SDK), the Alpine image it boots, xterm.js,
#   and static curl + jq for the guest (the image has only a curl stub
#   that needs apk and the internet).
# Run once; after that the app works without internet (fonts/icons fall back).
set -euo pipefail
cd "$(dirname "$0")"

UNKERNEL=0.3.0-261129-61519ce
ALPINE_SHA256=22e7226a1025ae2bdac7bc82c3508f037c20f73056fe0c8e8b1ae8c0a93b4095
XTERM=6.0.0
XTERM_FIT=0.11.0
CURL=8.23.0-1
CURL_TAR_SHA256=e20f26e5b87c1883608f286f86bdabf39d3b8556e8a8e75dfe205e14bd206199
JQ=1.8.2
JQ_SHA256=8b85c817833814ddca00a144c33705546355afccf0cf39b188f3cdb48b852309

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
rm -rf vendor && mkdir -p vendor

echo "-> unkernel $UNKERNEL"
(cd "$tmp" && npm pack "unkernel@$UNKERNEL" --silent >/dev/null)
mkdir -p "$tmp/uk" && tar xzf "$tmp"/unkernel-*.tgz -C "$tmp/uk"
mkdir -p vendor/unkernel
cp -r "$tmp/uk/package/dist/web.mjs" "$tmp/uk/package/dist/_chunks" \
      "$tmp/uk/package/dist/unkernel.wasm" "$tmp/uk/package/LICENSE" \
      "$tmp/uk/package/LICENSE-MIT" vendor/unkernel/

echo "-> Alpine image (4 MB)"
curl -fsSL -o vendor/alpine.erofs \
  "https://github.com/pithings/unkernel/releases/download/v$UNKERNEL/alpine.erofs"
echo "$ALPINE_SHA256  vendor/alpine.erofs" | sha256sum -c --quiet

echo "-> xterm.js $XTERM"
(cd "$tmp" && npm pack "@xterm/xterm@$XTERM" "@xterm/addon-fit@$XTERM_FIT" --silent >/dev/null)
mkdir -p "$tmp/xt" "$tmp/xf" vendor/xterm
tar xzf "$tmp"/xterm-xterm-*.tgz -C "$tmp/xt"
tar xzf "$tmp"/xterm-addon-fit-*.tgz -C "$tmp/xf"
cp "$tmp/xt/package/lib/xterm.js" "$tmp/xt/package/css/xterm.css" \
   "$tmp/xf/package/lib/addon-fit.js" vendor/xterm/

echo "-> jq $JQ (aarch64, static)"
curl -fsSL -o vendor/jq "https://github.com/jqlang/jq/releases/download/jq-$JQ/jq-linux-arm64"
echo "$JQ_SHA256  vendor/jq" | sha256sum -c --quiet

echo "-> curl $CURL (aarch64, static musl)"
curl -fsSL -o "$tmp/curl.tar.xz" "https://github.com/stunnel/static-curl/releases/download/$CURL/curl-linux-aarch64-musl-$CURL.tar.xz"
echo "$CURL_TAR_SHA256  $tmp/curl.tar.xz" | sha256sum -c --quiet
tar xJf "$tmp/curl.tar.xz" -C "$tmp" curl && cp "$tmp/curl" vendor/curl

echo "Done. Start: python3 serve.py  ->  http://localhost:8780/"
