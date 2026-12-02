/// Showing or hiding the Frontmatter Section (spec 0003): the one wording for the
/// View menu item and the header row's tooltip. MacJot's menu bar never shows
/// (ADR 0012), so the tooltip is where the shortcut can be found.
public enum NoteMetadataAction {
    /// What the action does next: show while collapsed, hide while expanded.
    public static func title(expanded: Bool) -> String {
        expanded ? "Hide Note Metadata" : "Show Note Metadata"
    }

    /// The title with View › Show Note Metadata's shortcut.
    public static func toolTip(expanded: Bool) -> String {
        "\(title(expanded: expanded)) (⌥⌘P)"
    }
}
