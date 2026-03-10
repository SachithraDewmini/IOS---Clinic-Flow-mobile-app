//
//  AppointmentViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Book Appointment - Date Selection
struct BookAppointmentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @State private var selectedDate = Date()
    @State private var displayMonth = Date()
    @State private var showDoctors  = false

    /// Optional specialty pre-filter passed in from ServiceSelectionView
    var initialSpecialty: String? = nil

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            VStack(spacing: 0) {
                ZStack {
                    LinearGradient.cfPrimaryGradient
                    VStack { CFNavBar(title: "Book Appointment", isDark: true, onBack: { dismiss() }); Spacer() }
                }
                .frame(height: 80)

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
            SelectDoctorView(initialSpecialty: initialSpecialty)
                .environmentObject(appointmentVM)
                .environmentObject(appState)
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Calendar View (Date Picker)
struct CalendarView: View {
    @Binding var selectedDate: Date
    @Binding var displayMonth: Date
    let days = ["Su","Mo","Tu","We","Th","Fr","Sa"]

    var body: some View {
        VStack(spacing: CFSpacing.sm) {
            HStack {
                Button {
                    displayMonth = Calendar.current.date(byAdding: .month, value: -1, to: displayMonth) ?? displayMonth
                } label: {
                    Image(systemName: "chevron.left").foregroundColor(Color.cfTextDark)
                }
                Spacer()
                Text(displayMonth.formatted(.dateTime.month(.wide).year()))
                    .font(CFFont.semibold(16)).foregroundColor(Color.cfTextDark)
                Spacer()
                Button {
                    displayMonth = Calendar.current.date(byAdding: .month, value: 1, to: displayMonth) ?? displayMonth
                } label: {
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
                    } else {
                        Color.clear.frame(width: 36, height: 36)
                    }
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
        for day in 1...daysInMonth {
            dates.append(cal.date(byAdding: .day, value: day - 1, to: startOfMonth))
        }
        return dates
    }
}

// MARK: - Select Doctor View
struct SelectDoctorView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState

    /// Pre-selected specialty coming from ServiceSelectionView (nil = show All)
    var initialSpecialty: String? = nil

    @State private var selectedSpecialty: String = "All"
    @State private var showDoctorProfile: Doctor? = nil
    @State private var showTimeSlots = false

    // All unique specialties derived from the doctor list
    private var allSpecialties: [String] {
        let specs = appointmentVM.availableDoctors.map { $0.specialty }
        return Array(NSOrderedSet(array: specs)) as! [String]
    }

    // Doctors filtered by selected specialty chip
    private var filteredDoctors: [Doctor] {
        guard selectedSpecialty != "All" else { return appointmentVM.availableDoctors }
        return appointmentVM.availableDoctors.filter { $0.specialty == selectedSpecialty }
    }

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Blue Header ──────────────────────────────
                ZStack(alignment: .bottom) {
                    LinearGradient.cfPrimaryGradient

                    VStack(alignment: .leading, spacing: 2) {
                        CFNavBar(title: "Available Doctors", isDark: true, onBack: { dismiss() })
                        Text("\(filteredDoctors.count) doctors found")
                            .font(CFFont.regular(13))
                            .foregroundColor(.white.opacity(0.75))
                            .padding(.horizontal, CFSpacing.md)
                            .padding(.bottom, 10)
                    }
                }
                .frame(height: 100)

                // ── Specialty Filter Chips ────────────────────
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        SpecialtyChip(title: "All",
                                      icon: "square.grid.2x2.fill",
                                      isSelected: selectedSpecialty == "All") {
                            selectedSpecialty = "All"
                        }
                        ForEach(allSpecialties, id: \.self) { spec in
                            SpecialtyChip(title: spec,
                                          icon: specialtyIcon(spec),
                                          isSelected: selectedSpecialty == spec) {
                                selectedSpecialty = spec
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.sm)
                }

                Divider()

                // ── Doctor List ───────────────────────────────
                if filteredDoctors.isEmpty {
                    Spacer()
                    VStack(spacing: CFSpacing.md) {
                        Image(systemName: "person.slash").font(.system(size: 40)).foregroundColor(.cfTextSecondary)
                        Text("No doctors available").font(CFFont.semibold(16)).foregroundColor(Color.cfTextDark)
                        Text("Try a different specialty").font(CFFont.regular(14)).foregroundColor(.cfTextSecondary)
                    }
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: CFSpacing.md) {
                            ForEach(filteredDoctors) { doctor in
                                DoctorListCard(
                                    doctor: doctor,
                                    isSelected: appointmentVM.selectedDoctor?.id == doctor.id
                                ) {
                                    showDoctorProfile = doctor
                                } onBook: {
                                    appointmentVM.selectedDoctor = doctor
                                    showTimeSlots = true
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, CFSpacing.md)
                        .padding(.bottom, CFSpacing.lg)
                    }
                }
            }

        }
        .navigationBarHidden(true)
        .onAppear {
            // Pre-select specialty coming from service selection
            if let init_spec = initialSpecialty {
                selectedSpecialty = init_spec
            }
            // Clear any previously selected doctor when entering screen
            appointmentVM.selectedDoctor = nil
        }
        .sheet(item: $showDoctorProfile) { doctor in
            DoctorProfileView(doctor: doctor) {
                appointmentVM.selectedDoctor = doctor
                showDoctorProfile = nil
                showTimeSlots = true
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
        case "Cardiologist":      return "heart.fill"
        case "General Physician": return "cross.case.fill"
        case "Pediatrician":      return "figure.child"
        case "Dermatologist":     return "sun.max.fill"
        case "Neurologist":       return "brain.head.profile"
        case "Orthopedic":        return "figure.walk"
        default:                  return "stethoscope"
        }
    }
}

