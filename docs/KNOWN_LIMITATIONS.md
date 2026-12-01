# Known limitations

- macOS 15 or later is required. The prebuilt Beta targets Apple Silicon.
- Apps expose selected text through Accessibility differently. Lala Translate uses a Clipboard fallback when Accessibility cannot read the selection during an explicit translation action; some selections may still be unavailable.
- The current development build uses ad-hoc signing, without Developer ID signing or Apple notarization. Gatekeeper may require manual approval in System Settings → Privacy & Security.
- Rebuilding an ad-hoc signed app can change its code identity and require Accessibility permission to be granted again.
- Translation does not start automatically when text is selected. Use the configured global shortcut (Option + T by default) or the menu bar action.
- Simplified and Traditional Chinese route to English. Other detected languages route to Simplified Chinese when Apple Translation supports the pair. A language may be detected before its translation model is available on the device. Low-confidence single words in the macOS English spelling dictionary default to English, including words shared across languages. A longer sentence can resolve such cases and ambiguous Han-only or mixed-language selections. Arbitrary language pairs cannot be selected.
