//
//  DebugMenuView.swift
//  houston_world2
//
//  Created by Adam Socki on 2/10/26.
//

import SwiftUI
import CoreLocation
import CoreMotion

struct DebugMenuView: View {
    @State private var locationManager = LocationManager()

    var body: some View {
        List {
            authorizationSection
            coordinateSection
            locationSection
            altitudeSection
            speedCourseSection
            headingSection
            headingRawSection
            geocodeSection
            barometerSection
            attitudeSection
            accelerationSection
            gravitySection
            rotationSection
            magneticFieldSection
        }
        .navigationTitle("Debug")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { locationManager.start() }
        .onDisappear { locationManager.stop() }
        .font(.system(.body, design: .monospaced))
    }

    // MARK: - Sections

    private var authorizationSection: some View {
        Section("Status") {
            row("Authorization", value: authorizationLabel)
            if let ts = locationManager.locationTimestamp {
                row("Last Fix", value: ts.formatted(date: .omitted, time: .standard))
            }
            row("Simulated", value: locationManager.isSimulatedBySoftware ? "Yes" : "No")
            row("Accessory", value: locationManager.isProducedByAccessory ? "Yes" : "No")
            if let error = locationManager.locationError {
                row("Error", value: error)
            }
        }
    }

    private var coordinateSection: some View {
        Section("Coordinates") {
            row("Latitude", value: fmt(locationManager.latitude, decimals: 6), unit: "°")
            row("Longitude", value: fmt(locationManager.longitude, decimals: 6), unit: "°")
            row("Lat (DMS)", value: dms(locationManager.latitude, isLat: true))
            row("Lon (DMS)", value: dms(locationManager.longitude, isLat: false))
            row("H Accuracy", value: fmt(locationManager.horizontalAccuracy, decimals: 1), unit: "m")
            if let floor = locationManager.floor {
                row("Floor", value: "\(floor)")
            }
        }
    }

    private var locationSection: some View {
        Section("Location (Decimal)") {
            row("Lat", value: fmt(locationManager.latitude, decimals: 8))
            row("Lon", value: fmt(locationManager.longitude, decimals: 8))
        }
    }

    private var altitudeSection: some View {
        Section("Altitude") {
            row("Altitude (MSL)", value: fmt(locationManager.altitude, decimals: 1), unit: "m")
            row("Altitude (ft)", value: fmt(locationManager.altitude * 3.28084, decimals: 1), unit: "ft")
            row("Ellipsoidal", value: fmt(locationManager.ellipsoidalAltitude, decimals: 1), unit: "m")
            row("V Accuracy", value: fmt(locationManager.verticalAccuracy, decimals: 1), unit: "m")
        }
    }

    private var speedCourseSection: some View {
        Section("Speed & Course") {
            row("Speed", value: fmt(max(0, locationManager.speed), decimals: 1), unit: "m/s")
            row("Speed", value: fmt(max(0, locationManager.speed) * 3.6, decimals: 1), unit: "km/h")
            row("Speed", value: fmt(max(0, locationManager.speed) * 2.23694, decimals: 1), unit: "mph")
            if locationManager.speedAccuracy >= 0 {
                row("Speed Acc", value: fmt(locationManager.speedAccuracy, decimals: 1), unit: "m/s")
            }
            row("Course", value: fmt(locationManager.course, decimals: 1), unit: "°")
            row("Direction", value: cardinalDirection(locationManager.course))
            if locationManager.courseAccuracy >= 0 {
                row("Course Acc", value: fmt(locationManager.courseAccuracy, decimals: 1), unit: "°")
            }
        }
    }

    private var headingSection: some View {
        Section("Heading") {
            row("Magnetic", value: fmt(locationManager.magneticHeading, decimals: 1), unit: "°")
            row("True", value: fmt(locationManager.trueHeading, decimals: 1), unit: "°")
            row("Direction", value: cardinalDirection(locationManager.trueHeading))
            row("Accuracy", value: fmt(locationManager.headingAccuracy, decimals: 1), unit: "°")
            if let ts = locationManager.headingTimestamp {
                row("Timestamp", value: ts.formatted(date: .omitted, time: .standard))
            }
        }
    }

    private var headingRawSection: some View {
        Section("Heading (Raw Magnetometer)") {
            row("X", value: fmt(locationManager.headingX, decimals: 2), unit: "µT")
            row("Y", value: fmt(locationManager.headingY, decimals: 2), unit: "µT")
            row("Z", value: fmt(locationManager.headingZ, decimals: 2), unit: "µT")
        }
    }