// MARK: - Specialty Filter Chip
private struct SpecialtyChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(title)
                    .font(CFFont.medium(13))
            }
            .foregroundColor(isSelected ? .white : Color.cfTextDark)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.cfAccent : Color.cfInputBG)
            .cornerRadius(CFRadius.pill)
            .overlay(
                RoundedRectangle(cornerRadius: CFRadius.pill)
                    .stroke(isSelected ? Color.clear : Color.cfTextSecondary.opacity(0.2), lineWidth: 1)
            )
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Doctor List Card
struct DoctorListCard: View {
    let doctor: Doctor
    var isSelected: Bool = false
    let onTap:  () -> Void   // View Profile
    let onBook: () -> Void   // Book

    var body: some View {
        VStack(spacing: 0) {
            // ── Top row ───────────────────────────────────────
            HStack(alignment: .top, spacing: CFSpacing.md) {
                DoctorAvatar(initials: doctor.initials, color: doctor.initialsColor, size: 52)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(doctor.name)
                            .font(CFFont.semibold(15))
                            .foregroundColor(Color.cfTextDark)
                        Spacer()
                        Text("Rs. \(doctor.consultationFee)")
                            .font(CFFont.bold(14))
                            .foregroundColor(Color.cfAccent)
                    }

                    // Specialty badge + availability badge
                    HStack(spacing: 6) {
                        Text(doctor.specialty)
                            .font(CFFont.medium(11))
                            .foregroundColor(Color(hex: doctor.initialsColor))
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Color(hex: doctor.initialsColor).opacity(0.12))
                            .cornerRadius(CFRadius.pill)

                        Spacer()

                        if doctor.availableToday {
                            HStack(spacing: 3) {
                                Circle().fill(Color.cfGreen).frame(width: 6, height: 6)
                                Text("Today")
                                    .font(CFFont.medium(11))
                                    .foregroundColor(.cfGreen)
                            }
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Color.cfGreen.opacity(0.10))
                            .cornerRadius(CFRadius.pill)
                        } else {
                            Text("Next: Nov 13")
                                .font(CFFont.regular(11))
                                .foregroundColor(.cfTextSecondary)
                        }
                    }

