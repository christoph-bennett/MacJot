# Coding standards

Judgement rules for reviewing MacJot changes. Each one comes from a problem a review actually found. Vocabulary is in [GLOSSARY.md](./GLOSSARY.md), and decisions are in [docs/adr/](./docs/adr/). Where an ADR and this file disagree, the ADR wins.

## AppKit

- **Compute editor geometry from the view's size and insets inside layout callbacks.** `NSTextView` calls `setFrameSize` (and `layout`, `drawBackground`) while it lays out text. Code that runs there asks for no layout (`glyphRange`, `boundingRect(forGlyphRange:in:)`, `ensureLayout`); it uses `bounds`, `textContainerOrigin` and fixed heights such as `FrontmatterSection.headerHeight`. Ticket 56: the header row's tooltip rect.
- **Tooltip rects follow the panel's lifecycle.** The Tooltip Suspender covers only plain `toolTip`s and segment tooltips. A view that registers a rect with `addToolTip` removes it when the Capture Panel closes and registers it again when the panel is shown, or a pending tooltip can fire as a ghost tooltip over other apps. Ticket 56: `EditorTextView.headerToolTipSuspended`.

## Wording

- **One source for an action's name.** When a menu item and a control's tooltip name the same action, both take the text from one function in JotCore, with a test for it (ADR 0012, `NoteMetadataAction`).
