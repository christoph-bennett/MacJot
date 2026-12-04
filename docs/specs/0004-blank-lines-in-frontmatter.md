# Spec 0004: Blank lines in frontmatter

Status: done

Vocabulary follows [GLOSSARY.md](../../GLOSSARY.md). Builds on the Frontmatter Section from [spec 0002](./0002-clips.md) and respects [ADR 0004](../adr/0004-return-starts-a-paragraph.md) (Return inside frontmatter inserts a single line break). No new ADR. Decided in a grilling on 2026-12-04.

## Problem Statement

I open a Clip, expand its Frontmatter Section, put the cursor at the end of `created: …` and press Return to add a key. The YAML immediately looks like ordinary Note text: the section's header row disappears, the lines lose their monospaced, dimmed look, and the opening `---` is drawn as a horizontal line. Typing a character brings the section back. If a blank line stays in the block (say, after I delete a line), the block stays ordinary text for good. Pressing Return again on that blank line starts a paragraph instead of a new line, because MacJot no longer thinks I'm in frontmatter.

The cause is how MacJot reads the top of a Note: a blank line anywhere before the closing fence turns the opening `---` into a horizontal line. YAML allows blank lines, and the fresh line Return creates is blank until I type on it.

## Solution

A blank line inside the frontmatter no longer ends it as long as what follows still looks like frontmatter: the closing fence, or a line shaped like YAML. A blank line followed by ordinary text still ends it, so a Note that starts with a horizontal line keeps working. A blank line right after the opening `---` still makes it a horizontal line, which is what the Horizontal Line menu item inserts. While I'm typing a block that has no closing fence yet, a blank line at its end keeps it open. The same reading applies everywhere MacJot looks at the top of a Note: styling, the Frontmatter Section, the Title and file name, line numbers and Return.

## User Stories

1. As a writer with the Frontmatter Section open, I want to press Return at the end of a YAML line and keep the section's look, so that adding a key doesn't make my metadata look broken.
2. As a writer, I want the section's header row to stay put while I add a key, so that the layout doesn't jump.
3. As a writer, I want a blank line between two YAML keys to keep the block as frontmatter, so that YAML I paste in or write by hand with blank lines is recognized.
4. As a writer, I want a blank line just before the closing `---` to keep the block as frontmatter, so that the state after Return at the end of the last key is stable.
5. As a writer, I want several blank lines in a row inside the block to count the same as one, so that the rule doesn't depend on how many I leave.
6. As a writer, I want Return on a blank line inside the frontmatter to insert a single line break, as on any other frontmatter line, so that I don't get paragraph breaks in YAML.
7. As a writer typing frontmatter that has no closing fence yet, I want a blank line at the end to keep the block open, so that Return keeps inserting single line breaks while I write it.
8. As a writer, I want indented lines, `- ` list entries and `#` comments after a blank line to keep the block as frontmatter, so that nested YAML values and comments work.
9. As a writer, I want a Note that starts with `---`, a blank line and text to keep showing a horizontal line, so that the Horizontal Line menu item's result is unchanged.
10. As a writer, I want a Note that starts with `---`, a line of text, a blank line and more ordinary text to keep showing a horizontal line, so that a later `---` in my Note doesn't swallow my opening paragraph into a hidden section.
11. As a writer, I want the Title of a Note whose frontmatter has a blank line to be the first line after the closing fence, so that it gets the same name as one without.
12. As a writer saving such a Note, I want its file name taken from that Title, not from a YAML line, so that Clips with blank lines in their frontmatter get sensible file names.
13. As a writer, I want the line numbers to skip such a frontmatter block as they skip any other, so that the gutter starts counting at the body.
14. As a writer, I want the collapsed Frontmatter Section to hide the whole block, blank lines included, so that collapsing works the same with or without them.
15. As a writer, I want ⌥⌘P to work on a Note whose frontmatter has blank lines, so that the shortcut doesn't beep on valid metadata.
16. As a writer who deliberately left a blank line in the block and is typing a new key below it, I accept that the block reads as ordinary text until I type the colon, because that case is rare and a looser rule would mistake ordinary text for keys.

## Implementation Decisions

- One reading of a Note's top, in `NoteStructure`, used by everything that asks about frontmatter. No editor-only "sticky" frontmatter state.
- Inside the block, on a blank line, look at the next non-blank line:
  - it is the closing fence (`---` or `...`): the block continues and closes there;
  - it looks like YAML: the block continues;
  - there is none (the text ends in blank lines): the block stays open (still being typed);
  - anything else: the opening `---` is a horizontal line and the lines after it are the body, as today (the Title is then the first non-blank line after the `---`).
- A blank line directly after the opening `---` always makes it a horizontal line, as today.
- "Looks like YAML", for the first non-blank line after a blank line: `key:` followed by a space, a tab or the line end, with no whitespace or colon in the key (matches: `tags: work`, `tags:`, `created_at: x`; doesn't match: `created at: x`, `tags:work`, `og:title: x`, `: x`); or a line starting with a space or tab; or a line starting with `- `; or a line starting with `#`.
- Lines without a blank line before them are not checked for YAML shape; the block reads as it does today.
- Return inside the block (blank lines included) keeps ADR 0004's single line break; it follows from the block counting as frontmatter, with no change to the Return logic itself.
- The styler, the Frontmatter Section, line numbers and the ⌥⌘P action need no change of their own: they ask for the frontmatter range.
- A blank line inside closed frontmatter is no paragraph gap (ticket 58), so the cursor may rest there: the editor moves the cursor off gaps, which made the line Return leaves after a key unreachable.
- `NoteStructure` gets a comment stating the rule and why (Return's fresh line is blank; a rule at the top must keep working).

## Testing Decisions

- Test behavior through existing seams only: the frontmatter range, Title line and Return results from `MarkdownEditing` (text and selection in, result out), and the file name from `NotesFolder`. No test of `NoteStructure` internals.
- `MarkdownEditingTests`: frontmatter range with a blank line before the closing fence, between keys, several blank lines in a row, before an indented line, a `- ` entry and a `#` comment; a blank line followed by ordinary text is a rule; a blank line right after the opening `---` stays a rule (the existing case stays green); Return on a blank line inside the block inserts a single break; Return in an unclosed block ending in a blank line inserts a single break; the Title line after a block with blank lines.
- `NotesFolderTests`: a Note whose frontmatter has a blank line is named after the line after the closing fence; the existing "unclosed fence ended by a blank line is a rule" case stays green.
- Prior art: the table-driven Return cases and the frontmatter range tests in `MarkdownEditingTests`, `noteName(for:)` in `NotesFolderTests`, `ruleIsNotFrontmatter` in `LineNumbersTests`.
- The styling is checked by hand with the reproduction from the Problem Statement.

## Out of Scope

- Validating YAML or flagging malformed frontmatter.
- Renaming files of existing Notes whose names were taken from a YAML line under the old rule.
- Avoiding the brief loss of styling while typing a new key below a deliberate blank line (story 16).
- Changing what Return inserts anywhere (ADR 0004 stands).

## Further Notes

- Found during the ticket 56 hand check on 2026-12-02 (BACKLOG Inbox), reproduced on 2026-12-04.
