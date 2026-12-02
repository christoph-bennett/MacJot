import AppKit
import JotCore
import KeyboardShortcuts
import Observation
import SwiftUI

/// The Settings window's panes, in the order the switcher shows them.
enum SettingsPane: String, CaseIterable {
    case general, editor, shortcuts

    var title: String {
        switch self {
        case .general: "General"
        case .editor: "Editor"
        case .shortcuts: "Shortcuts"
        }
    }
}

/// What the panes show that isn't a preference of their own.
@MainActor @Observable
final class SettingsState {
    var notesFolder: URL?
    var notesFolderIcon: NSImage?
    /// For the Date Prefix example; updated each time Settings opens.
    var today = Date.now
    var launchAtLogin = LaunchAtLogin.State.off
    /// See `Hotkey.unavailable`.
    var unavailableHotkeys: Set<Hotkey> = []
    /// The Date Prefix Format popover is open (ticket 39).
    var showsDatePrefixFormat = false
}

/// All panes share this width, so the window only changes height between them.
private let paneWidth: CGFloat = 460

/// The classic Mac settings layout: labels in a right-aligned column, controls
/// left-aligned next to them, explanations in small grey text 4 pt below a
/// control. Settings (`Row`s) are 16 pt apart, clearly more than the parts of
/// one setting, and a `Divider` gets the same 16 pt above and below; it spans
/// both columns. A grid rather than a `.columns` form, whose row spacing can't
/// be set (HIG audit, ticket 20).
private struct Pane<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 16) { content }
            .frame(width: paneWidth)
            .padding(.vertical, 20)
            .padding(.horizontal, 30)
            .fixedSize()
    }
}

/// One setting: its label in the right-aligned column, its controls and
/// explanations next to it. Without a label, the label cell stays empty.
private struct Row<Content: View>: View {
    let label: String?
    @ViewBuilder let content: Content

    init(_ label: String? = nil, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    var body: some View {
        GridRow(alignment: .firstTextBaseline) {
            if let label {
                Text(label)
                    .gridColumnAlignment(.trailing)
                    .accessibilityHidden(true)  // read with the controls instead, as LabeledContent did
            } else {
                Color.clear.frame(width: 0, height: 0)  // fixed: a flexible cell would widen the label column
            }
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .contain)
                .accessibilityLabel(label.map { Text($0) } ?? Text(""))
        }
    }
}

private struct Explanation: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct GeneralPane: View {
    /// The stored Date Prefix Format (ticket 39), decoded once per update; every
    /// change is saved and passed on at once, so new Notes use it.
    private func datePrefixFormat(_ current: DatePrefixFormat) -> Binding<DatePrefixFormat> {
        Binding(get: { current },
                set: { format in
                    datePrefixFormatData = (try? JSONEncoder().encode(format)) ?? Data()
                    onDatePrefixFormatChange(format)
                })
    }

    @AppStorage(SettingsWindowController.datePrefixKey) private var datePrefix = false
    @AppStorage(SettingsWindowController.datePrefixFormatKey) private var datePrefixFormatData = Data()
    @AppStorage(CapturePanelController.confirmTrashKey) private var confirmTrash = true
    @AppStorage(ClipConfirmationPill.durationKey) private var clipSeconds = ClipConfirmation.defaultDuration
    let state: SettingsState
    let onChooseNotesFolder: () -> Void
    let onDatePrefixChange: (Bool) -> Void
    let onDatePrefixFormatChange: (DatePrefixFormat) -> Void
    let onLaunchAtLoginChange: (Bool) -> Void
    let onResetPanel: () -> Void

