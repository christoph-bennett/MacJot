# 58: Type a new key on a fresh frontmatter line

**What to build:** Follow-up to ticket 57 ([spec 0004](../../../docs/specs/0004-blank-lines-in-frontmatter.md)), found in its hand check on 2026-12-04. In the expanded Frontmatter Section, Return at the end of `created: …` now keeps the section's look, but the new empty line it creates can't be edited, so I can't type a new frontmatter key there. Existing keys can be edited. After this ticket, the cursor lands on the new line after Return and whatever I type appears there, styled as frontmatter, so I can add a key such as `tags: work`.

**Blocked by:** 57 (done).

**Status:** done

- [x] Reproduction written down: what exactly happens on the new line (cursor not shown, typing lands elsewhere, keystrokes ignored).
- [x] Return at the end of a key, then typing, puts the typed text on the new line inside the block.
- [x] Clicking a blank line inside the expanded block puts the cursor there, and typing works.
- [x] Tests at the existing seams where the cause is in JotCore; otherwise a manual check.
- [x] Spec 0004 and ticket 57 state the `key:` rule as the code has it: no whitespace anywhere in the key (so `created at:` right after a blank line ends the block), not just "no space before the colon". Decided 2026-12-04.
- [x] Manual check: add `tags: work` below `created: …` in a Clip; the section keeps its look, collapsing hides the new key, the file contains it. Committed only after the user says "commit".

**Notes from implementing:**
- Reproduction (from the code): Return at the end of `created: …` leaves a blank line right after a non-blank one, which `MarkdownStyle.isParagraphGap(at:in:)` called a paragraph gap. The editor never lets the cursor rest on a gap (it jumps to the far side by direction), so the cursor went to the start of the closing `---`, and a click on that line or ↑/↓ skipped it the same way. The styler already ignored gaps inside frontmatter, so the line looked normal.
- Fix: a blank line inside closed frontmatter is no paragraph gap. Tested in `MarkdownStyleTests.paragraphGapAtACursorPosition` (before the closing fence, between keys, a gap in the body still counts). Invisibles now draw `¬` for those breaks instead of hiding one.
