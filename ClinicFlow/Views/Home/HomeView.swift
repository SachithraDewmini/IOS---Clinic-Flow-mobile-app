//
//  HomeView.swift
//  ClinicFlow
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authVM:        AuthViewModel
    @EnvironmentObject var homeVM:        HomeViewModel
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState:      AppState

    @State private var showNotifications  = false
    @State private var showMedicleRecords = false
    @State private var showClinicMap      = false
    @State private var showServiceSelect  = false
    @State private var showAppointments   = false
    @State private var animateHeader      = false
    @State private var animateCards       = false

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good Morning" }
        if h < 17 { return "Good Afternoon" }
        return "Good Evening"
    }

    private var greetingIcon: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "sun.rise.fill" }
        if h < 17 { return "sun.max.fill" }
        return "moon.stars.fill"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // ── Background ──────────────────────────────────────
                Color(hex: "#080F1E").ignoresSafeArea()

                // Ambient glow orbs
                GeometryReader { geo in
                    Circle()
                        .fill(Color(hex: "#1A3A8A").opacity(0.45))
                        .frame(width: 320, height: 320)
                        .blur(radius: 90)
                        .offset(x: -60, y: animateHeader ? -30 : -50)
                    Circle()
                        .fill(Color(hex: "#00C6B8").opacity(0.18))
                        .frame(width: 260, height: 260)
                        .blur(radius: 80)
                        .offset(x: geo.size.width - 100, y: 280)
                    Circle()
                        .fill(Color(hex: "#4B7BFF").opacity(0.12))
                        .frame(width: 200, height: 200)
                        .blur(radius: 70)
                        .offset(x: 60, y: geo.size.height * 0.55)
                }
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 6).repeatForever(autoreverses: true), value: animateHeader)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // ── Header ───────────────────────────────────
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Image(systemName: greetingIcon)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(.cfOrange)
                                    Text(greeting)
                                        .font(CFFont.medium(13))
                                        .foregroundColor(.cfTextSecondary)
                                }
                                Text(authVM.currentUser.fullName)
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            .opacity(animateHeader ? 1 : 0)
                            .offset(y: animateHeader ? 0 : 12)

                            Spacer()

                            Button { showNotifications = true } label: {
                                ZStack(alignment: .topTrailing) {
                                    Circle()
                                        .fill(Color.white.opacity(0.07))
                                        .frame(width: 46, height: 46)
                                        .overlay(
                                            Circle().stroke(Color.white.opacity(0.1), lineWidth: 1)
                                        )
                                    Image(systemName: "bell.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.white)
                                        .frame(width: 46, height: 46)
                                    Circle()
                                        .fill(Color.cfRed)
                                        .frame(width: 11, height: 11)
                                        .overlay(Circle().stroke(Color(hex: "#080F1E"), lineWidth: 2))
                                        .offset(x: 3, y: -3)
                                }
                            }
                            .opacity(animateHeader ? 1 : 0)
                            .offset(y: animateHeader ? 0 : 12)
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, 64)
                        .padding(.bottom, CFSpacing.md)

                        // ── Search Bar ───────────────────────────────
                        HStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color(hex: "#4B7BFF"))
                            Text("Search services, doctors...")
                                .font(CFFont.regular(15))
                                .foregroundColor(.cfTextSecondary)
                            Spacer()
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 15))
                                .foregroundColor(.cfTextSecondary)
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: CFRadius.xl)
                                .fill(Color.white.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: CFRadius.xl)
                                        .stroke(Color.white.opacity(0.09), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal, CFSpacing.md)
                        .opacity(animateCards ? 1 : 0)
                        .offset(y: animateCards ? 0 : 10)

                        // ── Hero Banner ──────────────────────────────
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: CFRadius.xl)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#1A3BB5"), Color(hex: "#0D2478")],
                                        startPoint: .topLeading, endPoint: .bottomTrailing
                                    )
                                )
                                .overlay(
                                    // Decorative circles
                                    ZStack {
                                        Circle()
                                            .fill(Color.white.opacity(0.06))
                                            .frame(width: 130, height: 130)
                                            .offset(x: 200, y: -30)
                                        Circle()
                                            .fill(Color.white.opacity(0.04))
                                            .frame(width: 90, height: 90)
                                            .offset(x: 240, y: 30)
                                        // top accent line
                                        VStack {
                                            Rectangle()
                                                .fill(
                                                    LinearGradient(
                                                        colors: [Color(hex: "#4B7BFF"), Color.clear],
                                                        startPoint: .leading, endPoint: .trailing
                                                    )
                                                )
                                                .frame(height: 2)
                                                .cornerRadius(1)
                                            Spacer()
                                        }
                                    }
                                )
                                .clipShape(RoundedRectangle(cornerRadius: CFRadius.xl))

                            HStack {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Your health,\nour priority.")
                                        .font(.system(size: 20, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                        .lineSpacing(2)
                                    Text("Book an appointment today")
                                        .font(CFFont.regular(13))
                                        .foregroundColor(Color.white.opacity(0.65))

                                    Button { showServiceSelect = true } label: {
                                        HStack(spacing: 6) {
                                            Text("Book Now")
                                                .font(CFFont.semibold(13))
                                            Image(systemName: "arrow.right")
                                                .font(.system(size: 12, weight: .semibold))
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 9)
                                        .background(
                                            Capsule().fill(Color(hex: "#4B7BFF"))
                                        )
                                    }
                                    .padding(.top, 4)
                                }
                                Spacer()
                                Image(systemName: "cross.case.fill")
                                    .font(.system(size: 52, weight: .thin))
                                    .foregroundColor(Color.white.opacity(0.12))
                                    .padding(.trailing, CFSpacing.md)
                            }
                            .padding(CFSpacing.lg)
                        }
                        .frame(height: 148)
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, CFSpacing.lg)
                        .opacity(animateCards ? 1 : 0)
                        .offset(y: animateCards ? 0 : 16)

                        // ── Quick Actions ────────────────────────────
                        VStack(alignment: .leading, spacing: CFSpacing.md) {
                            HomeSectionHeader(title: "Quick Actions")

                            HStack(spacing: CFSpacing.sm) {
                                QuickActionTile(
                                    icon: "calendar.badge.plus",
                                    title: "Appointments",
                                    subtitle: "Book & manage",
                                    color: Color(hex: "#4B7BFF"),
                                    action: { showAppointments = true }
                                )
                                QuickActionTile(
                                    icon: "doc.text.fill",
                                    title: "Records",
                                    subtitle: "View history",
                                    color: Color(hex: "#00C6B8"),
                                    action: { showMedicleRecords = true }
                                )
                                QuickActionTile(
                                    icon: "map.fill",
                                    title: "Clinic Map",
                                    subtitle: "Find your way",
                                    color: Color(hex: "#FF6B35"),
                                    action: { showClinicMap = true }
                                )
                            }
                            .padding(.horizontal, CFSpacing.md)
                        }
                        .padding(.top, CFSpacing.lg)
                        .opacity(animateCards ? 1 : 0)
                        .offset(y: animateCards ? 0 : 20)

                        // ── Health Stats Strip ───────────────────────
                        HStack(spacing: CFSpacing.sm) {
                            HealthStatPill(icon: "heart.fill",      value: "72",   unit: "bpm",  color: Color(hex: "#E74C3C"))
                            HealthStatPill(icon: "drop.fill",       value: "98",   unit: "%",    color: Color(hex: "#4B7BFF"))
                            HealthStatPill(icon: "waveform.path.ecg", value: "120/80", unit: "mmHg", color: Color(hex: "#2ECC71"))
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, CFSpacing.md)
                        .opacity(animateCards ? 1 : 0)

                        // ── Upcoming Appointments ────────────────────
                        VStack(alignment: .leading, spacing: CFSpacing.md) {
                            HStack {
                                HomeSectionHeader(title: "Upcoming")
                                Spacer()
                                Button { showAppointments = true } label: {
                                    Text("See all")
                                        .font(CFFont.medium(13))
                                        .foregroundColor(Color(hex: "#4B7BFF"))
                                }
                                .padding(.trailing, CFSpacing.md)
                            }

                            if homeVM.upcomingAppointments.isEmpty {
                                EmptyAppointmentCard { showServiceSelect = true }
                                    .padding(.horizontal, CFSpacing.md)
                            } else {
                                ForEach(homeVM.upcomingAppointments) { appt in
                                    UpcomingAppointmentCard(appointment: appt)
                                        .padding(.horizontal, CFSpacing.md)
                                }
                            }
                        }
                        .padding(.top, CFSpacing.lg)
                        .padding(.bottom, 110)
                        .opacity(animateCards ? 1 : 0)
                        .offset(y: animateCards ? 0 : 24)
                    }
                }
            }
            .sheet(isPresented: $showNotifications) { NotificationsView() }
            .navigationDestination(isPresented: $showAppointments) {
                AppointmentsListContent(isStandalone: true)
                    .environmentObject(appointmentVM)
                    .environmentObject(appState)
            }
            .navigationDestination(isPresented: $showMedicleRecords) { MedicleRecordsView() }
            .navigationDestination(isPresented: $showClinicMap)      { ClinicMapView()      }
            .navigationDestination(isPresented: $showServiceSelect)  { ServiceSelectionView() }
            .onAppear {
                withAnimation(.easeOut(duration: 0.6)) { animateHeader = true }
                withAnimation(.easeOut(duration: 0.7).delay(0.15)) { animateCards = true }
            }
        }
    }
}

