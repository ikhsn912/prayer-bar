import SwiftUI

@main
struct NextSholatApp: App {
    @StateObject private var store    = PrayerStore()
    @StateObject private var location = LocationManager()

    init() {
        LoginItemManager.registerIfNeeded()
        NotificationScheduler.requestPermission()
    }

    var body: some Scene {
        MenuBarExtra {
            MenuBarView(store: store, location: location)
        } label: {
            Text(store.menuBarTitle)
                .monospacedDigit()
        }
        .menuBarExtraStyle(.window)
    }
}
