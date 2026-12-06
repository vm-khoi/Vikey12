import SwiftUI

@main
struct Vikey12App: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // The status-item popover is hosted by AppDelegate on every supported macOS version.
        // Keeping a Settings scene gives the app a valid Scene without requiring macOS 13 MenuBarExtra.
        Settings { EmptyView() }
            .commands { appCommands }
    }

    @CommandsBuilder
    private var appCommands: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("Giới thiệu về Vikey12") { AboutPanel.show() }
            Button("Ghi nhận") { Windows.acknowledgements.show() }
            Divider()
        }
        CommandGroup(replacing: .appSettings) {
            Button("Mở Vikey12…") { Windows.main.show() }
                .keyboardShortcut(",")
        }
        CommandGroup(after: .windowList) {
            Button("Đóng cửa sổ") {
                (NSApp.keyWindow ?? NSApp.mainWindow)?.close()
            }
            .keyboardShortcut("w")
        }
        CommandGroup(replacing: .appTermination) {
            Button("Thoát") {
                if NSApp.currentEvent?.type == .keyDown && NSApp.currentEvent?.modifierFlags.contains(.command) == true {
                    QuitPrompt.show()
                } else {
                    NSApp.terminate(nil)
                }
            }
            .keyboardShortcut("q")
        }
    }
}


/// Cmd-Q asks whether to close the current window or quit the menu-bar app entirely.
@MainActor
enum QuitPrompt {
    static func show() {
        let windowToClose = NSApp.keyWindow ?? NSApp.mainWindow
        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = "Bạn muốn đóng cửa sổ hay thoát Vikey12?"
        alert.informativeText = "Đóng cửa sổ sẽ giữ Vikey12 chạy trên thanh menu."
        alert.addButton(withTitle: "Đóng cửa sổ")
        alert.addButton(withTitle: "Thoát Vikey12")
        alert.addButton(withTitle: "Huỷ")

        switch alert.runModal() {
        case .alertFirstButtonReturn:
            if let windowToClose {
                windowToClose.close()
            } else {
                Windows.main.close()
            }
        case .alertSecondButtonReturn:
            NSApp.terminate(nil)
        default:
            break
        }
    }
}
