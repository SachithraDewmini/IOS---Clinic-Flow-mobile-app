//
//  HomeView.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @State private var showNotifications  = false
    @State private var showAppointments   = false
    @State private var showMedicleRecords = false
    @State private var showClinicMap      = false
    @State private var showServiceSelect  = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.cfPrimaryGradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // ── Top Bar ──────────────────────────────────
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Good Morning")
                                    .font(CFFont.regular(14))
                                    .foregroundColor(.cfTextSecondary)
                                Text(authVM.currentUser.fullName)
                                    .font(CFFont.bold(22))
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            Button { showNotifications = true } label: {
                                ZStack(alignment: .topTrailing) {
                                    Image(systemName: "bell.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.white)
                                        .frame(width: 44, height: 44)
                                        .background(Color.cfDivider)
                                        .clipShape(Circle())
                                    Circle()
                                        .fill(Color.cfRed)
                                        .frame(width: 10, height: 10)
                                        .offset(x: 2, y: -2)
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, 60)

                        // ── Search Bar ───────────────────────────────
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.cfTextSecondary)
                            Text("Search Services, doctors...")
                                .font(CFFont.regular(15))
                                .foregroundColor(.cfTextSecondary)
                            Spacer()
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .frame(height: 48)
                        .background(Color.cfDivider)
                        .cornerRadius(CFRadius.md)
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, CFSpacing.md)

                        // ── Quick Actions ────────────────────────────
                        VStack(alignment: .leading, spacing: CFSpacing.md) {
                            Text("Quick Actions")
                                .font(CFFont.semibold(16))
                                .foregroundColor(.white)
                                .padding(.horizontal, CFSpacing.md)

                            HStack(spacing: CFSpacing.md) {
                                QuickActionButton(icon: "calendar",    title: "Appointments") { showAppointments = true }
                                QuickActionButton(icon: "folder.fill", title: "Records")      { showMedicleRecords = true }
                                QuickActionButton(icon: "map.fill",    title: "Clinic Maps")  { showClinicMap = true }
                            }
                            .padding(.horizontal, CFSpacing.md)
                        }
                        .padding(.top, CFSpacing.lg)

                        // ── Upcoming Appointments ────────────────────
                        VStack(alignment: .leading, spacing: CFSpacing.md) {
                            Text("Upcoming")
                                .font(CFFont.semibold(16))
                                .foregroundColor(.white)
                                .padding(.horizontal, CFSpacing.md)

                            if homeVM.upcomingAppointments.isEmpty {
                                CFCard {
                                    EmptyStateView(icon: "calendar.badge.plus",
                                                   title: "No Appointments",
                                                   message: "Book your first appointment")
                                }
                                .padding(.horizontal, CFSpacing.md)
                            } else {
                                ForEach(homeVM.upcomingAppointments) { appt in
                                    UpcomingAppointmentCard(appointment: appt)
                                        .padding(.horizontal, CFSpacing.md)
                                }
                            }
                        }
                        .padding(.top, CFSpacing.lg)
                        .padding(.bottom, 100)
                    }
                }
            }
            .sheet(isPresented: $showNotifications) { NotificationsView() }
            .navigationDestination(isPresented: $showAppointments)   { AppointmentsListView().environmentObject(appointmentVM).environmentObject(appState) }
            .navigationDestination(isPresented: $showMedicleRecords) { MedicleRecordsView() }
            .navigationDestination(isPresented: $showClinicMap)      { ClinicMapView()      }
            .navigationDestination(isPresented: $showServiceSelect)  { ServiceSelectionView() }
        }
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: CFSpacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.cfAccent)
                    .cornerRadius(CFRadius.md)

                Text(title)
                    .font(CFFont.medium(12))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Upcoming Appointment Card
struct UpcomingAppointmentCard: View {
    let appointment: Appointment

    var body: some View {
        CFCard {
            VStack(spacing: 0) {
                HStack {
                    DoctorAvatar(initials: appointment.doctor.initials,
                                 color: appointment.doctor.initialsColor,
                                 size: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(appointment.doctor.name)
                            .font(CFFont.semibold(15))
                            .foregroundColor(.white)
                        Text(appointment.doctor.specialty)
                            .font(CFFont.regular(13))
                            .foregroundColor(.cfTextSecondary)
                    }
                    Spacer()
                    StatusBadge(text: appointment.status.rawValue, color: .cfAccentLight)
                }

                Divider()
                    .background(Color.cfDivider)
                    .padding(.vertical, CFSpacing.md)

                HStack {
                    Label(appointment.date.formatted(date: .abbreviated, time: .omitted),
                          systemImage: "calendar")
                    Spacer()
                    Label(appointment.time, systemImage: "clock")
                    Spacer()
                    Label(appointment.room, systemImage: "door.left.hand.open")
                }
                .font(CFFont.regular(13))
                .foregroundColor(.cfTextSecondary)
            }
        }
    }
}
