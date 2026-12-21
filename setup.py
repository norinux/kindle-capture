"""
py2app セットアップ

ビルド:
    .venv/bin/python setup.py py2app
"""

from setuptools import setup

# リリース時はここだけ更新する（create_dmg.sh / release.sh はビルド済み .app から読む）
VERSION = "1.2.2"

APP = ["kindle_capture_app.py"]
OPTIONS = {
    "argv_emulation": False,
    "iconfile": "icon.icns",
    "plist": {
        "CFBundleName": "Kindle Capture",
        "CFBundleDisplayName": "Kindle Capture",
        "CFBundleIdentifier": "com.local.kindlecapture",
        "CFBundleVersion": VERSION,
        "CFBundleShortVersionString": VERSION,
        # Homebrew の Python でビルドしているため、同梱バイナリが macOS 26 以降を要求する
        "LSMinimumSystemVersion": "26.0",
        "NSAppleEventsUsageDescription": "Kindle のウィンドウ操作とページ送りのために必要です。",
        "NSScreenCaptureUsageDescription": "Kindle のスクリーンショットを撮るために必要です。",
    },
    "packages": ["PyQt6"],
    "includes": [
        "PIL",
        "PIL.PdfImagePlugin",
        "Quartz",
        "AppKit",
    ],
}

setup(
    app=APP,
    options={"py2app": OPTIONS},
    setup_requires=["py2app"],
)
