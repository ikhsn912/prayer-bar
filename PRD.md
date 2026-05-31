# Prayer Bar — Product Requirements Document (PRD)

## Product Overview

Prayer Bar is a minimal native macOS menu bar application that displays the next prayer time and a live countdown directly from the macOS menu bar.

The product is designed to feel invisible, lightweight, and instantly useful.

Unlike traditional Islamic apps that focus on dashboards, settings, content feeds, or community features, Prayer Bar focuses entirely on one thing:

> Helping users quickly know the next prayer time with zero friction.

The app should feel like a native macOS utility rather than a “full application.”

---

# Product Vision

Create the cleanest and most effortless prayer-time experience for macOS users.

Core principles:

* instant setup
* zero onboarding friction
* menu bar first
* native Apple-like experience
* minimal UI
* utility-focused
* fast and lightweight

---

# Problem Statement

Most prayer-time apps on desktop platforms:

* feel bloated
* require too many settings
* have poor desktop UX
* are visually noisy
* are designed like mobile apps ported to desktop
* interrupt the user instead of quietly assisting them

Mac users expect:

* simplicity
* elegance
* fast interactions
* invisible utilities

There is currently no minimal, high-quality prayer utility specifically designed for the macOS menu bar experience.

---

# Target Audience

## Primary Audience

Muslim macOS users who:

* work on laptops/desktops daily
* spend long hours coding/designing/writing
* want quick prayer visibility
* prefer minimal tools
* appreciate Apple-like UI

## Secondary Audience

* remote workers
* students
* digital nomads
* developers
* designers
* productivity-focused users

---

# Product Positioning

Prayer Bar is:

* not a full Islamic ecosystem
* not a content app
* not a community platform
* not a habit tracker

Instead:

> A tiny menu bar utility that quietly keeps users aware of prayer times throughout the day.

Comparable product philosophy:

* native macOS utilities
* minimal productivity tools
* lightweight timer apps
* menu bar widgets

---

# Success Metrics

## Primary Success Metrics

* User can fully setup app in under 5 seconds
* User understands next prayer immediately
* App opens instantly from menu bar
* App remains useful without requiring interaction

## Secondary Metrics

* Daily active usage
* Notification opt-in rate
* Retention after 7 days
* Low uninstall rate

---

# Core Features (V1)

## 1. Menu Bar Prayer Display

The app displays the upcoming prayer directly in the macOS menu bar.

Example states:

* 🕌 Maghrib 17:31
* Ashar in 01:12
* Fajr 04:37

Requirements:

* updates automatically
* compact width
* readable in light and dark mode
* dynamically resizes
* minimal visual noise

---

## 2. Dropdown Prayer Schedule

When the user clicks the menu bar item, a lightweight dropdown appears.

Dropdown contains:

* current city
* next prayer
* live countdown
* today's prayer schedule

Example:

```text
Jakarta, Indonesia

Next: Maghrib
17:31
in 01:12:43

Subuh      04:37
Dzuhur     11:58
Ashar      15:14
Maghrib    17:31
Isya       18:45
```

Requirements:

* instant open
* native macOS feel
* compact width
* no unnecessary controls
* no tabs
* no dashboard layout

---

## 3. Auto Location Detection

On first launch:

* app requests location permission
* if allowed:

  * detect city automatically
  * fetch prayer times immediately

No onboarding screens should appear.

Requirements:

* location setup under 5 seconds
* uses CoreLocation
* city detection automatic
* timezone automatic

---

## 4. Manual Location Selection

If user denies location access:

* menu bar displays:

  * 📍 Set Location

When clicked:

* user can manually search city
* selecting city immediately updates prayer times

Requirements:

* lightweight search UI
* no separate settings window
* locally stored city selection

---

## 5. Live Countdown

The app continuously updates countdown toward next prayer.

Requirements:

* auto refresh every second or minute
* switches automatically to next prayer
* handles day rollover correctly
* low CPU usage

---

## 6. Native Notifications

The app sends native macOS notifications when prayer time begins.

Example:

* “Maghrib time has started”
* “It’s time for Ashar”

Requirements:

* uses UserNotifications framework
* works while app is backgrounded
* lightweight notification style

---

# Non Goals (V1)

The following are intentionally excluded from version 1:

* account system
* cloud sync
* Islamic articles/content
* Quran features
* tasbih counter
* widgets
* Apple Watch support
* iPhone app
* adzan audio playback
* custom themes
* analytics dashboard
* complicated settings
* multiple locations
* prayer tracking
* streaks/gamification
* Ramadan features
* social/community features

---

# User Experience Principles

## 1. Zero Friction

The app should work almost immediately after install.

Avoid:

* onboarding slides
* tutorials
* forms
* signups
* accounts

---

## 2. Invisible Utility

The app should:

* stay out of the way
* require minimal interaction
* quietly provide useful information

The ideal experience:

> User installs app and forgets it exists, but checks it naturally throughout the day.

---

## 3. Native macOS Feel

The app should feel similar to:

* Apple utilities
* native menu bar apps
* system tools

Avoid:

* mobile-app styling
* oversized UI
* colorful gradients
* flashy animations
* heavy shadows

---

## 4. Simplicity Over Features

Every feature added should pass this test:

> Does this improve the core prayer-time experience?

If not, it should likely be excluded.

---

# User Flows

# Flow 1 — First Launch

1. User opens app
2. macOS requests location permission
3. User taps Allow
4. App detects city
5. Prayer times fetched
6. Menu bar updates

Completed in under 5 seconds.

---

# Flow 2 — Denied Permission

1. User denies location access
2. Menu bar displays:

   * 📍 Set Location
3. User clicks menu bar
4. Search input appears
5. User selects city
6. Prayer times load

---

# Flow 3 — Daily Usage

1. User glances at menu bar
2. Sees next prayer instantly
3. Optionally clicks dropdown
4. Reviews today's schedule
5. Closes dropdown

Interaction should feel effortless.

---

# Functional Requirements

## Prayer Data

Requirements:

* accurate prayer calculation
* timezone aware
* daily refresh
* fallback cache

API candidate:

* AlAdhan API

---

## State Persistence

The app should locally store:

* selected city
* notification preference
* last prayer schedule

Persistence mechanism:

* UserDefaults

---

## Offline Handling

If internet unavailable:

* show cached prayer times
* avoid crashing
* retry automatically

If API fails:

* display lightweight fallback state
* preserve previous data

---

# Technical Requirements

## Platform

* macOS only

## Frameworks

* SwiftUI
* AppKit
* CoreLocation
* UserNotifications

## Architecture Goals

* lightweight
* maintainable
* minimal abstraction
* fast startup

## Performance Goals

* low memory usage
* minimal CPU usage
* instant dropdown open

---

# UI Direction

## Visual Style

* monochrome
* subtle separators
* compact spacing
* native typography
* no bright accent colors

## Typography

* clean and readable
* system font preferred
* compact hierarchy

## Layout

* narrow dropdown width
* vertically efficient
* scannable at glance