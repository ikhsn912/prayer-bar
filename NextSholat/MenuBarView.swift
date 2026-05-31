import SwiftUI
import CoreLocation
import MapKit

// MARK: - Root

struct MenuBarView: View {
    @ObservedObject var store:    PrayerStore
    @ObservedObject var location: LocationManager
    @State private var alertsEnabled  = true
    @State private var showCityPicker = false
    @AppStorage("ns_onboarding_complete") private var onboardingComplete = false

    var body: some View {
        Group {
            if !onboardingComplete && location.authorizationStatus == .notDetermined {
                VStack(spacing: 0) {
                    OnboardingView {
                        onboardingComplete = true
                        location.requestPermission()
                    }
                    Strip()
                    BottomRow(alertsEnabled: $alertsEnabled)
                }
            } else if showCityPicker {
                VStack(spacing: 0) {
                    CityPickerView(isPresented: $showCityPicker, location: location) {
                        let coord = location.effectiveCoordinate
                        let tz    = location.effectiveTimezone
                        Task { await store.fetch(latitude: coord.latitude, longitude: coord.longitude, timezone: tz) }
                    }
                    Strip()
                    BottomRow(alertsEnabled: $alertsEnabled)
                }
            } else {
                // Outer timeline fires every 60 s to re-evaluate which prayer is "next"
                TimelineView(.periodic(from: .now, by: 60)) { clock in
                    let now  = clock.date
                    let next = store.nextPrayer(at: now)

                    VStack(spacing: 0) {
                        LocationRow(
                            cityName: location.cityName,
                            isManual: location.isManualLocation,
                            isDenied: location.isDenied && !location.isManualLocation
                        ) {
                            showCityPicker = true
                        }
                        Strip()
                        NextPrayerHero(prayer: next, isLoading: store.isLoading)
                        Strip()
                        PrayerSchedule(prayers: store.prayers, isLoading: store.isLoading, now: now, nextID: next?.id)
                        Strip()
                        BottomRow(alertsEnabled: $alertsEnabled)
                    }
                }
            }
        }
        .frame(width: 256)
        .background(.ultraThinMaterial)
        .task {
            if location.isManualLocation {
                if store.needsRefresh(at: .now) {
                    let coord = location.effectiveCoordinate
                    await store.fetch(latitude: coord.latitude, longitude: coord.longitude,
                                      timezone: location.effectiveTimezone)
                }
            } else if onboardingComplete {
                // Onboarding already completed — proceed with normal permission + fetch flow.
                location.requestPermission()
                if location.isDenied, store.needsRefresh(at: .now) {
                    await store.fetch()
                }
            }
            // First launch: permission will be requested after the user taps Continue.
        }
        // GPS location acquired → fetch with real coordinates.
        .onChange(of: location.coordinate) { coord in
            guard let coord else { return }
            Task {
                await store.fetch(latitude: coord.latitude, longitude: coord.longitude,
                                  timezone: location.effectiveTimezone)
            }
        }
        // Permission just denied → fall back to Jakarta.
        .onChange(of: location.authorizationStatus) { status in
            guard status == .denied || status == .restricted,
                  store.needsRefresh(at: .now) else { return }
            Task { await store.fetch() }
        }
        // Reset to Current Location while GPS is denied → fall back to Jakarta.
        .onChange(of: location.isManualLocation) { isManual in
            guard !isManual, location.isDenied, store.needsRefresh(at: .now) else { return }
            Task { await store.fetch() }
        }
    }
}

// MARK: - Onboarding

private struct OnboardingView: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "location.circle.fill")
                .font(.system(size: 36))
                .foregroundStyle(Color.accentColor)

            VStack(spacing: 8) {
                Text("Accurate Prayer Times")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)

                Text("Prayer Bar uses your location to calculate prayer times for your city.")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text("Your location is never stored or shared.")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)

            Button(action: onContinue) {
                Text("Continue")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 22)
    }
}

// MARK: - Location Row

private struct LocationRow: View {
    let cityName: String
    let isManual: Bool
    let isDenied: Bool
    let onTap:    () -> Void

