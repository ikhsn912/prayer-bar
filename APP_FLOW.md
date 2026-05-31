# Prayer Bar — App Flow

## Product Philosophy

Prayer Bar is designed around:

* speed
* simplicity
* invisibility
* low friction

The app should feel like a natural extension of macOS.

Users should:

* install it
* understand it instantly
* rarely need to configure anything

Core principle:

> The app should work within seconds after installation.

---

# Global UX Rules

Before defining flows, these rules apply to every interaction.

## Rule 1 — No Onboarding Screens

Do not create:

* welcome screens
* tutorials
* walkthroughs
* setup wizards
* intro carousels

The product should teach itself naturally.

---

## Rule 2 — Menu Bar First

The app lives primarily in:

* the macOS menu bar
* the dropdown interaction

Avoid:

* full application windows
* dashboard pages
* unnecessary modals

---

## Rule 3 — Instant Utility

Users should receive value immediately.

Target:

* useful within 5 seconds

---

## Rule 4 — Minimal Decisions

Users should not need to:

* configure prayer methods manually
* customize layouts
* setup accounts
* choose complicated preferences

Defaults should feel correct.

---

# Primary User Flow

# Flow 1 — First App Launch

## Goal

Get the user from install → working prayer times as quickly as possible.

---

## Step 1 — User Opens Prayer Bar

Behavior:

* app launches silently
* no dock icon
* menu bar item appears immediately

Temporary menu bar state:

```text
Loading...
```

---

## Step 2 — Request Location Permission

macOS native permission prompt appears.

System prompt:

> “Prayer Bar would like to use your location.”

No custom onboarding screen before this.

---

# Branch A — User Allows Location

---

## Step 3A — Detect Location

App behavior:

* detect current city automatically
* detect timezone automatically

Requirements:

* fast
* silent
* no manual confirmation needed

---

## Step 4A — Fetch Prayer Times

App behavior:

* request prayer times from API
* cache locally

Temporary state:

```text
Syncing prayers...
```

---

## Step 5A — Menu Bar Updates

Final menu bar state examples:

```text
🕌 Maghrib 17:31
```

or

```text
Ashar in 01:12
```

Success criteria:

* completed under 5 seconds
* no additional setup needed

---

# Branch B — User Denies Location

---

## Step 3B — Fallback State

Menu bar updates to:

```text
📍 Set Location
```

User can still use app.

No aggressive warnings.

---

## Step 4B — User Opens Dropdown

Dropdown contains:

* search field
* minimal helper text

Example:

```text
Search city...
```

---

## Step 5B — User Searches City

Behavior:

* live search results appear
* selecting result immediately updates prayer schedule

Examples:

* Jakarta, Indonesia
* Solo, Indonesia
* Kuala Lumpur, Malaysia

---

## Step 6B — Prayer Times Load

Menu bar updates:

```text
🕌 Maghrib 17:31
```

Selected city stored locally.

---

# Daily Usage Flow

# Flow 2 — Passive Daily Usage

## Goal

Enable fast glance-based interaction.

---

## Step 1 — User Glances at Menu Bar

User sees:

```text
Ashar in 01:12
```

or

```text
🕌 Maghrib 17:31
```

User immediately understands:

* next prayer
* remaining time

No interaction required.

---

## Step 2 — Countdown Updates

Behavior:

* updates automatically
* transitions smoothly
* no layout jumping

Requirements:

* low CPU usage
* visually stable

---

## Step 3 — Prayer Time Reached

Behavior:

* app switches to next prayer automatically
* notification optionally appears

Example:

```text
Maghrib time has started
```

---

## Step 4 — Continue Daily Cycle

App continuously cycles through:

* Fajr
* Dhuhr
* Asr
* Maghrib
* Isha

After Isha:

* automatically rolls over to next day

---

# Dropdown Interaction Flow

# Flow 3 — User Opens Dropdown

## Goal

Provide additional context without overwhelming the user.

---

## Step 1 — User Clicks Menu Bar

Dropdown opens instantly.

No:

