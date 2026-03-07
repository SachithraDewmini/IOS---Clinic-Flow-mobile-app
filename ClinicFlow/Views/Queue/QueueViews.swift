//
//  QueueViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Queue Status View
struct QueueStatusView: View {
    let token = SampleData.queueToken
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var showNotifications  = false
    @State private var showClinicMap      = false
    @State private var showCancelConfirm  = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // ── Top Bar ──────────────────────────────────
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Color.cfDivider)
                                .clipShape(Circle())
                        }
                        Spacer()
                        Text("Queue Status")
                            .font(CFFont.bold(20))
                            .foregroundColor(.white)
                        Spacer()
                        Button { showNotifications = true } label: {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: "bell.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color.cfDivider)
                                    .clipShape(Circle())
                                Circle().fill(Color.cfRed)
                                    .frame(width: 10, height: 10)
                                    .offset(x: 2, y: -2)
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, 60)

                    // ── Token Card ────────────────────────────────
                    CFCard {
                        VStack(spacing: CFSpacing.sm) {
                            Text("Your Token Number")
                                .font(CFFont.medium(13))
                                .foregroundColor(.cfTextSecondary)
                            Text(token.tokenNumber)
                                .font(.system(size: 64, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            HStack {
                                QueueStatView(value: "0\(token.aheadCount)", label: "Ahead")
                                Divider().background(Color.cfDivider).frame(height: 30)
                                QueueStatView(value: "~\(token.minWait)",    label: "Min Wait")
                                Divider().background(Color.cfDivider).frame(height: 30)
                                QueueStatView(value: token.serving,          label: "Serving")
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.lg)

                    // ── Service Info ──────────────────────────────
                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                        Text(token.service)
                            .font(CFFont.semibold(15)).foregroundColor(.cfAccentLight)
                        Text("\(token.aheadCount) People ahead of you")
                            .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 14)).foregroundColor(.cfAccentLight)
                            Text("Doctor is running 10 minutes late")
                                .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                            Spacer()
                        }
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Color.cfAccent.opacity(0.1))
                        .cornerRadius(CFRadius.md)
                        .overlay(RoundedRectangle(cornerRadius: CFRadius.md)
                            .stroke(Color.cfAccentLight.opacity(0.3), lineWidth: 1))
                    }
                    .padding(CFSpacing.md)
                    .background(Color.cfCardBG)
                    .cornerRadius(CFRadius.lg)
                    .overlay(RoundedRectangle(cornerRadius: CFRadius.lg)
                        .stroke(Color.cfDivider, lineWidth: 1))
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)

                    // ── Queue Timeline ────────────────────────────
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Queue Timeline")
                            .font(CFFont.semibold(15)).foregroundColor(.cfAccentLight)
                            .padding(.bottom, CFSpacing.md)
                        ForEach(queueTimeline, id: \.0) { item in
                            QueueTimelineRow(range: item.0, status: item.1, isYou: item.2)
                        }
                    }
                    .padding(CFSpacing.md)
                    .background(Color.cfCardBG)
                    .cornerRadius(CFRadius.lg)
                    .overlay(RoundedRectangle(cornerRadius: CFRadius.lg)
                        .stroke(Color.cfDivider, lineWidth: 1))
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)

                    // ── Buttons ───────────────────────────────────
                    VStack(spacing: CFSpacing.md) {
                        CFPrimaryButton("View Department Map") { showClinicMap = true }
                        CFPrimaryButton("Cancel Check-in", style: .destructive) { showCancelConfirm = true }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.lg)
                    .padding(.bottom, 100)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $showClinicMap) { ClinicMapView() }
        .sheet(isPresented: $showNotifications) {
            NotificationsView().environmentObject(appState)
        }
        .confirmationDialog("Cancel Check-in", isPresented: $showCancelConfirm, titleVisibility: .visible) {
            Button("Yes, Cancel Check-in", role: .destructive) {
                appState.selectedTab = 1
            }
            Button("Keep My Place", role: .cancel) {}
        } message: {
            Text("Are you sure? You will lose your place in the queue.")
        }
    }

    let queueTimeline: [(String, QueueTimelineStatus, Bool)] = [
        ("A35-A37", .completed,  false),
        ("A38",     .inProgress, false),
        ("A39-A41", .waiting,    false),
        ("A42 (You)",.next,      true),
    ]
}

