//
//  AppointmentViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI
import EventKit
struct BookAppointmentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @State private var selectedDate = Date()
    @State private var displayMonth = Date()
    @State private var showDoctors  = false

    // Resolve service metadata for the banner (nil when booking outside service flow)
    private var bookingService: ClinicService? {
        guard !appointmentVM.bookingServiceName.isEmpty else { return nil }
        return SampleData.services.first { $0.name == appointmentVM.bookingServiceName }
    }

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            VStack(spacing: 0) {
                ZStack {
                    LinearGradient.cfPrimaryGradient
                    VStack { CFNavBar(title: "Book Appointment", isDark: true, onBack: { dismiss() }); Spacer() }
                }
                .frame(height: 80)

                // ── Service context banner ────────────────────────
                if let svc = bookingService {
                    HStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(hex: svc.color).opacity(0.18))
                                .frame(width: 32, height: 32)
                            Image(systemName: svc.iconName)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: svc.color))
                        }
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Booking for")
                                .font(CFFont.regular(11))
                                .foregroundColor(.cfTextSecondary)
                            Text(svc.name)
                                .font(CFFont.semibold(13))
                                .foregroundColor(Color.cfTextDark)
                        }
                        Spacer()
                        // Show which specialty will be shown
                        if let sp = svc.doctorSpecialty {
                            Text(sp)
                                .font(CFFont.medium(11))
                                .foregroundColor(Color(hex: svc.color))
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(Color(hex: svc.color).opacity(0.10))
                                .cornerRadius(CFRadius.pill)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, 10)
                    .background(Color.cfAccent.opacity(0.05))
                    .overlay(Rectangle().fill(Color.cfAccent.opacity(0.15)).frame(height: 1), alignment: .bottom)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                // ── Booking-for-member banner ─────────────────────
                if !appointmentVM.bookingForName.isEmpty {
                    HStack(spacing: 10) {
                        Image(systemName: "person.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color.cfAccentLight)
                        Text("Booking for ")
                            .font(CFFont.regular(13))
                            .foregroundColor(.cfTextSecondary)
                        + Text(appointmentVM.bookingForName)
                            .font(CFFont.semibold(13))
                            .foregroundColor(Color.cfTextDark)
                        Spacer()
                        Button {
                            appointmentVM.bookingForName = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.cfTextSecondary.opacity(0.6))
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, 10)
                    .background(Color.cfAccent.opacity(0.08))
                    .overlay(
                        Rectangle()
                            .fill(Color.cfAccent.opacity(0.25))
                            .frame(height: 1),
                        alignment: .bottom
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: CFSpacing.lg) {
                        Text("Date")
                            .font(CFFont.semibold(15)).foregroundColor(Color.cfTextDark)
                            .padding(.horizontal, CFSpacing.md)

                        CalendarView(selectedDate: $selectedDate, displayMonth: $displayMonth)
                            .padding(.horizontal, CFSpacing.md)

                        HStack {
                            Text("SELECTED DATE").font(CFFont.medium(12)).foregroundColor(.cfTextSecondary)
                            Spacer()
                            Text(selectedDate.formatted(date: .long, time: .omitted))
                                .font(CFFont.semibold(14)).foregroundColor(Color.cfTextDark)
                        }
                        .padding()
                        .background(Color.cfInputBG).cornerRadius(CFRadius.md)
                        .padding(.horizontal, CFSpacing.md)
                    }
                    .padding(.vertical, CFSpacing.md)
                }

                CFPrimaryButton("View Available Doctors") {
                    appointmentVM.selectedDate = selectedDate
                    showDoctors = true
                }
                .padding(.horizontal, CFSpacing.md).padding(.bottom, 48)
            }
        }
        .navigationDestination(isPresented: $showDoctors) {
            SelectDoctorView()
                .environmentObject(appointmentVM)
                .environmentObject(appState)
        }
    }
}

// MARK: - Calendar View
struct CalendarView: View {
    @Binding var selectedDate: Date
    @Binding var displayMonth: Date
    let days = ["Su","Mo","Tu","We","Th","Fr","Sa"]

