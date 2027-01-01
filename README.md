# README
諸事情でC言語を復習することになった。  
そのC言語練習用リポジトリである。

## 準備
必要なもの: Docker (Compose v2)、make、VSCode

1. `make image` でイメージを作る (約2分)。
2. VSCode で、このフォルダを直接開く。
3. おすすめの拡張機能 clangd を入れる (SSH 先に入れる)。

## 使い方
```bash
make run p=01_number_guess   # 例の数当てゲームを動かす
make new p=02_string_tools   # 新しい作品を作る (C++ は lang=cpp)
```

詳しくは [.memo/使い方.md](.memo/使い方.md) に書いた。

- VSCode では、作品のファイルを開いて `Ctrl+Shift+B` でも動く。
- ファイルを増やすときは、同じフォルダに `.c` を置くだけでよい。
- プログラムがエラーで終わると、最後に `make: *** ... Error` と出る。その上の行を見る。
- コマンドの一覧は `make help`。

## 見る場所
| 場所 | 中身 |
|---|---|
| `src/` | 練習する場所 |
| [.docs/課題/](.docs/課題/README.md) | 練習課題 |
| [.docs/環境構成.md](.docs/環境構成.md) | 環境の設計 |
| [.memo/使い方.md](.memo/使い方.md) | 使い方の説明書 |
| `.memo/` | 自分用のメモ |
| [CLAUDE.md](CLAUDE.md) | LLM が守る方針 |
