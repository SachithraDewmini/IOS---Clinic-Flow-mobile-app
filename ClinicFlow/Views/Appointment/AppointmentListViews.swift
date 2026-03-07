//
//  AppointmentListViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI
import EventKit

// MARK: - Appointments List (standalone tab — owns its own NavigationStack)
struct AppointmentsListView: View {
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack(path: $appState.appointmentsNavigationPath) {
            AppointmentsListContent(isStandalone: false)
                .navigationDestination(isPresented: Binding(
                    get:  { false },
                    set:  { _ in }
                )) { EmptyView() }
        }
    }
}

// MARK: - Appointments List Content (reusable — pushed from Services tab OR used standalone)
struct AppointmentsListContent: View {
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    /// When true the view is pushed inside another NavigationStack (Services tab)
    /// and should show a back button instead of the large title header.
    var isStandalone: Bool = false

    @State private var showBookAppointment    = false
    @State private var selectedAppointment:   Appointment?
    @State private var showCancelConfirm      = false
    @State private var appointmentToCancel:   Appointment?
    @State private var directionsAppointment: Appointment?
    @State private var showDirectionsFromList = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                // ── Header ──────────────────────────────────────────
                if isStandalone {
                    // Back button version (pushed from another stack)
                    HStack(spacing: 12) {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 36, height: 36)
                                .background(Color.white.opacity(0.10))
                                .clipShape(Circle())
                        }
                        Text("My Appointments")
                            .font(CFFont.bold(20)).foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, 60)
                } else {
                    HStack {
                        Text("My Appointments")
                            .font(CFFont.bold(22)).foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, 60)
                }

                // ── Filter tabs ──────────────────────────────────────
                HStack(spacing: 0) {
                    ForEach(AppointmentStatus.allCases, id: \.self) { status in
                        Button { appointmentVM.currentFilter = status } label: {
                            Text(status.rawValue)
                                .font(CFFont.semibold(14))
                                .foregroundColor(appointmentVM.currentFilter == status ? .white : .cfTextSecondary)
                                .padding(.horizontal, CFSpacing.md)
                                .padding(.vertical, 8)
                                .background(appointmentVM.currentFilter == status ? Color.cfAccent : Color.clear)
                                .cornerRadius(CFRadius.pill)
                        }
                    }
                }
                .padding(4)
                .background(Color.cfCardBG)
                .cornerRadius(CFRadius.pill)
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                // ── List or empty ─────────────────────────────────────
                if appointmentVM.filteredAppointments.isEmpty {
                    Spacer()
                    EmptyAppointmentsView(status: appointmentVM.currentFilter)
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: CFSpacing.md) {
                            let grouped = groupedAppointments()
                            ForEach(grouped.keys.sorted(), id: \.self) { monthKey in
                                if let appts = grouped[monthKey] {
                                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                                        Text(monthKey)
                                            .font(CFFont.semibold(13))
                                            .foregroundColor(.cfTextSecondary)
                                            .padding(.horizontal, CFSpacing.md)
                                        ForEach(appts) { appt in
                                            appointmentCardForStatus(appt)
                                                .padding(.horizontal, CFSpacing.md)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.vertical, CFSpacing.md)
                        .padding(.bottom, 100)
                    }
                }
            }

            // ── FAB ───────────────────────────────────────────────────
            if appointmentVM.currentFilter == .upcoming {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button { showBookAppointment = true } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.cfAccent)
                                .clipShape(Circle())
                                .shadow(color: Color.cfAccent.opacity(0.5), radius: 10)
                        }
                        .padding(.trailing, CFSpacing.md)
                        .padding(.bottom, 90)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(item: $selectedAppointment) { appt in
            AppointmentDetailView(appointment: appt)
                .environmentObject(appointmentVM)
        }
        .sheet(isPresented: $showCancelConfirm) {
            if let appt = appointmentToCancel {
                CancelAppointmentView(appointment: appt) {
                    appointmentVM.cancelAppointment(appt)
                    showCancelConfirm = false
                }
            }
        }
        .navigationDestination(isPresented: $showBookAppointment) {
            BookAppointmentView()
                .environmentObject(appointmentVM)
                .environmentObject(appState)
        }
        .navigationDestination(isPresented: $showDirectionsFromList) {
            if let appt = directionsAppointment {
                AppointmentDirectionsView(
                    destination:     appt.location,
                    doctorName:      appt.doctor.name,
                    appointmentTime: appt.time
                )
            }
        }
    }

    @ViewBuilder
    private func appointmentCardForStatus(_ appt: Appointment) -> some View {
        switch appointmentVM.currentFilter {
        case .upcoming:
            AppointmentCard(
                appointment:     appt,
                onTap:           { selectedAppointment = appt },
                onCancel:        { appointmentToCancel = appt; showCancelConfirm = true },
                onDirections:    { directionsAppointment = appt; showDirectionsFromList = true },
                onAddToCalendar: { addToCalendar(appt) }
            )
        case .past:
            PastAppointmentCard(
                appointment: appt,
                onTap:       { selectedAppointment = appt },
                onRebook:    { appointmentVM.selectedDoctor = appt.doctor; showBookAppointment = true }
            )
        case .cancelled:
            CancelledAppointmentCard(
                appointment: appt,
                onTap:       { selectedAppointment = appt },
                onRebook:    { appointmentVM.selectedDoctor = appt.doctor; showBookAppointment = true }
            )
        }
    }

    private func addToCalendar(_ appt: Appointment) {
        guard !appt.isAddedToCalendar else { return }
        let store = EKEventStore()
        let requestAccess: (@escaping (Bool, Error?) -> Void) -> Void = { completion in
            if #available(iOS 17.0, *) {
                store.requestFullAccessToEvents(completion: completion)
            } else {
                store.requestAccess(to: .event, completion: completion)
            }
        }
        requestAccess { granted, _ in
            DispatchQueue.main.async {
                guard granted else { return }
                let event        = EKEvent(eventStore: store)
                event.title      = "Appointment – \(appt.doctor.name)"
                event.notes      = "Token: \(appt.tokenNumber) · \(appt.location)"
                event.location   = appt.location
                event.calendar   = store.defaultCalendarForNewEvents
                let cal          = Calendar.current
                var comps        = cal.dateComponents([.year, .month, .day], from: appt.date)
                let tf           = DateFormatter(); tf.dateFormat = "h:mm a"
                if let parsed = tf.date(from: appt.time) {
                    let tc = cal.dateComponents([.hour, .minute], from: parsed)
                    comps.hour = tc.hour; comps.minute = tc.minute
                } else { comps.hour = 9; comps.minute = 0 }
                event.startDate  = cal.date(from: comps) ?? appt.date
                event.endDate    = event.startDate.addingTimeInterval(30 * 60)
                if (try? store.save(event, span: .thisEvent)) != nil {
                    appointmentVM.markCalendarAdded(appointmentId: appt.id)
                }
            }
        }
    }

    private func groupedAppointments() -> [String: [Appointment]] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd"
        return Dictionary(grouping: appointmentVM.filteredAppointments) { appt in
            formatter.string(from: appt.date)
        }
    }
}