                    // Rating + experience
                    HStack(spacing: CFSpacing.md) {
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 11))
                                .foregroundColor(.cfOrange)
                            Text("\(doctor.rating, specifier: "%.1f") (\(doctor.reviewCount))")
                                .font(CFFont.regular(12))
                                .foregroundColor(.cfTextSecondary)
                        }
                        HStack(spacing: 3) {
                            Image(systemName: "briefcase.fill")
                                .font(.system(size: 11))
                                .foregroundColor(.cfTextSecondary)
                            Text("\(doctor.experience) yrs exp")
                                .font(CFFont.regular(12))
                                .foregroundColor(.cfTextSecondary)
                        }
                    }
                }
            }
            .padding(CFSpacing.md)

            Divider().padding(.horizontal, CFSpacing.md)

            // ── Action buttons ────────────────────────────────
            HStack(spacing: CFSpacing.sm) {
                Button(action: onTap) {
                    HStack(spacing: 5) {
                        Image(systemName: "person.circle").font(.system(size: 14))
                        Text("View Profile").font(CFFont.medium(14))
                    }
                    .foregroundColor(Color.cfAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.cfInputBG)
                    .cornerRadius(CFRadius.md)
                }

                Button(action: onBook) {
                    HStack(spacing: 5) {
                        Image(systemName: "calendar.badge.plus").font(.system(size: 14))
                        Text("Book").font(CFFont.semibold(14))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.cfAccent)
                    .cornerRadius(CFRadius.md)
                }
            }
            .padding(.horizontal, CFSpacing.md)
            .padding(.vertical, CFSpacing.sm)
        }
        .background(Color.white)
        .cornerRadius(CFRadius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: CFRadius.lg)
                .stroke(isSelected ? Color.cfAccent : Color.cfTextSecondary.opacity(0.15), lineWidth: isSelected ? 2 : 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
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
        .navigationBarHidden(true)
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
        .navigationBarHidden(true)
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
        .navigationBarHidden(true)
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
        .navigationBarHidden(true)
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

    @State private var showDirections    = false
    @State private var calendarAdded     = false
    @State private var showCalendarToast = false
    @State private var pulseCheck        = false
    @State private var cardVisible       = false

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
                        Circle().fill(Color.cfAccent.opacity(0.20)).frame(width: 110, height: 110)
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 64)).foregroundColor(.cfAccentLight)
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
                                Text("Appointment Details")
                                    .font(CFFont.semibold(16)).foregroundColor(.white)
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
                                    InfoRow(label: "Time", value: slot.time)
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

                        // View My Appointments
                        CFPrimaryButton("View My Appointments") {
                            appState.servicesNavigationPath = NavigationPath()
                            appState.servicesNavigationPath.append("appointments")
                            withAnimation { appState.selectedTab = 1 }
                        }

                        // Get Directions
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

                        // Add to Calendar (in-app — no device permissions)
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
                            .foregroundColor(calendarAdded ? Color.cfTeal : Color.cfAccentLight)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background((calendarAdded ? Color.cfTeal : Color.cfAccentLight).opacity(0.10))
                            .cornerRadius(CFRadius.pill)
                            .overlay(RoundedRectangle(cornerRadius: CFRadius.pill)
                                .stroke(calendarAdded ? Color.cfTeal : Color.cfAccentLight, lineWidth: 1.5))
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
                        Image(systemName: "calendar.badge.checkmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.cfTeal)
                        Text("Saved to your app calendar!")
                            .font(CFFont.medium(14)).foregroundColor(.white)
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

    // MARK: - In-app calendar save (no device permissions)
    private func addToCalendar() {
        appointmentVM.addLastBookingToAppCalendar()
        withAnimation {
            calendarAdded     = true
            showCalendarToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation { showCalendarToast = false }
        }
    }
}