* loading screen
* animation delays
* dashboard transitions

---

## Step 2 — Display Current City

Example:

```text
Jakarta, Indonesia
```

Purpose:

* reassure prayer accuracy

Visual priority:

* secondary
* subtle

---

## Step 3 — Display Next Prayer Section

Main focus area.

Example:

```text
Next: Maghrib
17:31
in 01:12:43
```

Requirements:

* visually clear
* easy to scan
* compact

---

## Step 4 — Display Prayer Schedule

Example:

```text
Subuh      04:37
Dzuhur     11:58
Ashar      15:14
Maghrib    17:31
Isya       18:45
```

Requirements:

* aligned rows
* compact spacing
* current prayer subtly highlighted

---

## Step 5 — Utility Actions

Minimal actions only.

Possible actions:

* Change Location
* Notification Toggle
* Quit Prayer Bar

Avoid:

* settings windows
* advanced menus
* complex controls

---

# Notification Flow

# Flow 4 — Prayer Notification

## Goal

Provide subtle reminders without interrupting workflow.

---

## Step 1 — Prayer Time Reached

Behavior:

* app detects current prayer start

---

## Step 2 — Notification Triggered

Native macOS notification appears.

Examples:

```text
Maghrib time has started
```

```text
It's time for Ashar
```

---

## Step 3 — User Interaction

User may:

* ignore notification
* dismiss notification
* open dropdown from menu bar later

No forced interaction.

---

# Startup Flow

# Flow 5 — macOS Startup

## Goal

Prayer Bar should feel permanently available.

---

## Step 1 — User Logs Into macOS

Behavior:

* Prayer Bar launches automatically
* no splash screen
* no visible app window

---

## Step 2 — Restore State

App restores:

* selected city
* cached prayer times
* notification settings

---

## Step 3 — Refresh Data

Behavior:

* refresh prayer data silently
* update menu bar if needed

User should not notice background syncing.

---

# Offline Flow

# Flow 6 — Internet Unavailable

## Goal

Maintain usefulness even without internet.

---

## Step 1 — API Request Fails

Behavior:

* app keeps existing prayer schedule
* avoid crashes
* retry in background

---

## Step 2 — Lightweight Fallback

Possible dropdown state:

```text
Unable to refresh
```

Requirements:

* subtle
* non-alarming
* temporary

---

# Midnight Rollover Flow

# Flow 7 — New Day Transition

## Goal

Handle prayer-day transition automatically.

---

## Step 1 — After Isha Ends

Behavior:

* app prepares next day's schedule

---

## Step 2 — Fetch New Prayer Data

Behavior:

* refresh prayer times automatically
* cache next day data

---

## Step 3 — Reset Countdown

Menu bar updates:

```text
Fajr in 05:12
```

Transition should feel seamless.

---

# Error Handling Flow

# Flow 8 — Invalid Location

## Goal

Recover gracefully from bad location data.

---

## Step 1 — City Lookup Fails

Behavior:

* lightweight fallback messaging
* allow retry

Example:

```text
Location unavailable
```

---

## Step 2 — User Searches Again

Search field remains accessible.

No blocking state.

---

# UX Anti-Flows

These flows should NEVER exist.

---

## Never Add

* onboarding wizard
* account creation
* tutorial flow
* dashboard homepage
* analytics screen
* social/community feeds
* achievement systems
* complicated settings
* feature tours
* modal-heavy interactions

---

# Interaction Principles

## Principle 1 — One Glance Understanding

At any moment, users should instantly know:

* next prayer
* remaining time

without cognitive effort.

---

## Principle 2 — No Maintenance Feeling

The app should feel:

* self-managing
* automatic
* dependable

Users should not feel responsible for configuring or maintaining it.

---

## Principle 3 — Quiet Presence

Prayer Bar should feel like:

* a calm utility
* not an attention-seeking app

The app should assist users quietly throughout the day.

---

# Final Experience Goal

The ideal user journey:

1. Install app
2. Allow location
3. Prayer times appear
4. User naturally checks it every day
5. User barely thinks ab