// MARK: - Empty State per Status
struct EmptyAppointmentsView: View {
    let status: AppointmentStatus
    var icon: String {
        switch status {
        case .upcoming:  return "calendar.badge.plus"
        case .past:      return "clock.arrow.circlepath"
        case .cancelled: return "xmark.circle"
        }
    }
    var title: String {
        switch status {
        case .upcoming:  return "No Upcoming Appointments"
        case .past:      return "No Past Appointments"
        case .cancelled: return "No Cancelled Appointments"
        }
    }
    var message: String {
        switch status {
        case .upcoming:  return "Tap + to book your first appointment"
        case .past:      return "Your completed appointments will appear here"
        case .cancelled: return "You haven't cancelled any appointments"
        }
    }
    var body: some View {
        EmptyStateView(icon: icon, title: title, message: message)
    }
}

// MARK: - Upcoming Appointment Card
struct AppointmentCard: View {
    let appointment:     Appointment
    let onTap:           () -> Void
    let onCancel:        () -> Void
    let onDirections:    () -> Void
    let onAddToCalendar: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {

                // ── Top row: doctor + status ──────────────────────
                HStack(spacing: CFSpacing.sm) {
                    DoctorAvatar(initials: appointment.doctor.initials,
                                 color: appointment.doctor.initialsColor, size: 48)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(appointment.doctor.name)
                            .font(CFFont.semibold(15)).foregroundColor(.white)
                        Text(appointment.doctor.specialty)
                            .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill").font(.system(size: 10)).foregroundColor(.cfOrange)
                            Text(String(format: "%.1f", appointment.doctor.rating))
                                .font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                            Text("·").foregroundColor(.cfTextSecondary)
                            Text("\(appointment.doctor.experience) yrs exp")
                                .font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                        }
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 5) {
                        StatusBadge(text: appointment.status.rawValue, color: .cfGreen)
                        // Calendar badge
                        if appointment.isAddedToCalendar {
                            HStack(spacing: 3) {
                                Image(systemName: "calendar.badge.checkmark")
                                    .font(.system(size: 10, weight: .semibold))
                                Text("Saved")
                                    .font(CFFont.medium(10))
                            }
                            .foregroundColor(Color.cfTeal)
                            .padding(.horizontal, 7).padding(.vertical, 3)
                            .background(Color.cfTeal.opacity(0.12))
                            .cornerRadius(CFRadius.pill)
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                }

                Divider().background(Color.cfDivider).padding(.vertical, CFSpacing.sm)

                // ── Info pills ────────────────────────────────────
                HStack {
                    AppointmentInfoPill(icon: "calendar",      text: appointment.date.formatted(date: .abbreviated, time: .omitted))
                    Spacer()
                    AppointmentInfoPill(icon: "clock",         text: appointment.time)
                    Spacer()
                    AppointmentInfoPill(icon: "location.fill", text: "Room \(appointment.room)")
                }

                // ── Payment + token row ───────────────────────────
                HStack {
                    Image(systemName: appointment.paymentStatus == .paid ? "checkmark.circle.fill" : "clock.fill")
                        .font(.system(size: 11))
                        .foregroundColor(appointment.paymentStatus == .paid ? .cfGreen : .cfOrange)
                    Text("Payment: \(appointment.paymentStatus.rawValue)")
                        .font(CFFont.regular(12))
                        .foregroundColor(appointment.paymentStatus == .paid ? .cfGreen : .cfOrange)
                    Spacer()
                    Text("Token: \(appointment.tokenNumber)")
                        .font(CFFont.medium(12)).foregroundColor(.cfAccentLight)
                }
                .padding(.top, CFSpacing.sm)

                // ── Action buttons ────────────────────────────────
                // Row 1: Directions + Cancel
                HStack(spacing: CFSpacing.sm) {
                    Button(action: onDirections) {
                        Label("Directions", systemImage: "map.fill")
                            .font(CFFont.medium(13)).foregroundColor(.cfAccentLight)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(Color.cfAccent.opacity(0.15)).cornerRadius(CFRadius.sm)
                    }
                    Button(action: onCancel) {
                        Label("Cancel", systemImage: "xmark")
                            .font(CFFont.medium(13)).foregroundColor(.cfRed)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(Color.cfRed.opacity(0.12)).cornerRadius(CFRadius.sm)
                    }
                }
                .padding(.top, CFSpacing.sm)

                // Row 2: Add to Calendar (full width)
                Button(action: onAddToCalendar) {
                    HStack(spacing: 6) {
                        Image(systemName: appointment.isAddedToCalendar
                              ? "calendar.badge.checkmark"
                              : "calendar.badge.plus")
                            .font(.system(size: 13, weight: .semibold))
                        Text(appointment.isAddedToCalendar
                             ? "Added to Calendar"
                             : "Add to Calendar")
                            .font(CFFont.medium(13))
                    }
                    .foregroundColor(appointment.isAddedToCalendar
                                     ? Color.cfTeal
                                     : Color.cfAccentLight.opacity(0.85))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        (appointment.isAddedToCalendar ? Color.cfTeal : Color.cfAccentLight)
                            .opacity(0.08)
                    )
                    .cornerRadius(CFRadius.sm)
                    .overlay(
                        RoundedRectangle(cornerRadius: CFRadius.sm)
                            .stroke(
                                (appointment.isAddedToCalendar ? Color.cfTeal : Color.cfAccentLight)
                                    .opacity(0.20),
                                lineWidth: 1
                            )
                    )
                }
                .disabled(appointment.isAddedToCalendar)
                .padding(.top, 6)
            }
            .padding(CFSpacing.md)
            .background(Color.cfCardBG)
            .cornerRadius(CFRadius.lg)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: appointment.isAddedToCalendar)
    }
}

