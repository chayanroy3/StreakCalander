# Streak Calendar

A clean, native macOS app for tracking habit streaks across multiple tasks —
with color‑coded calendars and a **desktop widget** that shows your KPIs on top.

![type: native macOS app](https://img.shields.io/badge/platform-macOS%2014%2B-orange)

---

## What it does

- **Multiple task tracker** — track as many habits as you like, each with its own icon and color.
- **Per‑task targets** — every task is either **Daily** (do it every day) or a **Weekly target** (e.g. 4×/week).
- **Color‑coded calendar** — a month grid per task; days you completed are filled in the task's color, today is outlined.
- **KPI indexes on top** — Current Streak, Longest Streak and Completion % shown on the dashboard *and* at the top of the widget.
- **Desktop widget** — placeable on the wallpaper (macOS Sonoma) or in Notification Center, in Small / Medium / Large sizes.
- **Settings & configuration** — theme (Auto / Light / Dark), accent color, week start day (Mon/Sun), and completion‑rate window (7 / 30 / 90 / 365 days).

The app ships with a few sample tasks so the app and widget aren't empty on first launch — delete them once you've added your own.

---

## Requirements

- **macOS 14 (Sonoma) or later** — required for widgets on the desktop.
- **Xcode 15 or later** — free from the Mac App Store.
- An Apple ID for local code signing (a free personal team is fine to run it on your own Mac).

---

## Build & run (5 minutes)

1. **Open the project.** Double‑click `StreakCalendar.xcodeproj`.
2. **Set your signing team.** For *each* target (select the blue **StreakCalendar** project → **StreakCalendar** target, then the **StreakWidgetExtension** target):
   - Go to **Signing & Capabilities**.
   - Tick **Automatically manage signing**.
   - Choose your **Team** (your Apple ID). Add it via **Xcode ▸ Settings ▸ Accounts** if it's not listed.
   - If you get a "bundle identifier is not available" error, change the prefix `com.pristineforests` to something unique (e.g. `com.yourname`) on **both** targets. Keep the widget ID as `<app‑id>.StreakWidgetExtension`.
3. **Pick the run target.** In the scheme selector at the top, choose **StreakCalendar** ▸ **My Mac**.
4. **Run.** Press **⌘R**. The app builds and launches.

> To keep it in your Applications folder: **Product ▸ Archive** → **Distribute App ▸ Custom ▸ Copy App**, or just drag the built `StreakCalendar.app` (right‑click the product in Xcode ▸ *Show in Finder*) into **Applications**.

---

## Add the desktop widget

1. **Run the app at least once** (so it writes data the widget can read).
2. **Right‑click the desktop** ▸ **Edit Widgets** (or click the date/time in the menu bar to open Notification Center ▸ **Edit Widgets**).
3. Search for **"Streak Overview"**, pick a size (Small / Medium / Large), and drag it to the desktop or Notification Center.

The widget refreshes automatically each hour and just after midnight, and immediately whenever you change data in the app.

---

## Using the app

- **Dashboard** — KPI cards on top, then a card per task. Click the circle on the right to mark **today** done/undone. Double‑click a card (or pick it in the sidebar) to open its calendar.
- **Task calendar** — tap any day to toggle completion. Use ‹ / Today / › to change month. Future days are disabled.
- **New task** — the **＋ New Task** button (sidebar bottom or dashboard). Choose a name, icon, color, and target type.
- **Edit / delete** — right‑click a task, or use the edit button in the calendar toolbar.
- **Settings** — **⌘,** (StreakCalendar ▸ Settings).

### How streaks are calculated

- **Daily task:** current streak = consecutive days completed up to today. An unfinished *today* never breaks the streak (it counts from yesterday until you either complete today or miss a full day).
- **Weekly task:** a week "counts" once you hit the target that week; current streak = consecutive successful weeks. The in‑progress week only adds to the streak once its target is met, but never breaks it.
- **Completion %:** share of expected completions met over the chosen window (Settings ▸ Completion window).

---

## Data & privacy

Everything is stored **locally** — no accounts, no network. Tasks and settings are written as JSON to your **App Group** container so the widget can read the same data:

```
~/Library/Group Containers/group.com.pristineforests.StreakCalendar/streaks.json
```

If the App Group is unavailable, the app automatically falls back to
`~/Library/Application Support/StreakCalendar/streaks.json` (the app still works; only the widget won't see data).

---

## Troubleshooting

- **Widget shows sample data or "Open Streak Calendar…"** → Launch the app once, then remove and re‑add the widget. Make sure both targets use the **same App Group** (`group.com.pristineforests.StreakCalendar`) under Signing & Capabilities.
- **Signing error mentioning App Groups with a free Apple ID** → App Groups sometimes need a paid Apple Developer account to provision. Options: use a paid team, or run just the app (remove the App Group capability from both targets and the app falls back to Application Support — the widget won't sync in that case).
- **"No account for team"** → Xcode ▸ Settings ▸ Accounts ▸ add your Apple ID, then re‑select the Team.
- **Widget not appearing in the gallery** → Build & run the app once; widgets only register after the containing app has launched.

---

## Regenerating the project (optional)

The included `StreakCalendar.xcodeproj` already works. If you ever need to
regenerate it, a [XcodeGen](https://github.com/yonaskolb/XcodeGen) spec is provided:

```bash
brew install xcodegen
cd StreakCalendar
xcodegen generate
```

---

## Project structure

```
StreakCalendar/
├── StreakCalendar.xcodeproj      # open this
├── App/                          # the macOS app (SwiftUI)
│   ├── StreakCalendarApp.swift   # @main entry + Settings scene
│   ├── ContentView.swift         # sidebar + detail
│   ├── DashboardView.swift       # KPI cards + task list
│   ├── Components.swift          # KPI card, task row, week strip
│   ├── TaskCalendarView.swift    # month grid, color‑coded days
│   ├── TaskEditorView.swift      # add / edit task
│   ├── SettingsView.swift        # preferences
│   ├── Assets.xcassets           # app icon + accent color
│   ├── Info.plist / *.entitlements
├── Widget/                       # WidgetKit desktop widget
│   ├── StreakWidgetBundle.swift  # @main widget bundle
│   ├── StreakProvider.swift      # timeline provider
│   ├── StreakWidget.swift        # KPI header + task lines (S/M/L)
│   ├── Info.plist / *.entitlements
├── Shared/                       # compiled into BOTH targets
│   ├── Models.swift              # HabitTask, AppSettings, StreakData
│   ├── StreakStore.swift         # load/save (App Group)
│   ├── StreakEngine.swift        # streak / KPI math
│   └── Theme.swift               # colors + palette
└── project.yml                   # XcodeGen spec (backup)
```

Built with SwiftUI + WidgetKit. Deployment target macOS 14.0.
