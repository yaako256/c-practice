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
make list      # 作品と課題の一覧
make run 01    # 例の数当てゲームを動かす
make new 02    # 課題 02 を書き始める
```

詳しくは [.memo/使い方.md](.memo/使い方.md) に書いた。

## 見る場所
| 場所 | 中身 |
|---|---|
| [src/](src/README.md) | **練習する場所**。課題の一覧もここ |
| [.memo/使い方.md](.memo/使い方.md) | 使い方の説明書 |
| `env/` | 環境の部品。ふだんは触らない |
| [.docs/環境構成.md](.docs/環境構成.md) | 環境の設計 |
| [CLAUDE.md](CLAUDE.md) | LLM が守る方針 |