// MARK: - Past Appointment Card
struct PastAppointmentCard: View {
    let appointment: Appointment
    let onTap:    () -> Void
    let onRebook: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: CFSpacing.sm) {
                    DoctorAvatar(initials: appointment.doctor.initials,
                                 color: appointment.doctor.initialsColor, size: 48)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(appointment.doctor.name)
                            .font(CFFont.semibold(15)).foregroundColor(.white)
                        Text(appointment.doctor.specialty)
                            .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill").font(.system(size: 10)).foregroundColor(.cfOrange)
                            Text(String(format: "%.1f", appointment.doctor.rating))
                                .font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                            Text("·").foregroundColor(.cfTextSecondary)
                            Text("\(appointment.doctor.experience) yrs exp")
                                .font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                        }
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 11)).foregroundColor(.cfTeal)
                        Text("Completed").font(CFFont.medium(11)).foregroundColor(.cfTeal)
                    }
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Color.cfTeal.opacity(0.15)).cornerRadius(CFRadius.pill)
                }

                Divider().background(Color.cfDivider).padding(.vertical, CFSpacing.sm)

                HStack {
                    AppointmentInfoPill(icon: "calendar",      text: appointment.date.formatted(date: .abbreviated, time: .omitted))
                    Spacer()
                    AppointmentInfoPill(icon: "clock",         text: appointment.time)
                    Spacer()
                    AppointmentInfoPill(icon: "location.fill", text: "Room \(appointment.room)")
                }

                HStack {
                    Image(systemName: "banknote.fill").font(.system(size: 11)).foregroundColor(.cfGreen)
                    Text("Rs. \(appointment.totalAmount)").font(CFFont.medium(12)).foregroundColor(.cfGreen)
                    Spacer()
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 11)).foregroundColor(.cfGreen)
                    Text("Paid").font(CFFont.regular(12)).foregroundColor(.cfGreen)
                    Spacer()
                    Text("Token: \(appointment.tokenNumber)").font(CFFont.medium(12)).foregroundColor(.cfAccentLight)
                }
                .padding(.top, CFSpacing.sm)

                HStack(spacing: CFSpacing.sm) {
                    Button {} label: {
                        Label("View Records", systemImage: "doc.text.fill")
                            .font(CFFont.medium(13)).foregroundColor(.cfAccentLight)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(Color.cfAccent.opacity(0.15)).cornerRadius(CFRadius.sm)
                    }
                    Button(action: onRebook) {
                        Label("Rebook", systemImage: "arrow.clockwise")
                            .font(CFFont.medium(13)).foregroundColor(.cfTeal)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(Color.cfTeal.opacity(0.12)).cornerRadius(CFRadius.sm)
                    }
                }
                .padding(.top, CFSpacing.sm)
            }
            .padding(CFSpacing.md)
            .background(Color.cfCardBG).cornerRadius(CFRadius.lg)
            .overlay(Rectangle().fill(Color.cfTeal).frame(width: 3).cornerRadius(CFRadius.pill), alignment: .leading)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Cancelled Appointment Card