enum QueueTimelineStatus { case completed, inProgress, waiting, next }

struct QueueTimelineRow: View {
    let range: String
    let status: QueueTimelineStatus
    let isYou: Bool

    var statusText: String {
        switch status {
        case .completed:  return "Completed"
        case .inProgress: return "In Progress"
        case .waiting:    return "Waiting"
        case .next:       return "Your turn next"
        }
    }

    var statusColor: Color {
        switch status {
        case .completed:  return .cfTextSecondary
        case .inProgress: return .cfAccentLight
        case .waiting:    return .cfTextSecondary
        case .next:       return .cfGreen
        }
    }

    var body: some View {
        HStack {
            Text(range)
                .font(CFFont.medium(14))
                .foregroundColor(isYou ? .white : .cfTextSecondary)
            Spacer()
            Text(statusText)
                .font(CFFont.regular(13))
                .foregroundColor(statusColor)
        }
        .padding(.vertical, 8)
    }
}

struct QueueStatView: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(CFFont.bold(20))
                .foregroundColor(.white)
            Text(label)
                .font(CFFont.regular(12))
                .foregroundColor(.cfTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Your Turn Alert View
struct YourTurnAlertView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            // Light blue-grey background matching screenshot
            Color(hex: "#EBF0FF").ignoresSafeArea()

            VStack(spacing: 0) {
                // ── Nav Bar ──────────────────────────────────────
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(Color(hex: "#1A2B6D"))
                            .frame(width: 40, height: 40)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
                    }
                    Spacer()
                    // Bell with badge (no title — matches screenshot)
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Color(hex: "#2D5BE3"))
                            .clipShape(Circle())
                        Circle().fill(Color.cfRed)
                            .frame(width: 10, height: 10)
                            .offset(x: 2, y: -2)
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, 60)

                // ── Blue Card ─────────────────────────────────────
                VStack(spacing: 0) {
                    // Title
                    Text("Queue Status")
                        .font(CFFont.bold(22))
                        .foregroundColor(.white)
                        .padding(.top, CFSpacing.lg)
                        .padding(.bottom, CFSpacing.lg)

                    // Clock icon with rings
                    ZStack {
                        Circle()
                            .stroke(Color.cfAccentLight.opacity(0.4), lineWidth: 5)
                            .frame(width: 112, height: 112)
                        Circle()
                            .stroke(Color.cfAccentLight, lineWidth: 3)
                            .frame(width: 82, height: 82)
                        Image(systemName: "clock.fill")
                            .font(.system(size: 38))
                            .foregroundColor(.cfAccentLight)
                    }
                    .padding(.bottom, CFSpacing.lg)

                    // Heading
                    Text("Your Turn is Next!")
                        .font(CFFont.bold(22))
                        .foregroundColor(.white)
                        .padding(.bottom, 6)

                    Text("Please proceed to the consultation room")
                        .font(CFFont.regular(14))
                        .foregroundColor(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, CFSpacing.lg)
                        .padding(.bottom, CFSpacing.lg)

                    // Token box
                    VStack(spacing: 6) {
                        Text("Your Token Number")
                            .font(CFFont.medium(13))
                            .foregroundColor(.white.opacity(0.7))
                        Text("A42")
                            .font(.system(size: 54, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CFSpacing.lg)
                    .background(Color.white.opacity(0.12))
                    .cornerRadius(CFRadius.lg)
                    .padding(.horizontal, CFSpacing.lg)
                    .padding(.bottom, CFSpacing.xl)
                }
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#2D5BE3"), Color(hex: "#1A2B6D")],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(CFRadius.xl)
                .shadow(color: Color(hex: "#2D5BE3").opacity(0.35), radius: 18, x: 0, y: 8)
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.lg)

                // ── Room & Doctor Info ────────────────────────────
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 10) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "#2D5BE3"))
                        Text("Room 203  -  General OPD")
                            .font(CFFont.semibold(15))
                            .foregroundColor(Color(hex: "#1A2B6D"))
                        Spacer()
                    }
                    Text("Dr. Sarah John is ready to see you")
                        .font(CFFont.regular(13))
                        .foregroundColor(Color(hex: "#2D5BE3"))
                        .padding(.leading, 26)
                }
                .padding(CFSpacing.md)
                .background(Color.white)
                .cornerRadius(CFRadius.lg)
                .overlay(
                    RoundedRectangle(cornerRadius: CFRadius.lg)
                        .stroke(Color(hex: "#2D5BE3").opacity(0.18), lineWidth: 1)
                )
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.lg)

                Spacer()

                // ── Action Buttons ────────────────────────────────
                VStack(spacing: CFSpacing.sm) {
                    // Primary: Get Directions
                    CFPrimaryButton("Get Directions to Room 203") {}

                    // Outline: I Need More Time
                    Button {} label: {
                        Text("I Need More Time")
                            .font(CFFont.semibold(16))
                            .foregroundColor(Color(hex: "#2D5BE3"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white)
                            .cornerRadius(CFRadius.pill)
                            .overlay(
                                RoundedRectangle(cornerRadius: CFRadius.pill)
                                    .stroke(Color(hex: "#2D5BE3"), lineWidth: 1.5)
                            )
                    }
                }
                .padding(.horizontal, CFSpacing.md)

                // ── Info Banner ───────────────────────────────────
                HStack(spacing: 8) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "#2D5BE3"))
                    Text("Please arrive within 5 minutes or your turn may be skipped")
                        .font(CFFont.regular(13))
                        .foregroundColor(Color(hex: "#2D5BE3"))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, CFSpacing.md)
                .padding(.vertical, 14)
                .background(Color(hex: "#2D5BE3").opacity(0.09))
                .cornerRadius(CFRadius.md)
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Arrived View
struct ArrivedView: View {
    var body: some View {
        ZStack {
            Color.cfAccent.ignoresSafeArea()

            VStack(spacing: CFSpacing.xl) {
                Spacer()

                ZStack {
                    Circle().fill(Color.white.opacity(0.15)).frame(width: 140, height: 140)
                    Circle().fill(Color.white.opacity(0.10)).frame(width: 100, height: 100)
                    Image(systemName: "scope")
                        .font(.system(size: 50, weight: .semibold))
                        .foregroundColor(.white)
                }

                Text("You've Arrived!")
                    .font(CFFont.bold(28))
                    .foregroundColor(.white)

                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.cfGreen)
                    Text("Destination Reached")
                        .font(CFFont.semibold(15))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.vertical, CFSpacing.sm)
                .background(Color.white.opacity(0.15))
                .cornerRadius(CFRadius.pill)

                Text("Please check in at the reception desk")
                    .font(CFFont.regular(15))
                    .foregroundColor(.white.opacity(0.8))

                CFCard(isDark: true) {
                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                        Text("Your Appointment")
                            .font(CFFont.semibold(15))
                            .foregroundColor(.white)
                        InfoRow(label: "Token",  value: "A43")
                        InfoRow(label: "Doctor", value: "Dr. Sarah Johnson")
                        InfoRow(label: "Time",   value: "10:00AM")
                    }
                }
                .padding(.horizontal, CFSpacing.md)

                Spacer()

                VStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("Check Queue Status") {}
                        .padding(.horizontal, CFSpacing.md)

                    Button {} label: {
                        Text("Back to Home")
                            .font(CFFont.semibold(15))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.bottom, 48)
            }
        }
    }
}

// MARK: - InfoRow Helper
struct InfoRow: View {
    let label: String
    let value: String
    var labelColor: Color = .cfTextSecondary
    var valueColor: Color = .white

    var body: some View {
        HStack {
            Text(label)
                .font(CFFont.regular(14))
                .foregroundColor(labelColor)
            Spacer()
            Text(value)
                .font(CFFont.medium(14))
                .foregroundColor(valueColor)
        }
    }
}
