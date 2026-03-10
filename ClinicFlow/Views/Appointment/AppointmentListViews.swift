//
//  AppointmentListViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Appointments List (standalone — owns its own NavigationStack)
struct AppointmentsListView: View {
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack(path: $appState.appointmentsNavigationPath) {
            AppointmentsListContent(isStandalone: false)
        }
    }
}

// MARK: - Appointments List Content
struct AppointmentsListContent: View {
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var isStandalone: Bool = false

    @State private var showBookAppointment    = false
    @State private var selectedAppointment:   Appointment?
    @State private var showCancelConfirm      = false
    @State private var appointmentToCancel:   Appointment?
    @State private var directionsAppointment: Appointment?
    @State private var showDirectionsFromList = false
    @State private var showAppCalendar        = false
    @State private var toastAppt:             Appointment?
    @State private var showToast              = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Header ───────────────────────────────────────────
                HStack(spacing: 10) {
                    if isStandalone {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 36, height: 36)
                                .background(Color.white.opacity(0.10))
                                .clipShape(Circle())
                        }
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("My Appointments")
                            .font(CFFont.bold(isStandalone ? 20 : 22))
                            .foregroundColor(.white)
                        let calSaved = appointmentVM.appointments.filter { $0.isAddedToCalendar }.count
                        if calSaved > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "calendar.badge.checkmark")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(Color.cfTeal)
                                Text("\(calSaved) saved to calendar")
                                    .font(CFFont.regular(11))
                                    .foregroundColor(Color.cfTeal.opacity(0.9))
                            }
                        }
                    }

                    Spacer()

                    // Calendar icon button
                    Button { showAppCalendar = true } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "calendar")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 38, height: 38)
                                .background(Color.white.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            let saved = appointmentVM.appointments.filter { $0.isAddedToCalendar }.count
                            if saved > 0 {
                                Circle()
                                    .fill(Color.cfTeal)
                                    .frame(width: 9, height: 9)
                                    .offset(x: 3, y: -3)
                            }
                        }
                    }

                    // New booking button
                    Button { showBookAppointment = true } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 38, height: 38)
                            .background(Color.cfAccent)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .shadow(color: Color.cfAccent.opacity(0.5), radius: 8)
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, 60)
                .padding(.bottom, CFSpacing.md)

                // ── Filter tabs ──────────────────────────────────────
                HStack(spacing: 0) {
                    ForEach(AppointmentStatus.allCases, id: \.self) { status in
                        Button { appointmentVM.currentFilter = status } label: {
                            HStack(spacing: 5) {
                                Text(status.rawValue)
                                    .font(CFFont.semibold(13))
                                    .foregroundColor(
                                        appointmentVM.currentFilter == status
                                        ? .white : .cfTextSecondary
                                    )
                                let cnt = appointmentVM.appointments
                                    .filter { $0.status == status }.count
                                if cnt > 0 {
                                    Text("\(cnt)")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(
                                            appointmentVM.currentFilter == status
                                            ? Color.cfAccent : Color(hex: "#9AAABB")
                                        )
                                        .frame(width: 18, height: 18)
                                        .background(
                                            appointmentVM.currentFilter == status
                                            ? Color.white : Color.white.opacity(0.08)
                                        )
                                        .clipShape(Circle())
                                }
                            }
                            .padding(.horizontal, CFSpacing.sm)
                            .padding(.vertical, 8)
                            .background(
                                appointmentVM.currentFilter == status
                                ? Color.cfAccent : Color.clear
                            )
                            .cornerRadius(CFRadius.pill)
                        }
                    }
                }
                .padding(4)
                .background(Color.cfCardBG)
                .cornerRadius(CFRadius.pill)
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, CFSpacing.sm)

                // ── List or empty ────────────────────────────────────
                if appointmentVM.filteredAppointments.isEmpty {
                    Spacer()
                    EmptyAppointmentsView(status: appointmentVM.currentFilter)
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: CFSpacing.md) {
                            let grouped = groupedAppointments()
                            ForEach(grouped.keys.sorted(), id: \.self) { key in
                                if let appts = grouped[key] {
                                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "calendar")
                                                .font(.system(size: 11, weight: .semibold))
                                                .foregroundColor(.cfTextSecondary)
                                            Text(key)
                                                .font(CFFont.semibold(12))
                                                .foregroundColor(.cfTextSecondary)
                                        }
                                        .padding(.horizontal, CFSpacing.md)
                                        ForEach(appts) { appt in
                                            cardForStatus(appt)
                                                .padding(.horizontal, CFSpacing.md)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.vertical, CFSpacing.sm)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        // In-app calendar sheet
        .sheet(isPresented: $showAppCalendar) {
            AppCalendarView()
                .environmentObject(appointmentVM)
        }
        // Toast overlay
        .overlay(alignment: .bottom) {
            if showToast {
                CFCalendarToastBanner(appointment: toastAppt)
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 100)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(99)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: showToast)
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

    // MARK: - Card dispatcher
    @ViewBuilder
    private func cardForStatus(_ appt: Appointment) -> some View {
        switch appointmentVM.currentFilter {
        case .upcoming:
            AppointmentCard(
                appointment:     appt,
                onTap:           { selectedAppointment = appt },
                onCancel:        { appointmentToCancel = appt; showCancelConfirm = true },
                onDirections:    { directionsAppointment = appt; showDirectionsFromList = true },
                onAddToCalendar: { saveToAppCalendar(appt) }
            )
        case .past:
            PastAppointmentCard(
                appointment:   appt,
                onTap:         { selectedAppointment = appt },
                onViewRecords: { selectedAppointment = appt },
                onRebook: {
                    appointmentVM.selectedDoctor = appt.doctor
                    showBookAppointment = true
                }
            )
        case .cancelled:
            CancelledAppointmentCard(
                appointment:   appt,
                onTap:         { selectedAppointment = appt },
                onViewDetails: { selectedAppointment = appt },
                onRebook: {
                    appointmentVM.selectedDoctor = appt.doctor
                    showBookAppointment = true
                }
            )
        }
    }

    // MARK: - In-app calendar save (no device permissions)
    private func saveToAppCalendar(_ appt: Appointment) {
        guard !appt.isAddedToCalendar else { return }
        appointmentVM.markCalendarAdded(appointmentId: appt.id)
        toastAppt = appointmentVM.appointments.first { $0.id == appt.id }
        withAnimation { showToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation { showToast = false }
        }
    }

    private func groupedAppointments() -> [String: [Appointment]] {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        return Dictionary(grouping: appointmentVM.filteredAppointments) {
            fmt.string(from: $0.date)
        }
    }
}

