# Emoji Dodge (SwiftUI / iOS)

Native iOS arcade game: move the player along the bottom and dodge falling emojis. Score increases with survival time.

## Technology stack

- Swift 5, SwiftUI
- iOS 17.0+ (iPhone and iPad)
- No backend, no third-party dependencies

## How to run

1. Open `project-source/EmojiDodge.xcodeproj` in Xcode.
2. Select an iPhone simulator or a connected device.
3. Press Run (⌘R).

Command-line build (simulator):

```bash
cd project-source
xcodebuild -scheme EmojiDodge -destination 'generic/platform=iOS Simulator' -configuration Debug build
```

## Project layout

```
emoji-dodge-swiftui/
  project-source/
    EmojiDodge.xcodeproj
    EmojiDodge/
      EmojiDodgeApp.swift    — app entry
      ContentView.swift      — home, gameplay, game over UI
      GameController.swift   — loop, spawning, collision, score
      Assets.xcassets
  README.md
  TOOLS.md
  PROMPTS.md
```

## Development approach

`GameController` is an `ObservableObject` that runs a 60 Hz `Timer` while playing. Obstacles are structs with random emoji glyphs and horizontal positions; fall speed scales with time. Collision uses distance between player and each obstacle. The player follows horizontal `DragGesture` coordinates; arrow buttons call `nudgePlayer` for tap controls. Phases (`home` / `playing` / `gameOver`) are switched from SwiftUI.

## App Store note

Add a real **1024×1024** app icon in `Assets.xcassets` before App Store submission; the catalog is set up but does not include image files.
