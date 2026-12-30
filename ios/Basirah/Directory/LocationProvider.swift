import CoreLocation
import Observation

// The current position is held in memory for sorting and is never stored or sent. Only the
// choice to sort by distance is remembered.
@MainActor
@Observable
final class LocationProvider: NSObject, CLLocationManagerDelegate {
    enum Status {
        case off, asking, locating, located, denied, failed
    }

    private static let key = "directory.nearest"

    private(set) var status = Status.off
    private(set) var place: CLLocation?

    @ObservationIgnored private let manager = CLLocationManager()
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    var isOn: Bool {
        [.asking, .locating, .located].contains(status)
    }

    func locate() {
        defaults.set(true, forKey: Self.key)
        switch manager.authorizationStatus {
        case .notDetermined:
            status = .asking
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            status = .denied
        default:
            status = .locating
            manager.requestLocation()
        }
    }

    func stop() {
        defaults.set(false, forKey: Self.key)
        status = .off
        place = nil
    }

    // Picks sorting by distance back up for someone who chose it before, without ever showing
    // the permission prompt unasked.
    func resume() {
        let allowed = [.authorizedWhenInUse, .authorizedAlways].contains(manager.authorizationStatus)
        guard allowed, defaults.bool(forKey: Self.key), status == .off || status == .located else { return }
        if status == .off {
            status = .locating
        }
        manager.requestLocation()
    }

    // Core Location calls its delegate on the thread the manager was created on, which is the
    // main thread here.
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        MainActor.assumeIsolated {
            guard status == .asking, manager.authorizationStatus != .notDetermined else { return }
            locate()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        MainActor.assumeIsolated {
            guard isOn, let latest = locations.last else { return }
            place = latest
            status = .located
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        MainActor.assumeIsolated {
            guard isOn, place == nil else { return }
            status = (error as? CLError)?.code == .denied ? .denied : .failed
        }
    }
}
