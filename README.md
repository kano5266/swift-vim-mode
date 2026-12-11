# VimMode

[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fkano5266%2Fswift-vim-mode%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/kano5266/swift-vim-mode)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fkano5266%2Fswift-vim-mode%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/kano5266/swift-vim-mode)

Vim's keys in an NSTextView, in Swift.

VimMode is a Swift port of CodeMirror's vim mode (vim.js), the one many web editors use, made to run inside AppKit's own text view. It has normal, insert, replace and visual modes (characters, lines and blocks), operators and motions with counts, text objects, registers, marks, macros, `.` to repeat, search, and ex commands such as `:s`, `:g`, `:sort`, `:normal` and `:map`.

- Swift on Foundation and AppKit. No JavaScript and no web view.
- vim.js's own suite of 715 tests runs against it, typed into a real view, and 694 pass. All but one of the 21 that fail also fail on vim.js in the same views. [DEVIATIONS.md](Sources/VimMode/DEVIATIONS.md) lists them, and every other place where the port differs.
- Input methods work. In normal mode every key goes to vim before AppKit sees it, so a Japanese or Chinese input method cannot swallow `j`. In insert mode they type as usual.
- Undo comes in vim's steps. An insert is one step. Like Vim, it is broken by an arrow key or a click, and like CodeMirror, by a pause of half a second in the typing.
- Edit › Undo and Redo (⌘Z and ⇧⌘Z) are vim's `u` and `<C-r>`, as in gvim's Edit menu. Edit › Paste (⌘V) pastes before the cursor and stays in normal mode, as gvim's does.
- TextKit 1. TextKit 2 works but is experimental, as it is slow on long texts. Each key lays the text out from its start to the cursor, so it slows down the further the cursor is into the text.

## Requirements

macOS 13 or later, and Swift 6.2 (Xcode 26). Its tests pass on macOS 15, 26 and 27; GitHub has no older Macs to run them on.

## Install

Add the package with Swift Package Manager:

```swift
.package(url: "https://github.com/kano5266/swift-vim-mode", from: "0.1.0"),
```

Then add `"VimMode"` to your target's dependencies.

## Use

```swift
import VimMode

let text = VimTextView(frame: frame)     // an NSTextView
let bar = VimBar(for: text)              // vim's line: the mode, pending keys, messages, : and /
text.attachVim()                         // detachVim() turns vim off again
text.load("Hello")                       // a new text, with no undo history

bar.onSave = { save() }                  // :w
text.onModeChange = { mode in … }        // .normal, .insert, .visual, .visualLine …
text.onEdit = { range, newText in … }    // every change to the characters
VimTextView.setOption("pcre", false)     // search with Vim's own regular expressions
text.ex("imap jk <Esc>")                 // any ex command, as typed after :
```

Mappings and options set with `ex` apply to every view, as in Vim. Lines of a vimrc can be given to it one by one, as far as vim.js knows their commands.

Put the text view in a scroll view and the bar under it.

For TextKit 2, subclass the view:

```swift
final class MyTextView: VimTextView {
  override class var usesTextKit2: Bool { true }
}
```

## What the view takes over

- It is its text storage's delegate, which is how it hears of every change. Give the storage another delegate and vim loses track of the text. Use `onEdit` instead.
- It is its own undo manager.
- It sets itself up as plain text in a 13-point monospaced font, with automatic quotes, dashes, spelling correction and text replacement off. Change these after making it.
- It is made in code. It cannot be loaded from a storyboard or a XIB.
- Registers, marks, macros and options belong to the app, not to one view, as Vim's belong to the editor rather than to one window.

## Try it

```sh
swift run VimModeDemo
```

opens a window with a text to try the keys on.

## Test

```sh
swift test --no-parallel
```

runs vim.js's suite against the engine, the text view's own cases on TextKit 1 and 2, and the public interface as an app sees it. The 21 known failures are listed in `Tests/VimModeTests/EngineTests.swift`. A new failure fails the run, and so does a listed one that starts to pass.

## Licence

MIT. See [LICENSE](LICENSE).

VimMode is ported from CodeMirror's vim mode (vim.js, by Marijn Haverbeke and others), also MIT. Its notice is in [THIRD-PARTY-NOTICES](THIRD-PARTY-NOTICES).
