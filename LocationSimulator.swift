import Foundation
import CoreLocation
import MapKit

@MainActor
final class LocationSimulator: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var actualLocation: CLLocation?
    @Published var simulatedCoordinate: CLLocationCoordinate2D?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isSimulationActive = false
    @Published var errorMessage: String?

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        authorizationStatus = manager.authorizationStatus
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func refreshLocation() {
        guard authorizationStatus == .authorizedAlways ||
              authorizationStatus == .authorizedWhenInUse else {
            requestPermission()
            return
        }
        manager.requestLocation()
    }

    func startSimulation(latitude: Double, longitude: Double) {
        guard CLLocationCoordinate2DIsValid(
            CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        ) else {
            errorMessage = "Enter a valid latitude and longitude."
            return
        }

        simulatedCoordinate = CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
        isSimulationActive = true
        errorMessage = nil
    }

    func stopSimulation() {
        isSimulationActive = false
        simulatedCoordinate = nil
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if authorizationStatus == .authorizedAlways ||
           authorizationStatus == .authorizedWhenInUse {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        actualLocation = locations.last
        errorMessage = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        errorMessage = error.localizedDescription
    }

    var displayedCoordinate: CLLocationCoordinate2D? {
        isSimulationActive ? simulatedCoordinate : actualLocation?.coordinate
    }
}