    var body: some View {
        let format = SettingsWindowController.decodeDatePrefixFormat(datePrefixFormatData)
        Pane {
            Row("Notes Folder:") {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        if let folder = state.notesFolder, let icon = state.notesFolderIcon {
                            Image(nsImage: icon)
                                .resizable()
                                .frame(width: 16, height: 16)
                            Text(folder.lastPathComponent)
                        }
                        Button("Choose…", action: onChooseNotesFolder)
                    }
                    if let folder = state.notesFolder {
                        Text("Currently configured folder: \(SavedNotesFolder.display(folder))")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .truncationMode(.middle)
                            .lineLimit(1)
                            .textSelection(.enabled)
                    }
                    Explanation(text: "Choosing another folder doesn’t move your notes.")
                }
            }
            Divider()
            Row("New Notes:") {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Toggle("Start file names with the creation date", isOn: $datePrefix)
                        Button("Format…") { state.showsDatePrefixFormat = true }
                            .disabled(!datePrefix)
                            .popover(isPresented: Binding(get: { state.showsDatePrefixFormat },
                                                          set: { state.showsDatePrefixFormat = $0 }),
                                     arrowEdge: .bottom) {
                                DatePrefixFormatEditor(format: datePrefixFormat(format), today: state.today) {
                                    state.showsDatePrefixFormat = false
                                }
                            }
                    }
                    // Today's date, so the example matches what the next Note gets.
                    Explanation(text: "Named like “\(format.string(for: state.today))plan.md”. "
                                + "Existing files keep their names.")
                }
            }
            Row("Trash:") {
                Toggle("Ask before moving notes to the Trash", isOn: $confirmTrash)
            }
            Divider()
            Row("Startup:") {
                VStack(alignment: .leading, spacing: 4) {
                    // Checked while awaiting approval too: it's registered, and
                    // unchecking it unregisters it.
                    Toggle("Open MacJot at login", isOn: Binding(
                        get: { state.launchAtLogin == .on || state.launchAtLogin == .needsApproval },
                        set: { onLaunchAtLoginChange($0) }))
                    .disabled(state.launchAtLogin == .unavailable)
                    switch state.launchAtLogin {
                    case .needsApproval:
                        Explanation(text: "MacJot isn’t allowed to open at login. Allow it in System Settings, "
                                    + "under Login Items & Extensions.")
                        Button("Open Login Items Settings…", action: LaunchAtLogin.openSystemSettings)
                    case .unavailable:
                        Explanation(text: "Only available when MacJot runs from its app.")
                    case .on, .off:
                        EmptyView()
                    }
                }
            }
            Row("Clips:") {
                VStack(alignment: .leading, spacing: 4) {
                    Stepper(value: $clipSeconds, in: ClipConfirmation.durations, step: ClipConfirmation.step) {
                        Text("Show the confirmation for \(clipSeconds.formatted(.number.precision(.fractionLength(0...1)))) seconds")
                    }
                    Explanation(text: "The small “Added to MacJot” message after a clip.")
                }
            }
            Row("Capture Panel:") {
                VStack(alignment: .leading, spacing: 4) {
                    Button("Reset Size & Position", action: onResetPanel)
                    Explanation(text: "Puts the panel and its note list back to their original size, in the middle of the screen.")
                }
            }
        }
        .onChange(of: datePrefix) { _, on in
            onDatePrefixChange(on)
            if !on { state.showsDatePrefixFormat = false }
        }
    }
}

struct EditorPane: View {
    @AppStorage(SettingsWindowController.fontSizeKey) private var fontSize = SettingsWindowController.defaultFontSize
    @AppStorage(SettingsWindowController.lineSpacingKey) private var lineSpacing = LineSpacing.normal
    @AppStorage(SettingsWindowController.relativeDatesKey) private var relativeDates = true
    @AppStorage(SettingsWindowController.lineNumbersKey) private var lineNumbers = true
    @AppStorage(SettingsWindowController.currentLineKey) private var currentLine = true
    @AppStorage(SettingsWindowController.invisiblesKey) private var invisibles = false
    @AppStorage(SettingsWindowController.wrapLinesKey) private var wrapLines = true
    @AppStorage(SettingsWindowController.expandFrontmatterKey) private var expandMetadata = false
    let onFontSizeChange: (CGFloat) -> Void
    let onLineSpacingChange: (LineSpacing) -> Void
    let onLineNumbersChange: (Bool) -> Void
    let onCurrentLineChange: (Bool) -> Void
    let onInvisiblesChange: (Bool) -> Void
    let onWrapLinesChange: (Bool) -> Void
    let onRelativeDatesChange: (Bool) -> Void

    private static let sizes: [Double] = [11, 12, 13, 14, 15, 16, 18, 20, 22, 24]
    /// A sample date for the explanation, in the format the switch would show.
    private static let absoluteExample: String = {
        let formatter = RelativeDateFormatter()
        formatter.isRelative = false
        return formatter.string(for: .now)
    }()

    var body: some View {
        Pane {
            Row("Font Size:") {
                Picker("Font Size", selection: $fontSize) {
                    // A stored size that isn't in the list (set elsewhere) is shown too.
                    ForEach(Array(Set(Self.sizes + [fontSize])).sorted(), id: \.self) { size in
                        Text("\(Int(size)) pt").tag(size)
                    }
                }
                .labelsHidden()
                .fixedSize()
            }
            Row("Line Spacing:") {
                Picker("Line Spacing", selection: $lineSpacing) {
                    ForEach(LineSpacing.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                .labelsHidden()
                .fixedSize()
            }
            Row("Line Numbers:") {
                Toggle("Show line numbers", isOn: $lineNumbers)
            }
            Row("Long Lines:") {
                Toggle("Wrap lines", isOn: $wrapLines)
            }
            Row("Current Line:") {
                Toggle("Highlight current line", isOn: $currentLine)
            }
            Row("Invisibles:") {
                Toggle("Show invisible characters", isOn: $invisibles)
            }
            Row("Note Metadata:") {
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("Expand when a note opens", isOn: $expandMetadata)
                    Explanation(text: "The frontmatter block at the top of a note, like a Clip’s source. Press ⌥⌘P to show or hide it.")
                }
            }
            Divider()
            Row("Note List:") {
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("Show relative dates", isOn: $relativeDates)
                    Explanation(text: relativeDates
                                ? "Like “now”, “2h” or “Mon”."
                                : "Like “\(Self.absoluteExample)”.")
                }
            }
        }
        .onChange(of: fontSize) { _, size in onFontSizeChange(size) }
        .onChange(of: lineSpacing) { _, spacing in onLineSpacingChange(spacing) }
        .onChange(of: relativeDates) { _, on in onRelativeDatesChange(on) }
        .onChange(of: lineNumbers) { _, on in onLineNumbersChange(on) }
        .onChange(of: currentLine) { _, on in onCurrentLineChange(on) }
        .onChange(of: invisibles) { _, on in onInvisiblesChange(on) }
        .onChange(of: wrapLines) { _, on in onWrapLinesChange(on) }
    }
}

