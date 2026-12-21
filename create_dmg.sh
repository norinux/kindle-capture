#!/bin/bash
# Kindle Capture DMG インストーラー作成スクリプト
set -e

APP_NAME="Kindle Capture"
DMG_NAME="KindleCapture"
APP_PATH="dist/${APP_NAME}.app"
DMG_DIR="dist/dmg"

if [ ! -d "$APP_PATH" ]; then
    echo "エラー: ${APP_PATH} が見つかりません。先に ./build.sh でビルドしてください。"
    exit 1
fi

# バージョンはビルド済み .app の Info.plist から取得（元は setup.py の VERSION）
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist")
DMG_OUTPUT="dist/${DMG_NAME}-${VERSION}-arm64.dmg"

# 署名チェック
SIGN_INFO=$(codesign -dvvv "$APP_PATH" 2>&1 | grep "Signature=" || true)
if echo "$SIGN_INFO" | grep -q "adhoc"; then
    echo "ℹ ad-hoc 署名です。利用者はアップデートのたびに画面収録・アクセシビリティの再許可が必要です。"
    echo ""
fi
if ! codesign --verify --deep --strict "$APP_PATH" 2>/dev/null; then
    echo "エラー: 署名検証に失敗しました。このまま配布すると「壊れているため開けません」と表示されます。"
    echo "  ./build.sh でビルドし直してください。"
    exit 1
fi

echo "=== DMG 作成中 ==="

# 作業ディレクトリ準備
rm -rf "$DMG_DIR" "$DMG_OUTPUT"
mkdir -p "$DMG_DIR"

# .app をコピー
cp -R "$APP_PATH" "$DMG_DIR/"

# Applications へのシンボリックリンク
ln -s /Applications "$DMG_DIR/Applications"

# DMG 作成
hdiutil create -volname "$APP_NAME" \
    -srcfolder "$DMG_DIR" \
    -ov -format UDZO \
    "$DMG_OUTPUT"

# 後片付け
rm -rf "$DMG_DIR"

# チェックサム
(cd dist && shasum -a 256 "$(basename "$DMG_OUTPUT")" > "$(basename "$DMG_OUTPUT").sha256")

echo ""
echo "=== 完了 ==="
echo "DMG: $DMG_OUTPUT"
du -sh "$DMG_OUTPUT"
cat "${DMG_OUTPUT}.sha256"
