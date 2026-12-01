import XCTest
@testable import LalaTranslate
final class CoreTests: XCTestCase {
    func testRouting() {
        XCTAssertEqual(LanguagePreference.target(for: "en"), "zh-Hans")
        XCTAssertEqual(LanguagePreference.target(for: "zh-Hans"), "en")
        XCTAssertEqual(LanguagePreference.target(for: "zh-Hant"), "en")
        XCTAssertEqual(LanguagePreference.target(for: "fr"), "zh-Hans")
        XCTAssertEqual(LanguagePreference.target(for: nil), "zh-Hans")
    }
    func testLanguageDetectionAndRouting() {
        for (text, expectedSource) in LanguageDetectionFixtures.recognized {
            let source = LanguagePreference.source(for: text)
            XCTAssertEqual(source, expectedSource, text)
            XCTAssertEqual(LanguagePreference.target(for: source), expectedSource.hasPrefix("zh") ? "en" : "zh-Hans", text)
        }
    }

    func testAmbiguousAndNonLinguisticText() {
        for text in LanguageDetectionFixtures.ambiguous {
            XCTAssertNil(LanguagePreference.source(for: text), text)
        }
    }

    @MainActor func testShortEnglishWordsStartTranslation() {
        let service = TranslationService()
        for word in ["open", "no", "test"] {
            service.submit(word)
            XCTAssertEqual(service.request?.text, word)
            XCTAssertEqual(service.request?.source, "en")
            XCTAssertEqual(service.request?.target, "zh-Hans")
            XCTAssertTrue(service.busy)
            XCTAssertNil(service.message)
        }
    }

    @MainActor func testAmbiguousTextDoesNotStartTranslation() {
        let service = TranslationService()
        service.submit("Hello world")
        let previousRequest = service.request?.id
        service.submit("東京")
        XCTAssertNotEqual(service.request?.id, previousRequest)
        XCTAssertEqual(service.request?.text, "東京")
        XCTAssertNil(service.request?.source)
        XCTAssertFalse(service.busy)
        XCTAssertNil(service.result)
        XCTAssertEqual(service.message, "无法识别语言，请选择较完整的一句话。")
        service.submit("今日は東京で本を買いました。")
        XCTAssertEqual(service.request?.source, "ja")
        XCTAssertTrue(service.busy)
        XCTAssertNil(service.message)
    }

    func testInputBoundaries() throws {
        XCTAssertThrowsError(try SelectionError.validate(" \n\t"))
        XCTAssertThrowsError(try SelectionError.validate(String(repeating: "字", count: 10_001)))
        XCTAssertEqual(try SelectionError.validate(String(repeating: "字", count: 10_000)).count, 10_000)
        XCTAssertEqual(try SelectionError.validate(" test \n"), "test")
    }
    @MainActor func testRepeatedAndSupersededRequests() {
        let service = TranslationService()
        service.submit("This is a translation test.")
        let first = service.request?.id
        service.submit("This is a translation test.")
        XCTAssertEqual(first, service.request?.id)
        service.submit("这是一个翻译测试。")
        XCTAssertNotEqual(first, service.request?.id)
        XCTAssertEqual(service.request?.target, "en")
        service.showError(.noSelection)
        XCTAssertNil(service.request)
        XCTAssertFalse(service.busy)
        XCTAssertTrue(service.message?.contains("No text selected.") == true)
    }
    @MainActor func testPermissionFailureAndCancel() {
        let service = TranslationService()
        service.submit("Hello world")
        service.showError(.permissionRequired)
        XCTAssertTrue(service.needsPermission)
        XCTAssertNil(service.result)
        XCTAssertNil(service.request)
        service.submit("Hello world")
        XCTAssertFalse(service.needsPermission)
        service.cancel()
        XCTAssertFalse(service.busy)
        XCTAssertNil(service.request)
    }
}
