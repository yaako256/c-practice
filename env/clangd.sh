#!/bin/sh
# VSCode の拡張機能 clangd から呼ばれ、コンテナの中の clangd を動かす
# 設定は .vscode/settings.json の clangd.path
set -eu
cd "$(dirname "$0")/.."
root=$(pwd)

if ! docker image inspect c-practice-dev >/dev/null 2>&1; then
  echo "イメージがありません。先に make image を実行してください" >&2
  exit 1
fi

# ホストとコンテナで違う場所を対応させる
# ホストに C のヘッダはないため、make image が作った写しを開かせる
export COMPOSE_IGNORE_ORPHANS=true
exec docker compose -f env/compose.yaml --progress quiet run --rm -T dev clangd \
  --path-mappings="$root/env/.cache/include=/usr/include,$root=/workspace" \
  --background-index=false \
  --header-insertion=never \
  "$@"
