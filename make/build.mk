# コンテナの中で、作品をビルドして動かす。Makefile から読み込まれる

# src/01_number_guess や 01_number_guess/ のように書いても、作品名だけを取り出す
override p := $(filter-out .%,$(firstword $(subst /, ,$(patsubst src/%,%,$(p)))))

# ------------------------------------------
# ビルドの設定。VSCode の補完の設定 (.clangd) とそろえる
# ------------------------------------------
WARN     := -Wall -Wextra -Wpedantic -Wshadow -Wconversion
COMMON   := $(WARN) -g -O0
CFLAGS   := -std=c17 -D_XOPEN_SOURCE=700 $(COMMON)
CXXFLAGS := -std=c++20 $(COMMON)
LDLIBS   := -lncursesw -lm

# メモリの間違いを見つける道具は同時に使えないため、結果を2つに分ける
#   san:   AddressSanitizer と UndefinedBehaviorSanitizer (run、build)
#   plain: 何も足さない (debug、memcheck)
ifneq ($(filter debug memcheck,$(MAKECMDGOALS)),)
VARIANT := plain
SAN     :=
else
VARIANT := san
SAN     := -fsanitize=address,undefined -fno-omit-frame-pointer
endif

# ------------------------------------------
# ファイル
# ------------------------------------------
SRC  := src/$(p)
OUT  := build/$(p)/$(VARIANT)
APP  := $(OUT)/app
SRCS := $(wildcard $(SRC)/*.c $(SRC)/*.cpp)
OBJS := $(SRCS:$(SRC)/%=$(OUT)/%.o)
# C++ のファイルが1つでもあれば、g++ でリンクする
LD   := $(if $(filter %.cpp,$(SRCS)),g++,gcc)

MK := Makefile make/build.mk

# ------------------------------------------
# コマンド
# ------------------------------------------
.PHONY: run build debug memcheck fmt man check-p FORCE

run: $(APP)
	@cd $(SRC) && $(CURDIR)/$(APP) $(a)

build: $(APP)
	@echo '$(APP) ができました'

debug: $(APP)
	@cd $(SRC) && gdb -q --args $(CURDIR)/$(APP) $(a)

memcheck: $(APP)
	@cd $(SRC) && valgrind -q --leak-check=full --track-origins=yes --error-exitcode=1 $(CURDIR)/$(APP) $(a)

fmt: check-p
	@clang-format -i $(wildcard $(SRC)/*.[ch] $(SRC)/*.cpp $(SRC)/*.hpp)

# 関数の説明 (3、2) を、同じ名前のコマンドの説明 (1) より先に探す
man:
	@[ -n '$(n)' ] || { echo '名前を付けてください: make man n=printf' >&2; exit 1; }
	@MANROFFOPT='-W break' man -L ja -S 3:2:7:1 '$(n)'

check-p:
	@[ -n '$(p)' ] || { echo '作品名を付けてください: make run p=作品名' >&2; exit 1; }
	@[ -d '$(SRC)' ] || { echo '$(SRC) がありません。make new p=$(p) で作れます' >&2; exit 1; }
	@[ -n '$(SRCS)' ] || { echo '$(SRC) に .c も .cpp もありません' >&2; exit 1; }

# ------------------------------------------
# ビルド
# ------------------------------------------
$(APP): $(OBJS) $(OUT)/objs.txt
	@$(LD) $(SAN) $(OBJS) $(LDLIBS) -o $@

$(OUT)/%.c.o: $(SRC)/%.c $(MK) | check-p
	@mkdir -p $(@D)
	@gcc $(CFLAGS) $(SAN) -MMD -MP -c $< -o $@

$(OUT)/%.cpp.o: $(SRC)/%.cpp $(MK) | check-p
	@mkdir -p $(@D)
	@g++ $(CXXFLAGS) $(SAN) -MMD -MP -c $< -o $@

# ファイルを消したときにも、リンクし直すため
$(OUT)/objs.txt: FORCE | check-p
	@mkdir -p $(@D)
	@echo '$(OBJS)' | cmp -s - $@ || echo '$(OBJS)' > $@

-include $(OBJS:.o=.d)