// MARK: - Section Header
private struct HomeSectionHeader: View {
    let title: String
    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(Color(hex: "#4B7BFF"))
                .frame(width: 3, height: 16)
                .cornerRadius(2)
            Text(title)
                .font(CFFont.semibold(16))
                .foregroundColor(.white)
        }
        .padding(.horizontal, CFSpacing.md)
    }
}

// MARK: - Quick Action Tile (redesigned)
struct QuickActionTile: View {
    let icon:    String
    let title:   String
    let subtitle: String
    let color:   Color
    let action:  () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.18))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(CFFont.semibold(13))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(CFFont.regular(11))
                        .foregroundColor(.cfTextSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(CFSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: CFRadius.lg)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: CFRadius.lg)
                            .stroke(color.opacity(0.25), lineWidth: 1)
                    )
            )
            .scaleEffect(pressed ? 0.95 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.easeInOut(duration: 0.12)) { pressed = true } }
                .onEnded   { _ in withAnimation(.easeInOut(duration: 0.18)) { pressed = false } }
        )
    }
}

// Keep the old QuickActionButton for compatibility
struct QuickActionButton: View {
    let icon: String; let title: String; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: CFSpacing.sm) {
                Image(systemName: icon).font(.system(size: 22)).foregroundColor(.white)
                    .frame(width: 56, height: 56).background(Color.cfAccent).cornerRadius(CFRadius.md)
                Text(title).font(CFFont.medium(12)).foregroundColor(.white).multilineTextAlignment(.center)
            }.frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Health Stat Pill
