import CoreLocation
import Foundation
import Observation

@MainActor
@Observable
final class EntryLocationRequest: NSObject, CLLocationManagerDelegate {
    enum Status: Equatable {
        case idle, authorizing, locating, unavailable, available(Person.Location)
    }

    private(set) var status: Status = .idle
    @ObservationIgnored private lazy var manager = makeManager()

    var location: Person.Location? {
        if case let .available(location) = status { return location }
        return nil
    }

    func start() {
        guard status != .authorizing, status != .locating else { return }
        status = .authorizing
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else {
            resolveAuthorization(manager)
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard status == .authorizing else { return }
        resolveAuthorization(manager)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard status == .locating else { return }
        guard let fix = locations.last, fix.horizontalAccuracy >= 0,
              abs(fix.timestamp.timeIntervalSinceNow) <= 60,
              let location = Person.Location(latitude: fix.coordinate.latitude, longitude: fix.coordinate.longitude) else {
            status = .unavailable
            return
        }
        status = .available(location)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        guard status == .locating else { return }
        status = .unavailable
    }

    private func makeManager() -> CLLocationManager {
        let manager = CLLocationManager()
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.delegate = self
        return manager
    }

    private func resolveAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .notDetermined:
            break
        case .authorizedWhenInUse, .authorizedAlways:
            status = .locating
            manager.requestLocation()
        case .restricted, .denied:
            status = .unavailable
        @unknown default:
            status = .unavailable
        }
    }
}
