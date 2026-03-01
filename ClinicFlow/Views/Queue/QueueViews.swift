//
//  QueueViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Token Generated View
struct TokenGeneratedView: View {
    @State private var showQueueStatus   = false
    @State private var showDepartmentMap = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: CFSpacing.lg) {
                    ZStack {
                        Circle()
                            .fill(Color.cfAccent.opacity(0.2))
                            .frame(width: 120, height: 120)
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.cfAccentLight)
                    }

                    Text("Token Generated")
                        .font(CFFont.bold(24))
                        .foregroundColor(.white)

                    Text("Check-in Successful!")
                        .font(CFFont.semibold(18))
                        .foregroundColor(.cfTextSecondary)

                    Text("You've been added to the queue")
                        .font(CFFont.regular(14))
                        .foregroundColor(.cfTextSecondary)
                }

                VStack(spacing: CFSpacing.sm) {
                    Text("Your Token Number")
                        .font(CFFont.medium(14))
                        .foregroundColor(.cfTextSecondary)

                    Text("A42")
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.vertical, CFSpacing.md)
                        .frame(maxWidth: .infinity)
                        .background(Color.cfDivider)
                        .cornerRadius(CFRadius.lg)
                        .padding(.horizontal, CFSpacing.xl)
                }
                .padding(.top, CFSpacing.xl)

                CFCard {
                    VStack(spacing: CFSpacing.sm) {
                        InfoRow(label: "Service",        value: "General OPD")
                        InfoRow(label: "Check-in Time",  value: "9:15 AM")
                        InfoRow(label: "Est. Wait Time", value: "~15 minutes")
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.lg)

                Spacer()

                VStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("Queue Status")      { showQueueStatus   = true }
                    CFPrimaryButton("Department Map", style: .outline) { showDepartmentMap = true }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
        .navigationDestination(isPresented: $showQueueStatus)   { QueueStatusView() }
        .navigationDestination(isPresented: $showDepartmentMap) { ClinicMapView()   }
    }
}

// MARK: - Queue Status View
struct QueueStatusView: View {
    let token = SampleData.queueToken

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.cfDivider)
                        .clipShape(Circle())
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, 60)

                Text("Queue Status")
                    .font(CFFont.bold(22))
                    .foregroundColor(.white)
                    .padding(.top, CFSpacing.md)

                CFCard {
                    VStack(spacing: CFSpacing.sm) {
                        Text("Your Token Number")
                            .font(CFFont.medium(13))
                            .foregroundColor(.cfTextSecondary)

                        Text(token.tokenNumber)
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        HStack {
                            QueueStatView(value: "\(token.aheadCount)", label: "Ahead")
                            Divider().background(Color.cfDivider).frame(height: 30)
                            QueueStatView(value: "\(token.minWait)",    label: "Min Wait")
                            Divider().background(Color.cfDivider).frame(height: 30)
                            QueueStatView(value: token.serving,         label: "Serving")
                        }

                        HStack(spacing: 4) {
                            Text(token.service)
                                .font(CFFont.medium(13))
                                .foregroundColor(.cfAccentLight)
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundColor(.cfGreen)
                            Text("Doctor is running 10 minutes late")
                                .font(CFFont.regular(12))
                                .foregroundColor(.cfTextSecondary)
                        }
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.lg)

                VStack(alignment: .leading, spacing: 0) {
                    Text("Queue Timeline")
                        .font(CFFont.semibold(15))
                        .foregroundColor(.white)
                        .padding(.bottom, CFSpacing.md)

                    ForEach(queueTimeline, id: \.0) { item in
                        QueueTimelineRow(range: item.0, status: item.1, isYou: item.2)
                    }
                }
                .padding(CFSpacing.md)
                .background(Color.cfCardBG)
                .cornerRadius(CFRadius.lg)
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                Spacer()

                VStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("View Department Map") {}
                    CFPrimaryButton("Cancel Check-in", style: .destructive) {}
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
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
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.cfDivider)
                        .clipShape(Circle())
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, 60)

                Text("Queue Status")
                    .font(CFFont.bold(22))
                    .foregroundColor(.white)
                    .padding(.top, CFSpacing.md)

                CFCard {
                    VStack(spacing: CFSpacing.md) {
                        ZStack {
                            Circle().fill(Color.cfAccent.opacity(0.2)).frame(width: 80, height: 80)
                            Image(systemName: "clock.fill")
                                .font(.system(size: 36))
                                .foregroundColor(.cfAccentLight)
                        }

                        Text("Your Turn is Next!")
                            .font(CFFont.bold(20))
                            .foregroundColor(.white)

                        Text("Please proceed to the consultation room")
                            .font(CFFont.regular(14))
                            .foregroundColor(.cfTextSecondary)
                            .multilineTextAlignment(.center)

                        VStack(spacing: 4) {
                            Text("Your Token Number")
                                .font(CFFont.medium(13))
                                .foregroundColor(.cfTextSecondary)
                            Text("A42")
                                .font(.system(size: 56, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }

                        VStack(alignment: .leading, spacing: CFSpacing.sm) {
                            HStack {
                                Image(systemName: "location.fill").foregroundColor(.cfAccentLight)
                                Text("Room 203 - General OPD")
                                    .font(CFFont.medium(14))
                                    .foregroundColor(.white)
                            }
                            HStack {
                                Image(systemName: "person.fill").foregroundColor(.cfAccentLight)
                                Text("Dr. Sarah John is ready to see you")
                                    .font(CFFont.regular(13))
                                    .foregroundColor(.cfTextSecondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(CFSpacing.md)
                        .background(Color.cfDivider)
                        .cornerRadius(CFRadius.md)
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.lg)

                HStack {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.cfOrange)
                    Text("Please arrive within 5 minutes or your turn may be skipped")
                        .font(CFFont.regular(13))
                        .foregroundColor(.cfTextSecondary)
                }
                .padding(CFSpacing.md)
                .background(Color.cfOrange.opacity(0.1))
                .cornerRadius(CFRadius.md)
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                Spacer()

                VStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("Get Directions to Room 203") {}
                    CFPrimaryButton("I Need More Time", style: .outline) {}
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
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
