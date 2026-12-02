import Testing
@testable import JotCore

/// The action that shows or hides the Frontmatter Section (spec 0003): one wording
/// for the View menu item and the header row's tooltip.
struct NoteMetadataActionTests {
    @Test func collapsedOffersToShow() {
        #expect(NoteMetadataAction.title(expanded: false) == "Show Note Metadata")
        #expect(NoteMetadataAction.toolTip(expanded: false) == "Show Note Metadata (⌥⌘P)")
    }

    @Test func expandedOffersToHide() {
        #expect(NoteMetadataAction.title(expanded: true) == "Hide Note Metadata")
        #expect(NoteMetadataAction.toolTip(expanded: true) == "Hide Note Metadata (⌥⌘P)")
    }
}
