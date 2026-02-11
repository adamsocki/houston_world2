//
//  CompassView.swift
//  houston_world2
//
//  Created by Adam Socki on 2/10/26.
//

import SwiftUI

struct CompassView: View {
    @State private var locationManager = LocationManager()

    /// North vector in device screen coordinates (from rotation matrix).
    private var nx: Double { locationManager.northX }
    private var ny: Double { locationManager.northY }
    private var nz: Double { locationManager.northZ }

    /// Angle to rotate the default "up" arrow to point toward the north vector.
    /// Uses acos of the y-component (dot product of default-up and target).
    private var rotationAngle: Double {
        acos(min(1, max(-1, ny)))
    }

    /// Axis of rotation: cross product of default "up" direction and the north vector.
    /// This axis is perpendicular to both, giving the shortest-arc rotation.
    private var rotationAxis: (x: CGFloat, y: CGFloat, z: CGFloat) {
        // Cross product of (0,-1,0) × (nx,-ny,nz) in SwiftUI coords = (-nz, 0, nx)
        let axisX = -nz
        let axisZ = nx
        let length = sqrt(axisX * axisX + axisZ * axisZ)

        if length < 0.001 {
            // North is nearly straight up or down on screen — pick z-axis
            return ny > 0 ? (0, 0, 1) : (0, 0, 1)
        }
        return (CGFloat(axisX / length), 0, CGFloat(axisZ / length))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            compassDial
                .frame(width: 280, height: 280)
                .rotation3DEffect(
                    .radians(rotationAngle),
                    axis: rotationAxis,
                    perspective: 0.4
                )

            headingLabel
        }
        .navigationTitle("Compass")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear { locationManager.start() }
        .onDisappear { locationManager.stop() }
    }

    // MARK: - Compass Dial

    private var compassDial: some View {
        ZStack {
            // Outer ring
            Circle()
                .stroke(Color.white.opacity(0.3), lineWidth: 2)

            // Tick marks
            ForEach(0..<72, id: \.self) { tick in
                let angle = Double(tick) * 5.0
                let isMajor = tick % 9 == 0  // every 45°
                let isCardinal = tick % 18 == 0  // every 90°

                Rectangle()
                    .fill(isCardinal ? Color.white : Color.white.opacity(isMajor ? 0.6 : 0.25))
                    .frame(width: isCardinal ? 2 : 1, height: isCardinal ? 16 : (isMajor ? 10 : 6))
                    .offset(y: -130)
                    .rotationEffect(.degrees(angle))
            }

            // Cardinal labels
            cardinalLabel("N", angle: 0, color: .red)
            cardinalLabel("E", angle: 90, color: .white.opacity(0.7))
            cardinalLabel("S", angle: 180, color: .white.opacity(0.7))
            cardinalLabel("W", angle: 270, color: .white.opacity(0.7))

            // Compass needle
            needle
        }
    }

    private func cardinalLabel(_ text: String, angle: Double, color: Color) -> some View {
        Text(text)
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(color)
            .offset(y: -105)
            .rotationEffect(.degrees(angle))
    }

    private var needle: some View {
        ZStack {
            // North half (red)
            NeedleHalf()
                .fill(Color.red)
                .frame(width: 24, height: 80)
                .offset(y: -40)

            // South half (white/gray)
            NeedleHalf()
                .fill(Color.white.opacity(0.5))
                .frame(width: 24, height: 80)
                .rotationEffect(.degrees(180))
                .offset(y: 40)

            // Center dot
            Circle()
                .fill(Color.white)
                .frame(width: 10, height: 10)
        }
    }

    // MARK: - Heading Label

    private var headingLabel: some View {
        VStack {
            Spacer()

            VStack(spacing: 4) {
                Text(String(format: "%.0f°", locationManager.trueHeading))
                    .font(.system(size: 48, weight: .light, design: .rounded))
                    .foregroundStyle(.white)

                Text(cardinalDirection(locationManager.trueHeading))
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.bottom, 80)
        }
    }

    private func cardinalDirection(_ degrees: Double) -> String {
        guard degrees >= 0 else { return "—" }
        let directions = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
                          "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        let index = Int(round(degrees / 22.5)) % 16
        return directions[index]
    }
}

// MARK: - Needle Shape

struct NeedleHalf: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: 0))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    NavigationStack {
        CompassView()
    }
}
