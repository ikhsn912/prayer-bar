import CoreLocation
import MapKit

struct Coordinate: Equatable {
    let latitude:  Double
    let longitude: Double

    static let jakarta = Coordinate(latitude: -6.2088, longitude: 106.8456)
}

// MARK: - City Search

@MainActor
final class CitySearchManager: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    @Published private(set) var completions: [MKLocalSearchCompletion] = []
    @Published private(set) var isSearching = false

    private let completer    = MKLocalSearchCompleter()
    private var debounceTask: Task<Void, Never>?

    override init() {
        super.init()
        completer.delegate    = self
        completer.resultTypes = .address
    }

    func search(_ query: String) {
        debounceTask?.cancel()
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 3 else {
            completions = []
            isSearching = false
            completer.queryFragment = ""
            return
        }
        debounceTask = Task {
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            isSearching = true
            completer.queryFragment = trimmed
        }
    }

    // Resolves a completion to coordinates + timezone. Called only on user selection.
    func resolve(_ completion: MKLocalSearchCompletion) async -> (name: String, coordinate: Coordinate, timezone: String?)? {
        let request = MKLocalSearch.Request(completion: completion)
        guard let item = try? await MKLocalSearch(request: request).start().mapItems.first else {
            return nil
        }
        let p       = item.placemark
        let city    = p.locality ?? p.administrativeArea ?? completion.title
        let country = p.country  ?? ""
        let name    = [city, country].filter { !$0.isEmpty }.joined(separator: ", ")
        let coord   = Coordinate(latitude: p.coordinate.latitude, longitude: p.coordinate.longitude)
        return (name, coord, p.timeZone?.identifier)
    }

    func reset() {
        debounceTask?.cancel()
        completer.queryFragment = ""
        completions = []
        isSearching = false
    }

    // MARK: - MKLocalSearchCompleterDelegate

    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        Task { @MainActor in
            // Keep only city/area-level results:
            // - titles starting with a digit are street addresses ("123 Main St")
            // - subtitles with more than 3 comma-separated parts are full street addresses
            let filtered = completer.results.filter { c in
                guard !(c.title.first?.isNumber ?? false) else { return false }
                return c.subtitle.components(separatedBy: ", ").count <= 3
            }
            self.completions = Array(filtered.prefix(5))
            self.isSearching = false
        }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        Task { @MainActor in
            self.completions = []
            self.isSearching = false
        }
    }
}

// MARK: - Location Manager

@MainActor
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var coordinate:          Coordinate?
    @Published private(set) var cityName:            String
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var isManualLocation:    Bool

    private let manager  = CLLocationManager()
    private let geocoder = CLGeocoder()

    private enum Keys {
        static let city      = "ns_city"
        static let isManual  = "ns_is_manual"
        static let manualLat = "ns_manual_lat"
        static let manualLng = "ns_manual_lng"
        static let manualTZ  = "ns_manual_tz"
    }

    var effectiveCoordinate: Coordinate {
        if isManualLocation,
           let lat = UserDefaults.standard.object(forKey: Keys.manualLat) as? Double,
           let lng = UserDefaults.standard.object(forKey: Keys.manualLng) as? Double {
            return Coordinate(latitude: lat, longitude: lng)
        }
        return coordinate ?? .jakarta
    }

    var effectiveTimezone: String {
        if isManualLocation, let tz = UserDefaults.standard.string(forKey: Keys.manualTZ) {
            return tz
        }
        return "Asia/Jakarta"
    }

    var isDenied: Bool {
        authorizationStatus == .denied || authorizationStatus == .restricted
    }

    override init() {
        let d = UserDefaults.standard
        isManualLocation = d.bool(forKey: Keys.isManual)
        cityName         = d.string(forKey: Keys.city) ?? "Jakarta, Indonesia"
        super.init()
        manager.delegate        = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        authorizationStatus     = manager.authorizationStatus
        // Don't surface a stale cached city when GPS access is denied.
        if !isManualLocation && isDenied {
            cityName = "Surakarta, Indonesia"
        }
    }

    func requestPermission() {
        guard !isManualLocation else { return }
        switch authorizationStatus {
        case .notDetermined:
            manager.requestAlwaysAuthorization()
        case .authorized, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            break
        @unknown default:
            break
        }
    }

    func setManualCity(name: String, coordinate: Coordinate, timezone: String?) {
        let d = UserDefaults.standard
        cityName         = name
        isManualLocation = true
        self.coordinate  = nil
        d.set(name, forKey: Keys.city)
        d.set(true, forKey: Keys.isManual)
        d.set(coordinate.latitude,  forKey: Keys.manualLat)
        d.set(coordinate.longitude, forKey: Keys.manualLng)
        if let tz = timezone { d.set(tz, forKey: Keys.manualTZ) }
        else { d.removeObject(forKey: Keys.manualTZ) }
    }

    func resetToCurrentLocation() {
        let d = UserDefaults.standard
        isManualLocation = false
        d.set(false, forKey: Keys.isManual)
        d.removeObject(forKey: Keys.manualLat)
        d.removeObject(forKey: Keys.manualLng)
        d.removeObject(forKey: Keys.manualTZ)
        if isDenied {
            // Permission is blocked — can't locate. Show the disabled label
            // and let the UI guide the user to System Settings.
            cityName = "Surakarta, Indonesia"
        } else if authorizationStatus == .authorized || authorizationStatus == .authorizedAlways {
            cityName = "Locating…"
            manager.requestLocation()
        } else {
            cityName = "Locating…"
            requestPermission()
        }
    }

    // MARK: - CLLocationManagerDelegate

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
            if !self.isManualLocation {
                if status == .authorized || status == .authorizedAlways {
                    self.cityName = "Locating…"
                    manager.requestLocation()
                } else if status == .denied || status == .restricted {
                    self.cityName = "Surakarta, Indonesia"
                }
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            guard !self.isManualLocation else { return }
            self.coordinate = Coordinate(
                latitude:  location.coordinate.latitude,
                longitude: location.coordinate.longitude
            )
            await self.reverseGeocode(location)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // coordinate stays nil — callers fall back to Jakarta
    }

    // MARK: - Geocoding

    private func reverseGeocode(_ location: CLLocation) async {
        guard let place = try? await geocoder.reverseGeocodeLocation(location).first else { return }
        let city    = place.locality ?? place.administrativeArea ?? ""
        let country = place.country  ?? ""
        cityName    = [city, country].filter { !$0.isEmpty }.joined(separator: ", ")
        UserDefaults.standard.set(cityName, forKey: Keys.city)
    }
}
