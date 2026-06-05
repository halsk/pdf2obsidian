# Obsidian プラグイン設定

[L3-N0X/obsidian-marker](https://github.com/L3-N0X/obsidian-marker) プラグインを self-hosted Marker サーバと連携させる手順。

## 1. プラグインインストール

Obsidian デスクトップで：

1. 設定 → Community plugins → **Browse**
2. `Marker` で検索 → `Marker PDF to MD` (作者: L3-N0X) を選択
3. **Install** → **Enable**

> Community plugins が無効になっている場合は、設定 → Community plugins → **Turn on community plugins** で有効化。

## 2. プラグイン設定

設定 → Community plugins → Marker PDF to MD → **Settings**：

| 設定項目 | 値 |
|---------|-----|
| **Backend / Endpoint** | `Self-hosted` を選択 |
| **API URL** | `http://localhost:8001` |
| **Output folder** | お好み（例: `PDF/` Vault 内のパス） |
| **OCR language** | 必要な言語（日本語含めるなら `ja` 等） |

「Self-hosted」が選べない場合はプラグインのバージョンが古い可能性、最新へアップデート。

## 3. 動作確認

1. Obsidian Vault に PDF をドラッグ&ドロップ or 既存 PDF を選択
2. コマンドパレット (`Cmd/Ctrl + P`) → `Marker: Convert PDF to Markdown`
3. しばし待つ（10 ページ PDF で CPU mode の場合 30 秒〜数分）
4. Output folder に `.md` ファイル + 画像が生成される

## クロス端末利用（Tailscale 経由）

別端末（例: ノート PC）の Obsidian から、Mac mini / WSL2 の Marker server を呼び出したい場合：

| 設定項目 | 値 |
|---------|-----|
| **API URL** | `http://<Mac mini or WSL2 の Tailscale IP>:8001` |

例: `http://100.70.239.65:8001`

Tailscale に両端末が同 tailnet で繋がっていれば疎通可能。

## トラブル時

→ [docs/troubleshooting.md](troubleshooting.md) 参照。
