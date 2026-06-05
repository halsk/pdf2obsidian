# WSL2 セットアップ手順

WSL2 (Ubuntu 想定) に Marker self-hosted server を立てる手順。

## 前提

- WSL2 (Ubuntu 22.04 / 24.04 等)
- Python 3.10+
- [uv](https://docs.astral.sh/uv/) (`curl -LsSf https://astral.sh/uv/install.sh | sh`)
- ディスク空き容量 **約 5GB**（Marker のモデル DL 含む）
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

または直接：

```bash
uv pip install "marker-pdf[full]==1.10.2" starlette fastapi uvicorn python-multipart
```

## 3. systemd user unit の配置

このリポの [`systemd/marker-server.service`](../systemd/marker-server.service) を
`~/.config/systemd/user/marker-server.service` にコピー：

```bash
cp systemd/marker-server.service ~/.config/systemd/user/
```

ユーザー名 `hal` を実環境のユーザー名に置換が必要なら `sed -i "s/hal/$USER/g" ~/.config/systemd/user/marker-server.service` 等で対応。

## 4. service 起動 + 自動起動有効化

```bash
systemctl --user daemon-reload
systemctl --user enable --now marker-server.service
```

## 5. 初回モデル DL（5〜15 分）

初回起動時に Hugging Face から ML モデル群が DL される。`:8001` で listen 開始まで時間がかかる。

```bash
# 進捗確認
journalctl --user -u marker-server -f
# モデル DL 後に "Application startup complete" が出れば OK
```

## 6. 動作確認

```bash
# localhost
curl http://localhost:8001/

# Tailscale 経由 (他端末から疎通したい場合)
curl http://$(tailscale ip -4):8001/

# OpenAPI スキーマ
curl http://localhost:8001/openapi.json | head
```

## 7. Obsidian プラグイン設定

→ [docs/obsidian-plugin-setup.md](obsidian-plugin-setup.md) 参照。

## 停止 / 再起動 / アップデート

```bash
# 停止
systemctl --user stop marker-server

# 再起動
systemctl --user restart marker-server

# アップデート（requirements.txt の version を bump 後）
cd ~/workspace/marker-server
source .venv/bin/activate
uv pip install --upgrade -r /path/to/pdf2obsidian/requirements.txt
systemctl --user restart marker-server
```

## ログ確認

```bash
# 直近
journalctl --user -u marker-server -n 50 --no-pager

# リアルタイム
journalctl --user -u marker-server -f
```