    var body: some View {
        VStack(spacing: CFSpacing.sm) {
            HStack {
                Button { displayMonth = Calendar.current.date(byAdding: .month, value: -1, to: displayMonth) ?? displayMonth } label: {
                    Image(systemName: "chevron.left").foregroundColor(Color.cfTextDark)
                }
                Spacer()
                Text(displayMonth.formatted(.dateTime.month(.wide).year()))
                    .font(CFFont.semibold(16)).foregroundColor(Color.cfTextDark)
                Spacer()
                Button { displayMonth = Calendar.current.date(byAdding: .month, value: 1, to: displayMonth) ?? displayMonth } label: {
                    Image(systemName: "chevron.right").foregroundColor(Color.cfTextDark)
                }
            }
            HStack {
                ForEach(days, id: \.self) { d in
                    Text(d).font(CFFont.medium(13)).foregroundColor(.cfTextSecondary).frame(maxWidth: .infinity)
                }
            }
            let dates = generateDates()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(Array(dates.enumerated()), id: \.offset) { _, date in
                    if let date = date {
                        let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                        let isToday    = Calendar.current.isDateInToday(date)
                        Button { selectedDate = date } label: {
                            Text("\(Calendar.current.component(.day, from: date))")
                                .font(CFFont.medium(14))
                                .foregroundColor(isSelected ? .white : (isToday ? Color.cfAccent : Color.cfTextDark))
                                .frame(width: 36, height: 36)
                                .background(isSelected ? Color.cfAccent : Color.clear)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(isToday && !isSelected ? Color.cfAccent : Color.clear, lineWidth: 1))
                        }
                    } else { Color.clear.frame(width: 36, height: 36) }
                }
            }
        }
        .padding(CFSpacing.md)
        .background(Color.cfInputBG).cornerRadius(CFRadius.lg)
    }

    private func generateDates() -> [Date?] {
        let cal = Calendar.current
        let startOfMonth = cal.date(from: cal.dateComponents([.year,.month], from: displayMonth))!
        let firstWeekday = cal.component(.weekday, from: startOfMonth) - 1
        let daysInMonth  = cal.range(of: .day, in: .month, for: displayMonth)!.count
        var dates: [Date?] = Array(repeating: nil, count: firstWeekday)
        for day in 1...daysInMonth { dates.append(cal.date(byAdding: .day, value: day - 1, to: startOfMonth)) }
        return dates
    }
}

