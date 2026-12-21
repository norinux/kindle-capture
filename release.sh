#!/bin/bash
# Kindle Capture リリーススクリプト
#
# ビルド → DMG 作成 → GitHub Releases に下書きとしてアップロードまでを行う。
# 下書きは GitHub 上で内容を確認してから「Publish release」で公開する。
#
# 使い方:
#   1. setup.py の VERSION を更新してコミット & push
#   2. ./release.sh
set -e

APP_NAME="Kindle Capture"
APP_PATH="dist/${APP_NAME}.app"

# ── 事前チェック ──
if [ -n "$(git status --porcelain)" ]; then
    echo "エラー: 未コミットの変更があります。コミットしてから実行してください。"
    exit 1
fi
git fetch -q origin
if [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ]; then
    echo "エラー: HEAD が origin/main と一致しません。main を push してから実行してください。"
    exit 1
fi

# ── ビルド & DMG ──
./build.sh
bash create_dmg.sh

VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist")
TAG="v${VERSION}"
DMG="dist/KindleCapture-${VERSION}-arm64.dmg"
# サイトの「ダウンロード」ボタンは releases/latest/download/KindleCapture-arm64.dmg を指すので、
# バージョンなしの名前でも同じ DMG を添付する
LATEST_DMG="dist/KindleCapture-arm64.dmg"
cp "$DMG" "$LATEST_DMG"

if gh release view "$TAG" >/dev/null 2>&1; then
    echo "エラー: リリース ${TAG} は既に存在します。setup.py の VERSION を上げてください。"
    exit 1
fi

NOTES=$(mktemp)
cat > "$NOTES" <<EOF
## ダウンロード

**[KindleCapture-${VERSION}-arm64.dmg](https://github.com/norinux/kindle-capture/releases/download/${TAG}/KindleCapture-${VERSION}-arm64.dmg)**（macOS 26 以降・Apple Silicon Mac 用）

## インストール

1. DMG を開き、\`Kindle Capture.app\` を \`Applications\` フォルダにドラッグ
2. アプリを開くと「Apple は、"Kindle Capture" にマルウェアが含まれていないことを検証できませんでした」と表示されるので「完了」を押す
3. **システム設定 → プライバシーとセキュリティ** を開き、下の方にある「"Kindle Capture" は Mac を保護するためにブロックされました」の **「このまま開く」** を押す
4. 初回起動時に **画面収録** と **アクセシビリティ** の権限を許可する

> このアプリは Apple の公証（notarization）を受けていないため、初回のみ上記 2〜3 の手順が必要です。
> アップデート後は画面収録・アクセシビリティの権限を再度許可してください。

## チェックサム (SHA-256)

\`\`\`
$(cat "${DMG}.sha256")
\`\`\`
EOF

echo ""
echo "=== GitHub Releases に下書きを作成 (${TAG}) ==="
gh release create "$TAG" "$DMG" "${DMG}.sha256" "$LATEST_DMG" \
    --target main \
    --title "${TAG}" \
    --notes-file "$NOTES" \
    --draft
rm -f "$NOTES"

echo ""
echo "下書きを作成しました。内容を確認して公開してください:"
gh release view "$TAG" --json url --jq .url