    private var iconName: String {
        if isDenied { return "location.slash" }
        if isManual { return "mappin" }
        return "location.fill"
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 5) {
                Image(systemName: iconName)
                    .font(.system(size: 9))
                    .foregroundStyle(.tertiary)
                Text(cityName)
                    .font(.system(size: 11))
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - City Picker

private struct CityPickerView: View {
    @Binding var isPresented: Bool
    @ObservedObject var location: LocationManager
    let onCitySelected: () -> Void

    @State private var searchText = ""
    @StateObject private var searcher = CitySearchManager()
    @FocusState private var searchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Search field
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                TextField("Search city…", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                    .foregroundStyle(.primary)
                    .focused($searchFocused)
                    .onChange(of: searchText) { text in
                        searcher.search(text)
                    }
                Button {
                    if searchText.isEmpty {
                        searcher.reset()
                        isPresented = false
                    } else {
                        searchText = ""
                        searcher.reset()
                    }
                } label: {
                    Image(systemName: searchText.isEmpty ? "xmark" : "xmark.circle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.quaternary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .onAppear {
                // MenuBarExtra panels don't shift first-responder automatically
                // when a new view appears inside them — set focus explicitly.
                NSApp.activate(ignoringOtherApps: true)
                searchFocused = true
            }

            Strip()

            if location.isDenied {
                DeniedLocationRow()
            } else {
                CurrentLocationRow(isActive: !location.isManualLocation) {
                    location.resetToCurrentLocation()
                    searcher.reset()
                    isPresented = false
                    onCitySelected()
                }
            }

            // Search hint / results
            let trimmedSearch = searchText.trimmingCharacters(in: .whitespaces)
            if !trimmedSearch.isEmpty && trimmedSearch.count < 3 {
                Strip()
                Text("Type at least 3 characters")
                    .font(.system(size: 11))
                    .foregroundStyle(.quaternary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            } else if searcher.isSearching || !searcher.completions.isEmpty {
                Strip()
                if searcher.isSearching {
                    Text("Searching…")
                        .font(.system(size: 11))
                        .foregroundStyle(.quaternary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                } else {
                    ForEach(searcher.completions.indices, id: \.self) { i in
                        let c = searcher.completions[i]
                        CityResultRow(completion: c) {
                            commitSelection(c)
                        }
                    }
                }
            }
        }
    }

    private func commitSelection(_ completion: MKLocalSearchCompletion) {
        Task {
            guard let resolved = await searcher.resolve(completion) else { return }
            location.setManualCity(
                name:       resolved.name,
                coordinate: resolved.coordinate,
                timezone:   resolved.timezone
            )
            searcher.reset()
            isPresented = false
            onCitySelected()
        }
    }
}

private struct CurrentLocationRow: View {
    let isActive: Bool
    let action:   () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "location.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(isActive ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.tertiary))
                Text("Use Current Location")
                    .font(.system(size: 12))
                    .foregroundStyle(isActive ? AnyShapeStyle(.primary) : AnyShapeStyle(.secondary))
                Spacer()
                if isActive {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Color.accentColor)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(Color.primary.opacity(isHovered ? 0.10 : 0))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { inside in
            withAnimation(.easeOut(duration: 0.12)) { isHovered = inside }
        }
    }
}

private struct DeniedLocationRow: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 10))
                    .foregroundStyle(.orange)
                Text("Location Permission Required")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 6)

            Button("Open System Settings") {
                NSWorkspace.shared.open(
                    URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices")!
                )
            }
            .buttonStyle(.plain)
            .font(.system(size: 11))
            .foregroundStyle(Color.accentColor)
            .padding(.horizontal, 14)
            .padding(.bottom, 10)
        }
    }
}

private struct CityResultRow: View {
    let completion: MKLocalSearchCompletion
    let action:     () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "mappin")
                    .font(.system(size: 10))
                    .foregroundStyle(.quaternary)
                Text(displayName)
                    .font(.system(size: 12))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.primary.opacity(isHovered ? 0.10 : 0))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { inside in
            withAnimation(.easeOut(duration: 0.12)) { isHovered = inside }
        }
    }

    private var displayName: String {
        [completion.title, completion.subtitle]
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }
}

// MARK: - Next Prayer Hero