// MARK: - Select Doctor View
struct SelectDoctorView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState

    @State private var selectedSpecialty = "All"
    @State private var showDoctorProfile: Doctor?
    @State private var showTimeSlots     = false
    @State private var chipsVisible      = false
    @State private var listVisible       = false

    // ── Service context ──────────────────────────────────────
    private var bookingService: ClinicService? {
        guard !appointmentVM.bookingServiceName.isEmpty else { return nil }
        return SampleData.services.first { $0.name == appointmentVM.bookingServiceName }
    }

    /// Specialty that must be shown — nil means free choice (no service context)
    private var lockedSpecialty: String? { bookingService?.doctorSpecialty }

    // ── Chip list (only shown when NOT locked) ────────────────
    private var specialties: [String] {
        ["All"] + Array(
            Set(appointmentVM.availableDoctors.map { $0.specialty })
        ).sorted()
    }

    // ── Active filter (locked wins over chip selection) ───────
    private var activeSpecialty: String? {
        if let locked = lockedSpecialty { return locked }
        return selectedSpecialty == "All" ? nil : selectedSpecialty
    }

    // ── Filtered doctor list ──────────────────────────────────
    private var filteredDoctors: [Doctor] {
        guard let sp = activeSpecialty else { return appointmentVM.availableDoctors }
        return appointmentVM.availableDoctors.filter { $0.specialty == sp }
    }

    var body: some View {
        ZStack {
            Color(hex: "#F4F6FB").ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Header ─────────────────────────────────────────
                ZStack(alignment: .bottom) {
                    LinearGradient.cfPrimaryGradient.ignoresSafeArea(edges: .top)
                    VStack(spacing: 0) {
                        CFNavBar(title: "Available Doctors", isDark: true, onBack: { dismiss() })

                        // Context subtitle row
                        HStack(spacing: 8) {
                            // Service badge (when coming from service flow)
                            if let svc = bookingService {
                                HStack(spacing: 5) {
                                    Image(systemName: svc.iconName)
                                        .font(.system(size: 10, weight: .bold))
                                    Text(svc.name)
                                        .font(CFFont.medium(11))
                                }
                                .foregroundColor(Color(hex: svc.color))
                                .padding(.horizontal, 9).padding(.vertical, 4)
                                .background(Color(hex: svc.color).opacity(0.18))
                                .cornerRadius(CFRadius.pill)
                            }

                            Text("\(filteredDoctors.count) doctor\(filteredDoctors.count == 1 ? "" : "s") available")
                                .font(CFFont.regular(12))
                                .foregroundColor(Color.white.opacity(0.55))

                            Spacer()

                            // Active specialty pill
                            if let sp = activeSpecialty {
                                Text(sp)
                                    .font(CFFont.semibold(11))
                                    .foregroundColor(Color.cfAccentLight)
                                    .padding(.horizontal, 9).padding(.vertical, 4)
                                    .background(Color.cfAccentLight.opacity(0.14))
                                    .cornerRadius(CFRadius.pill)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.bottom, 10)
                    }
                }
                .frame(height: lockedSpecialty == nil ? 108 : 108)

                // ── Specialty chips (only shown when NOT locked) ───
                if lockedSpecialty == nil {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(specialties, id: \.self) { sp in
                                SpecialtyChip(
                                    title: sp,
                                    icon: specialtyIcon(sp),
                                    isSelected: selectedSpecialty == sp
                                ) {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                        selectedSpecialty = sp
                                        listVisible = false
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
                                            listVisible = true
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.vertical, CFSpacing.md)
                    }
                    .opacity(chipsVisible ? 1 : 0)
                    .offset(y: chipsVisible ? 0 : -10)
                    .background(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
                } else {
                    // Locked — show a non-interactive specialty label strip
                    HStack(spacing: 8) {
                        Image(systemName: specialtyIcon(lockedSpecialty!))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color.cfAccent)
                        Text("Showing \(lockedSpecialty!) specialists only")
                            .font(CFFont.medium(13))
                            .foregroundColor(Color(hex: "#4A6080"))
                        Spacer()
                        Image(systemName: "lock.fill")
                            .font(.system(size: 11))
                            .foregroundColor(Color(hex: "#B0BECC"))
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
                }

                // ── Doctor list ────────────────────────────────────
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        if filteredDoctors.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 40))
                                    .foregroundColor(Color(hex: "#C0CCDD"))
                                Text("No doctors found")
                                    .font(CFFont.semibold(16))
                                    .foregroundColor(Color(hex: "#8A9BB0"))
                                Text("Try a different specialty")
                                    .font(CFFont.regular(13))
                                    .foregroundColor(Color(hex: "#B0BECC"))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 60)
                        } else {
                            ForEach(Array(filteredDoctors.enumerated()), id: \.element.id) { idx, doctor in
                                ModernDoctorCard(
                                    doctor:     doctor,
                                    isSelected: appointmentVM.selectedDoctor?.id == doctor.id,
                                    onTap:  { showDoctorProfile = doctor },
                                    onBook: {
                                        appointmentVM.selectedDoctor = doctor
                                        showTimeSlots = true
                                    }
                                )
                                .opacity(listVisible ? 1 : 0)
                                .offset(y: listVisible ? 0 : 18)
                                .animation(
                                    .spring(response: 0.45, dampingFraction: 0.8)
                                        .delay(Double(idx) * 0.06),
                                    value: listVisible
                                )
                            }
                        }
                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)
                }

                // ── Continue button ────────────────────────────────
                VStack(spacing: 0) {
                    Divider()
                    CFPrimaryButton(
                        appointmentVM.selectedDoctor == nil
                            ? "Select a Doctor to Continue"
                            : "Continue with \(appointmentVM.selectedDoctor!.name.components(separatedBy: " ").prefix(3).joined(separator: " "))"
                    ) {
                        if appointmentVM.selectedDoctor != nil { showTimeSlots = true }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)
                    .padding(.bottom, 36)
                    .disabled(appointmentVM.selectedDoctor == nil)
                    .opacity(appointmentVM.selectedDoctor == nil ? 0.6 : 1)
                }
                .background(Color.white)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            // If locked, pre-select the chip so toggling back works correctly
            if let locked = lockedSpecialty {
                selectedSpecialty = locked
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) { chipsVisible = true }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2)) { listVisible  = true }
        }
        .sheet(item: $showDoctorProfile) { doctor in
            DoctorProfileView(doctor: doctor) {
                appointmentVM.selectedDoctor = doctor
                showDoctorProfile = nil
                showTimeSlots     = true
            }
        }
        .navigationDestination(isPresented: $showTimeSlots) {
            TimeSlotsView()
                .environmentObject(appointmentVM)
                .environmentObject(appState)
        }
    }

    private func specialtyIcon(_ specialty: String) -> String {
        switch specialty {
        case "All":               return "square.grid.2x2.fill"
        case "Cardiologist":      return "heart.fill"
        case "General Physician": return "cross.case.fill"
        case "Pediatrician":      return "figure.and.child.holdinghands"
        case "Dermatologist":     return "allergens.fill"
        case "Orthopedic":        return "figure.walk"
        case "Neurologist":       return "brain.head.profile"
        default:                  return "stethoscope"
        }
    }
}

