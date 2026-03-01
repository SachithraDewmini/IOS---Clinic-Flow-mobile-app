//
//  NavigationViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Navigation Guide View
struct NavigationGuideView: View {
    @Environment(\.dismiss) var dismiss
    @State private var currentStep = 0

    let steps = [
        "Start at Main Lobby",
        "Turn right towards Building B corridor",
        "Take elevator to 2nd Floor",
        "Room 203 on your left",
    ]

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Navigation", onBack: { dismiss() })

                CFCard {
                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                        Text("Navigating to")
                            .font(CFFont.regular(13))
                            .foregroundColor(.cfTextSecondary)
                        Text("General OPD - Room 203")
                            .font(CFFont.semibold(16))
                            .foregroundColor(.white)

                        HStack(spacing: CFSpacing.xl) {
                            VStack {
                                Text("2 min").font(CFFont.bold(22)).foregroundColor(.white)
                                Text("Estimated time").font(CFFont.regular(11)).foregroundColor(.cfTextSecondary)
                            }
                            VStack {
                                Text("150 m").font(CFFont.bold(22)).foregroundColor(.white)
                                Text("Distance").font(CFFont.regular(11)).foregroundColor(.cfTextSecondary)
                            }
                        }
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                // Map placeholder
                ZStack {
                    Color.cfCardBG
                    VStack {
                        Image(systemName: "map.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.cfDivider)
                        Text("Indoor Map")
                            .font(CFFont.medium(15))
                            .foregroundColor(.cfTextSecondary)
                    }
                    VStack {
                        Spacer()
                        HStack {
                            Circle()
                                .fill(Color.cfAccent)
                                .frame(width: 16, height: 16)
                                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                            Text("You are here - Main Lobby")
                                .font(CFFont.medium(12))
                                .foregroundColor(.cfAccentLight)
                            Spacer()
                        }
                        .padding()
                    }
                }
                .frame(height: 200)
                .cornerRadius(CFRadius.lg)
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                CFCard {
                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                        Text("• Current Step")
                            .font(CFFont.semibold(14))
                            .foregroundColor(.cfGreen)

                        ForEach(steps.indices, id: \.self) { idx in
                            HStack(spacing: CFSpacing.sm) {
                                Circle()
                                    .fill(idx <= currentStep ? Color.cfAccent : Color.cfDivider)
                                    .frame(width: 8, height: 8)
                                Text(steps[idx])
                                    .font(CFFont.regular(14))
                                    .foregroundColor(idx == currentStep ? .white : .cfTextSecondary)
                            }
                        }
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                Spacer()

                CFPrimaryButton("End Navigation") { dismiss() }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 48)
            }
        }
    }
}

// MARK: - Clinic Map View
struct ClinicMapView: View {
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""

    let quickNav = [
        ("General OPD", "cross.circle.fill", Color.cfAccent),
        ("Laboratory",  "flask.fill",         Color.cfTeal),
        ("Pharmacy",    "pills.fill",          Color.cfGreen),
        ("Emergency",   "cross.fill",          Color.cfRed),
    ]

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Clinic Map", onBack: { dismiss() })

                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.cfTextSecondary)
                    TextField("Search departments, rooms...", text: $searchText)
                        .font(CFFont.regular(15))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, CFSpacing.md)
                .frame(height: 48)
                .background(Color.cfDivider)
                .cornerRadius(CFRadius.md)
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, CFSpacing.md)

                ZStack {
                    Color.cfCardBG
                    Image(systemName: "map.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.cfDivider)
                    VStack {
                        Spacer()
                        HStack {
                            VStack(spacing: 2) {
                                Image(systemName: "location.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.cfAccent)
                                Text("You are here\nMain Lobby")
                                    .font(CFFont.regular(10))
                                    .foregroundColor(.cfTextSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(CFSpacing.sm)
                            .background(Color.cfCardBG)
                            .cornerRadius(CFRadius.sm)
                            Spacer()
                        }
                        .padding()
                    }
                }
                .frame(height: 250)
                .cornerRadius(CFRadius.lg)
                .padding(.horizontal, CFSpacing.md)

                Text("Quick Navigation")
                    .font(CFFont.semibold(15))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: CFSpacing.sm) {
                    ForEach(quickNav, id: \.0) { item in
                        VStack(spacing: 6) {
                            Image(systemName: item.1)
                                .font(.system(size: 20))
                                .foregroundColor(item.2)
                                .frame(width: 44, height: 44)
                                .background(item.2.opacity(0.15))
                                .cornerRadius(CFRadius.sm)
                            Text(item.0)
                                .font(CFFont.regular(11))
                                .foregroundColor(.cfTextSecondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.sm)

                Spacer()
            }
        }
    }
}

// MARK: - Notifications View
struct NotificationsView: View {
    @Environment(\.dismiss) var dismiss
    let notifications = SampleData.notifications

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Image(systemName: "line.3.horizontal")
                        .foregroundColor(.white)
                        .padding()
                }

                Text("Notifications")
                    .font(CFFont.bold(22))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom, CFSpacing.md)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.sm) {
                        ForEach(notifications) { notif in
                            NotificationRow(notification: notif)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 32)
                }
            }
        }
    }
}

