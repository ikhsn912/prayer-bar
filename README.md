# Prayer Bar

A minimal native macOS menu bar app that shows prayer times and a live countdown — always visible, never in the way.

![macOS](https://img.shields.io/badge/macOS-12%2B-black) ![Swift](https://img.shields.io/badge/Swift-5.9-orange) ![SwiftUI](https://img.shields.io/badge/SwiftUI-native-blue)

---

## What it does

Prayer Bar lives in your menu bar and quietly keeps you aware of prayer times throughout the day.

- **Menu bar title** — shows the next prayer and time remaining (e.g. `Maghrib · 42m`)
- **Popup** — click to see today's full schedule with a live countdown
- **Notifications** — reminder 10 minutes before each prayer, and again at prayer time
- **Location-aware** — detects your city automatically, or let you search and pick one manually

---

## Features

- Live countdown to the next prayer, updated every second
- Full daily schedule (Fajr, Dhuhr, Asr, Maghrib, Isha)
- Auto location detection via CoreLocation
- Manual city search powered by MapKit
- Adaptive Light and Dark Mode support
- Native macOS notifications with 10-minute reminders
- Minimal onboarding — ready in under 5 seconds
- Offline support with cached prayer times
- Launches at login

---

## Screenshots

> Coming soon

---

## Tech Stack

| Layer | Technology |
|---|---|
| UI | SwiftUI |
| Location | CoreLocation |
| City Search | MapKit (`MKLocalSearchCompleter`) |
| Prayer Data | [AlAdhan API](https://aladhan.com/prayer-times-api) |
| Notifications | UserNotifications |
| Persistence | UserDefaults |

---

## Requirements

- macOS 12 or later
- Xcode 15 or later

---

## Getting Started

```bash
git clone https://github.com/ikhsn912/prayer-bar.git
cd prayer-bar
open NextSholat.xcodeproj
```

Build and run in Xcode. The app will appear in your menu bar.

---

## Privacy

- Location is used only to calculate prayer times for your city
- Location data is never stored on any server or shared with third parties
- City name is cached locally in UserDefaults only

---

## License

MIT
