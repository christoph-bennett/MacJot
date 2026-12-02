# 56: Shortcut hint on the Frontmatter Section header

**What to build:** Make ⌥⌘P findable inside MacJot ([spec 0003](../../../docs/specs/0003-metadata-shortcut-hint.md), grilled 2026-12-02). MacJot is an accessory app, so View › Show Note Metadata ⌥⌘P never shows. When the pointer rests on the Frontmatter Section's header row, a tooltip shows "Show Note Metadata (⌥⌘P)" while the section is collapsed and "Hide Note Metadata (⌥⌘P)" while it is open. The View menu item uses the same wording from the same source. The tooltip goes away with the other tooltips when the Capture Panel closes and comes back when it reopens. The Settings explanation under "Expand when a note opens" mentions the shortcut. The header row looks the same as before.

**Blocked by:** None (can start immediately).

**Status:** done

- [x] JotCore tests: the wording for collapsed is "Show Note Metadata", for expanded "Hide Note Metadata"; the tooltip form of each ends with "(⌥⌘P)".
- [x] The View menu item's title comes from the same wording and still follows the state.
- [x] The tooltip appears anywhere on the header row (chevron and summary), including the "Click to view Note metadata" row, and not over the YAML lines, the body, or a Note without frontmatter.
- [x] After ⌥⌘P or a click on the header row, the next tooltip names the new action.
- [x] The tooltip area follows the header row when frontmatter is added or removed, and when the panel is resized.
- [x] Closing the Capture Panel with the pointer on the header row leaves no tooltip on screen; after reopening, the header row tooltip works again.
- [x] The Settings explanation reads "The frontmatter block at the top of a note, like a Clip's source. Press ⌥⌘P to show or hide it."
- [x] Manual check in light and dark; committed only after the user says "commit".

**Notes from implementing:**
- Wording lives in `NoteMetadataAction` (JotCore); the menu item and the tooltip both use it.
- The tooltip rect is not moved on expand/collapse: the header row stays put, and the text is supplied when the tooltip appears.
- The Tooltip Suspender only handles plain tooltips, so the editor removes and re-adds its header rect itself on close and show.
- The header rect is computed without asking the layout manager, since `setFrameSize` runs during layout.
- 2026-12-02: hand checks passed (area, text update, resize and frontmatter changes, close/reopen, after typing and scrolling).
