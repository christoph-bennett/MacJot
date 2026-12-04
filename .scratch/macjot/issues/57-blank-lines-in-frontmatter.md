# 57: Blank lines in frontmatter

**What to build:** Adding a key in the expanded Frontmatter Section no longer breaks it ([spec 0004](../../../docs/specs/0004-blank-lines-in-frontmatter.md), grilled 2026-12-04). Today, Return at the end of `created: …` leaves a blank line before the closing fence, MacJot then reads the opening `---` as a horizontal line, and the YAML looks like ordinary Note text until a character is typed (for good, if a blank line stays). After this ticket, a blank line inside the block ends it only when the next non-blank line is neither the closing fence (`---` or `...`) nor shaped like YAML (`key:` followed by a space, a tab or the line end, no whitespace or colon in the key, so `created at:` and `og:title:` don't count; a line starting with a space or tab, `- `, or `#`). A blank line right after the opening `---` still makes it a horizontal line. A block with no closing fence yet that ends in blank lines stays open, so Return keeps inserting single line breaks. Styling, the Frontmatter Section, the Title and file name, line numbers, ⌥⌘P and Return all follow this one reading.

**Blocked by:** None (can start immediately).

**Status:** done

- [x] Tests: the frontmatter range covers the whole block when a blank line sits before the closing fence, between two keys, or several blank lines in a row do.
- [x] Tests: a blank line followed by an indented line, a `- ` entry or a `#` comment keeps the block as frontmatter.
- [x] Tests: a blank line followed by ordinary text makes the opening `---` a horizontal line, even if a `---` comes later; `---` with a blank line right after it stays a horizontal line (existing cases stay green).
- [x] Tests: Return on a blank line inside the block, and in an unclosed block ending in a blank line, inserts a single line break.
- [x] Tests: the Title of a Note whose frontmatter has a blank line is the first line after the closing fence, and the file name comes from it.
- [x] The rule and its reason are stated in a comment where the Note's top is read.
- [x] Manual check: expand the section, Return at the end of `created: …` keeps the header row and the YAML styling; a blank line left in the block keeps it too; collapsing hides the whole block; ⌥⌘P works on that Note. Committed only after the user says "commit".

**Notes from implementing:**
- The Return cases pass under the old rule too: Return on an empty line already inserts a single break (ADR 0004, ticket 23 update). "An unclosed block ending in blank lines stays open" is pinned by the Title test instead (an open block has no Title).
- The `key:` check allows no whitespace anywhere in the key (`created at:` after a blank line ends the block), stricter than the spec's first wording "no space before the colon"; Clips only write single-word keys. Spec and this ticket were aligned to the code in ticket 58.
- Review: a Markdown `# Heading` or `- item` after a blank line counts as YAML-shaped, so `---`, a paragraph, a blank line and a heading followed later by `---` becomes frontmatter. Accepted with the rule (grilled Q5).
- 2026-12-04 hand check: after Return at the end of `created: …` the styling stays. The new empty line can't be edited (existing keys can); split off as its own ticket.