// MARK: - Specialty Chip
private struct SpecialtyChip: View {
    let title:      String
    let icon:       String
    let isSelected: Bool
    let onTap:      () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: isSelected ? 12 : 11, weight: .semibold))
                Text(title)
                    .font(CFFont.medium(13))
            }
            .foregroundColor(isSelected ? .white : Color(hex: "#4A6080"))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                isSelected
                    ? AnyView(LinearGradient(
                        colors: [Color(hex: "#2D5BE3"), Color(hex: "#4B7BFF")],
                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    : AnyView(Color.white)
            )
            .cornerRadius(CFRadius.pill)
            .overlay(
                RoundedRectangle(cornerRadius: CFRadius.pill)
                    .stroke(isSelected ? Color.clear : Color(hex: "#DDE3EE"), lineWidth: 1.2)
            )
            .shadow(
                color: isSelected ? Color.cfAccent.opacity(0.30) : Color.black.opacity(0.04),
                radius: isSelected ? 6 : 2, y: isSelected ? 3 : 1
            )
            .scaleEffect(isSelected ? 1.03 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Modern Doctor Card
private struct ModernDoctorCard: View {
    let doctor:     Doctor
    let isSelected: Bool
    let onTap:      () -> Void
    let onBook:     () -> Void

    private var avatarBG: Color { Color(hex: doctor.initialsColor).opacity(0.15) }
    private var avatarFG: Color { Color(hex: doctor.initialsColor) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 14) {

                // Avatar
                ZStack {
                    Circle()
                        .fill(avatarBG)
                        .frame(width: 54, height: 54)
                    Text(doctor.initials)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(avatarFG)
                }

                // Info
                VStack(alignment: .leading, spacing: 5) {
                    Text(doctor.name)
                        .font(CFFont.semibold(15))
                        .foregroundColor(Color(hex: "#1A2340"))

                    // Specialty tag
                    Text(doctor.specialty)
                        .font(CFFont.medium(11))
                        .foregroundColor(avatarFG)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(avatarBG)
                        .cornerRadius(CFRadius.pill)

                    // Rating + experience
                    HStack(spacing: 10) {
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 10))
                                .foregroundColor(Color(hex: "#F59E0B"))
                            Text(String(format: "%.1f", doctor.rating))
                                .font(CFFont.medium(12))
                                .foregroundColor(Color(hex: "#4A6080"))
                            Text("(\(doctor.reviewCount))")
                                .font(CFFont.regular(11))
                                .foregroundColor(Color(hex: "#9AAABB"))
                        }
                        HStack(spacing: 3) {
                            Image(systemName: "briefcase.fill")
                                .font(.system(size: 10))
                                .foregroundColor(Color(hex: "#9AAABB"))
                            Text("\(doctor.experience) yrs exp")
                                .font(CFFont.regular(11))
                                .foregroundColor(Color(hex: "#9AAABB"))
                        }
                    }
                }

                Spacer()

                // Fee + availability column
                VStack(alignment: .trailing, spacing: 6) {
                    Text("Rs. \(doctor.consultationFee)")
                        .font(CFFont.bold(14))
                        .foregroundColor(Color.cfAccent)

                    if doctor.availableToday {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.cfGreen)
                                .frame(width: 6, height: 6)
                            Text("Today")
                                .font(CFFont.medium(11))
                                .foregroundColor(Color.cfGreen)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.cfGreen.opacity(0.10))
                        .cornerRadius(CFRadius.pill)
                    } else {
                        Text("Next: Nov 13")
                            .font(CFFont.regular(11))
                            .foregroundColor(Color(hex: "#9AAABB"))
                    }
                }
            }
            .padding(CFSpacing.md)

            // Book button row
            Divider()
                .padding(.horizontal, CFSpacing.md)

            HStack(spacing: 10) {
                // View profile
                Button(action: onTap) {
                    HStack(spacing: 5) {
                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 13))
                        Text("View Profile")
                            .font(CFFont.medium(13))
                    }
                    .foregroundColor(Color.cfAccent)
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background(Color.cfAccent.opacity(0.07))
                    .cornerRadius(CFRadius.md)
                }
                .buttonStyle(.plain)

                // Book
                Button(action: onBook) {
                    HStack(spacing: 5) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 13))
                        Text("Book")
                            .font(CFFont.semibold(13))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#2D5BE3"), Color(hex: "#4B7BFF")],
                            startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(CFRadius.md)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, CFSpacing.md)
            .padding(.vertical, 10)
        }
        .background(Color.white)
        .cornerRadius(CFRadius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: CFRadius.lg)
                .stroke(
                    isSelected ? Color.cfAccent : Color(hex: "#E8EDF4"),
                    lineWidth: isSelected ? 2 : 1
                )
        )
        .shadow(
            color: isSelected ? Color.cfAccent.opacity(0.18) : Color.black.opacity(0.04),
            radius: isSelected ? 10 : 4, y: 2
        )
        .scaleEffect(isSelected ? 1.01 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isSelected)
    }
}