struct CancelledAppointmentCard: View {
    let appointment: Appointment
    let onTap:    () -> Void
    let onRebook: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: CFSpacing.sm) {
                    DoctorAvatar(initials: appointment.doctor.initials,
                                 color: appointment.doctor.initialsColor, size: 48).opacity(0.65)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(appointment.doctor.name)
                            .font(CFFont.semibold(15)).foregroundColor(.white.opacity(0.75))
                        Text(appointment.doctor.specialty)
                            .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill").font(.system(size: 10)).foregroundColor(.cfOrange.opacity(0.65))
                            Text(String(format: "%.1f", appointment.doctor.rating))
                                .font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                            Text("·").foregroundColor(.cfTextSecondary)
                            Text("\(appointment.doctor.experience) yrs exp")
                                .font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                        }
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle.fill").font(.system(size: 11)).foregroundColor(.cfRed)
                        Text("Cancelled").font(CFFont.medium(11)).foregroundColor(.cfRed)
                    }
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Color.cfRed.opacity(0.15)).cornerRadius(CFRadius.pill)
                }

                Divider().background(Color.cfDivider).padding(.vertical, CFSpacing.sm)

                HStack {
                    AppointmentInfoPill(icon: "calendar",      text: appointment.date.formatted(date: .abbreviated, time: .omitted), dimmed: true)
                    Spacer()
                    AppointmentInfoPill(icon: "clock",         text: appointment.time,           dimmed: true)
                    Spacer()
                    AppointmentInfoPill(icon: "location.fill", text: "Room \(appointment.room)", dimmed: true)
                }

                HStack(spacing: 6) {
                    Image(systemName: "arrow.uturn.left.circle.fill")
                        .font(.system(size: 11))
                        .foregroundColor(appointment.paymentStatus == .refunded ? .cfGreen : .cfOrange)
                    Text(appointment.paymentStatus == .refunded ? "Refund Processed" : "Refund Pending")
                        .font(CFFont.regular(12))
                        .foregroundColor(appointment.paymentStatus == .refunded ? .cfGreen : .cfOrange)
                    Spacer()
                    Text("Token: \(appointment.tokenNumber)")
                        .font(CFFont.medium(12)).foregroundColor(.cfTextSecondary.opacity(0.7))
                }
                .padding(.top, CFSpacing.sm)

                HStack(spacing: CFSpacing.sm) {
                    Button {} label: {
                        Label("View Details", systemImage: "doc.text")
                            .font(CFFont.medium(13)).foregroundColor(.cfTextSecondary)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(Color.cfDivider).cornerRadius(CFRadius.sm)
                    }
                    Button(action: onRebook) {
                        Label("Rebook", systemImage: "arrow.clockwise")
                            .font(CFFont.medium(13)).foregroundColor(.cfAccentLight)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(Color.cfAccent.opacity(0.15)).cornerRadius(CFRadius.sm)
                    }
                }
                .padding(.top, CFSpacing.sm)
            }
            .padding(CFSpacing.md)
            .background(Color.cfCardBG.opacity(0.75)).cornerRadius(CFRadius.lg)
            .overlay(Rectangle().fill(Color.cfRed).frame(width: 3).cornerRadius(CFRadius.pill), alignment: .leading)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Shared Info Pill
