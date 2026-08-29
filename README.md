# Snap Studio Display Windows

An Alfred workflow keyword named `snap` that adapts to the primary display:

- Studio Display: leave Obsidian's native fullscreen mode, then restore the frontmost windows to:

  - Google Chrome: `{left: 0, top: 30, right: 1475, bottom: 1440}`
  - Obsidian: `{x: 1475, y: 30, width: 1085, height: 1410}`
- Any other primary display: put Obsidian into native macOS fullscreen and leave Chrome unchanged.

Download `Snap Studio Display Windows.alfredworkflow` from the [latest release](https://github.com/MrPickles/snap-windows-alfredworkflow/releases/latest), import it into Alfred, then type `snap`.

The workflow uses AppleScriptObjC for primary-display detection and macOS Accessibility via System Events for native fullscreen and window placement. It has no third-party dependencies. The first run may ask you to allow Alfred to control Google Chrome, Obsidian, and System Events in System Settings.

The workflow icon is the BetterTouchTool application icon extracted from the official folivora.ai release bundle.

## Build

After editing `info.plist` or `layout.applescript`, run:

```sh
./build.sh
```

The script validates `info.plist`, compiles the AppleScript as a syntax check, reads the output filename from the plist's `name` field, and packages `info.plist`, `layout.applescript`, and the optional `icon.png`.

## Release

Update the top-level `version` in `info.plist`, commit it, then push a matching tag:

```sh
git tag v1.0.0
git push origin main v1.0.0
```

The release workflow requires the tag and plist version to match. It builds the ignored `.alfredworkflow` archive and attaches it to a GitHub Release.
