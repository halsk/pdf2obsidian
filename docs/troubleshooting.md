# トラブルシューティング

## サーバ関連

### `:8001` に接続できない

```bash
# WSL2
systemctl --user status marker-server
journalctl --user -u marker-server -n 50 --no-pager

# macOS
launchctl list | grep marker-server
tail -50 ~/Library/Logs/marker-server.log
tail -50 ~/Library/Logs/marker-server.error.log
```

**よくある原因**：

| 症状 | 原因 | 対処 |
|------|------|------|
| 起動直後はログだけ流れるが listen しない | 初回モデル DL 中（5〜15 分） | 待機 |
| `ModuleNotFoundError: starlette` | server 系の extras 未インストール | `uv pip install starlette fastapi uvicorn python-multipart` |
| `OSError: [Errno 98] Address already in use` | ポート衝突 | `ss -tlnp \| grep 8001` で competing process を確認、別ポートに変更（service ファイルの `--port` 引数） |
| `RuntimeError: CUDA initialization` warning | NVIDIA driver が古い | 警告のみ、CPU mode で動作するので無視可 |

### モデル DL が失敗する

```bash
# キャッシュディレクトリを確認
ls ~/.cache/huggingface/

# 容量不足？
df -h ~

# 手動でモデルを pre-fetch
~/workspace/marker-server/.venv/bin/python -c "from marker.models import create_model_dict; create_model_dict()"
```

## Obsidian プラグイン側

### Convert ボタンを押しても何も起きない

- プラグインの **Backend / Endpoint** が `Self-hosted` になっているか
- **API URL** が `http://localhost:8001` （Tailscale 経由なら正しい IP）
- ブラウザで `http://localhost:8001/openapi.json` にアクセスできるか
- Obsidian の Developer Tools (Cmd/Ctrl+Shift+I) で console にエラーが出ていないか

### `Failed to fetch` エラー

- CORS 制限の可能性。`marker_server` 側で `--host 0.0.0.0` で listen していることを確認
- ネットワーク疎通: `curl -v http://localhost:8001/` で確認

### Vault に書き込まれない

- プラグインの **Output folder** 設定を確認
- Obsidian が Vault のフォルダに書き込み権限を持っているか
- macOS: フルディスクアクセス権限を Obsidian に付与（システム設定 → プライバシーとセキュリティ）

## パフォーマンス

### 10 ページ PDF で 5 分以上かかる

- CPU mode で重い処理は仕様（NVIDIA GPU / Apple Silicon MPS 推奨）
- 一度に処理する PDF を 10 ページ以下に分割
- `marker_server` の今後のバージョンで並列化が改善される可能性、`requirements.txt` の version 更新を検討

### メモリ不足 (OOM Kill)

- WSL2 の場合、`.wslconfig` で memory 上限を引き上げ（例: `memory=12GB`）
- 大きい PDF は事前にページ分割（`pdftk`, `qpdf` 等）
