# ============================================================
# c-practice Makefile
# ============================================================
# 使い方の一覧
#   make help
#
# ホストで打つと、コンテナを動かして、その中で同じ make を動かす。
# コンテナの中で行う処理は make/build.mk に書く。
# ============================================================

.DEFAULT_GOAL := help

# 作品名とプログラムの引数。コンテナの中の make には、環境変数で渡す
p ?=
a ?=
n ?=
lang ?= c
export p a n

ifdef IN_DEV_CONTAINER
include make/build.mk
else

export DEV_UID := $(shell id -u)
export DEV_GID := $(shell id -g)

IMAGE := c-practice-dev
# clangd などを同時に動かしていても、警告を出さない
export COMPOSE_IGNORE_ORPHANS := true
# 入力か出力がパイプやファイルのときは、端末を割り当てない (-T)
DEV = { [ -t 0 ] && [ -t 1 ]; } && tty= || tty=-T; \
	docker compose --progress quiet run --rm $$tty -e p -e a -e n dev

# ==========================================
### 練習
# ==========================================
.PHONY: new run build debug memcheck fmt man

## 作品を作る (make new p=作品名、C++ は lang=cpp)
new:
	@echo '$(p)' | grep -Eqx '[a-z0-9][a-z0-9_]*' || { echo '作品名は、英小文字・数字・_ にしてください: make new p=02_string_tools' >&2; exit 1; }
	@[ -d 'templates/$(lang)' ] || { echo 'lang は c か cpp にしてください' >&2; exit 1; }
	@[ ! -e 'src/$(p)' ] || { echo 'src/$(p) は、もうあります' >&2; exit 1; }
	@cp -r 'templates/$(lang)' 'src/$(p)'
	@echo 'src/$(p) を作りました。make run p=$(p) で動きます'

## ビルドして動かす (引数は a="in.bmp out.bmp")
run: in-container
## ビルドだけ行う
build: in-container
## gdb で動かす
debug: in-container
## 初期化していない値の使用などを valgrind で調べる
memcheck: in-container
## 書式を整える
fmt: in-container
## 関数の説明を読む (make man n=printf)
man: in-container

.PHONY: in-container
in-container: ensure-image
	@$(DEV) make --no-print-directory $(MAKECMDGOALS)

# ==========================================
### 環境
# ==========================================
.PHONY: image shell clean ensure-image

## イメージと、VSCode 用のヘッダの写しを作り直す
image:
	docker compose build
	@rm -rf .cache/include && mkdir -p .cache
	@$(DEV) cp -rL /usr/include .cache/include

## コンテナに入る
shell: ensure-image
	@$(DEV) bash

## ビルドの結果を消す
clean:
	rm -rf build

ensure-image:
	@docker image inspect $(IMAGE) >/dev/null 2>&1 || $(MAKE) --no-print-directory image

endif

# ==========================================
### その他
# ==========================================
.PHONY: help

## この一覧を出す
help:
	@awk '/^### / {printf "\n\033[1;35m%s\033[0m\n", substr($$0, 5); next} /^## / {desc=substr($$0, 4); next} /^[a-z-]+:/ {if (desc) {sub(/:.*/, "", $$1); printf "  \033[36m%-10s\033[0m %s\n", $$1, desc; desc=""}}' Makefile