// MARK: - Calendar Toast Banner
private struct CFCalendarToastBanner: View {
    let appointment: Appointment?

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.cfTeal.opacity(0.20))
                    .frame(width: 36, height: 36)
                Image(systemName: "calendar.badge.checkmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.cfTeal)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Saved to App Calendar!")
                    .font(CFFont.semibold(14))
                    .foregroundColor(.white)
                if let appt = appointment {
                    Text("\(appt.doctor.name) · \(appt.date.formatted(date: .abbreviated, time: .omitted))")
                        .font(CFFont.regular(12))
                        .foregroundColor(Color(hex: "#9AAABB"))
                }
            }
            Spacer()
        }
        .padding(.horizontal, CFSpacing.md)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: CFRadius.lg)
                .fill(Color(hex: "#1A2B50"))
                .shadow(color: Color.black.opacity(0.30), radius: 16, y: 4)
        )
    }
}

// MARK: ═══════════════════════════════════════
// MARK: - IN-APP CALENDAR VIEW
// MARK: ═══════════════════════════════════════
struct AppCalendarView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel

    @State private var displayMonth = Date()
    @State private var selectedDate: Date? = nil

    private var savedAppointments: [Appointment] {
        appointmentVM.appointments.filter { $0.isAddedToCalendar }
    }

    private var markedDateKeys: Set<String> {
        Set(savedAppointments.map { calKey($0.date) })
    }

    private var selectedDateAppointments: [Appointment] {
        guard let sel = selectedDate else { return [] }
        let key = calKey(sel)
        return savedAppointments.filter { calKey($0.date) == key }
    }

    private var daysInMonth: [Date?] {
        let cal = Calendar.current
        guard
            let monthStart = cal.date(
                from: cal.dateComponents([.year, .month], from: displayMonth)
            ),
            let range = cal.range(of: .day, in: .month, for: monthStart)
        else { return [] }

        let weekday = cal.component(.weekday, from: monthStart) - 1
        var days: [Date?] = Array(repeating: nil, count: weekday)
        for day in range {
            days.append(
                cal.date(byAdding: .day, value: day - 1, to: monthStart)
            )
        }
        return days
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#0A1628"), Color(hex: "#101C38")],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                // Handle + header
                VStack(spacing: CFSpacing.md) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.20))
                        .frame(width: 40, height: 4)
                        .padding(.top, CFSpacing.md)

                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("My Calendar")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            let n = savedAppointments.count
                            Text("\(n) appointment\(n == 1 ? "" : "s") saved")
                                .font(CFFont.regular(13))
                                .foregroundColor(Color(hex: "#7A95C2"))
                        }
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color(hex: "#7A95C2"))
                                .frame(width: 32, height: 32)
                                .background(Color.white.opacity(0.08))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, CFSpacing.lg)
                }

                // Month navigator
                HStack {
                    Button { shiftMonth(-1) } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text(monthYearLabel(displayMonth))
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Button { shiftMonth(1) } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.top, CFSpacing.md)

                // Weekday labels
                let weekdays = ["S","M","T","W","T","F","S"]
                HStack(spacing: 0) {
                    ForEach(Array(weekdays.enumerated()), id: \.offset) { _, label in
                        Text(label)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#4A6080"))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)
                .padding(.bottom, 6)

                // Calendar grid
                let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(Array(daysInMonth.enumerated()), id: \.offset) { _, dateOpt in
                        if let date = dateOpt {
                            CalendarGridCell(
                                date:       date,
                                isToday:    Calendar.current.isDateInToday(date),
                                isSelected: selectedDate.map {
                                    Calendar.current.isDate($0, inSameDayAs: date)
                                } ?? false,
                                hasEvent:   markedDateKeys.contains(calKey(date))
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedDate = date
                                }
                            }
                        } else {
                            Color.clear.frame(height: 44)
                        }
                    }
                }
                .padding(.horizontal, CFSpacing.md)

                Divider()
                    .background(Color.white.opacity(0.08))
                    .padding(.top, CFSpacing.md)

                // Events panel
                calendarEventsPanel
            }
        }
        .onAppear {
            if let first = savedAppointments
                .filter({ $0.status == .upcoming })
                .sorted(by: { $0.date < $1.date }).first {
                displayMonth = first.date
            }
        }
    }

    @ViewBuilder
    private var calendarEventsPanel: some View {
        if let sel = selectedDate {
            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                HStack {
                    Text(sel.formatted(date: .complete, time: .omitted))
                        .font(CFFont.semibold(14))
                        .foregroundColor(.white)
                    Spacer()
                    let n = selectedDateAppointments.count
                    if n > 0 {
                        Text("\(n) event\(n == 1 ? "" : "s")")
                            .font(CFFont.regular(12))
                            .foregroundColor(Color.cfTeal)
                    }
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.top, CFSpacing.md)

                if selectedDateAppointments.isEmpty {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "calendar.badge.minus")
                                .font(.system(size: 28))
                                .foregroundColor(Color(hex: "#4A6080"))
                            Text("No appointments on this date")
                                .font(CFFont.regular(13))
                                .foregroundColor(Color(hex: "#4A6080"))
                        }
                        Spacer()
                    }
                    .padding(.top, CFSpacing.lg)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 10) {
                            ForEach(selectedDateAppointments) { appt in
                                CalendarEventRow(appt: appt)
                            }
                        }
                        .padding(.horizontal, CFSpacing.lg)
                        .padding(.bottom, 40)
                    }
                }
            }
        } else {
            // All saved events
            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                Text("All Saved Appointments")
                    .font(CFFont.semibold(14))
                    .foregroundColor(.white)
                    .padding(.horizontal, CFSpacing.lg)
                    .padding(.top, CFSpacing.md)

                if savedAppointments.isEmpty {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "calendar.badge.plus")
                                .font(.system(size: 32))
                                .foregroundColor(Color(hex: "#4A6080"))
                            Text("No appointments saved yet")
                                .font(CFFont.semibold(14))
                                .foregroundColor(Color(hex: "#7A95C2"))
                            Text("Tap \"Save\" on any upcoming appointment")
                                .font(CFFont.regular(12))
                                .foregroundColor(Color(hex: "#4A6080"))
                                .multilineTextAlignment(.center)
                        }
                        Spacer()
                    }
                    .padding(.top, CFSpacing.xl)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 10) {
                            ForEach(savedAppointments.sorted { $0.date < $1.date }) { appt in
                                CalendarEventRow(appt: appt)
                            }
                        }
                        .padding(.horizontal, CFSpacing.lg)
                        .padding(.bottom, 40)
                    }
                }
            }
        }
        Spacer()
    }

    // MARK: Helpers
    private func calKey(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    private func monthYearLabel(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "MMMM yyyy"
        return f.string(from: date)
    }

    private func shiftMonth(_ by: Int) {
        guard let shifted = Calendar.current.date(
            byAdding: .month, value: by, to: displayMonth
        ) else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            displayMonth = shifted
            selectedDate = nil
        }
    }
}

