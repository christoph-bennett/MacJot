import Foundation
import Testing
@testable import JotCore

/// Seam 2: the spans the editor styles. Asserted as (kind, covered text) pairs.
struct MarkdownStyleTests {
    private func spans(_ text: String) -> [String] {
        let ns = text as NSString
        return MarkdownStyle.spans(in: text, range: NSRange(location: 0, length: ns.length)).map {
            "\($0.kind):\(ns.substring(with: $0.range))"
        }
    }

    @Test func heading() {
        #expect(spans("## Plan") == ["heading(2):## Plan", "marker:## "])
    }

    @Test func boldItalicStrikethrough() {
        #expect(spans("a **b** c") == ["bold:**b**", "marker:**", "marker:**"])
        #expect(spans("a *b* c") == ["italic:*b*", "marker:*", "marker:*"])
        #expect(spans("a _b_ c") == ["italic:_b_", "marker:_", "marker:_"])
        #expect(spans("a ~~b~~ c") == ["strikethrough:~~b~~", "marker:~~", "marker:~~"])
    }

    @Test func boldItalic() {
        #expect(spans("***both***") == ["bold:***both***", "italic:***both***", "marker:***", "marker:***"])
    }

    @Test func emphasisAndLinksMayContainCode() {
        #expect(spans("**run `make` now**").contains("bold:**run `make` now**"))
        #expect(spans("[`foo`](u)").contains("link:`foo`"))
    }

    @Test func emphasisDelimitersInsideCodeAreLiteral() {
        #expect(!spans("`a **b` c**").contains { $0.hasPrefix("bold") })
    }

    @Test func boldIsNotAlsoReadAsItalic() {
        #expect(!spans("**bold**").contains { $0.hasPrefix("italic") })
    }

    @Test func snakeCaseIsNotItalic() {
        #expect(spans("my_var_name").isEmpty)
    }

    @Test func inlineCodeIsNotParsedFurther() {
        #expect(spans("run `a **b**` now") == ["code:`a **b**`", "marker:`", "marker:`"])
    }

    @Test func link() {
        #expect(spans("see [docs](https://x.y) now") == ["link:docs", "marker:[", "marker:](https://x.y)"])
    }

    @Test func listQuoteAndTaskMarkers() {
        #expect(spans("- item") == ["marker:- "])
        #expect(spans("12. item") == ["marker:12. "])
        #expect(spans("- [x] done") == ["marker:- ", "checkbox(checked: true):[x]", "completedTask:done"])
        #expect(spans("- [ ] todo") == ["marker:- ", "checkbox(checked: false):[ ]"])
        #expect(spans("* [X]") == ["marker:* ", "checkbox(checked: true):[X]"])  // nothing to strike through
        #expect(spans("- [x]   two words  ") == ["marker:- ", "checkbox(checked: true):[x]", "completedTask:two words"])
        #expect(spans("1. [ ] x") == ["marker:1. "])
        #expect(spans("> quoted") == ["quote:> quoted", "marker:> "])
    }

    @Test(arguments: ["***", "* * *", "---", "- - -", "___"])
    func horizontalRuleIsDimmedAsAWhole(rule: String) {
        #expect(spans(rule) == ["marker:\(rule)", "rule:\(rule)"])  // dimmed, and drawn as a line (ticket 36)
    }

    @Test func blankLineBetweenParagraphs() {
        #expect(spans("a\n\nb") == ["paragraphGap:\n"])
    }

    @Test(arguments: [
        ("a\n\nb", 2, true),            // the spacer between two paragraphs
        ("a\n\nb", 1, false),           // end of the paragraph above
        ("a\n\nb", 3, false),           // start of the paragraph below
        ("a\n\n\nb", 3, false),         // a further blank line has full height
        ("\nb", 0, false),              // a blank first line isn't a gap
        ("a\n\n", 2, true),
        ("a\n\n", 3, false),            // the new paragraph after Return
        // Ticket 58: frontmatter lines are YAML, not paragraphs. The line Return
        // leaves after a key is a place to type the next key.
        ("---\na: b\n\n---\nT", 9, false),        // before the closing fence
        ("---\na: b\n\nc: d\n---\nT", 9, false),  // between two keys
        ("---\na: b\n---\nT\n\nU", 15, true),     // the body after the block still has gaps
    ])
    func paragraphGapAtACursorPosition(text: String, location: Int, isGap: Bool) {
        #expect(MarkdownStyle.isParagraphGap(at: location, in: text) == isGap)
    }

    @Test func spansStayWithinTheRequestedRange() {
        let text = "**one**\n**two**"
        let ns = text as NSString
        let second = ns.lineRange(for: NSRange(location: 9, length: 0))
        let found = MarkdownStyle.spans(in: text, range: second).map { ns.substring(with: $0.range) }
        #expect(found == ["**two**", "**", "**"])
    }

    @Test func tokenizingAFewThousandLinesIsFast() {
        let text = String(repeating: "# Head\nSome **bold** and *italic* with `code` and [l](u).\n\n- item\n", count: 1500)
        let start = ContinuousClock.now
        _ = MarkdownStyle.spans(in: text, range: NSRange(location: 0, length: (text as NSString).length))
        #expect(ContinuousClock.now - start < .seconds(3))  // CI runners took 1.05-1.34 s; locally well under 1 s
    }
}

/// Which lines the styler redoes after an edit: a blank line's gap styling
/// depends on the line before it, so a change can ripple down a run of blank lines.
struct RestyleRangeTests {
    private func restyled(_ text: String, edited: String) -> String {
        let ns = text as NSString
        let range = MarkdownStyle.linesToRestyle(in: text, edited: ns.range(of: edited))
        return ns.substring(with: range)
    }

    @Test func theEditedLineAndTheNextOne() {
        #expect(restyled("one\ntwo\nthree\nfour", edited: "two") == "two\nthree\n")
    }

    // "a⏎" typed before a gap: the old gap is now a second blank line and loses its gap styling.
    @Test func aRunOfBlankLinesAfterTheEditIsRestyledToItsEnd() {
        #expect(restyled("a\n\n\n\nGamma", edited: "a") == "a\n\n\n\nGamma")
    }

    @Test func aWhitespaceOnlyLineCountsAsBlank() {
        #expect(restyled("a\n\n  \n\nb\nc", edited: "a") == "a\n\n  \n\nb\n")
    }

    @Test func stopsAtTheEndOfTheText() {
        #expect(restyled("a\n\n\n", edited: "a") == "a\n\n\n")
    }
}
