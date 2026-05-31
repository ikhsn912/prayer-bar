import ServiceManagement

enum LoginItemManager {
    static func registerIfNeeded() {
        let service = SMAppService.mainApp
        guard service.status == .notRegistered else { return }
        try? service.register()
    }
}
