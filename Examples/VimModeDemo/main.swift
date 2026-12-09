import AppKit
import VimMode

/// `swift run VimModeDemo`: a window with vim's keys in its text and vim's line under it.
@MainActor final class Demo: NSObject, NSApplicationDelegate {
  let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 720, height: 480),
                        styleMask: [.titled, .closable, .resizable, .miniaturizable], backing: .buffered, defer: false)
  let text = VimTextView(frame: NSRect(x: 0, y: 0, width: 720, height: 450))

  func applicationDidFinishLaunching(_ notification: Notification) {
    let scroll = NSScrollView()
    scroll.hasVerticalScroller = true
    scroll.documentView = text
    let bar = VimBar(for: text)
    bar.onSave = { [weak self] in self?.window.isDocumentEdited = false }
    text.onEdit = { [weak self] _, _ in self?.window.isDocumentEdited = true }
    text.attachVim()
    text.load("""
      VimMode: vim's keys in an NSTextView.

      Try dw, 3j, gg, G, /keys, n, :s/vim/Vim/g, qa…q and @a.
      Try ci" in "this quoted string", and da( on (these words).
      Press i to type, Esc to go back, v for visual mode, u to undo.
      :w calls the bar's onSave.
      """)

    let content = NSView()
    for view in [scroll, bar] as [NSView] {
      view.translatesAutoresizingMaskIntoConstraints = false
      content.addSubview(view)
    }
    NSLayoutConstraint.activate([
      scroll.leadingAnchor.constraint(equalTo: content.leadingAnchor),
      scroll.trailingAnchor.constraint(equalTo: content.trailingAnchor),
      scroll.topAnchor.constraint(equalTo: content.topAnchor),
      scroll.bottomAnchor.constraint(equalTo: bar.topAnchor),
      bar.leadingAnchor.constraint(equalTo: content.leadingAnchor),
      bar.trailingAnchor.constraint(equalTo: content.trailingAnchor),
      bar.bottomAnchor.constraint(equalTo: content.bottomAnchor),
    ])
    window.contentView = content
    window.title = "VimMode"
    window.center()
    window.makeKeyAndOrderFront(nil)
    window.makeFirstResponder(text)
    if #available(macOS 14, *) { NSApp.activate() } else { NSApp.activate(ignoringOtherApps: true) }
  }

  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

let app = NSApplication.shared
let demo = Demo()
app.delegate = demo
app.setActivationPolicy(.regular)
let menu = NSMenu(), item = NSMenuItem()
item.submenu = NSMenu()
item.submenu!.addItem(withTitle: "Quit VimModeDemo", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
menu.addItem(item)
app.mainMenu = menu
app.run()