private struct HealthStatPill: View {
    let icon:  String
    let value: String
    let unit:  String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(color)
            Text(value)
                .font(CFFont.semibold(13))
                .foregroundColor(.white)
            Text(unit)
                .font(CFFont.regular(11))
                .foregroundColor(.cfTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: CFRadius.md)
                .fill(color.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: CFRadius.md).stroke(color.opacity(0.2), lineWidth: 1))
        )
    }
}

// MARK: - Empty Appointment Card
private struct EmptyAppointmentCard: View {
    let action: () -> Void
    var body: some View {
        VStack(spacing: CFSpacing.md) {
            ZStack {
                Circle().fill(Color(hex: "#4B7BFF").opacity(0.12)).frame(width: 64, height: 64)
                Image(systemName: "calendar.badge.plus")
                    .font(.system(size: 26))
                    .foregroundColor(Color(hex: "#4B7BFF"))
            }
            VStack(spacing: 4) {
                Text("No upcoming appointments")
                    .font(CFFont.semibold(15)).foregroundColor(.white)
                Text("Book a visit with your doctor today")
                    .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
            }
            Button(action: action) {
                Text("Book Appointment")
                    .font(CFFont.semibold(14))
                    .foregroundColor(.white)
                    .padding(.horizontal, CFSpacing.lg)
                    .padding(.vertical, 11)
                    .background(Capsule().fill(Color(hex: "#4B7BFF")))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(CFSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: CFRadius.xl)
                .fill(Color.white.opacity(0.04))
                .overlay(RoundedRectangle(cornerRadius: CFRadius.xl).stroke(Color.white.opacity(0.08), lineWidth: 1))
        )
    }
}

// MARK: - Upcoming Appointment Card (redesigned)
struct UpcomingAppointmentCard: View {
    let appointment: Appointment

    var body: some View {
        VStack(spacing: 0) {
            // Top: doctor info
            HStack(spacing: CFSpacing.md) {
                DoctorAvatar(initials: appointment.doctor.initials,
                             color: appointment.doctor.initialsColor, size: 46)

                VStack(alignment: .leading, spacing: 3) {
                    Text(appointment.doctor.name)
                        .font(CFFont.semibold(15))
                        .foregroundColor(.white)
                    Text(appointment.doctor.specialty)
                        .font(CFFont.regular(13))
                        .foregroundColor(.cfTextSecondary)
                }
                Spacer()
                // Status pill
                Text(appointment.status.rawValue)
                    .font(CFFont.semibold(11))
                    .foregroundColor(Color(hex: "#4B7BFF"))
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Capsule().fill(Color(hex: "#4B7BFF").opacity(0.15)))
                    .overlay(Capsule().stroke(Color(hex: "#4B7BFF").opacity(0.3), lineWidth: 1))
            }
            .padding(CFSpacing.md)

            // Divider with gradient
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color.clear, Color.white.opacity(0.08), Color.clear],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(height: 1)

            // Bottom: date/time/room chips
            HStack(spacing: CFSpacing.sm) {
                InfoChip(icon: "calendar",              text: appointment.date.formatted(date: .abbreviated, time: .omitted))
                InfoChip(icon: "clock",                 text: appointment.time)
                InfoChip(icon: "door.left.hand.open",   text: "Rm \(appointment.room)")
            }
            .padding(.horizontal, CFSpacing.md)
            .padding(.vertical, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: CFRadius.xl)
                .fill(Color(hex: "#1A2640"))
                .overlay(
                    RoundedRectangle(cornerRadius: CFRadius.xl)
                        .stroke(Color.white.opacity(0.07), lineWidth: 1)
                )
        )
        // Left accent bar
        .overlay(
            HStack {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(hex: "#4B7BFF"))
                    .frame(width: 3)
                    .padding(.vertical, 16)
                Spacer()
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: CFRadius.xl))
    }
}

private struct InfoChip: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Color(hex: "#4B7BFF"))
            Text(text)
                .font(CFFont.regular(12))
                .foregroundColor(.cfTextSecondary)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: CFRadius.sm).fill(Color.white.opacity(0.05)))
        .frame(maxWidth: .infinity)
    }
}
