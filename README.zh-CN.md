# Lala Translate

[English](README.md) | **简体中文**

一款轻量、原生的 macOS 翻译工具，基于 Apple Translation framework。

**选中文字 → Option + T → 翻译。**

无需账号。无需 API Key。不使用第三方翻译服务。

**[下载 v0.1.2 Beta](https://github.com/annamade-design/lala-translate/releases/download/v0.1.2-beta/LalaTranslate-v0.1.2-beta-macOS-arm64.zip)** · [发布说明和 SHA-256](https://github.com/annamade-design/lala-translate/releases/tag/v0.1.2-beta)

macOS 15+ · Apple Silicon · Beta

> **Beta：**当前预编译版本使用 ad-hoc 签名，尚未经过 Apple notarization。首次启动时，macOS 可能需要你在「系统设置 → 隐私与安全性」中手动允许打开。

![Lala Translate 预览](docs/assets/lala-translate-preview.png)

## 快速开始

1. 下载最新的 Beta 版本。
2. 解压 `LalaTranslate-v0.1.2-beta-macOS-arm64.zip`。
3. 将 `Lala Translate.app` 移动到「应用程序」文件夹 `/Applications`。
4. 打开 Lala Translate。
5. 前往「系统设置 → 隐私与安全性 → 辅助功能」，为 Lala Translate 开启辅助功能权限。
6. 在其他 App 中选中文字。
7. 按 **Option + T** 即可翻译。

如果辅助功能无法直接读取当前选中的文字，Lala Translate 会在用户主动触发翻译时使用 Clipboard fallback 获取选区，并尽可能恢复原来的剪贴板内容。

## 首次打开时出现「Apple 无法验证」提示

当前 Lala Translate Beta 采用免费测试分发方式，尚未使用 Apple Developer ID 签名，也未经过 Apple notarization（公证）。

因此，macOS 在首次打开时可能提示：

> Apple 无法验证“Lala Translate”是否包含可能危害 Mac 或泄露隐私的恶意软件。

这是因为 macOS 无法验证当前 Beta 的开发者签名与公证状态，**并不表示系统已经检测到 Lala Translate 含有恶意软件**。

如果出现该提示：

1. 先尝试打开一次 Lala Translate。
2. 打开「系统设置 → 隐私与安全性」。
3. 向下找到关于 Lala Translate 的安全提示。
4. 点击「仍要打开 / Open Anyway」。
5. 再次确认打开 App。
6. 打开后，根据提示为 Lala Translate 开启「辅助功能」权限。

无需关闭 Gatekeeper，也无需运行任何 Terminal 安全绕过命令。

## 功能

- 默认全局快捷键为 **Option + T**，现在可以在 Settings 中修改。
- 自定义快捷键会自动保存，重新打开 App 后仍然有效。
- 点击 **Reset** 可恢复默认 Option + T。
- **Auto Translate on Selection** 暂未实现，目前显示为 **Coming later**。
- 菜单栏仍提供 **Translate Selected Text** 操作。
- 通过 macOS 辅助功能读取当前选中的文字；无法读取时，在用户主动翻译时使用 Clipboard fallback。
- 不后台监听剪贴板，也不会在普通 Command+C 后自动翻译。
- 使用 macOS Natural Language 识别原文。简体和繁体中文翻译为英文。含汉字的日文及其他语言在 Apple Translation 支持对应组合时翻译为简体中文。单独选中的短词如果难以识别，但出现在 macOS 英语拼写词典中，会按英语翻译。其他歧义选区可改选较完整的一句话。
- 原生浮动翻译面板，支持 Speak、Copy 和 Pin。
- 可选 Launch at Login。
- 无账号、无 API Key、不使用第三方翻译 API，也不保存翻译历史。

## 系统要求

- macOS 15 或更高版本。
- 当前 Beta 预编译版本支持 Apple Silicon (`arm64`)。
- 需要开启辅助功能权限。
### 更新版本后辅助功能显示异常

由于当前 Beta 使用 ad-hoc 签名，从较早版本的 Beta 更新后，macOS 可能需要重新授予辅助功能权限。

如果「系统设置 → 隐私与安全性 → 辅助功能」中已经显示 Lala Translate 为开启状态，但 App 内仍显示「辅助功能未授权」，请按以下步骤处理：

1. 完全退出 Lala Translate。
2. 打开「系统设置 → 隐私与安全性 → 辅助功能」。
3. 将列表中的 **Lala Translate** 整条删除，而不只是关闭开关。
4. 确认最新版 `Lala Translate.app` 已放在 `/Applications`。
5. 重新打开 Lala Translate，并再次授予辅助功能权限。
6. 完全退出 App，然后重新打开一次。

如果仍然无效，可以只重置 Lala Translate 的辅助功能授权：

```bash
tccutil reset Accessibility io.github.annamade-design.LalaTranslate
```

然后重新打开 Lala Translate，并再次授予辅助功能权限。

## 隐私

翻译使用 Apple Translation framework。不使用 Google、DeepL、OpenAI 或其他第三方翻译 API，也不保存翻译历史。

Lala Translate 不会在后台监听剪贴板。Clipboard fallback 只会在用户主动翻译、且辅助功能无法读取选区时使用，并会尽可能恢复原来的剪贴板内容。

## 开发

以下命令供开发者使用：

```sh
./scripts/build.sh
./scripts/check.sh
```

## License

MIT License

Copyright (c) 2026 Anna Cheung
