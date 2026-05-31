# Prayer Bar — Design System & UI Direction

## Design Philosophy

Prayer Bar should feel like:

* a native macOS utility
* calm and unobtrusive
* lightweight
* instantly understandable
* invisible until needed

The app should NOT feel like:

* a mobile app ported to desktop
* a dashboard
* a productivity suite
* a modern SaaS web app
* an Islamic content platform

Core principle:

> The UI should disappear behind usefulness.

---

# Overall Product Feeling

Prayer Bar should evoke:

* calmness
* clarity
* quiet confidence
* focus
* simplicity

The experience should feel:

* intentional
* frictionless
* natural inside macOS

Users should feel:

> “This looks like it belongs on my Mac.”

---

# Platform Principles

## Native First

Always prioritize native macOS patterns.

Use:

* native menu bar interactions
* native dropdown behavior
* system typography
* standard spacing rhythms
* AppKit/SwiftUI defaults where possible

Avoid:

* custom component systems
* overly branded UI
* web-style layouts
* oversized interactions
* mobile-inspired navigation

---

# Visual Style

## Theme

The interface should be:

* monochrome
* minimal
* typography-focused
* subtle

No strong branding needed.

The utility itself is the product.

---

## Color Palette

### Primary UI

* Use native macOS colors whenever possible
* Follow system dark/light appearance automatically

### Preferred Appearance

* neutral tones
* grayscale hierarchy
* soft contrast
* subtle separators

Avoid:

* bright green Islamic themes
* gold gradients
* excessive shadows
* saturated accent colors
* glassmorphism
* neon effects

---

# Typography

## Typography Philosophy

Typography is the main visual hierarchy.

The UI should rely on:

* spacing
* alignment
* typography weight

rather than:

* cards
* backgrounds
* colorful containers

---

## Font

Use:

* SF Pro
* native macOS system font

Never use:

* decorative Arabic fonts
* geometric startup fonts
* heavy bold branding fonts

---

## Typography Hierarchy

### Menu Bar Text

Purpose:

* quick glance readability

Style:

* compact
* medium weight
* highly legible

Examples:

* “🕌 Maghrib 17:31”
* “Ashar in 01:12”

---

### Dropdown Heading

Purpose:

* communicate next prayer clearly

Style:

* slightly larger
* semibold
* centered or visually balanced

---

### Prayer List

Purpose:

* fast scanning

Style:

* monospaced alignment feeling
* compact rows
* subtle hierarchy

---

# Layout Principles

## Compact by Default

The dropdown should feel:

* dense but readable
* efficient
* compact vertically

Avoid:

* excessive whitespace
* giant padding
* oversized rows
* card stacking

---

## Width

Preferred dropdown width:

* narrow
* utility-sized
* approximately similar to native Wi-Fi/Bluetooth dropdowns

Goal:

* quick glance interaction

---

## Spacing

Spacing should feel:

* deliberate
* minimal
* balanced

Prefer:

* 4pt
* 8pt
* 12pt rhythm

Avoid:

* large breathing spaces
* marketing-style layouts

---

# Menu Bar Design

## Purpose

The menu bar should communicate:

* next prayer
* urgency/time remaining
* minimal context

at a glance.

---

## Behavior

Requirements:

* updates automatically
* resizes naturally
* remains readable on small displays
* works with crowded menu bars

---

## Preferred Formats

### Option A

```text
🕌 Maghrib 17:31
```

### Option B

```text
Ashar in 01:12
```

### Option C

```text
Maghrib • 17:31
```

---

## Avoid

Do not:

* use large icons
* show all prayer times
* add emoji overload
* use animated menu bar text
* use colorful indicators

---

# Dropdown Design

## Overall Feel

The dropdown should feel similar to:

* native menu utilities
* Raycast simplicity
* Apple system dropdowns
* lightweight productivity tools

But even more minimal.

---

# Dropdown Structure

## Section 1 — Location

Purpose:

* reassure prayer accuracy

Example:

```text
Jakarta, Indonesia
```

Style:

* subtle
* secondary hierarchy
* compact

---

## Section 2 — Next Prayer

This is the most important section.

Example:

```text
Next: Maghrib
17:31
in 01:12:43
```

Requirements:

* visually prioritized
* easy to understand instantly
* centered or strongly grouped

---

## Section 3 — Prayer Schedule

Example:

```text
Subuh      04:37
Dzuhur     11:58
Ashar      15:14
Maghrib    17:31
Isya       18:45
```

Requirements:

* compact rows
* fast scanning
* aligned spacing
* current/next prayer subtly highlighted

---

## Section 4 — Utility Actions

Minimal utility actions only.

Possible actions:

* Change Location
* Notification Toggle
* Quit Prayer Bar

Avoid:

* settings pages
* preferences windows
* advanced controls

---

# Interaction Design

## Open Speed

Dropdown should feel instant.

Target:

* no noticeable delay
* no loading screens
* no skeleton loaders

---

## Animations

Animations should be:

* minimal
* subtle
* nearly invisible

Avoid:

* springy motion
* bouncing transitions
* playful animations
* flashy effects

---

## Hover States

Use native macOS hover feedback.

Avoid:

* custom hover glows
* oversized hover areas
* web-style buttons

---

# Notification Design

## Tone

Notifications should feel:

* calm
* respectful
* quiet

Example:

* “Maghrib time has started”
* “It’s time for Ashar”

Avoid:

* excessive excitement
* religious quotes
* long messages
* loud alerts

---

# Empty & Error States

## No Location Access

Menu bar:

```text
📍 Set Location
```

Dropdown:

* simple city search
* minimal guidance

Avoid:

* error-heavy language
* permission tutorials
* large warnings

---

## Offline State

Behavior:

* continue showing cached times
* lightweight fallback messaging

Example:

```text
Unable to refresh
```

---

# UX Rules

## Rule 1

Every interaction should feel:

> faster than expected.

---

## Rule 2

The user should never feel:

* overwhelmed
* interrupted
* forced into setup

---

## Rule 3

The app should prioritize:

* glanceability
* clarity
* simplicity

over feature density.

---

## Rule 4

If a feature requires:

* a complex settings page
* multiple toggles
* onboarding explanation

it probably should not exist.

---

# Anti-Patterns

Never turn Prayer Bar into:

* a super app
* a dashboard
* a productivity system
* a content feed
* a social app
* a habit tracker

Avoid:

* giant dropdowns
* analytics graphs
* colorful cards
* motivational quotes
* unnecessary icons
* gamification
* streaks
* badges

---

# Inspiration References

Product feeling references:

* native macOS utilities
* Raycast
* Notion Calendar menu bar
* minimal timer apps
* clean productivity utilities

Not visual copies.
Only product-feeling references.

---

# Technical UI Guidelines

## SwiftUI Direction

Prefer:

* native SwiftUI components
* simple view hierarchy
* minimal custom styling

Avoid:

* deeply nested abstractions
* overengineered component systems
* excessive custom modifiers

---

## Performance

UI should:

* open instantly
* consume minimal memory
* avoid unnecessary rendering

Countdown updates should:

* remain lightweight
* avoid layout jumping

---

# Accessibility

Requirements:

* support dark mode
* support light mode
* readable contrast
* keyboard accessible
* scalable typography where possible

---

# Final Design Principle

Prayer Bar succeeds when:

> Users stop noticing the app itself and simply rely on it naturally every day.

The product should feel:

* quiet
* dependable
* native
* effortless
* timeless