struct AppointmentInfoPill: View {
    let icon: String
    let text: String
    var dimmed: Bool = false
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 11))
            Text(text).font(CFFont.regular(12))
        }
        .foregroundColor(dimmed ? .cfTextSecondary.opacity(0.6) : .cfTextSecondary)
    }
}

// MARK: - Appointment Detail View (sheet)
struct AppointmentDetailView: View {
    let appointment: Appointment
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showCancel     = false
    @State private var showDirections = false

    var statusColor: Color {
        switch appointment.status {
        case .upcoming:  return .cfGreen
        case .past:      return .cfTeal
        case .cancelled: return .cfRed
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.cfPrimaryGradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        CFNavBar(title: "Appointment Details", onBack: { dismiss() })

                        VStack(spacing: 4) {
                            Text(appointment.status.rawValue + " Appointment")
                                .font(CFFont.medium(13)).foregroundColor(statusColor)
                            Text(appointment.date.formatted(date: .long, time: .omitted))
                                .font(CFFont.bold(20)).foregroundColor(.white)
                            Text(appointment.time)
                                .font(CFFont.regular(14)).foregroundColor(.cfTextSecondary)
                        }
                        .padding(.top, CFSpacing.md)

                        CFCard {
                            VStack(alignment: .leading, spacing: CFSpacing.md) {
                                Text("Doctor Information").font(CFFont.semibold(15)).foregroundColor(.white)
                                HStack(spacing: CFSpacing.sm) {
                                    DoctorAvatar(initials: appointment.doctor.initials,
                                                 color: appointment.doctor.initialsColor, size: 54)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(appointment.doctor.name).font(CFFont.semibold(15)).foregroundColor(.white)
                                        Text(appointment.doctor.specialty).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                                        HStack(spacing: 4) {
                                            Image(systemName: "star.fill").font(.system(size: 11)).foregroundColor(.cfOrange)
                                            Text(String(format: "%.1f", appointment.doctor.rating))
                                                .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                                            Text("·").foregroundColor(.cfTextSecondary)
                                            Text("\(appointment.doctor.experience) yrs exp")
                                                .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md).padding(.top, CFSpacing.md)

                        CFCard {
                            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                                Text("Location").font(CFFont.semibold(15)).foregroundColor(.white)
                                HStack {
                                    Image(systemName: "location.fill").foregroundColor(.cfAccentLight)
                                    Text(appointment.location).font(CFFont.regular(14)).foregroundColor(.cfTextSecondary)
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md).padding(.top, CFSpacing.md)

                        CFCard {
                            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                                Text("Appointment Details").font(CFFont.semibold(15)).foregroundColor(.white)
                                InfoRow(label: "Date",    value: appointment.date.formatted(date: .abbreviated, time: .omitted))
                                InfoRow(label: "Time",             value: appointment.time)
                                InfoRow(label: "Token Number",     value: appointment.tokenNumber)
                                InfoRow(label: "Status",           value: appointment.status.rawValue, valueColor: statusColor)
                                InfoRow(label: "Consultation Fee", value: "Rs. \(appointment.consultationFee)")
                                InfoRow(label: "Service Charge",   value: "Rs. \(appointment.serviceCharge)")
                                Divider().background(Color.cfDivider)
                                InfoRow(label: "Total Amount",     value: "Rs. \(appointment.totalAmount)", valueColor: .cfAccentLight)
                                InfoRow(label: "Payment Status",   value: appointment.paymentStatus.rawValue,
                                        valueColor: appointment.paymentStatus == .paid ? .cfGreen : .cfOrange)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md).padding(.top, CFSpacing.md)

                        if appointment.status == .upcoming {
                            CFCard {
                                VStack(alignment: .leading, spacing: CFSpacing.sm) {
                                    Text("Cancellation Policy").font(CFFont.semibold(15)).foregroundColor(.white)
                                    PolicyRow(text: "Free cancellation up to 24 hours before")
                                    PolicyRow(text: "50% Refund within 24 hours")
                                    PolicyRow(text: "No refund within 2 hours")
                                }
                            }
                            .padding(.horizontal, CFSpacing.md).padding(.top, CFSpacing.md)
                        }

                        VStack(spacing: CFSpacing.md) {
                            switch appointment.status {
                            case .upcoming:
                                CFPrimaryButton("Get Directions") { showDirections = true }
                                Button { dismiss() } label: {
                                    Text("Add to Calendar").font(CFFont.medium(15)).foregroundColor(.cfTextSecondary)
                                }
                                CFPrimaryButton("Cancel Appointment", style: .destructive) { showCancel = true }
                            case .past:
                                CFPrimaryButton("View Medical Records") {}
                                CFPrimaryButton("Book Again", style: .outline) { dismiss() }
                            case .cancelled:
                                CFPrimaryButton("Book Again") { dismiss() }
                                Button { dismiss() } label: {
                                    Text("Back to Appointments").font(CFFont.medium(15)).foregroundColor(.cfTextSecondary)
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.vertical, CFSpacing.lg)
                    }
                }
            }
            .sheet(isPresented: $showCancel) {
                CancelAppointmentView(appointment: appointment) {
                    appointmentVM.cancelAppointment(appointment)
                    showCancel = false
                    dismiss()
                }
            }
            .navigationDestination(isPresented: $showDirections) {
                AppointmentDirectionsView(
                    destination:     appointment.location,
                    doctorName:      appointment.doctor.name,
                    appointmentTime: appointment.time
                )
            }
        }
    }
}

struct PolicyRow: View {
    let text: String
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "circle.fill").font(.system(size: 5)).foregroundColor(.cfTextSecondary)
            Text(text).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
        }
    }
}