// MARK: - Doctor Profile View
struct DoctorProfileView: View {
    let doctor: Doctor
    let onBook: () -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    CFNavBar(title: "Doctor Profile", onBack: { dismiss() })
                    VStack(spacing: CFSpacing.md) {
                        DoctorAvatar(initials: doctor.initials, color: doctor.initialsColor, size: 80)
                        Text(doctor.name).font(CFFont.bold(22)).foregroundColor(.white)
                        Text(doctor.specialty).font(CFFont.regular(15)).foregroundColor(.cfTextSecondary)
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill").foregroundColor(.yellow)
                            Text("\(doctor.rating, specifier: "%.1f") (\(doctor.reviewCount) reviews)")
                                .font(CFFont.medium(14)).foregroundColor(.cfTextSecondary)
                        }
                    }
                    .padding(.top, CFSpacing.md)

                    CFCard {
                        VStack(alignment: .leading, spacing: CFSpacing.md) {
                            Text("About").font(CFFont.semibold(16)).foregroundColor(.white)
                            Text(doctor.about).font(CFFont.regular(14)).foregroundColor(.cfTextSecondary)
                            Text("Qualifications").font(CFFont.semibold(16)).foregroundColor(.white)
                            ForEach(doctor.qualifications, id: \.self) { q in
                                HStack(spacing: 6) {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(.cfGreen).font(.system(size: 14))
                                    Text(q).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                                }
                            }
                            HStack {
                                Text("Consultation Fee").font(CFFont.semibold(15)).foregroundColor(.white)
                                Spacer()
                                Text("Rs. \(doctor.consultationFee)").font(CFFont.bold(18)).foregroundColor(.cfAccentLight)
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md).padding(.top, CFSpacing.lg)

                    CFPrimaryButton("Book Appointment") { onBook() }
                        .padding(.horizontal, CFSpacing.md).padding(.vertical, CFSpacing.lg)
                }
            }
        }
    }
}

// MARK: - Time Slots View
struct TimeSlotsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @State private var showConfirmBooking = false
    let sectionTitles = ["Morning Slots","Afternoon Slots"]

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()
            VStack(spacing: 0) {
                CFNavBar(title: "Select Time", onBack: { dismiss() })

                if let doctor = appointmentVM.selectedDoctor {
                    CFCard {
                        HStack {
                            DoctorAvatar(initials: doctor.initials, color: doctor.initialsColor, size: 44)
                            VStack(alignment: .leading) {
                                Text(doctor.name).font(CFFont.semibold(15)).foregroundColor(.white)
                                Text(appointmentVM.selectedDate.formatted(date: .abbreviated, time: .omitted))
                                    .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                            }
                            Spacer()
                        }
                    }
                    .padding(.horizontal, CFSpacing.md).padding(.top, CFSpacing.md)
                }

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: CFSpacing.lg) {
                        ForEach(0..<appointmentVM.timeSlots.count, id: \.self) { sectionIdx in
                            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                                Text(sectionTitles[sectionIdx])
                                    .font(CFFont.semibold(15)).foregroundColor(.white)
                                    .padding(.horizontal, CFSpacing.md)
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                                    ForEach(appointmentVM.timeSlots[sectionIdx]) { slot in
                                        TimeSlotButton(slot: slot) {
                                            appointmentVM.selectTimeSlot(slot, section: sectionIdx)
                                        }
                                    }
                                }
                                .padding(.horizontal, CFSpacing.md)
                            }
                        }
                        if let selected = appointmentVM.selectedTimeSlot {
                            HStack {
                                Text("Selected Time").font(CFFont.medium(14)).foregroundColor(.cfTextSecondary)
                                Spacer()
                                Text(selected.time).font(CFFont.semibold(15)).foregroundColor(.cfAccentLight)
                            }
                            .padding(CFSpacing.md)
                            .background(Color.cfCardBG).cornerRadius(CFRadius.md)
                            .padding(.horizontal, CFSpacing.md)
                        }
                    }
                    .padding(.vertical, CFSpacing.md)
                }

                CFPrimaryButton("Continue to Payment") { showConfirmBooking = true }
                    .padding(.horizontal, CFSpacing.md).padding(.bottom, 48)
            }
        }
        .navigationDestination(isPresented: $showConfirmBooking) {
            ConfirmBookingView()
                .environmentObject(appointmentVM)
                .environmentObject(appState)
        }
    }
}

// MARK: - Time Slot Button
struct TimeSlotButton: View {
    let slot: TimeSlot
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            Text(slot.time)
                .font(CFFont.medium(13))
                .foregroundColor(slot.isSelected ? .white : (slot.isAvailable ? Color.cfTextDark : Color.cfTextSecondary))
                .frame(maxWidth: .infinity).padding(.vertical, 10)
                .background(slot.isSelected ? Color.cfAccent : (slot.isAvailable ? Color.cfInputBG : Color.cfInputBG.opacity(0.3)))
                .cornerRadius(CFRadius.md)
        }
        .disabled(!slot.isAvailable)
    }
}

