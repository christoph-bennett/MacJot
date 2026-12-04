# Backlog

Ideas and requirements not yet built. New items go to **Inbox**; when triaged they move to **Planned** (and become a ticket in `.scratch/macjot/issues/`), **Later**, or **Not planned** (with the reason). Vocabulary: [GLOSSARY.md](./GLOSSARY.md). The MVP ([spec 0001](./docs/specs/0001-mvp.md)) is complete (git tag `mvp`); its decided items stay listed below.

## Inbox

- **Make ⌥⌘I (Show Invisibles) discoverable.** MacJot is an accessory app, so the menu bar that lists the shortcut is never shown, and no control in the Capture Panel hints at it. Split off from the ⌥⌘P decision of 2026-12-02 because there is no UI element to attach a hint to.
- **One place for "no paragraph gap in frontmatter".** The rule lives in four places (`MarkdownStyle.isParagraphGap(at:in:codeBlocks:)`, `LineNumbers`, `MarkdownEditing.newline`, the styler's frontmatter pass), and open frontmatter counts as frontmatter in `MarkdownEditing.isInFrontmatter` but not in the gap check (closed only). Idea: pass a frontmatter end into the internal `isParagraphGap(_:blankLine:codeBlocks:)` next to `codeBlocks`. From the ticket 58 retro, 2026-12-04.

## Planned

Decided 2026-12-04 (grilled):

- **Blank lines in frontmatter.** Return at the end of `created: …` in the expanded Frontmatter Section made the YAML look like ordinary Note text (seen 2026-12-02 during the ticket 56 hand check): a blank line before the closing fence turned the opening `---` into a horizontal line. Now a blank line ends frontmatter only when the next non-blank line is neither the closing fence nor YAML-shaped (`key:`, indented, `- `, `#`); a blank line right after the opening `---` stays a rule; an unclosed block ending in blank lines stays open. One rule for styling, the section, Title, file name, line numbers and Return. Spec 0004. → ticket 57

Decided 2026-12-02 (grilled):

- **Make ⌥⌘P (Note Metadata) discoverable.** MacJot is an accessory app, so View › Show Note Metadata ⌥⌘P is never visible; the shortcut was only in the README. The Frontmatter Section's whole header row gets a tooltip that follows the state ("Show Note Metadata (⌥⌘P)" / "Hide Note Metadata (⌥⌘P)"), the same pattern as the sidebar button. The Settings explanation under "Expand when a note opens" adds "Press ⌥⌘P to show or hide it." The tooltip is suspended with the others when the panel closes, so no ghost tooltip returns. Not in the `⋯` menu (Note actions are file actions, and the button is disabled for a Draft); no always-visible hint in the row. Spec 0003. → ticket 56

Decided 2026-11-17 (grilled):

- **A sidebar button in the editor toolbar, and `⋯` disabled for a Draft.** A hotkey summon opens the Note List collapsed, and ⌃⌘S was the only way to show it, so a `sidebar.left` button joins the Formatting Toolbar row. The `⋯` Note actions button did nothing on a Draft (no file, no actions) while looking clickable; it is now disabled until the Note has a file. → ticket 55
- **The Capture Panel steps back when another app takes focus**, instead of floating dimmed above it. A panel with content drops to normal level (behind the other app's windows) when it loses Key to another app, and returns to floating on Key or on summon; an untouched Draft still hides (ticket 2). Triggered by Key status, not app activation, because the panel is non-activating. → ticket 54

Decided 2026-11-15 (grilled; spec and tickets follow):

- **Clip Hotkey: send the selection from any app to a new Note** (⌃⌥C by default). The hotkey presses ⌘C in the frontmost app, reads the pasteboard and restores the clipboard (ADR 0011, needs Accessibility); the Note gets `created`, `source` and `page` frontmatter (ADR 0010); a pill, the Clip Confirmation, says it was added, for a duration set in Settings. Plain text only at first. Tickets 43 to 51 (spec 0002, revised after a sparring session): signing, Frontmatter Section (two tickets), pasteboard and ⌘C inspector, Clip Hotkey recorder, Note from clipboard text, Clip Confirmation and Last Clip, hotkey capture, Service. Images come after a grilling that uses the inspector's findings (ADR 0008 and the flat Notes Folder are in tension with attachments).

Decided 2026-10-11:

- **Faster in-memory search**: each Note's search text folded once (case, accents) when loaded, then a byte search per keystroke; results unchanged. Ticket 40 showed search over 50 ms from roughly 200 Notes. → ticket 41
- **Search benchmark**: a script run by hand that times loading and searching 1,000, 5,000 and 10,000 generated Notes, against 50 ms per keystroke and 1 s to load. It decides whether the Search Index (Later) gets built. → ticket 40

Triaged 2026-10-10 (next batch: for daily use, no public release yet):

- **Find and replace in the editor** (⌘F): the standard macOS find bar, which NSTextView offers on TextKit 1 (`usesFindBar`, incremental search). The panel's shortcuts go through `CapturePanel.sendEvent`, so ⌘F, ⌘G and ⌘⇧G must be added there. → ticket 24
- **Hint while a Note is empty**: a dimmed placeholder in the editor such as "Leave this note empty to move it to the Trash", so emptying a Note isn't a surprise. Chosen over a confirmation dialog: trashing happens on leave (panel close, switching Notes, quit), where a dialog would block or arrive in a closing panel, and nothing is lost (⌘Z while open, Finder's Trash afterwards). → ticket 25
- **Trash an emptied Note with its full contents, even when deleted slowly.** The Trash gets the last autosaved version; deleting with pauses autosaves shrinking versions, so in the worst case only a few characters end up there (select-all + Delete is fine). Fix: trash the longest version saved since the Note was opened, or the version it was opened with. → ticket 26 (decided: the longest)
- **`scripts/install.sh`: MacJot often doesn't start after installing** (`open` fails with error -600 although the script waits for the old process to quit). Found 2026-10-09. → ticket 27

Picked from Later 2026-10-10:

- **Setting: word wrap on/off** (on by default). Off: long lines run on and the editor scrolls horizontally, useful for tables and code. On TextKit 1 this is `isHorizontallyResizable`, the text container not tracking the view's width, and a horizontal scroller. Seen in STTextView (github.com/krzyzanowskim/STTextView, GPL: ideas only, no code). → ticket 28
- **Open `.md` files from Finder in MacJot** → ticket 30 (decided 2026-10-10: Open With only, never the default app; files in the Notes Folder open, others get an alert).
- **Highlight the current line**: a faint background behind the line with the cursor, following light/dark; with a toggle in Settings > Editor. → ticket 29

Decided 2026-10-10, after trying ticket 30's alert:

- **Outside Files open read-only**, with a **Move to Notes Folder** button, instead of the alert for files outside the Notes Folder (ADR 0007). → tickets 31 and 32

Picked from Later 2026-10-10 (second round):

- **Line spacing**: Tight / Normal / Relaxed below Font Size. → ticket 33
- **Show invisible characters**: `·` `→` `¬` `¶`, in Settings > Editor and View > Show Invisibles (⌥⌘I). → ticket 34
- **Code block button**, with fenced blocks styled monospaced. → ticket 35
- **Horizontal line** in the heading pop-up, drawn as a thin rule. → ticket 36
- **Search by several words**, in any order, `"quotes"` for a phrase; instead of an SQLite index. → ticket 37
- **Setting: custom Date Prefix format**, configured Hazel-style with tokens (Year, Month, Day, Separator) in a popover from Settings > General; the prefix is found by the Title, never parsed (ADR 0009, designed 2026-10-11). → tickets 38 and 39

Earlier:

- **Rename to MacJot** → ticket 17, ADR 0006 (decided 2026-10-09; replaces the Inbox item "Final app name and bundle ID"). Released on GitHub only, so Apple's rule against "Mac" in third-party names is an accepted risk. User-facing texts, app bundle, executable and process, bundle ID, Application Support folder, scripts and `SERVICES.md`; Swift module and type names stay. New installs default to `~/Documents/MacJot`; an existing Notes Folder is never moved or renamed.
- **Settings always opens on General** when its window opens, instead of the last pane → ticket 18.
- **HIG audit of Settings and the Note List** → ticket 19, fixes in tickets 20 to 22: layout, spacing, typography. An audit first, the user approves which findings get fixed.

- **Line numbers in the editor**, on by default, with a Settings option to turn them off → ticket 16.

## Later

- **SQLite FTS5 Search Index** (moved from Not planned 2026-10-11): build it only if ticket 40's benchmark fails 50 ms per keystroke or 1 s to load at up to 10,000 Notes, and the faster in-memory search (Inbox) isn't enough. FTS5's trigram tokenizer would keep matching inside words (ticket 37). ADR 0001 applies: derived, disposable, never a source of truth. One Search Index, for the current Notes Folder only. When the Notes Folder changes, MacJot discards it and rebuilds it from the new folder, and Search falls back to in-memory matching while it rebuilds. It's checked against the files at every launch anyway, as other tools edit them while MacJot isn't running.
- **Faster loading** (2026-10-11): loading 10,000 Notes takes 4.1 s (3.8 s before ticket 41 added folding; limit 1 s, crossed at roughly 2,400 Notes). At 5,000, about 70% of it is finding the Markdown markers to strip from each line (1.19 s of 1.9 s; reading the files is 75 ms). Options: skip stripping on lines without Markdown characters (45% of lines in the real Notes have some, so roughly half the cost); show the Titles first and build the search text in the background; keep the summaries on disk between launches (a light Search Index; a folder change still pays once). Decide when the Notes get near it.
- **On-device embeddings (seen in Stik, 2026-10-11)**: nothing decided. Candidates: search by meaning (finding "Rechnung" with "invoice"), Related Notes for the open Note, a duplicate hint while capturing, grouping similar Notes (would conflict with ADR 0008). Stik keeps `~/.stik/embeddings.json`: for each Note path a vector, a content hash (only changed Notes are recomputed) and a language; 512 numbers for English, 640 for German, which suggests Apple's NaturalLanguage sentence embeddings, on the Mac, no network. Would reopen part of "AI features" (Not planned).
- Editor support for tables and images.
- **Rich text to Markdown for Clips**: a selection's bold, links and lists kept as Markdown; the first Clips are plain text.
- Slash commands and templates; wiki-links (renaming would have to update links, see ADR 0003).

## Not planned

Decided 2026-11-15:

- **Switching the build over to Xcode (decided 2026-11-17)**: Xcode is installed, but the SwiftPM build, `scripts/test.sh`, the ad-hoc-signed bundle and the vendored KeyboardShortcuts patch (ADR 0005) stay as they are; they work, and changing them buys nothing now. Revisit only if a Developer ID certificate for notarised distribution comes up.
- **AppleScript / System Events for a Clip's page URL or other app details**: a separate Automation permission per app and more moving parts. A Clip takes only what the Accessibility API and the pasteboard give; what isn't there isn't there (Safari has no `url`).
- **Append the selection to an existing Note ("Clips")**: the Clip Hotkey makes a new Note per selection instead.

Decided 2026-10-10 (second round of Later):

- **Subfolders, notebooks, per-folder hotkeys**: a deliberate absence; one flat Notes Folder, found again with Search (ADR 0008).
- **Pinned sticky windows; several editor windows at once**: MacJot is one panel showing one Note, summoned and dismissed; separate windows would make it a document-based app.
- **Settings in a config file**: no reason yet to keep one beside the Settings window (hand edits, dotfiles, scripts); revisit if one comes up.
- **`==highlight==`**: not standard Markdown; most other tools show the `==` literally.
- **Copy a Note as rich text**: Copy as Markdown covers it; faithful rich text for lists and headings needs a converter of its own.
- **Conflict-resolution UI for concurrent external edits**: local unsaved edits win; a conflict needs two editors on one Note at the same moment.

Earlier:

- **Editing Outside Files in place**: Notes live in one folder, and moving a file there keeps the Note List, Search, renaming and trashing consistent; Outside Files are read-only until moved (ADR 0007, decided 2026-10-10).
- **App Store / sandboxed build**: MacJot is released on GitHub only (ADR 0006; "Mac" in the name wouldn't pass review), and a sandbox would restrict access to the Notes Folder (decided 2026-10-10).
- **Keep macOS inline predictions in the editor**: they insert line breaks past the Return handling (ADR 0004); catching those reliably is a lot of fragile work for little gain (decided 2026-10-10).
- **Hotkey to reopen the last Note**: the Search Hotkey already opens the most recently changed Note, and Return continues writing in it (decided 2026-10-10).
- **Underline**: Markdown has no syntax for it; `<u>` would put HTML in the files.
- **AI features (except on-device embeddings, Later), dictation, encryption, Git sync, Apple Notes import**: outside the "quick plain-Markdown capture" scope (decided when comparing with Stik).
- **Streaks/stats, analytics, localisation, custom themes and opacity**: same reason.
- **Moving Notes when the Notes Folder changes**: the user moves them; MacJot only shows a hint (Q30).
- **Renaming existing files when the Date Prefix setting changes**: the setting applies to new Notes only (Q22).
