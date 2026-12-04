import Foundation

/// The Title is the first non-blank line of a Note, after any frontmatter.
enum Title {
    static let maxSlugLength = 60

    /// Whether the text has no content at all. Frontmatter counts as content,
    /// so a Note can be non-blank yet have no Title.
    static func isBlank(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// The first non-blank line after any frontmatter, trimmed; `nil` if there is none.
    static func of(_ text: String) -> String? {
        let ns = text as NSString
        return NoteStructure(ns).titleLine.map { ns.substring(with: $0).trimmingCharacters(in: .whitespaces) }
    }

    /// Whether the Title line is complete, i.e. a line break follows it.
    static func isFinished(_ text: String) -> Bool {
        let ns = text as NSString
        return NoteStructure(ns).titleLine.map { NSMaxRange($0) < ns.length } ?? false
    }

    /// Filename stem derived from a Title: leading Markdown ignored, Latin
    /// accents transliterated (`Ü` → `U`, `ß` → `ss`), other non-ASCII dropped,
    /// lowercase letters and digits joined by single hyphens, cut to
    /// `maxSlugLength` at a word boundary, `untitled` if nothing remains.
    static func slug(_ title: String) -> String {
        let plain = withoutLeadingMarkdown(title).precomposedStringWithCanonicalMapping
        let ascii = plain.applyingTransform(StringTransform("Latin-ASCII"), reverse: false) ?? plain

        var words: [String] = []
        var word = ""
        for scalar in ascii.lowercased().unicodeScalars {
            if scalar.isASCII, CharacterSet.alphanumerics.contains(scalar) {
                word.unicodeScalars.append(scalar)
            } else if !word.isEmpty {
                words.append(word)
                word = ""
            }
        }
        if !word.isEmpty { words.append(word) }

        var slug = ""
        for word in words {
            let next = slug.isEmpty ? word : "\(slug)-\(word)"
            if next.count > maxSlugLength {
                // A single overlong first word is truncated rather than dropped.
                if slug.isEmpty { slug = String(word.prefix(maxSlugLength)) }
                break
            }
            slug = next
        }
        return slug.isEmpty ? "untitled" : slug
    }

    /// Strips block-level prefixes, repeatedly: `> - [ ] # Plan` → `Plan`.
    /// Inline markers (`**`, `_`, `` ` ``) need no special handling: the slug
    /// treats them as separators.
    private static func withoutLeadingMarkdown(_ title: String) -> Substring {
        let prefix = /^\s*(?:>|#{1,6}(?=\s)|[-*+](?=\s)|\d+[.)](?=\s)|\[[ xX]\](?=\s))\s*/
        var rest = Substring(title)
        while let match = rest.prefixMatch(of: prefix), !match.output.isEmpty {
            rest = rest[match.range.upperBound...]
        }
        return rest
    }
}

/// How a Note's text is laid out: its frontmatter and its Title line. The one
/// place these rules live; `Title`, the editing commands and the styler all use it.
/// Ranges are UTF-16, line ranges exclude the line break.
struct NoteStructure {
    enum Frontmatter: Equatable {
        case none
        /// `---` on the first line, no closing fence yet and nothing that ends the block: still being typed.
        case open(NSRange)
        /// From the opening fence to the end of the closing `---` (or `...`).
        case closed(NSRange)
    }

    let frontmatter: Frontmatter
    let titleLine: NSRange?

    /// Spec 0004: a blank line inside the block ends it, making the `---` first line a
    /// horizontal rule (the Title is then sought after that line), only when the next
    /// non-blank line is neither the closing fence nor YAML-shaped. YAML allows blank
    /// lines, and Return at the end of a key leaves one before the closing fence until
    /// something is typed. A blank line right after the `---` always makes it a rule
    /// (the Horizontal Line command inserts `---` and a blank line), and blank lines
    /// that end the text keep an unclosed block open.
    init(_ ns: NSString) {
        var frontmatter = Frontmatter.none
        var titleLine: NSRange?
        var lineIndex = 0
        var inFence = false
        ns.enumerateSubstrings(in: NSRange(location: 0, length: ns.length), options: .byLines) { line, range, _, stop in
            defer { lineIndex += 1 }
            let trimmed = (line ?? "").trimmingCharacters(in: .whitespaces)
            if lineIndex == 0, trimmed == "---" {
                inFence = true
                frontmatter = .open(NSRange(location: 0, length: ns.length))
                return
            }
            if inFence {
                if Self.isClosingFence(trimmed) {
                    frontmatter = .closed(NSRange(location: 0, length: NSMaxRange(range)))
                    inFence = false
                    titleLine = nil
                } else if trimmed.isEmpty {
                    if lineIndex > 1, Self.blankLineKeepsFrontmatter(ns, after: NSMaxRange(range)) { return }
                    // A rule after all: the lines after the `---` are the body.
                    frontmatter = .none
                    inFence = false
                } else if titleLine == nil {
                    titleLine = range  // only counts if the block turns out to be a rule
                }
                return
            }
            if !trimmed.isEmpty {
                titleLine = titleLine ?? range
                stop.pointee = true
            }
        }
        if inFence { titleLine = nil }  // still open: no Title yet
        self.frontmatter = frontmatter
        self.titleLine = titleLine
    }

    private static func isClosingFence(_ trimmed: String) -> Bool {
        trimmed == "---" || trimmed == "..."
    }

    /// A line shaped like YAML: `key:` (then a space or the line end), an indented
    /// line, a list entry, a comment.
    private static let yamlShaped = #"^([^\s:]+:(\s|$)|[ \t]|- |#)"#

    /// Whether a blank line ending at `location` leaves the block frontmatter: the
    /// first non-blank line after it closes the block or is YAML-shaped, or there
    /// is none (still being typed).
    private static func blankLineKeepsFrontmatter(_ ns: NSString, after location: Int) -> Bool {
        var next: String?
        ns.enumerateSubstrings(in: NSRange(location: location, length: ns.length - location), options: .byLines) { line, _, _, stop in
            if !(line ?? "").trimmingCharacters(in: .whitespaces).isEmpty { next = line; stop.pointee = true }
        }
        guard let next else { return true }
        return isClosingFence(next.trimmingCharacters(in: .whitespaces))
            || next.range(of: yamlShaped, options: .regularExpression) != nil
    }
}