/// A recorder per hotkey (KeyboardShortcuts, ADR 0005). It warns about
/// combinations macOS uses and blocks ones in MacJot's menus; `HotkeyCheck` adds
/// "already the other hotkey" and "another app has it". A rejected combination
/// isn't saved, so the previous hotkey stays active. Clearing one turns it off.
struct ShortcutsPane: View {
    let state: SettingsState
    let onRestoreDefaults: () -> Void

    var body: some View {
        Pane {
            Row("Capture:") {
                VStack(alignment: .leading, spacing: 4) {
                    recorder(for: .capture)
                    unavailableNote(for: .capture)
                    Explanation(text: "Opens MacJot with a new note, from any app.")
                }
            }
            Divider()
            Row("Search:") {
                VStack(alignment: .leading, spacing: 4) {
                    recorder(for: .search)
                    unavailableNote(for: .search)
                    Explanation(text: "Opens MacJot with your notes and the search field, from any app.")
                }
            }
            Divider()
            Row("Clip:") {
                VStack(alignment: .leading, spacing: 4) {
                    recorder(for: .clip)
                    unavailableNote(for: .clip)
                    Explanation(text: "Adds the text you’ve selected in any app as a new note.")
                    PermissionStatus()
                }
            }
            Divider()
            Row("Service:") {
                VStack(alignment: .leading, spacing: 4) {
                    Button("Open Keyboard Shortcuts") { Self.openServicesShortcuts() }
                    Explanation(text: "“Clip to MacJot” is in the Services menu of apps once it’s turned on in System Settings > Keyboard > Keyboard Shortcuts > Services > Text. There you can also give it a shortcut.")
                }
            }
            Divider()
            Row {
                VStack(alignment: .leading, spacing: 4) {
                    Button("Restore Defaults", action: onRestoreDefaults)
                    Explanation(text: "Sets the hotkeys back to \(Hotkey.capture.defaultDisplayString), "
                                + "\(Hotkey.search.defaultDisplayString) and \(Hotkey.clip.defaultDisplayString).")
                }
            }
        }
    }

    /// System Settings at Keyboard, where the Shortcuts button leads to Services.
    private static func openServicesShortcuts() {
        NotificationCenter.default.post(name: ClipPermission.willOpenSettings, object: nil)
        guard let url = URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension") else { return }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.open(url, configuration: configuration)
    }

    @ViewBuilder
    private func unavailableNote(for hotkey: Hotkey) -> some View {
        if state.unavailableHotkeys.contains(hotkey) {
            Text("Another app is using this combination, so it doesn’t work in MacJot. Record a different one.")
                .font(.callout)
                .foregroundStyle(.red)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func recorder(for hotkey: Hotkey) -> some View {
        KeyboardShortcuts.Recorder(for: hotkey.name) { _ in
            // Saved only after passing the check below, so it's registered now.
            Hotkey.unavailable.remove(hotkey)
            state.unavailableHotkeys = Hotkey.unavailable
        }
        .shortcutValidation { shortcut in
                hotkey.problem(recording: shortcut).map { .disallow(reason: $0) } ?? .allow
            }
    }
}

/// Whether MacJot may press ⌘C in other apps, as the Clip Hotkey needs. Follows
/// changes made in System Settings while this is showing, and when MacJot comes
/// to the front again afterwards.
private struct PermissionStatus: View {
    @State private var granted = ClipPermission.isGranted

    var body: some View {
        HStack(spacing: 8) {
            Text("\(ClipPermission.settingsName): \(granted ? "granted" : "not granted")")
                .font(.callout)
                .foregroundStyle(granted ? Color.secondary : Color.red)
            Button("Open Privacy Settings") { ClipPermission.openPrivacySettings() }
                .controlSize(.small)
        }
        .onReceive(DistributedNotificationCenter.default().publisher(for: ClipPermission.changedNotification)) { _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in refresh() }
        // The notification doesn't fire for every change (switching the permission off
        // and straight on again left "not granted" showing): ask once a second too.
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in refresh() }
        .onAppear(perform: refresh)
    }

    private func refresh() {
        let now = ClipPermission.isGranted
        if now != granted { granted = now }
    }
}
