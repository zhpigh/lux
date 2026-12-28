// SPDX-License-Identifier: MIT OR Apache-2.0
// Static source-code redline audit tests:
// 1. Every source file <= 400 lines.
// 2. Zero hardcoded colors outside LuxSuiteTokens.swift.
// 3. Zero WebView / WKWebView / col-resize usage.

import XCTest

final class LuxUISuiteAuditTests: XCTestCase {

    private func sourcesRootURL() -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // LuxUISuiteTests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // LuxUISuite
            .appendingPathComponent("Sources/LuxUISuite")
    }

    private func allSwiftSourceFiles() throws -> [URL] {
        let root = sourcesRootURL()
        let enumerator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)
        var result: [URL] = []
        while let url = enumerator?.nextObject() as? URL {
            if url.pathExtension == "swift" {
                result.append(url)
            }
        }
        return result.sorted { $0.path < $1.path }
    }

    func testEverySourceFileWithin400Lines() throws {
        let files = try allSwiftSourceFiles()
        XCTAssertFalse(files.isEmpty)

        for url in files {
            let content = try String(contentsOf: url, encoding: .utf8)
            let lineCount = content.components(separatedBy: .newlines).count
            XCTAssertLessThanOrEqual(
                lineCount,
                400,
                "File \(url.lastPathComponent) has \(lineCount) lines (limit: 400)"
            )
        }
    }

    func testZeroHardcodedColorsOutsideTokenRegistry() throws {
        let files = try allSwiftSourceFiles()
        let forbiddenPatterns = [
            "Color(red:",
            "Color(.sRGB",
            "Color(hex:",
            "Color(hue:",
            "LuxRGBA(hex:",
            "NSColor(srgbRed:",
            "UIColor(red:",
            "Color.white",
            "Color.black",
            "Color.red",
            "Color.blue",
            "Color.green",
            "Color.yellow",
            "Color.orange",
            "Color.gray",
            "Color.purple"
        ]

        for url in files where url.lastPathComponent != "LuxSuiteTokens.swift" {
            let content = try String(contentsOf: url, encoding: .utf8)
            for pattern in forbiddenPatterns {
                XCTAssertFalse(
                    content.contains(pattern),
                    "Hardcoded color pattern '\(pattern)' found in \(url.lastPathComponent)"
                )
            }
        }
    }

    func testZeroWebViewOrForbiddenCursorUsage() throws {
        let files = try allSwiftSourceFiles()
        let bannedTokens = ["WKWebView", "UIWebView", "WebKit", "col-resize"]

        for url in files {
            let content = try String(contentsOf: url, encoding: .utf8)
            for token in bannedTokens {
                XCTAssertFalse(
                    content.contains(token),
                    "Forbidden token '\(token)' found in \(url.lastPathComponent)"
                )
            }
        }
    }
}
