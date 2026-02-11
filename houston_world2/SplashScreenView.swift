//
//  SplashScreenView.swift
//  houston_world2
//
//  Created by Adam Socki on 2/10/26.
//

import SwiftUI

struct SplashScreenView: View {
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var titleOffset: CGFloat = 20
    @State private var ringRotation: Double = 0
    @State private var ringScale: CGFloat = 0.8
    @State private var ringOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.1, green: 0.08, blue: 0.25),
                    Color(red: 0.05, green: 0.05, blue: 0.15)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                ZStack {
                    // Outer rotating ring
                    Circle()
                        .strokeBorder(
                            AngularGradient(
                                colors: [
                                    .blue.opacity(0.6),
                                    .cyan.opacity(0.3),
                                    .purple.opacity(0.6),
                                    .blue.opacity(0.6)
                                ],
                                center: .center
                            ),
                            lineWidth: 3
                        )
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(ringRotation))
                        .scaleEffect(ringScale)
                        .opacity(ringOpacity)

                    // Inner glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    .cyan.opacity(0.15),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 70
                            )
                        )
                        .frame(width: 140, height: 140)
                        .opacity(logoOpacity)

                    // Globe icon
                    Image(systemName: "globe.americas.fill")
                        .font(.system(size: 64, weight: .thin))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.cyan, .blue],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)
                }

                // App title
                VStack(spacing: 8) {
                    Text("Houston")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .white.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .opacity(titleOpacity)
                        .offset(y: titleOffset)

                    Text("World 2")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundStyle(.cyan.opacity(0.7))
                        .opacity(subtitleOpacity)
                        .offset(y: titleOffset)
                }

                Spacer()

                // Bottom loading indicator
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { index in
                        LoadingDot(delay: Double(index) * 0.2)
                    }
                }
                .opacity(subtitleOpacity)
                .padding(.bottom, 60)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                logoOpacity = 1
                logoScale = 1.0
            }

            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                ringOpacity = 1
                ringScale = 1.0
            }

            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                ringRotation = 360
            }

            withAnimation(.easeOut(duration: 0.7).delay(0.4)) {
                titleOpacity = 1
                titleOffset = 0
            }

            withAnimation(.easeOut(duration: 0.6).delay(0.7)) {
                subtitleOpacity = 1
            }
        }
    }
}

private struct LoadingDot: View {
    let delay: Double
    @State private var opacity: Double = 0.3

    var body: some View {
        Circle()
            .fill(.cyan.opacity(opacity))
            .frame(width: 8, height: 8)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 0.6)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    opacity = 1.0
                }
            }
    }
}

#Preview {
    SplashScreenView()
}
