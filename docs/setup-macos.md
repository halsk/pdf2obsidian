# macOS (Mac mini) セットアップ手順

macOS に Marker self-hosted server を立てる手順。常駐は `launchd`。

## 前提

- macOS（Apple Silicon 推奨、Intel Mac でも可）
- Python 3.10+ (Homebrew: `brew install python@3.12`)
- [uv](https://docs.astral.sh/uv/) (`brew install uv` または公式 installer)
- ディスク空き容量 **約 5GB**
- ポート `8001` 空き

## 1. ディレクトリ作成 + venv

```bash
mkdir -p ~/workspace/marker-server && cd ~/workspace/marker-server
uv venv
```

## 2. Marker インストール

```bash
source .venv/bin/activate
uv pip install -r /path/to/pdf2obsidian/requirements.txt
```

Apple Silicon の場合、`torch` が自動で MPS (Metal Performance Shaders) を検出し
GPU 加速が効きまする。Intel Mac の場合は CPU mode（推論やや遅い）。

## 3. launchd plist の配置

このリポの [`launchd/com.geolonia.marker-server.plist`](../launchd/com.geolonia.marker-server.plist) を
`~/Library/LaunchAgents/com.geolonia.marker-server.plist` にコピー：

```bash
cp launchd/com.geolonia.marker-server.plist ~/Library/LaunchAgents/
```

⚠️ plist 内のパスはユーザー名 `hal` を前提に書かれているため、Mac mini の実ユーザー名と
異なる場合は置換が必要：

```bash
sed -i '' "s|/Users/hal|/Users/$USER|g" ~/Library/LaunchAgents/com.geolonia.marker-server.plist
```

## 4. 起動 + 自動起動有効化

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.geolonia.marker-server.plist
launchctl kickstart -k gui/$(id -u)/com.geolonia.marker-server
```

## 5. 初回モデル DL（5〜15 分）

```bash
# ログ追跡
tail -f ~/Library/Logs/marker-server.log

# モデル DL 後に "Application startup complete" が出れば OK
```

## 6. 動作確認

```bash
# localhost
curl http://localhost:8001/

# Tailscale 経由
curl http://$(tailscale ip -4):8001/

# OpenAPI スキーマ
curl http://localhost:8001/openapi.json | head
```

## 7. Obsidian プラグイン設定

→ [docs/obsidian-plugin-setup.md](obsidian-plugin-setup.md) 参照。

## 停止 / 再起動 / アップデート

```bash
# 停止
launchctl bootout gui/$(id -u)/com.geolonia.marker-server

# 再起動
launchctl bootout gui/$(id -u)/com.geolonia.marker-server
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.geolonia.marker-server.plist

# アップデート（requirements.txt の version を bump 後）
cd ~/workspace/marker-server
source .venv/bin/activate
uv pip install --upgrade -r /path/to/pdf2obsidian/requirements.txt
launchctl kickstart -k gui/$(id -u)/com.geolonia.marker-server
```

## ログ確認

```bash
# 標準出力
tail -f ~/Library/Logs/marker-server.log

# 標準エラー
tail -f ~/Library/Logs/marker-server.error.log

# launchd の状態
launchctl list | grep marker-server
# 出力例: <PID> <ExitCode> com.geolonia.marker-server
```

## ファイアウォール許可

初回起動時、macOS が `marker_server` の incoming network 受信について確認ダイアログを
出す場合あり。Tailscale 経由疎通させたいので **「許可」** を選択。

## Apple Silicon の MPS 確認

```bash
~/workspace/marker-server/.venv/bin/python -c "import torch; print('MPS available:', torch.backends.mps.is_available())"
```

`True` なら GPU 加速が効く。`False` なら CPU mode のみ。
