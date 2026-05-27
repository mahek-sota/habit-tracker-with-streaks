# Habit Tracker with Streaks

A fully native iOS habit tracker built with **SwiftUI**, **Core Data**, **Local
Notifications**, and **Swift Charts**. Offline-first, smooth, and focused on the
one thing that keeps habits sticky: not breaking the streak.

> Built because every habit app I tried was either too complex or too
> forgettable. This one stays out of the way — tap to complete, watch the streak
> grow, and dig into the analytics when you want to.

## Features

- **Daily checklist** — tap a habit to mark it done with a springy, haptic
  confirmation. Today's progress is summarised in a ring at the top.
- **Streaks** — current streak (stays alive until the day ends) and all-time
  longest streak per habit.
- **Analytics with Swift Charts**
  - 30-day completion-rate trend (area + line)
  - Combined weekly pattern (which weekdays you actually show up)
  - Per-habit current-streak leaderboard
  - A GitHub-style contribution heatmap on each habit's detail screen
- **Local notifications** — opt-in daily reminders per habit, scheduled with
  `UNCalendarNotificationTrigger` so they fire at the right time and repeat.
- **Offline-first persistence** — everything lives in a local Core Data
  (SQLite) store. No account, no network required.
- **Personalisation** — pick an SF Symbol icon and a colour for each habit.
- **iPhone & iPad**, light & dark mode.

## Requirements

- **Xcode 16 or newer** (the project uses file-system synchronized groups).
- **iOS 17.0+** deployment target.

## Getting started

```bash
open HabitTracker.xcodeproj
```

Then pick an iPhone simulator (or your device) and hit **Run** (⌘R).

On first launch the app asks for notification permission — grant it to receive
habit reminders. Add a habit with the **+** button, then check it off each day.

> ℹ️ The project ships with an empty asset for the App Store icon plus a
> generated development icon. Replace `HabitTracker/Assets.xcassets/AppIcon`
> with your own artwork before shipping.

## Project structure

```
HabitTracker/
├─ HabitTrackerApp.swift          # @main entry; injects Core Data + requests notifications
├─ Persistence/
│  └─ PersistenceController.swift # Core Data stack (+ in-memory preview store)
├─ Model/
│  ├─ HabitTracker.xcdatamodeld   # Habit + HabitCompletion entities
│  ├─ Habit+Extensions.swift      # streak / completion-rate / weekday analytics
│  ├─ HabitCompletion+Extensions.swift
│  ├─ HabitStatistics.swift       # value types for charts
│  └─ SampleData.swift            # seeds the preview store
├─ ViewModels/
│  └─ HabitService.swift          # all Core Data mutations + reminder scheduling
├─ Notifications/
│  └─ NotificationManager.swift   # authorization + scheduling + foreground banners
├─ Views/
│  ├─ RootView.swift              # Today / Stats tab shell
│  ├─ Today/                      # list, row, add/edit, detail
│  ├─ Stats/                      # analytics dashboard
│  └─ Components/                 # ProgressRing, StreakBadge, CheckmarkButton, heatmap…
└─ Support/                       # Date math, colour hex, icons, haptics
```

## How streaks are calculated

Each completion is stored as a single day normalised to midnight. The
**current streak** counts consecutive completed days ending today — and it stays
"alive" until the day is over, so an unchecked habit early in the day doesn't
prematurely reset to zero. The **longest streak** is the longest consecutive run
anywhere in the habit's history. See `Habit+Extensions.swift`.

## Architecture notes

- Views are driven directly by `@FetchRequest`, so the UI updates automatically
  when Core Data changes.
- All writes funnel through `HabitService`, which also (re)schedules or cancels
  the matching local notification — keeping side effects in one place.
- Analytics are computed on plain value types (`DayStat`, `WeekdayStat`,
  `DailyTotal`) to keep the Swift Charts code simple.