private struct NextPrayerHero: View {
    let prayer:    Prayer?
    let isLoading: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 3) {
                Text(prayer?.name ?? (isLoading ? "Loading…" : "—"))
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(prayer != nil ? .primary : .quaternary)

                if let prayer {
                    // Inner timeline re-renders every second for the live countdown
                    TimelineView(.periodic(from: .now, by: 1)) { clock in
                        Text(countdown(to: prayer.date, from: clock.date))
                            .font(.system(size: 11).monospacedDigit())
                            .foregroundStyle(Color.accentColor)
                    }
                } else {
                    Text("—")
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(.quaternary)
                }
            }

            Spacer()

            Text(prayer?.time ?? "—")
                .font(.system(size: 22, weight: .thin).monospacedDigit())
                .foregroundStyle(prayer != nil ? .secondary : .quaternary)
                .padding(.top, 5)
        }
        .padding(.horizontal, 14)
        .padding(.top, 13)
        .padding(.bottom, 12)
    }

    private func countdown(to date: Date, from now: Date) -> String {
        let total = max(0, Int(date.timeIntervalSince(now)))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%02d:%02d", m, s)
    }
}

// MARK: - Prayer Schedule

private struct PrayerSchedule: View {
    let prayers:   [Prayer]
    let isLoading: Bool
    let now:       Date
    let nextID:    UUID?

    var body: some View {
        VStack(spacing: 0) {
            if isLoading {
                Text("Fetching prayer times…")
                    .font(.system(size: 11))
                    .foregroundStyle(.quaternary)
                    .padding(.vertical, 16)
            } else if prayers.isEmpty {
                Text("No data")
                    .font(.system(size: 11))
                    .foregroundStyle(.quaternary)
                    .padding(.vertical, 16)
            } else {
                ForEach(prayers) { prayer in
                    PrayerRow(
                        prayer: prayer,
                        isNext: prayer.id == nextID
                    )
                }
            }
        }
        .padding(.vertical, 5)
    }
}

private struct PrayerRow: View {
    let prayer: Prayer
    let isNext: Bool

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(isNext ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(Color.clear))
                .frame(width: 5, height: 5)

            Text(prayer.name)
                .font(.system(size: 12, weight: isNext ? .medium : .regular))
                .foregroundStyle(.primary)

            Spacer()

            Text(prayer.time)
                .font(.system(size: 11).monospacedDigit())
                .foregroundStyle(isNext ? AnyShapeStyle(.secondary) : AnyShapeStyle(.tertiary))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 5)
    }
}

// MARK: - Bottom Row

private struct BottomRow: View {
    @Binding var alertsEnabled: Bool

    var body: some View {
        HStack(spacing: 0) {
            AlertsButton(alertsEnabled: $alertsEnabled)
            Spacer()
            QuitButton()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }
}

private struct AlertsButton: View {
    @Binding var alertsEnabled: Bool
    @State private var isHovered = false

    var body: some View {
        Button {
            alertsEnabled.toggle()
        } label: {
            HStack(spacing: 5) {
                Image(systemName: alertsEnabled ? "bell.fill" : "bell.slash")
                    .font(.system(size: 10))
                Text(alertsEnabled ? "Alerts on" : "Alerts off")
                    .font(.system(size: 11))
            }
            .foregroundStyle(isHovered ? AnyShapeStyle(.primary) : AnyShapeStyle(.secondary))
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.primary.opacity(isHovered ? 0.10 : 0))
            )
        }
        .buttonStyle(.plain)
        .onHover { inside in
            withAnimation(.easeOut(duration: 0.12)) { isHovered = inside }
        }
    }
}

private struct QuitButton: View {
    @State private var isHovered = false

    var body: some View {
        Button("Quit") {
            NSApplication.shared.terminate(nil)
        }
        .buttonStyle(.plain)
        .font(.system(size: 11))
        .foregroundStyle(isHovered ? AnyShapeStyle(.primary) : AnyShapeStyle(.secondary))
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.primary.opacity(isHovered ? 0.10 : 0))
        )
        .keyboardShortcut("q")
        .onHover { inside in
            withAnimation(.easeOut(duration: 0.12)) { isHovered = inside }
        }
    }
}

// MARK: - Helpers

private struct Strip: View {
    var body: some View { Divider().opacity(0.18) }
}

private extension View {
    func cursor(_ cursor: NSCursor) -> some View {
        onHover { inside in inside ? cursor.push() : NSCursor.pop() }
    }
}