struct NotificationRow: View {
    let notification: CFNotification

    var bgColor: Color {
        switch notification.type {
        case .doctorRunningLate:         return Color.cfOrange.opacity(0.15)
        case .yourTurnSoon:              return Color.cfGreen.opacity(0.15)
        case .labResultsReady:           return Color.cfAccent.opacity(0.15)
        case .appointmentReminder:       return Color.cfTeal.opacity(0.15)
        case .prescriptionReady:         return Color.cfAccentLight.opacity(0.15)
        case .doctorRequestedLabTests:   return Color.cfOrange.opacity(0.15)
        }
    }

    var iconColor: Color {
        switch notification.type {
        case .doctorRunningLate:         return .cfOrange
        case .yourTurnSoon:              return .cfGreen
        case .labResultsReady:           return .cfAccentLight
        case .appointmentReminder:       return .cfTeal
        case .prescriptionReady:         return .cfAccentLight
        case .doctorRequestedLabTests:   return .cfOrange
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: CFSpacing.md) {
            Circle()
                .fill(iconColor.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: "bell.fill")
                        .font(.system(size: 16))
                        .foregroundColor(iconColor)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(CFFont.semibold(14))
                    .foregroundColor(.white)
                Text(notification.message)
                    .font(CFFont.regular(13))
                    .foregroundColor(.cfTextSecondary)
                    .lineLimit(2)
                if !notification.time.isEmpty {
                    Text(notification.time)
                        .font(CFFont.regular(11))
                        .foregroundColor(.cfTextSecondary)
                }
            }

            Spacer()

            if !notification.isRead {
                Circle().fill(Color.cfAccent).frame(width: 8, height: 8).padding(.top, 4)
            }
        }
        .padding(CFSpacing.md)
        .background(bgColor)
        .cornerRadius(CFRadius.md)
    }
}

// MARK: - Visit Progress View
struct VisitProgressView: View {
    @Environment(\.dismiss) var dismiss
    let steps = SampleData.visitSteps

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Visit Progress", onBack: { dismiss() })

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(steps.indices, id: \.self) { idx in
                            HStack(alignment: .top, spacing: CFSpacing.md) {
                                VStack(spacing: 0) {
                                    Circle()
                                        .fill(stepColor(steps[idx].status))
                                        .frame(width: 16, height: 16)
                                    if idx < steps.count - 1 {
                                        Rectangle()
                                            .fill(Color.cfDivider)
                                            .frame(width: 2)
                                            .frame(maxHeight: .infinity)
                                    }
                                }
                                .frame(width: 16)

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(steps[idx].title)
                                            .font(CFFont.semibold(15))
                                            .foregroundColor(.white)
                                        Spacer()
                                        if let time = steps[idx].time {
                                            Text(time)
                                                .font(CFFont.regular(12))
                                                .foregroundColor(.cfTextSecondary)
                                        }
                                    }
                                    if let detail = steps[idx].detail {
                                        Text(detail)
                                            .font(CFFont.regular(13))
                                            .foregroundColor(stepColor(steps[idx].status))
                                    } else if steps[idx].status == .pending {
                                        Text("Pending")
                                            .font(CFFont.regular(13))
                                            .foregroundColor(.cfTextSecondary)
                                    }
                                }
                                .padding(.bottom, CFSpacing.lg)
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.md)
                }
            }
        }
    }

    func stepColor(_ status: StepStatus) -> Color {
        switch status {
        case .completed:  return .cfGreen
        case .inProgress: return .cfAccentLight
        case .pending:    return .cfTextSecondary
        }
    }
}

