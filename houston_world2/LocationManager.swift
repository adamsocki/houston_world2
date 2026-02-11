//
//  LocationManager.swift
//  houston_world2
//
//  Created by Adam Socki on 2/10/26.
//

import CoreLocation
import CoreMotion
import Observation

@Observable
final class LocationManager: NSObject, CLLocationManagerDelegate {

    // MARK: - Location
    var latitude: Double = 0
    var longitude: Double = 0
    var altitude: Double = 0
    var ellipsoidalAltitude: Double = 0
    var speed: Double = 0
    var speedAccuracy: Double = -1
    var course: Double = 0
    var courseAccuracy: Double = -1
    var horizontalAccuracy: Double = 0
    var verticalAccuracy: Double = 0
    var floor: Int?
    var locationTimestamp: Date?
    var isSimulatedBySoftware: Bool = false
    var isProducedByAccessory: Bool = false

    // MARK: - Heading
    var magneticHeading: Double = 0
    var trueHeading: Double = 0
    var headingAccuracy: Double = 0
    var headingX: Double = 0
    var headingY: Double = 0
    var headingZ: Double = 0
    var headingTimestamp: Date?

    // MARK: - Reverse Geocode
    var placemark: CLPlacemark?
    var geocodeError: String?

    // MARK: - Barometric Altimeter
    var relativeAltitude: Double?
    var barometricPressure: Double?

    // MARK: - Device Motion (Attitude)
    var pitch: Double = 0
    var roll: Double = 0
    var yaw: Double = 0

    // MARK: - Acceleration (User)
    var userAccelX: Double = 0
    var userAccelY: Double = 0
    var userAccelZ: Double = 0

    // MARK: - Gravity
    var gravityX: Double = 0
    var gravityY: Double = 0
    var gravityZ: Double = 0

    // MARK: - Rotation Rate
    var rotationX: Double = 0
    var rotationY: Double = 0
    var rotationZ: Double = 0

    // MARK: - Magnetic Field
    var magneticFieldX: Double = 0
    var magneticFieldY: Double = 0
    var magneticFieldZ: Double = 0
    var magneticFieldAccuracy: CMMagneticFieldCalibrationAccuracy = .uncalibrated

    // MARK: - North Vector in Device Coordinates (from rotation matrix)
    // Computed from the xTrueNorthZVertical reference frame rotation matrix.
    // x = right on screen, y = up on screen, z = toward user
    var northX: Double = 0
    var northY: Double = 1
    var northZ: Double = 0

    // MARK: - Status
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var locationError: String?

    private let locationManager = CLLocationManager()
    private let motionManager = CMMotionManager()
    private let altimeter = CMAltimeter()
    private let geocoder = CLGeocoder()
    private var lastGeocodeTime: Date = .distantPast

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = kCLDistanceFilterNone
        locationManager.headingFilter = kCLHeadingFilterNone
    }

    func start() {
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        locationManager.startUpdatingHeading()
        startMotionUpdates()
        startAltimeterUpdates()
    }

    func stop() {
        locationManager.stopUpdatingLocation()
        locationManager.stopUpdatingHeading()
        motionManager.stopDeviceMotionUpdates()
        altimeter.stopRelativeAltitudeUpdates()
    }

    private func startMotionUpdates() {
        guard motionManager.isDeviceMotionAvailable else { return }
        motionManager.deviceMotionUpdateInterval = 1.0 / 30.0
        motionManager.startDeviceMotionUpdates(using: .xTrueNorthZVertical, to: .main) { [weak self] motion, error in
            guard let self, let motion else { return }
            self.pitch = motion.attitude.pitch * 180 / .pi
            self.roll = motion.attitude.roll * 180 / .pi
            self.yaw = motion.attitude.yaw * 180 / .pi
            self.userAccelX = motion.userAcceleration.x
            self.userAccelY = motion.userAcceleration.y
            self.userAccelZ = motion.userAcceleration.z
            self.gravityX = motion.gravity.x
            self.gravityY = motion.gravity.y
            self.gravityZ = motion.gravity.z
            self.rotationX = motion.rotationRate.x
            self.rotationY = motion.rotationRate.y
            self.rotationZ = motion.rotationRate.z
            self.magneticFieldX = motion.magneticField.field.x
            self.magneticFieldY = motion.magneticField.field.y
            self.magneticFieldZ = motion.magneticField.field.z
            self.magneticFieldAccuracy = motion.magneticField.accuracy

            // Extract north vector in device coordinates from rotation matrix.
            // R maps reference → device (xTrueNorthZVertical: X=north, Y=west, Z=up).
            // north_device = R * (1,0,0) = first column of R = (m11, m21, m31)
            let rm = motion.attitude.rotationMatrix
            self.northX = rm.m11   // right on screen
            self.northY = rm.m21   // up on screen
            self.northZ = rm.m31   // toward user (out of screen)
        }
    }

    private func startAltimeterUpdates() {
        guard CMAltimeter.isRelativeAltitudeAvailable() else { return }
        altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] data, error in
            guard let self, let data else { return }
            self.relativeAltitude = data.relativeAltitude.doubleValue
            self.barometricPressure = data.pressure.doubleValue
        }
    }

    private func reverseGeocode(_ location: CLLocation) {
        guard Date().timeIntervalSince(lastGeocodeTime) > 5 else { return }
        lastGeocodeTime = Date()
        geocoder.cancelGeocode()
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let self else { return }
            if let error {
                self.geocodeError = error.localizedDescription
                self.placemark = nil
            } else {
                self.placemark = placemarks?.first
                self.geocodeError = nil
            }
        }
    }

    // MARK: - CLLocationManagerDelegate

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        MainActor.assumeIsolated {
            latitude = location.coordinate.latitude
            longitude = location.coordinate.longitude
            altitude = location.altitude
            ellipsoidalAltitude = location.ellipsoidalAltitude
            speed = location.speed
            speedAccuracy = location.speedAccuracy
            course = location.course
            courseAccuracy = location.courseAccuracy
            horizontalAccuracy = location.horizontalAccuracy
            verticalAccuracy = location.verticalAccuracy
            floor = location.floor?.level
            locationTimestamp = location.timestamp
            isSimulatedBySoftware = location.sourceInformation?.isSimulatedBySoftware ?? false
            isProducedByAccessory = location.sourceInformation?.isProducedByAccessory ?? false
            reverseGeocode(location)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        MainActor.assumeIsolated {
            magneticHeading = newHeading.magneticHeading
            trueHeading = newHeading.trueHeading
            headingAccuracy = newHeading.headingAccuracy
            headingX = newHeading.x
            headingY = newHeading.y
            headingZ = newHeading.z
            headingTimestamp = newHeading.timestamp
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        MainActor.assumeIsolated {
            authorizationStatus = manager.authorizationStatus
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        MainActor.assumeIsolated {
            locationError = error.localizedDescription
        }
    }
}
