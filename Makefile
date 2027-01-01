# ============================================================
# c-practice Makefile
# ============================================================
# 使い方の一覧
#   make help
#
# ホストで打つと、コンテナを動かして、その中で同じ make を動かす。
# コンテナの中で行う処理は env/build.mk に書く。
# ============================================================

.DEFAULT_GOAL := help

# p: 作品、a: プログラムの引数、n: 関数名。コンテナの中の make には、環境変数で渡す
p ?=
a ?=
n ?=
lang ?= c
export p a n

CMD := $(firstword $(MAKECMDGOALS))
ARG := $(word 2,$(MAKECMDGOALS))

# ------------------------------------------
# 「make run 01」の 01 を、p=01 とみなす
# ------------------------------------------
WORK_CMDS := run build debug memcheck fmt

ifneq ($(filter $(CMD),$(WORK_CMDS) new man),)
ifneq ($(word 3,$(MAKECMDGOALS)),)
$(error 指定できるのは1つだけです。プログラムの引数は a="..." で渡してください)
endif
ifneq ($(ARG),)
ifeq ($(CMD),man)
override n := $(ARG)
else
override p := $(ARG)
endif
# make は 01 も作るものだと思うので、何もしないものとして用意する
.PHONY: $(ARG)
$(ARG):
	@:
endif
endif

# ------------------------------------------
# 作品を探す。01、1、01_number_guess、number_guess、src/01_number_guess/ のどれでもよい
# ------------------------------------------
ifneq ($(filter $(CMD),$(WORK_CMDS)),)
override p := $(filter-out .%,$(firstword $(subst /, ,$(patsubst src/%,%,$(p)))))
ifneq ($(p),)
FOUND := $(sort $(patsubst src/%/,%,$(wildcard src/$(p)/ src/$(p)_*/ src/0$(p)_*/ src/[0-9][0-9]_$(p)/)))
ifeq ($(words $(FOUND)),0)
$(error 作品「$(p)」が src/ にありません。一覧は make list)
endif
ifneq ($(words $(FOUND)),1)
$(error 「$(p)」に当てはまる作品が複数あります: $(FOUND))
endif
override p := $(FOUND)
else
$(error 作品の番号を付けてください: make $(CMD) 01 (一覧は make list))
endif
endif

ifdef IN_DEV_CONTAINER
include env/build.mk
else

export DEV_UID := $(shell id -u)
export DEV_GID := $(shell id -g)
# clangd などを同時に動かしていても、警告を出さない
export COMPOSE_IGNORE_ORPHANS := true

IMAGE := c-practice-dev
COMPOSE := docker compose -f env/compose.yaml
# 入力か出力がパイプやファイルのときは、端末を割り当てない (-T)
DEV = { [ -t 0 ] && [ -t 1 ]; } && tty= || tty=-T; \
	$(COMPOSE) --progress quiet run --rm $$tty -e p -e a -e n dev

# ==========================================
### 練習
# ==========================================
.PHONY: $(WORK_CMDS) man

## ビルドして動かす (引数は a="in.bmp _out.bmp")
run: in-container
## ビルドだけ行う
build: in-container
## gdb で動かす
debug: in-container
## 初期化していない値の使用などを valgrind で調べる
memcheck: in-container
## 書式を整える
fmt: in-container
## 関数の説明を読む (make man printf)
man: in-container

.PHONY: in-container
in-container: ensure-image
	@$(DEV) make --no-print-directory $(CMD)

# ==========================================
### 環境
# ==========================================
.PHONY: image shell clean ensure-image

## コンテナに入る
shell: ensure-image
	@$(DEV) bash

## ビルドの結果を消す
clean:
	rm -rf env/.cache/build

## イメージと、VSCode 用のヘッダの写しを作り直す
image:
	$(COMPOSE) build
	@rm -rf env/.cache/include && mkdir -p env/.cache
	@$(DEV) cp -rL /usr/include env/.cache/include

ensure-image:
	@docker image inspect $(IMAGE) >/dev/null 2>&1 || $(MAKE) --no-print-directory image

endif

# ==========================================
### 作品
# ==========================================
.PHONY: list new

## 作品の一覧を出す (* は書き始めたもの)
list:
	@sh env/works.sh list

## 書き始める (make new 02)。自分の作品は make new 名前。C++ は lang=cpp
new:
	@sh env/works.sh new '$(p)' '$(lang)'

# ==========================================
### その他
# ==========================================
.PHONY: help

## この一覧を出す
help:
	@awk '/^### / {printf "\n\033[1;35m%s\033[0m\n", substr($$0, 5); next} /^## / {desc=substr($$0, 4); next} /^[a-z-]+:/ {if (desc) {sub(/:.*/, "", $$1); printf "  \033[36m%-10s\033[0m %s\n", $$1, desc; desc=""}}' Makefile