// MARK: - Confirm Booking View
struct ConfirmBookingView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @State private var showPayment = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    CFNavBar(title: "Confirm Booking", onBack: { dismiss() })
                    Text("Appointment Summary")
                        .font(CFFont.semibold(15)).foregroundColor(.cfTextSecondary)
                        .padding(.top, CFSpacing.md)

                    if let doctor = appointmentVM.selectedDoctor {
                        CFCard {
                            VStack(alignment: .leading, spacing: CFSpacing.md) {
                                Text("Doctor Details").font(CFFont.semibold(15)).foregroundColor(.white)
                                HStack(spacing: CFSpacing.md) {
                                    DoctorAvatar(initials: doctor.initials, color: doctor.initialsColor, size: 48)
                                    VStack(alignment: .leading) {
                                        Text(doctor.name).font(CFFont.semibold(15)).foregroundColor(.white)
                                        Text(doctor.specialty).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                                    }
                                }
                                Divider().background(Color.cfDivider)
                                Text("Date & Time").font(CFFont.semibold(15)).foregroundColor(.white)
                                InfoRow(label: "Date", value: appointmentVM.selectedDate.formatted(date: .long, time: .omitted))
                                if let slot = appointmentVM.selectedTimeSlot {
                                    InfoRow(label: "Time", value: slot.time)
                                }
                                Divider().background(Color.cfDivider)
                                Text("Payment Details").font(CFFont.semibold(15)).foregroundColor(.white)
                                InfoRow(label: "Consultation Fee", value: "Rs. \(doctor.consultationFee)")
                                InfoRow(label: "Service Charge",   value: "Rs. \(doctor.serviceCharge)")
                                Divider().background(Color.cfDivider)
                                InfoRow(label: "Total", value: "Rs. \(doctor.totalFee)",
                                        labelColor: .white, valueColor: .cfAccentLight)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md).padding(.top, CFSpacing.md)
                    }

                    CFPrimaryButton("Proceed to Payment") { showPayment = true }
                        .padding(.horizontal, CFSpacing.md).padding(.vertical, CFSpacing.lg)
                }
            }
        }
        .navigationDestination(isPresented: $showPayment) {
            PaymentView()
                .environmentObject(appointmentVM)
                .environmentObject(appState)
        }
    }
}

// MARK: - Payment View
struct PaymentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @State private var selectedPayment  = "Credit/Debit Card"
    @State private var showConfirmation = false
    let paymentMethods = ["Credit/Debit Card","Mobile Wallet","Bank Transfer","Pay at Clinic"]

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            VStack(spacing: 0) {
                ZStack {
                    LinearGradient.cfPrimaryGradient
                    VStack { CFNavBar(title: "Payment", isDark: true, onBack: { dismiss() }); Spacer() }
                }
                .frame(height: 80)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {
                        if let doctor = appointmentVM.selectedDoctor {
                            VStack(spacing: CFSpacing.sm) {
                                InfoRow(label: "Consultation Fee", value: "Rs. \(doctor.consultationFee)",
                                        labelColor: .cfTextSecondary, valueColor: Color.cfTextDark)
                                InfoRow(label: "Service Charge",   value: "Rs. \(doctor.serviceCharge)",
                                        labelColor: .cfTextSecondary, valueColor: Color.cfTextDark)
                                Divider()
                                InfoRow(label: "Total", value: "Rs. \(doctor.totalFee)",
                                        labelColor: Color.cfTextDark, valueColor: Color.cfAccent)
                            }
                            .padding().background(Color.cfInputBG).cornerRadius(CFRadius.lg)
                        }
                        Text("Payment Method")
                            .font(CFFont.semibold(16)).foregroundColor(Color.cfTextDark)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ForEach(paymentMethods, id: \.self) { method in
                            HStack {
                                Image(systemName: paymentIcon(method)).foregroundColor(Color.cfAccent).frame(width: 24)
                                Text(method).font(CFFont.medium(15)).foregroundColor(Color.cfTextDark)
                                Spacer()
                                Image(systemName: selectedPayment == method ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(selectedPayment == method ? Color.cfAccent : .cfTextSecondary)
                            }
                            .padding().background(Color.cfInputBG).cornerRadius(CFRadius.md)
                            .onTapGesture { selectedPayment = method }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md).padding(.vertical, CFSpacing.md)
                }

                if let doctor = appointmentVM.selectedDoctor {
                    CFPrimaryButton("Pay Rs. \(doctor.totalFee)") {
                        appointmentVM.confirmBooking()
                        showConfirmation = true
                    }
                    .padding(.horizontal, CFSpacing.md).padding(.bottom, 48)
                }
            }
        }
        .navigationDestination(isPresented: $showConfirmation) {
            AppointmentConfirmationView()
                .environmentObject(appointmentVM)
                .environmentObject(appState)
        }
    }

    func paymentIcon(_ method: String) -> String {
        switch method {
        case "Credit/Debit Card": return "creditcard.fill"
        case "Mobile Wallet":     return "iphone"
        case "Bank Transfer":     return "building.columns.fill"
        default:                  return "mappin.circle.fill"
        }
    }
}

