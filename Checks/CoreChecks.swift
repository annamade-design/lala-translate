import Foundation
@main struct CoreChecks {
    @MainActor static func main() throws {
        var checks = 0
        func check(_ condition: @autoclosure () -> Bool, _ name: String) {
            guard condition() else { fatalError("FAILED: \(name)") }
            checks += 1
        }
        for (source, target) in [("en", "zh-Hans"), ("zh-Hans", "en"), ("zh-Hant", "en"), ("fr", "zh-Hans")] {
            check(LanguagePreference.target(for: source) == target, "language routing")
        }
        check(LanguagePreference.target(for: nil) == "zh-Hans", "unknown routing")
        for (text, source) in LanguageDetectionFixtures.recognized {
            let detected = LanguagePreference.source(for: text)
            check(detected == source, "source for \(text): \(detected ?? "unknown")")
            check(LanguagePreference.target(for: detected) == (source.hasPrefix("zh") ? "en" : "zh-Hans"), "target for \(text)")
        }
        for text in LanguageDetectionFixtures.ambiguous {
            check(LanguagePreference.source(for: text) == nil, "ambiguous source for \(text)")
        }
        for value in [" \n\t", String(repeating: "字", count: 10_001)] {
            do { _ = try SelectionError.validate(value); fatalError("Invalid input accepted") }
            catch is SelectionError { checks += 1 }
        }
        let maximum = try SelectionError.validate(String(repeating: "字", count: 10_000))
        check(maximum.count == 10_000, "boundary")
        let trimmed = try SelectionError.validate(" test \n")
        check(trimmed == "test", "trimming")
        let service = TranslationService()
        service.submit("This is a translation test.")
        let first = service.request?.id
        service.submit("This is a translation test.")
        check(first == service.request?.id, "duplicate suppression")
        service.submit("这是一个翻译测试。")
        check(first != service.request?.id, "new request supersedes old")
        check(service.request?.target == "en", "request routing")
        service.showError(.noSelection)
        check(service.request == nil && !service.busy, "empty clears active request")
        check(service.message?.contains("No text selected.") == true, "empty feedback")
        service.showError(.permissionRequired)
        check(service.needsPermission && service.result == nil, "permission feedback")
        service.submit("Hello world")
        check(!service.needsPermission, "permission state reset")
        for word in ["open", "no", "test"] {
            service.submit(word)
            check(service.request?.text == word && service.request?.source == "en", "short English request for \(word)")
            check(service.request?.target == "zh-Hans" && service.busy && service.message == nil, "short English translation for \(word)")
        }
        service.submit("東京")
        check(service.request?.source == nil && !service.busy, "ambiguous input does not start translation")
        check(service.message == "无法识别语言，请选择较完整的一句话。", "ambiguous input feedback")
        service.submit("今日は東京で本を買いました。")
        check(service.request?.source == "ja" && service.busy && service.message == nil, "translation resumes with context")
        service.cancel()
        check(service.request == nil && !service.busy, "cancel")
        print("PASS: \(checks) core checks")
    }
}