// MARK: - Calendar Grid Cell
private struct CalendarGridCell: View {
    let date:       Date
    let isToday:    Bool
    let isSelected: Bool
    let hasEvent:   Bool
    let onTap:      () -> Void

    private var dayNum: String {
        let f = DateFormatter(); f.dateFormat = "d"
        return f.string(from: date)
    }
    private var isPast: Bool {
        date < Calendar.current.startOfDay(for: Date())
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 3) {
                Text(dayNum)
                    .font(.system(
                        size: 15,
                        weight: (isToday || isSelected) ? .bold : .regular,
                        design: .rounded
                    ))
                    .foregroundColor(
                        isSelected ? .white
                        : isToday  ? Color.cfAccentLight
                        : isPast   ? Color(hex: "#3A5070")
                        :            Color(hex: "#C0D0E0")
                    )
                    .frame(width: 36, height: 36)
                    .background { cellBG }

                Circle()
                    .fill(hasEvent ? Color.cfTeal : Color.clear)
                    .frame(width: 5, height: 5)
            }
        }
        .buttonStyle(.plain)
        .frame(height: 50)
    }

    @ViewBuilder
    private var cellBG: some View {
        if isSelected {
            LinearGradient(
                colors: [Color.cfAccent, Color.cfAccentLight],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(Circle())
        } else if isToday {
            Circle().stroke(Color.cfAccentLight, lineWidth: 1.5)
        } else {
            Color.clear
        }
    }
}