    private var geocodeSection: some View {
        Section("Reverse Geocode") {
            if let pm = locationManager.placemark {
                if let name = pm.name {
                    row("Name", value: name)
                }
                if let thoroughfare = pm.thoroughfare {
                    row("Street", value: [pm.subThoroughfare, thoroughfare].compactMap { $0 }.joined(separator: " "))
                }
                if let city = pm.locality {
                    row("City", value: city)
                }
                if let subLocality = pm.subLocality {
                    row("Neighborhood", value: subLocality)
                }
                if let state = pm.administrativeArea {
                    row("State", value: state)
                }
                if let subAdmin = pm.subAdministrativeArea {
                    row("County", value: subAdmin)
                }
                if let postalCode = pm.postalCode {
                    row("Postal Code", value: postalCode)
                }
                if let country = pm.country {
                    row("Country", value: country)
                }
                if let isoCode = pm.isoCountryCode {
                    row("ISO Code", value: isoCode)
                }
                if let tz = pm.timeZone {
                    row("Time Zone", value: tz.identifier)
                }
                if let water = pm.ocean {
                    row("Ocean", value: water)
                }
                if let inland = pm.inlandWater {
                    row("Inland Water", value: inland)
                }
            } else if let error = locationManager.geocodeError {
                row("Error", value: error)
            } else {
                row("Status", value: "Waiting...")
            }
        }
    }

    private var barometerSection: some View {
        Section("Barometer") {
            if let pressure = locationManager.barometricPressure {
                row("Pressure", value: fmt(pressure, decimals: 2), unit: "kPa")
                row("Pressure", value: fmt(pressure * 10, decimals: 1), unit: "hPa")
            }
            if let relAlt = locationManager.relativeAltitude {
                row("Rel. Altitude", value: fmt(relAlt, decimals: 2), unit: "m")
            }
            if locationManager.barometricPressure == nil && locationManager.relativeAltitude == nil {
                row("Status", value: "Unavailable")
            }
        }
    }

    private var attitudeSection: some View {
        Section("Attitude") {
            row("Pitch", value: fmt(locationManager.pitch, decimals: 2), unit: "°")
            row("Roll", value: fmt(locationManager.roll, decimals: 2), unit: "°")
            row("Yaw", value: fmt(locationManager.yaw, decimals: 2), unit: "°")
        }
    }

    private var accelerationSection: some View {
        Section("User Acceleration") {
            row("X", value: fmt(locationManager.userAccelX, decimals: 4), unit: "g")
            row("Y", value: fmt(locationManager.userAccelY, decimals: 4), unit: "g")
            row("Z", value: fmt(locationManager.userAccelZ, decimals: 4), unit: "g")
        }
    }

    private var gravitySection: some View {
        Section("Gravity") {
            row("X", value: fmt(locationManager.gravityX, decimals: 4), unit: "g")
            row("Y", value: fmt(locationManager.gravityY, decimals: 4), unit: "g")
            row("Z", value: fmt(locationManager.gravityZ, decimals: 4), unit: "g")
        }
    }

    private var rotationSection: some View {
        Section("Rotation Rate") {
            row("X", value: fmt(locationManager.rotationX, decimals: 4), unit: "rad/s")
            row("Y", value: fmt(locationManager.rotationY, decimals: 4), unit: "rad/s")
            row("Z", value: fmt(locationManager.rotationZ, decimals: 4), unit: "rad/s")
        }
    }

    private var magneticFieldSection: some View {
        Section("Magnetic Field (Calibrated)") {
            row("X", value: fmt(locationManager.magneticFieldX, decimals: 2), unit: "µT")
            row("Y", value: fmt(locationManager.magneticFieldY, decimals: 2), unit: "µT")
            row("Z", value: fmt(locationManager.magneticFieldZ, decimals: 2), unit: "µT")
            row("Calibration", value: magneticCalibrationLabel)
        }
    }

    // MARK: - Helpers

    private func row(_ label: String, value: String, unit: String? = nil) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            if let unit {
                Text("\(value) \(unit)")
            } else {
                Text(value)
            }
        }
    }

    private func fmt(_ value: Double, decimals: Int) -> String {
        String(format: "%.\(decimals)f", value)
    }

    private func dms(_ decimal: Double, isLat: Bool) -> String {
        let absolute = abs(decimal)
        let degrees = Int(absolute)
        let minutesDecimal = (absolute - Double(degrees)) * 60
        let minutes = Int(minutesDecimal)
        let seconds = (minutesDecimal - Double(minutes)) * 60
        let direction: String
        if isLat {
            direction = decimal >= 0 ? "N" : "S"
        } else {
            direction = decimal >= 0 ? "E" : "W"
        }
        return String(format: "%d° %d' %.1f\" %@", degrees, minutes, seconds, direction)
    }

    private func cardinalDirection(_ degrees: Double) -> String {
        guard degrees >= 0 else { return "—" }
        let directions = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
                          "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        let index = Int(round(degrees / 22.5)) % 16
        return directions[index]
    }

    private var authorizationLabel: String {
        switch locationManager.authorizationStatus {
        case .notDetermined: "Not Determined"
        case .restricted: "Restricted"
        case .denied: "Denied"
        case .authorizedAlways: "Always"
        case .authorizedWhenInUse: "When In Use"
        @unknown default: "Unknown"
        }
    }

    private var magneticCalibrationLabel: String {
        switch locationManager.magneticFieldAccuracy {
        case .uncalibrated: "Uncalibrated"
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        @unknown default: "Unknown"
        }
    }
}

#Preview {
    NavigationStack {
        DebugMenuView()
    }
}
