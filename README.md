# pdf2obsidian

PDF を Markdown に変換し、Obsidian Vault に取り込むための **セットアップキット**。

このリポジトリは **独自のソフトウェアを提供しません**。下記の優れた OSS を組み合わせて
self-hosted で運用するための **手順書 / 設定ファイル / インストールスクリプト** のみを集めたものです。

## 依存する OSS（本リポは独自実装を含みません）

| 役割 | プロジェクト | リンク |
|------|-------------|--------|
| PDF → Markdown 変換エンジン | **Marker** (VikParuchuri/marker) | https://github.com/VikParuchuri/marker |
| Obsidian プラグイン | **obsidian-marker** (L3-N0X/obsidian-marker) | https://github.com/L3-N0X/obsidian-marker |

Marker は OCR + 数式 + 表 + 画像 を含む高品質な構造化 Markdown 出力を行う ML ベースのツール。
self-hosted 可能で、SaaS 依存なしで運用できる。

## 構成図

```
[Obsidian (デスクトップ)]
       │ obsidian-marker プラグイン経由
       ↓
[localhost:8001  marker_server]
       │ POST /marker
       ↓
[Marker (VikParuchuri/marker) self-hosted]
       │ PDF → Markdown 化
       ↓
[Obsidian Vault に MD ファイル + 画像]
```

## 対応環境

- **WSL2 (Linux)** — systemd user service で常駐 → [docs/setup-wsl2.md](docs/setup-wsl2.md)
- **macOS (Mac mini)** — launchd plist で常駐 → [docs/setup-macos.md](docs/setup-macos.md)
- **Obsidian プラグイン設定** → [docs/obsidian-plugin-setup.md](docs/obsidian-plugin-setup.md)
- **トラブルシュート** → [docs/troubleshooting.md](docs/troubleshooting.md)

## 必要ライブラリ

[requirements.txt](requirements.txt) を参照。主要は `marker-pdf[full]` + `starlette` / `fastapi` / `uvicorn` / `python-multipart`。

## クイックスタート（WSL2）

```bash
git clone https://github.com/halsk/pdf2obsidian.git
cd pdf2obsidian
./scripts/install-wsl2.sh
```

詳細は [docs/setup-wsl2.md](docs/setup-wsl2.md) を参照。

## ライセンス

[MIT](LICENSE) — ただし本体である Marker / obsidian-marker のライセンスは各リポを参照のこと。