// MARK: - Appointment Directions View
struct AppointmentDirectionsView: View {
    @Environment(\.dismiss) var dismiss

    let destination:     String
    let doctorName:      String
    let appointmentTime: String

    @State private var currentStep = 0
    @State private var navigating  = false

    let steps: [DirectionStep] = [
        DirectionStep(icon: "door.left.hand.open",  instruction: "Enter through Main Entrance",      detail: "Use the automatic sliding doors at the front"),
        DirectionStep(icon: "arrow.right",           instruction: "Turn right at Reception",          detail: "Pass the information desk on your left"),
        DirectionStep(icon: "figure.walk",           instruction: "Walk along Corridor B",            detail: "Follow the blue line on the floor for ~60 m"),
        DirectionStep(icon: "elevator",              instruction: "Take Elevator to Floor 2",         detail: "Elevators are on your right past the pharmacy"),
        DirectionStep(icon: "arrow.left",            instruction: "Turn left out of the elevator",   detail: "Walk past the nursing station"),
        DirectionStep(icon: "mappin.circle.fill",    instruction: "Arrive at Room 203",               detail: "Your destination is on the right-hand side"),
    ]

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Get Directions", onBack: { dismiss() })

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {

                        // Destination summary card
                        CFCard {
                            HStack(spacing: CFSpacing.md) {
                                ZStack {
                                    Circle().fill(Color.cfAccent.opacity(0.2)).frame(width: 48, height: 48)
                                    Image(systemName: "mappin.circle.fill")
                                        .font(.system(size: 24)).foregroundColor(.cfAccentLight)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Navigating to").font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                                    Text(destination).font(CFFont.semibold(15)).foregroundColor(.white)
                                    Text(doctorName + " · " + appointmentTime)
                                        .font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                                }
                                Spacer()
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)

                        // Stats row
                        HStack(spacing: 0) {
                            DirectionStatView(value: "~3",  unit: "min", label: "Walk time", icon: "figure.walk", color: .cfAccentLight)
                            Divider().background(Color.cfDivider).frame(height: 40)
                            DirectionStatView(value: "180", unit: "m",   label: "Distance",  icon: "ruler",       color: .cfTeal)
                            Divider().background(Color.cfDivider).frame(height: 40)
                            DirectionStatView(value: "2",   unit: "fl",  label: "Floors",    icon: "elevator",    color: .cfGreen)
                        }
                        .padding(.vertical, CFSpacing.md)
                        .background(Color.cfCardBG)
                        .cornerRadius(CFRadius.lg)
                        .padding(.horizontal, CFSpacing.md)

                        // Indoor map placeholder
                        ZStack {
                            Color.cfCardBG.cornerRadius(CFRadius.lg)
                            VStack(spacing: 6) {
                                Image(systemName: "map.fill").font(.system(size: 56)).foregroundColor(Color.cfDivider)
                                Text("Indoor Map · Floor 2").font(CFFont.medium(13)).foregroundColor(.cfTextSecondary)
                            }
                            VStack {
                                Spacer()
                                HStack {
                                    HStack(spacing: 6) {
                                        Circle().fill(Color.cfAccent).frame(width: 12, height: 12)
                                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                                        Text("You are here — Main Lobby")
                                            .font(CFFont.medium(11)).foregroundColor(.cfAccentLight)
                                    }
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(Color.cfCardBG.opacity(0.9)).cornerRadius(CFRadius.pill)
                                    Spacer()
                                }
                                .padding(CFSpacing.sm)
                            }
                            VStack {
                                HStack {
                                    Spacer()
                                    HStack(spacing: 6) {
                                        Image(systemName: "mappin.fill").font(.system(size: 11)).foregroundColor(.cfRed)
                                        Text("Room 203").font(CFFont.medium(11)).foregroundColor(.white)
                                    }
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(Color.cfRed.opacity(0.85)).cornerRadius(CFRadius.pill)
                                }
                                .padding(CFSpacing.sm)
                                Spacer()
                            }
                        }
                        .frame(height: 200)
                        .padding(.horizontal, CFSpacing.md)

                        // Step-by-step list
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Step-by-Step Directions")
                                .font(CFFont.semibold(15)).foregroundColor(.white)
                                .padding(.horizontal, CFSpacing.md)
                                .padding(.bottom, CFSpacing.sm)

                            ForEach(steps.indices, id: \.self) { idx in
                                DirectionStepRow(
                                    step:       steps[idx],
                                    stepNumber: idx + 1,
                                    isActive:   navigating && idx == currentStep,
                                    isDone:     navigating && idx < currentStep,
                                    isLast:     idx == steps.count - 1
                                )
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)

                        // On-arrival info
                        CFCard {
                            HStack(spacing: CFSpacing.md) {
                                Image(systemName: "info.circle.fill")
                                    .foregroundColor(.cfTeal).font(.system(size: 20))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("On Arrival").font(CFFont.semibold(14)).foregroundColor(.white)
                                    Text("Check in at the nurses' station outside Room 203 and show your token number.")
                                        .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.bottom, CFSpacing.xl)
                    }
                    .padding(.top, CFSpacing.md)
                }

                // Navigation controls
                VStack(spacing: CFSpacing.sm) {
                    if !navigating {
                        CFPrimaryButton("Start Navigation") {
                            navigating = true
                        }
                    } else if currentStep < steps.count - 1 {
                        CFPrimaryButton("Next Step →") {
                            withAnimation { currentStep += 1 }
                        }
                        if currentStep > 0 {
                            Button {
                                withAnimation { currentStep -= 1 }
                            } label: {
                                Text("← Previous Step")
                                    .font(CFFont.medium(14)).foregroundColor(.cfTextSecondary)
                            }
                        }
                    } else {
                        CFPrimaryButton("You've Arrived! 🎉") { dismiss() }
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
                .padding(.top, CFSpacing.sm)
                .background(LinearGradient.cfPrimaryGradient)
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Direction Models
struct DirectionStep {
    let icon:        String
    let instruction: String
    let detail:      String
}

struct DirectionStepRow: View {
    let step:       DirectionStep
    let stepNumber: Int
    let isActive:   Bool
    let isDone:     Bool
    let isLast:     Bool

    var dotColor: Color {
        if isDone   { return .cfGreen }
        if isActive { return .cfAccentLight }
        return .cfDivider
    }

    var body: some View {
        HStack(alignment: .top, spacing: CFSpacing.md) {
            VStack(spacing: 0) {
                ZStack {
                    Circle().fill(dotColor.opacity(0.2)).frame(width: 32, height: 32)
                    if isDone {
                        Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundColor(.cfGreen)
                    } else if isActive {
                        Image(systemName: step.icon).font(.system(size: 13, weight: .semibold)).foregroundColor(.cfAccentLight)
                    } else {
                        Text("\(stepNumber)").font(CFFont.semibold(13)).foregroundColor(.cfTextSecondary)
                    }
                }
                if !isLast {
                    Rectangle()
                        .fill(isDone ? Color.cfGreen.opacity(0.4) : Color.cfDivider)
                        .frame(width: 2).frame(minHeight: 44)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(step.instruction)
                    .font(CFFont.semibold(14))
                    .foregroundColor(isActive ? .white : .cfTextSecondary)
                Text(step.detail)
                    .font(CFFont.regular(12))
                    .foregroundColor(.cfTextSecondary.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, isLast ? 0 : CFSpacing.lg)
            Spacer()
        }
        .padding(.horizontal, 4)
        .animation(.easeInOut(duration: 0.25), value: isActive)
    }
}

struct DirectionStatView: View {
    let value: String
    let unit:  String
    let label: String
    let icon:  String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 16)).foregroundColor(color)
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value).font(CFFont.bold(18)).foregroundColor(.white)
                Text(unit).font(CFFont.regular(11)).foregroundColor(.cfTextSecondary)
            }
            Text(label).font(CFFont.regular(11)).foregroundColor(.cfTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Cancel Appointment View
struct CancelAppointmentView: View {
    let appointment: Appointment
    let onConfirm:   () -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()
            VStack(spacing: CFSpacing.lg) {
                CFNavBar(title: "Cancel Appointment?", onBack: { dismiss() })
                Spacer()
                ZStack {
                    Circle().fill(Color.cfOrange.opacity(0.2)).frame(width: 100, height: 100)
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 44)).foregroundColor(.cfOrange)
                }
                Text("Cancel Appointment?").font(CFFont.bold(22)).foregroundColor(.white)
                Text("Are you sure you want to cancel?\nYou may lose your scheduled slot.")
                    .font(CFFont.regular(15)).foregroundColor(.cfTextSecondary).multilineTextAlignment(.center)
                CFCard {
                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                        InfoRow(label: "Doctor",    value: appointment.doctor.name)
                        InfoRow(label: "Specialty", value: appointment.doctor.specialty)
                        InfoRow(label: "Date",      value: appointment.date.formatted(date: .abbreviated, time: .omitted))
                        InfoRow(label: "Time",      value: appointment.time)
                        InfoRow(label: "Room",      value: "Room \(appointment.room)")
                        Divider().background(Color.cfDivider)
                        InfoRow(label: "Consultation Fee", value: "Rs. \(appointment.consultationFee)")
                        InfoRow(label: "Total Amount",     value: "Rs. \(appointment.totalAmount)", valueColor: .cfOrange)
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                Spacer()
                VStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("Yes, Cancel Appointment", style: .destructive, action: onConfirm)
                    CFPrimaryButton("No, Keep Appointment",    style: .outline)    { dismiss() }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
    }
}