// MARK: - Appointment Confirmation
struct AppointmentConfirmationView: View {
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var showDirections      = false
    @State private var calendarAdded       = false
    @State private var calendarDenied      = false
    @State private var showCalendarToast   = false
    @State private var calendarToastMsg    = ""
    @State private var pulseCheck          = false
    @State private var cardVisible         = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: CFSpacing.lg) {
                    Spacer().frame(height: 60)

                    // ── Animated success icon ─────────────────────
                    ZStack {
                        Circle()
                            .fill(Color.cfAccent.opacity(0.10))
                            .frame(width: pulseCheck ? 160 : 140, height: pulseCheck ? 160 : 140)
                            .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulseCheck)
                        Circle()
                            .fill(Color.cfAccent.opacity(0.20))
                            .frame(width: 110, height: 110)
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 64))
                            .foregroundColor(.cfAccentLight)
                    }
                    .onAppear { pulseCheck = true }

                    // ── Heading ───────────────────────────────────
                    VStack(spacing: 6) {
                        Text("Appointment Confirmed!")
                            .font(CFFont.bold(24)).foregroundColor(.white)
                        Text("Your appointment has been booked successfully.")
                            .font(CFFont.regular(14)).foregroundColor(.cfTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, CFSpacing.lg)
                    }

                    // ── Detail card ───────────────────────────────
                    if let doctor = appointmentVM.selectedDoctor {
                        CFCard {
                            VStack(alignment: .leading, spacing: CFSpacing.md) {
                                HStack {
                                    Text("Appointment Details")
                                        .font(CFFont.semibold(16)).foregroundColor(.white)
                                    Spacer()
                                    // Calendar badge if already added
                                    if calendarAdded {
                                        HStack(spacing: 4) {
                                            Image(systemName: "calendar.badge.checkmark")
                                                .font(.system(size: 12, weight: .semibold))
                                            Text("In Calendar")
                                                .font(CFFont.medium(11))
                                        }
                                        .foregroundColor(Color.cfGreen)
                                        .padding(.horizontal, 8).padding(.vertical, 4)
                                        .background(Color.cfGreen.opacity(0.12))
                                        .cornerRadius(CFRadius.pill)
                                        .transition(.scale.combined(with: .opacity))
                                    }
                                }

                                HStack(spacing: CFSpacing.sm) {
                                    DoctorAvatar(initials: doctor.initials,
                                                 color: doctor.initialsColor, size: 48)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(doctor.name).font(CFFont.semibold(15)).foregroundColor(.white)
                                        Text(doctor.specialty).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                                    }
                                    Spacer()
                                    StatusBadge(text: "Confirmed", color: .cfGreen)
                                }

                                Divider().background(Color.cfDivider)

                                InfoRow(label: "Date",
                                        value: appointmentVM.selectedDate.formatted(date: .long, time: .omitted))
                                if let slot = appointmentVM.selectedTimeSlot {
                                    InfoRow(label: "Time",  value: slot.time)
                                }
                                InfoRow(label: "Token Number", value: "A42")
                                InfoRow(label: "Location",     value: "Room 203 - General OPD")

                                Divider().background(Color.cfDivider)

                                InfoRow(label: "Consultation Fee", value: "Rs. \(doctor.consultationFee)")
                                InfoRow(label: "Service Charge",   value: "Rs. \(doctor.serviceCharge)")
                                InfoRow(label: "Total Paid",
                                        value: "Rs. \(doctor.totalFee)", valueColor: .cfGreen)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .opacity(cardVisible ? 1 : 0)
                        .offset(y: cardVisible ? 0 : 24)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2), value: cardVisible)
                    }

                    // ── QR code ───────────────────────────────────
                    VStack(spacing: CFSpacing.sm) {
                        ZStack {
                            RoundedRectangle(cornerRadius: CFRadius.md)
                                .fill(Color.white).frame(width: 120, height: 120)
                                .shadow(color: Color.black.opacity(0.12), radius: 8, y: 4)
                            Image(systemName: "qrcode")
                                .font(.system(size: 76)).foregroundColor(Color.cfTextDark)
                        }
                        Text("Show this QR code at check-in")
                            .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                    }

                    // ── Action buttons ────────────────────────────
                    VStack(spacing: CFSpacing.md) {

                        // ① View My Appointments
                        CFPrimaryButton("View My Appointments") {
                            // Push appointments list into Services tab stack
                            appState.servicesNavigationPath.append("appointments")
                        }

                        // ② Get Directions
                        Button { showDirections = true } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "map.fill").font(.system(size: 15))
                                Text("Get Directions").font(CFFont.semibold(16))
                            }
                            .foregroundColor(Color.cfAccentLight)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(Color.cfAccent.opacity(0.15))
                            .cornerRadius(CFRadius.pill)
                            .overlay(RoundedRectangle(cornerRadius: CFRadius.pill)
                                .stroke(Color.cfAccentLight, lineWidth: 1.5))
                        }

                        // ③ Add to Calendar
                        Button {
                            addToCalendar()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: calendarAdded
                                      ? "calendar.badge.checkmark"
                                      : "calendar.badge.plus")
                                    .font(.system(size: 15))
                                Text(calendarAdded ? "Added to Calendar" : "Add to Calendar")
                                    .font(CFFont.semibold(15))
                            }
                            .foregroundColor(calendarAdded ? Color.cfGreen : Color.cfAccentLight)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(
                                (calendarAdded ? Color.cfGreen : Color.cfAccentLight).opacity(0.10)
                            )
                            .cornerRadius(CFRadius.pill)
                            .overlay(
                                RoundedRectangle(cornerRadius: CFRadius.pill)
                                    .stroke(
                                        calendarAdded ? Color.cfGreen : Color.cfAccentLight,
                                        lineWidth: 1.5
                                    )
                            )
                            .animation(.spring(response: 0.35, dampingFraction: 0.75), value: calendarAdded)
                        }
                        .disabled(calendarAdded)
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 48)
                }
            }

            // ── Toast overlay ─────────────────────────────────────
            if showCalendarToast {
                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        Image(systemName: calendarDenied ? "calendar.badge.exclamationmark" : "calendar.badge.checkmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(calendarDenied ? Color.cfOrange : Color.cfGreen)
                        Text(calendarToastMsg)
                            .font(CFFont.medium(14))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: CFRadius.lg)
                            .fill(Color(hex: "#1A2B50"))
                            .shadow(color: Color.black.opacity(0.25), radius: 12, y: 4)
                    )
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 100)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: showCalendarToast)
            }
        }
        .navigationBarHidden(true)
        .onAppear { cardVisible = true }
        .navigationDestination(isPresented: $showDirections) {
            AppointmentDirectionsView(
                destination:     "Room 203 - General OPD",
                doctorName:      appointmentVM.selectedDoctor?.name ?? "",
                appointmentTime: appointmentVM.selectedTimeSlot?.time ?? ""
            )
        }
    }

    // MARK: - EventKit calendar integration
    private func addToCalendar() {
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
                if granted {
                    let event        = EKEvent(eventStore: store)
                    event.title      = "Appointment – \(appointmentVM.selectedDoctor?.name ?? "Doctor")"
                    event.notes      = "Token: A42 · Room 203 – General OPD\nConsultation Fee: Rs. \(appointmentVM.selectedDoctor?.consultationFee ?? 0)"
                    event.location   = "Room 203 – General OPD"
                    event.calendar   = store.defaultCalendarForNewEvents

                    // Build the event start time from selectedDate + time slot string
                    let base = appointmentVM.selectedDate
                    let cal  = Calendar.current
                    var comps = cal.dateComponents([.year, .month, .day], from: base)

                    if let timeStr = appointmentVM.selectedTimeSlot?.time {
                        let tf = DateFormatter()
                        tf.dateFormat = "h:mm a"
                        if let parsed = tf.date(from: timeStr) {
                            let tc = cal.dateComponents([.hour, .minute], from: parsed)
                            comps.hour   = tc.hour
                            comps.minute = tc.minute
                        }
                    } else {
                        comps.hour = 9; comps.minute = 0
                    }

                    event.startDate = cal.date(from: comps) ?? base
                    event.endDate   = event.startDate.addingTimeInterval(30 * 60) // 30 min

                    do {
                        try store.save(event, span: .thisEvent)
                        withAnimation {
                            calendarAdded     = true
                            calendarDenied    = false
                            calendarToastMsg  = "Appointment saved to your calendar!"
                            showCalendarToast = true
                        }
                        // Mark in view model so list badge shows
                        appointmentVM.markLastBookingCalendarAdded()
                    } catch {
                        withAnimation {
                            calendarDenied    = true
                            calendarToastMsg  = "Could not save event. Please try manually."
                            showCalendarToast = true
                        }
                    }
                } else {
                    withAnimation {
                        calendarDenied    = true
                        calendarToastMsg  = "Calendar access denied. Enable in Settings."
                        showCalendarToast = true
                    }
                }
                // Auto-dismiss toast after 3 s
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation { showCalendarToast = false }
                }
            }
        }
    }
}
