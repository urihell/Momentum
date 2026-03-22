# Momentum

A lightweight macOS menu bar app for staying focused on one task at a time. Momentum uses a Pomodoro-style focus engine, streak tracking, and gentle nudges to help you maintain momentum throughout your workday — without the overhead of a full project management tool.

## Features

- Menu bar popover with current task, up-next queue, and stats
- Pomodoro focus timer with configurable work/break intervals
- Natural language task input with priority parsing (e.g., "Fix login bug !high")
- Quick capture overlay for adding tasks without context-switching
- Daily streak tracking and weekly progress chart
- Idle, check-in, and end-of-day notification nudges
- Completion sound effects
- Launch at login support
- Dynamic menu bar icon reflecting timer and completion states
- Timer persistence and session recovery on relaunch

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| Cmd+Shift+M | Open quick capture overlay |

## Build

**Requirements:** Xcode 15+, macOS 14+, [XcodeGen](https://github.com/yonaskolb/XcodeGen)

```bash
# Generate the Xcode project and build
xcodegen generate && xcodebuild -project Momentum.xcodeproj -scheme Momentum build

# Run tests
xcodebuild -project Momentum.xcodeproj -scheme MomentumTests -destination "platform=macOS" test
```
