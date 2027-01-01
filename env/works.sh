#!/bin/sh
# 作品の一覧と作成。make list と make new から呼ばれる
set -eu
cd "$(dirname "$0")/../src"

fail() {
  echo "$1" >&2
  exit 1
}

# 書き始めているか (.c か .cpp があるか)
started() {
  for f in "$1"/*.c "$1"/*.cpp; do
    [ ! -e "$f" ] || return 0
  done
  return 1
}

list() {
  for dir in [0-9][0-9]_*/; do
    dir=${dir%/}
    mark=' '
    ! started "$dir" || mark='*'
    title=
    [ ! -f "$dir/課題.md" ] || title=$(sed -n '1s/^# [0-9]* //p' "$dir/課題.md")
    printf '%s %-20s %s\n' "$mark" "$dir" "$title"
  done
}

new() {
  name=${1#src/}
  name=${name%/}
  template=../env/templates/$2
  [ -n "$name" ] || fail '番号か名前を付けてください: make new 02、make new my_game'
  [ -d "$template" ] || fail 'lang は c か cpp にしてください'
  echo "$name" | grep -Eqx '[a-z0-9_]+' || fail '名前に使えるのは、英小文字、数字、_ だけです'

  # 1桁の番号は、2桁にそろえる
  case $name in [0-9]) name=0$name ;; esac

  case $name in
    [0-9][0-9]) number=$name ;;
    [0-9][0-9]_?*) number=${name%%_*} ;;
    [0-9]*) fail '番号は2桁にしてください: 21_my_game' ;;
    *) number= ;;
  esac

  if [ -n "$number" ]; then
    set -- "$number"_*/
    if [ -d "$1" ]; then
      dir=${1%/}
      [ "$name" = "$number" ] || [ "$name" = "$dir" ] || fail "$number 番は、もう $dir が使っています"
    else
      [ "$name" != "$number" ] || fail "$number 番の課題はありません。一覧は make list"
      dir=$name
    fi
  else
    # 番号がなければ、最後の番号の次を付ける
    last=$(ls -d [0-9][0-9]_*/ 2>/dev/null | tail -1 | cut -c1-2)
    last=${last#0}
    dir=$(printf '%02d_%s' $((${last:-0} + 1)) "$name")
  fi

  ! started "$dir" || fail "src/$dir は、もう書き始めています"
  mkdir -p "$dir"
  cp "$template"/* "$dir"/
  echo "src/$dir に雛形を置きました。make run ${dir%%_*} で動きます"
}

command=$1
shift
"$command" "$@"
