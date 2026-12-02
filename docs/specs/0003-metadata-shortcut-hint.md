# Spec 0003: Note Metadata shortcut hint

Status: ready-for-agent

Vocabulary follows [GLOSSARY.md](../../GLOSSARY.md). Builds on the Frontmatter Section from [spec 0002](./0002-clips.md). No new ADR. Decided in a grilling on 2026-12-02.

## Problem Statement

A Note with frontmatter, such as a Clip, shows its Frontmatter Section collapsed to one line. ⌥⌘P shows or hides it, but nothing in MacJot tells me so. MacJot is an accessory app, so the menu bar where View › Show Note Metadata ⌥⌘P is listed never appears. The shortcut is only in the README, and I won't find it there while I'm working in a Note.

## Solution

When I rest the pointer on the Frontmatter Section's header row, a tooltip names the action and its shortcut: "Show Note Metadata (⌥⌘P)" while the section is collapsed, "Hide Note Metadata (⌥⌘P)" while it is open. Settings mentions the shortcut too, in the explanation under "Expand when a note opens". The tooltip follows the rules of the other Capture Panel tooltips: it goes away when the panel closes and comes back when it reopens, so it never lingers as a ghost tooltip.

## User Stories

1. As a writer reading a Clip, I want a tooltip on the collapsed header row that says "Show Note Metadata (⌥⌘P)", so that I learn the shortcut where I need it.
2. As a writer with the Frontmatter Section open, I want the tooltip to say "Hide Note Metadata (⌥⌘P)", so that it describes what the shortcut does now.
3. As a writer, I want the tooltip anywhere on the header row (chevron and summary), so that it covers the same area a click does.
4. As a writer, I want no such tooltip over the YAML lines of an open section or over the Note's body, so that tooltips don't get in the way of editing.
5. As a writer, I want no such tooltip in a Note without frontmatter, since there is no header row there.
6. As a writer, I want the tooltip text to update after I press ⌥⌘P or click the header row, so that it never names the wrong action.
7. As a writer, I want the View menu item and the tooltip to use the same wording, so that the action has one name in MacJot.
8. As a writer who closes the Capture Panel with the pointer on the header row, I want no tooltip left on screen, so that no ghost tooltip floats over other apps.
9. As a writer who reopens the Capture Panel, I want the header row tooltip back, so that it works the same after every summon.
10. As a writer looking for the "Expand when a note opens" setting, I want its explanation to mention ⌥⌘P, so that I know I can toggle the section without changing the setting.
11. As a writer, I want the header row to look the same as before, with no always-visible shortcut text, so that the collapsed section stays one quiet line.

## Implementation Decisions

- One source for the action's wording lives in JotCore: a function of the expanded state that returns "Show Note Metadata" or "Hide Note Metadata", and the same with " (⌥⌘P)" appended for the tooltip. The View menu item's state-dependent title and the header row tooltip both use it.
- The editor's text view registers a tooltip rect over the header row only, and supplies the text when asked, so the text matches the expanded state when the tooltip appears. The rect is updated whenever the header row's frame changes: frontmatter appears or disappears, the section expands or collapses, or layout changes.
- The Tooltip Suspender removes all tooltip rects from the panel's views when the panel closes but restores only plain and segment tooltips. The editor therefore re-registers the header row rect when the panel is shown again. The ghost-tooltip protection stays as it is.
- The Settings explanation under "Expand when a note opens" becomes: "The frontmatter block at the top of a note, like a Clip's source. Press ⌥⌘P to show or hide it."
- The `⋯` Note actions menu doesn't get a metadata item: its items act on the Note's file, and the button is disabled for a Draft.
- The header row's drawn text doesn't change.

## Testing Decisions

- Tests check external behavior: given a state, the wording MacJot shows. They don't test how the tooltip rect is registered.
- JotCore gets tests for the wording function: collapsed gives "Show Note Metadata", expanded gives "Hide Note Metadata", and the tooltip form of each ends with "(⌥⌘P)". Prior art: `FrontmatterSummaryTests`.
- The tooltip area, the text update, suspension on close, restoration on reopen and the Settings text are checked by hand. The project has no test target for app code, and ticket 55's sidebar tooltip was checked the same way.

## Out of Scope

- Making ⌥⌘I (Show Invisibles) discoverable. It has no control to attach a hint to; it is in the BACKLOG Inbox.
- A list of all keyboard shortcuts, or a Help menu.
- Changing the ⌥⌘P shortcut or the header row's appearance.

## Further Notes

- The collapsed header row of a Note whose frontmatter has neither `source` nor `page` already reads "Click to view Note metadata". The tooltip adds the shortcut there too; the text stays.
- The ghost-tooltip item was closed on 2026-12-02 after one unexplained sighting in about two weeks. A rect-based tooltip in the text view is the same kind of mechanism that was suspected then, so the hand checks after closing the panel matter.
