import Foundation

private let defaultLatitude  = -6.2088
private let defaultLongitude = 106.8456
private let defaultTimezone  = "Asia/Jakarta"
private let method           = "11"   // MUIS (Singapore / SE-Asia)

private let cacheKeyPrayers  = "ns_prayers"
private let cacheKeyFajr     = "ns_tomorrow_fajr"
private let cacheKeyDate     = "ns_fetch_date"
private let cacheKeyTimezone = "ns_cache_timezone"

private func makeCalendar(timezone: String) -> Calendar {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: timezone) ?? TimeZone(identifier: defaultTimezone)!
    return c
}

@MainActor
final class PrayerStore: ObservableObject {
    @Published private(set) var prayers:      [Prayer] = []
    @Published private(set) var tomorrowFajr: Prayer?
    @Published private(set) var isLoading    = false
    @Published private(set) var fetchError:  String?

    @Published private(set) var menuBarTitle = "Prayer Bar"
    private var titleTimer: Timer?

    init() {
        restore()
        refreshTitle()
        titleTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.refreshTitle()
        }
    }

    deinit { titleTimer?.invalidate() }

    func nextPrayer(at now: Date) -> Prayer? {
        prayers.first { $0.date > now } ?? tomorrowFajr
    }

    func needsRefresh(at now: Date) -> Bool {
        prayers.isEmpty || (prayers.allSatisfy { $0.date <= now } && tomorrowFajr == nil)
    }

    private func refreshTitle() {
        let now          = Date()
        let gracePeriod: TimeInterval = 10 * 60

        // A prayer began within the last 10 minutes — show "Name · Now".
        if let active = prayers.first(where: { $0.date <= now && $0.date >= now - gracePeriod }) {
            menuBarTitle = "\(active.name) · Now"
            return
        }

        // Count down to the next upcoming prayer.
        guard let next = nextPrayer(at: now) else { menuBarTitle = "Prayer Bar"; return }
        let total   = max(0, Int(next.date.timeIntervalSince(now)))
        let minutes = total / 60
        let h       = minutes / 60
        let m       = minutes % 60
        let timeStr = h > 0 ? "\(h)h" : "\(m)m"
        menuBarTitle = "\(next.name) · \(timeStr)"
    }

    func fetch(
        latitude:  Double = defaultLatitude,
        longitude: Double = defaultLongitude,
        timezone:  String = defaultTimezone
    ) async {
        guard !isLoading else { return }
        isLoading  = true
        fetchError = nil
        defer { isLoading = false }

        let cal = makeCalendar(timezone: timezone)

        do {
            let now   = Date()
            let today = try await loadPrayers(for: now, latitude: latitude, longitude: longitude,
                                              timezone: timezone, calendar: cal)
            prayers = today
            persist(timezone: timezone)

            if today.allSatisfy({ $0.date <= now }) {
                let tomorrow     = cal.date(byAdding: .day, value: 1, to: now)!
                let tomorrowList = try await loadPrayers(for: tomorrow, latitude: latitude, longitude: longitude,
                                                         timezone: timezone, calendar: cal)
                tomorrowFajr = tomorrowList.first(where: { $0.name == "Fajr" })
            } else {
                tomorrowFajr = nil
            }
            persist(timezone: timezone)
            refreshTitle()
            NotificationScheduler.schedule(prayers: prayers, tomorrowFajr: tomorrowFajr)
        } catch is CancellationError {
            // View closed before fetch finished — not an error.
        } catch {
            fetchError = error.localizedDescription
        }
    }

    // MARK: - Persistence

    private func restore() {
        let defaults = UserDefaults.standard
        let timezone = defaults.string(forKey: cacheKeyTimezone) ?? defaultTimezone
        let cal      = makeCalendar(timezone: timezone)

        guard let savedDate = defaults.object(forKey: cacheKeyDate) as? Date,
              cal.isDateInToday(savedDate) else { return }

        if let data  = defaults.data(forKey: cacheKeyPrayers),
           let saved = try? JSONDecoder().decode([Prayer].self, from: data) {
            prayers = saved
        }
        if let data  = defaults.data(forKey: cacheKeyFajr),
           let saved = try? JSONDecoder().decode(Prayer.self, from: data) {
            tomorrowFajr = saved
        }
    }

    private func persist(timezone: String) {
        let defaults = UserDefaults.standard
        defaults.set(Date(),    forKey: cacheKeyDate)
        defaults.set(timezone,  forKey: cacheKeyTimezone)

        if let data = try? JSONEncoder().encode(prayers) {
            defaults.set(data, forKey: cacheKeyPrayers)
        }
        if let fajr = tomorrowFajr, let data = try? JSONEncoder().encode(fajr) {
            defaults.set(data, forKey: cacheKeyFajr)
        } else {
            defaults.removeObject(forKey: cacheKeyFajr)
        }
    }

    // MARK: - Networking

    private func loadPrayers(
        for date: Date,
        latitude: Double, longitude: Double,
        timezone: String, calendar: Calendar
    ) async throws -> [Prayer] {
        let (data, _) = try await URLSession.shared.data(
            from: apiURL(for: date, latitude: latitude, longitude: longitude,
                         timezone: timezone, calendar: calendar)
        )
        let raw = try JSONDecoder().decode(TimingsEnvelope.self, from: data).data.timings
        return buildPrayers(from: raw, on: date, calendar: calendar)
    }

    private func apiURL(
        for date: Date,
        latitude: Double, longitude: Double,
        timezone: String, calendar: Calendar
    ) -> URL {
        let f        = DateFormatter()
        f.dateFormat = "dd-MM-yyyy"
        f.timeZone   = calendar.timeZone
        let dateStr  = f.string(from: date)

        var c        = URLComponents(string: "https://api.aladhan.com/v1/timings/\(dateStr)")!
        c.queryItems = [
            .init(name: "latitude",       value: String(latitude)),
            .init(name: "longitude",      value: String(longitude)),
            .init(name: "method",         value: method),
            .init(name: "timezonestring", value: timezone),
        ]
        return c.url!
    }

    // MARK: - Parsing

    private func buildPrayers(from raw: RawTimings, on date: Date, calendar: Calendar) -> [Prayer] {
        let defs: [(name: String, rawTime: String, icon: String)] = [
            ("Fajr",    raw.fajr,    "moon.stars"),
            ("Dhuhr",   raw.dhuhr,   "sun.max"),
            ("Asr",     raw.asr,     "sun.min"),
            ("Maghrib", raw.maghrib, "sun.horizon"),
            ("Isha",    raw.isha,    "moon.fill"),
        ]
        return defs.compactMap { def in
            guard let prayerDate = parseTime(def.rawTime, on: date, calendar: calendar) else { return nil }
            return Prayer(
                name: def.name,
                time: String(def.rawTime.prefix(5)),
                date: prayerDate,
                icon: def.icon
            )
        }
    }

    private func parseTime(_ raw: String, on date: Date, calendar: Calendar) -> Date? {
        let hhmm  = String(raw.prefix(5))
        let parts = hhmm.split(separator: ":")
        guard parts.count == 2,
              let h = Int(parts[0]),
              let m = Int(parts[1]) else { return nil }

        var dc    = calendar.dateComponents([.year, .month, .day], from: date)
        dc.hour   = h
        dc.minute = m
        dc.second = 0
        return calendar.date(from: dc)
    }
}

// MARK: - Decodable

private struct TimingsEnvelope: Decodable {
    let data: TimingsData
}
private struct TimingsData: Decodable {
    let timings: RawTimings
}
private struct RawTimings: Decodable {
    let fajr:    String
    let dhuhr:   String
    let asr:     String
    let maghrib: String
    let isha:    String

    enum CodingKeys: String, CodingKey {
        case fajr    = "Fajr"
        case dhuhr   = "Dhuhr"
        case asr     = "Asr"
        case maghrib = "Maghrib"
        case isha    = "Isha"
    }
}
