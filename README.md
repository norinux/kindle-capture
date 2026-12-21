# Kindle Capture

Kindle アプリのウィンドウを自動キャプチャし、全ページのスクリーンショットを1つのPDFにまとめる macOS デスクトップアプリ。

![icon](icon.png)

## 機能

- Kindle ウィンドウの自動検出
- 自動ページ送り & スクリーンショット
- リアルタイムプレビュー & プログレスバー
- 途中停止対応
- PNG → PDF 一括変換

## 必要環境

- macOS 26 Tahoe 以降（Apple Silicon）
- Kindle アプリ

## インストール

1. **[KindleCapture-arm64.dmg をダウンロード](https://github.com/norinux/kindle-capture/releases/latest/download/KindleCapture-arm64.dmg)**（過去のバージョンは [Releases](https://github.com/norinux/kindle-capture/releases)）
2. DMG を開き、`Kindle Capture.app` を `Applications` にドラッグ&ドロップ
3. アプリを開くと「Apple は、"Kindle Capture" にマルウェアが含まれていないことを検証できませんでした」と表示されるので「完了」を押す
4. **システム設定 → プライバシーとセキュリティ** の下の方にある **「このまま開く」** を押す

本アプリは Apple の公証（notarization）を受けていないため、初回のみ 3〜4 の操作が必要です。

## 開発者向け

### ソースから実行

Python 3.12+ が必要です。

```bash
python -m venv .venv
.venv/bin/pip install -r requirements.txt

# GUI アプリとして起動
.venv/bin/python kindle_capture_app.py

# CLI として使う場合
.venv/bin/python kindle_capture.py --pages 327
```

### ビルド & リリース

```bash
.venv/bin/pip install py2app

./build.sh          # .app をビルドして署名（証明書が無ければ ad-hoc 署名）
bash create_dmg.sh  # dist/KindleCapture-<version>-arm64.dmg を作成
```

リリースは `setup.py` の `VERSION` を上げてコミット & push し、`./release.sh` を実行すると
ビルド・DMG 作成・GitHub Releases への下書きアップロードまで行います。下書きを確認して公開してください。

## CLI オプション

```
--pages     総ページ数（必須）
--start     開始ページ番号（デフォルト: 1）
--direction ページ送り方向 left/right（デフォルト: right）
--delay     ページ送り後の待ち秒数（デフォルト: 1.0）
--output    出力PDFファイル名
--outdir    PNG保存先ディレクトリ
```

## 権限

初回起動時に以下の macOS 権限が必要です（アップデート後は再度許可してください）：

- **画面収録** — スクリーンショットの撮影
- **アクセシビリティ** — Kindle のウィンドウ操作・キー送信