// MARK: - Calendar Event Row
private struct CalendarEventRow: View {
    let appt: Appointment

    var body: some View {
        HStack(spacing: 12) {
            // Time bar
            VStack(spacing: 2) {
                Text(appt.time)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(Color.cfAccentLight)
                    .multilineTextAlignment(.center)
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.cfTeal)
                    .frame(width: 2)
                    .frame(maxHeight: .infinity)
            }
            .frame(width: 44)

            // Event details
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    DoctorAvatar(initials: appt.doctor.initials,
                                 color: appt.doctor.initialsColor, size: 32)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(appt.doctor.name)
                            .font(CFFont.semibold(13))
                            .foregroundColor(.white)
                        Text(appt.doctor.specialty)
                            .font(CFFont.regular(11))
                            .foregroundColor(Color(hex: "#7A95C2"))
                    }
                    Spacer()
                    statusPill(appt.status)
                }

                HStack(spacing: 10) {
                    HStack(spacing: 4) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 9))
                            .foregroundColor(Color(hex: "#4A6080"))
                        Text(appt.location)
                            .font(CFFont.regular(11))
                            .foregroundColor(Color(hex: "#7A95C2"))
                            .lineLimit(1)
                    }
                    Spacer()
                    Text("Token \(appt.tokenNumber)")
                        .font(CFFont.medium(11))
                        .foregroundColor(Color.cfAccentLight.opacity(0.7))
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: CFRadius.md)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: CFRadius.md)
                        .stroke(Color.cfTeal.opacity(0.20), lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private func statusPill(_ status: AppointmentStatus) -> some View {
        let color: Color = status == .upcoming ? Color.cfTeal : Color(hex: "#7A95C2")
        HStack(spacing: 3) {
            Circle().fill(color).frame(width: 5, height: 5)
            Text(status.rawValue).font(CFFont.medium(10)).foregroundColor(color)
        }
        .padding(.horizontal, 7).padding(.vertical, 3)
        .background(color.opacity(0.12))
        .cornerRadius(CFRadius.pill)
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
    let appointment:   Appointment
    let onTap:         () -> Void
    let onViewRecords: () -> Void
    let onRebook:      () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Tappable info section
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
                }
                .padding(CFSpacing.md)
            }
            .buttonStyle(.plain)

            // Action buttons — outside the tap button so they register independently
            HStack(spacing: CFSpacing.sm) {
                Button(action: onViewRecords) {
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
            .padding(.horizontal, CFSpacing.md)
            .padding(.bottom, CFSpacing.md)
        }
        .background(Color.cfCardBG).cornerRadius(CFRadius.lg)
        .overlay(Rectangle().fill(Color.cfTeal).frame(width: 3).cornerRadius(CFRadius.pill), alignment: .leading)
    }
}
// MARK: - Cancelled Appointment Card
struct CancelledAppointmentCard: View {
    let appointment:   Appointment
    let onTap:         () -> Void
    let onViewDetails: () -> Void
    let onRebook:      () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Tappable info section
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
                }
                .padding(CFSpacing.md)
            }
            .buttonStyle(.plain)

            // Action buttons — outside the tap button so they register independently
            HStack(spacing: CFSpacing.sm) {
                Button(action: onViewDetails) {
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
            .padding(.horizontal, CFSpacing.md)
            .padding(.bottom, CFSpacing.md)
        }
        .background(Color.cfCardBG.opacity(0.75)).cornerRadius(CFRadius.lg)
        .overlay(Rectangle().fill(Color.cfRed).frame(width: 3).cornerRadius(CFRadius.pill), alignment: .leading)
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
    @State private var showCancel         = false
    @State private var showDirections     = false
    @State private var showMedicalRecords = false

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
                                CFPrimaryButton("View Medical Records") { showMedicalRecords = true }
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
            .navigationDestination(isPresented: $showMedicalRecords) {
                MedicleRecordsView()
            }
        }
        .navigationBarHidden(true)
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
