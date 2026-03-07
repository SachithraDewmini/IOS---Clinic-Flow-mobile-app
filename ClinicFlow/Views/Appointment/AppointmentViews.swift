//
//  AppointmentViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI
import EventKit

// MARK: - Book Appointment - Date Selection
struct BookAppointmentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState: AppState
    @State private var selectedDate = Date()
    @State private var displayMonth = Date()
    @State private var showDoctors  = false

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
    @State private var specialty = "All Specialties"
    @State private var showDoctorProfile: Doctor?
    @State private var showTimeSlots = false

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            VStack(spacing: 0) {
                ZStack {
                    LinearGradient.cfPrimaryGradient
                    VStack { CFNavBar(title: "Available Doctors", isDark: true, onBack: { dismiss() }); Spacer() }
                }
                .frame(height: 80)

                HStack {
                    Text("Specialty").font(CFFont.medium(14)).foregroundColor(.cfTextSecondary)
                    Spacer()
                    HStack {
                        Text(specialty).font(CFFont.medium(14)).foregroundColor(Color.cfTextDark)
                        Image(systemName: "chevron.down").font(.system(size: 12)).foregroundColor(.cfTextSecondary)
                    }
                    .padding(.horizontal, CFSpacing.md).padding(.vertical, 8)
                    .background(Color.cfInputBG).cornerRadius(CFRadius.md)
                }
                .padding(.horizontal, CFSpacing.md).padding(.vertical, CFSpacing.md)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {
                        ForEach(appointmentVM.availableDoctors) { doctor in
                            DoctorListCard(doctor: doctor) {
                                showDoctorProfile = doctor
                            } onBook: {
                                appointmentVM.selectedDoctor = doctor
                                showTimeSlots = true
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md).padding(.bottom, 32)
                }

                CFPrimaryButton("Continue") {
                    if appointmentVM.selectedDoctor != nil { showTimeSlots = true }
                }
                .padding(.horizontal, CFSpacing.md).padding(.bottom, 48)
            }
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
}

// MARK: - Doctor List Card
struct DoctorListCard: View {
    let doctor: Doctor
    let onTap:  () -> Void
    let onBook: () -> Void

    var body: some View {
        HStack(spacing: CFSpacing.md) {
            DoctorAvatar(initials: doctor.initials, color: doctor.initialsColor, size: 50)
            VStack(alignment: .leading, spacing: 4) {
                Text(doctor.name).font(CFFont.semibold(15)).foregroundColor(Color.cfTextDark)
                Text(doctor.specialty).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                if doctor.availableToday {
                    HStack(spacing: 4) {
                        Circle().fill(Color.cfGreen).frame(width: 6, height: 6)
                        Text("Available Today").font(CFFont.regular(12)).foregroundColor(.cfGreen)
                    }
                } else {
                    Text("Next available Nov 13").font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                }
            }
            Spacer()
            Text("Rs. \(doctor.consultationFee)").font(CFFont.semibold(14)).foregroundColor(Color.cfAccent)
        }
        .padding(CFSpacing.md)
        .background(Color.cfInputBG).cornerRadius(CFRadius.lg)
        .onTapGesture(perform: onTap)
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
    @State private var showDirections = false
    @State private var showCalendar   = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: CFSpacing.lg) {
                    Spacer().frame(height: 60)

                    // ── Success icon ──────────────────────────────
                    ZStack {
                        Circle().fill(Color.cfAccent.opacity(0.12)).frame(width: 140, height: 140)
                        Circle().fill(Color.cfAccent.opacity(0.22)).frame(width: 105, height: 105)
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 64)).foregroundColor(.cfAccentLight)
                    }

                    // ── Heading ───────────────────────────────────
                    VStack(spacing: 6) {
                        Text("Appointment Confirmed!")
                            .font(CFFont.bold(24)).foregroundColor(.white)
                        Text("Your appointment has been booked successfully.")
                            .font(CFFont.regular(14)).foregroundColor(.cfTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, CFSpacing.lg)
                    }

                    // ── Appointment detail card ───────────────────
                    if let doctor = appointmentVM.selectedDoctor {
                        CFCard {
                            VStack(alignment: .leading, spacing: CFSpacing.md) {
                                Text("Appointment Details")
                                    .font(CFFont.semibold(16)).foregroundColor(.white)

                                // Doctor row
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
                    }

                    // ── QR code ───────────────────────────────────
                    VStack(spacing: CFSpacing.sm) {
                        ZStack {
                            RoundedRectangle(cornerRadius: CFRadius.md)
                                .fill(Color.white).frame(width: 110, height: 110)
                            Image(systemName: "qrcode")
                                .font(.system(size: 70)).foregroundColor(Color.cfTextDark)
                        }
                        Text("Show this QR code at check-in")
                            .font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                    }

                    // ── Action buttons ────────────────────────────
                    VStack(spacing: CFSpacing.md) {

                        // View My Appointments → pops entire booking stack, then jumps to Appointments tab
                        CFPrimaryButton("View My Appointments") {
                            appState.appointmentsNavigationPath = NavigationPath()
                            appState.selectedTab = 1
                        }

                        // Get Directions → navigates to directions screen
                        Button { showDirections = true } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "map.fill").font(.system(size: 15))
                                Text("Get Directions").font(CFFont.semibold(16))
                            }
                            .foregroundColor(Color.cfAccentLight)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(Color.cfAccent.opacity(0.15))
                            .cornerRadius(CFRadius.pill)
                            .overlay(
                                RoundedRectangle(cornerRadius: CFRadius.pill)
                                    .stroke(Color.cfAccentLight, lineWidth: 1.5)
                            )
                        }

                        // Add to Calendar
                        Button { showCalendar = true } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "calendar.badge.plus")
                                Text("Add to Calendar")
                            }
                            .font(CFFont.medium(14)).foregroundColor(.cfTextSecondary)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 48)
                }
            }
        }
        .navigationDestination(isPresented: $showDirections) {
            AppointmentDirectionsView(
                destination:     "Room 203 - General OPD",
                doctorName:      appointmentVM.selectedDoctor?.name ?? "",
                appointmentTime: appointmentVM.selectedTimeSlot?.time ?? ""
            )
        }
        .sheet(isPresented: $showCalendar) {
            CalendarAppointmentsSheet(
                appointments:      appointmentVM.appointments,
                newAppointment:    appointmentVM.appointments.last
            )
            .environmentObject(appointmentVM)
        }
    }
}

// MARK: - Calendar Appointments Sheet

struct CalendarAppointmentsSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel

    let appointments: [Appointment]
    let newAppointment: Appointment?

    @State private var selectedMonth: Date = Date()
    @State private var addedToDevice = false
    @State private var permissionDenied = false
    @State private var showSuccessBanner = false

    private var upcomingAppointments: [Appointment] {
        appointments.filter { $0.status == .upcoming }
            .sorted { $0.date < $1.date }
    }

    // Dates that have an upcoming appointment
    private var appointmentDates: Set<String> {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return Set(upcomingAppointments.map { fmt.string(from: $0.date) })
    }

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                // ── Header ─────────────────────────────────────
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                            .background(Color.cfDivider)
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text("My Appointment Calendar")
                        .font(CFFont.bold(17))
                        .foregroundColor(.white)
                    Spacer()
                    // balance the X button
                    Color.clear.frame(width: 32, height: 32)
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.lg)
                .padding(.bottom, CFSpacing.md)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.lg) {

                        // ── Month calendar ──────────────────────
                        CFCard {
                            VStack(spacing: CFSpacing.md) {
                                // Month navigator
                                HStack {
                                    Button {
                                        selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
                                    } label: {
                                        Image(systemName: "chevron.left")
                                            .foregroundColor(.white)
                                            .frame(width: 32, height: 32)
                                            .background(Color.cfDivider)
                                            .clipShape(Circle())
                                    }
                                    Spacer()
                                    Text(selectedMonth.formatted(.dateTime.month(.wide).year()))
                                        .font(CFFont.bold(18))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Button {
                                        selectedMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                                    } label: {
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.white)
                                            .frame(width: 32, height: 32)
                                            .background(Color.cfDivider)
                                            .clipShape(Circle())
                                    }
                                }

                                // Day headers
                                HStack {
                                    ForEach(["Su","Mo","Tu","We","Th","Fr","Sa"], id: \.self) { d in
                                        Text(d)
                                            .font(CFFont.medium(12))
                                            .foregroundColor(.cfTextSecondary)
                                            .frame(maxWidth: .infinity)
                                    }
                                }

                                // Calendar grid
                                let dates = generateMonthDates(for: selectedMonth)
                                let fmt = DateFormatter()
                                let _ = { fmt.dateFormat = "yyyy-MM-dd" }()

                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                                    ForEach(Array(dates.enumerated()), id: \.offset) { _, date in
                                        if let date = date {
                                            let key       = fmt.string(from: date)
                                            let hasAppt   = appointmentDates.contains(key)
                                            let isToday   = Calendar.current.isDateInToday(date)
                                            let isNewAppt = newAppointment.map {
                                                Calendar.current.isDate($0.date, inSameDayAs: date)
                                            } ?? false

                                            ZStack {
                                                Circle()
                                                    .fill(isNewAppt  ? Color.cfGreen :
                                                          hasAppt    ? Color.cfAccent :
                                                          isToday    ? Color.cfDivider :
                                                                       Color.clear)
                                                    .frame(width: 34, height: 34)

                                                if isToday && !hasAppt && !isNewAppt {
                                                    Circle()
                                                        .stroke(Color.cfAccentLight, lineWidth: 1.5)
                                                        .frame(width: 34, height: 34)
                                                }

                                                Text("\(Calendar.current.component(.day, from: date))")
                                                    .font(CFFont.medium(13))
                                                    .foregroundColor(hasAppt || isNewAppt || isToday ? .white : .cfTextSecondary)
                                            }
                                        } else {
                                            Color.clear.frame(width: 34, height: 34)
                                        }
                                    }
                                }

                                // Legend
                                HStack(spacing: CFSpacing.lg) {
                                    LegendDot(color: .cfGreen,       label: "New appointment")
                                    LegendDot(color: .cfAccent,      label: "Upcoming")
                                    LegendDot(color: .cfDivider,     label: "Today")
                                }
                                .padding(.top, 4)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)

                        // ── Upcoming appointments list ───────────
                        VStack(alignment: .leading, spacing: CFSpacing.sm) {
                            Text("UPCOMING APPOINTMENTS")
                                .font(CFFont.semibold(12))
                                .foregroundColor(.cfTextSecondary)
                                .padding(.horizontal, CFSpacing.md)

                            if upcomingAppointments.isEmpty {
                                CFCard {
                                    EmptyStateView(
                                        icon: "calendar.badge.exclamationmark",
                                        title: "No Upcoming Appointments",
                                        message: "Book an appointment to see it here"
                                    )
                                }
                                .padding(.horizontal, CFSpacing.md)
                            } else {
                                ForEach(upcomingAppointments) { appt in
                                    CalendarAppointmentRow(
                                        appointment: appt,
                                        isNew: newAppointment?.id == appt.id
                                    )
                                    .padding(.horizontal, CFSpacing.md)
                                }
                            }
                        }

                        // ── Add to device calendar button ────────
                        VStack(spacing: CFSpacing.sm) {
                            if addedToDevice {
                                HStack(spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.cfGreen)
                                    Text("Added to your device calendar!")
                                        .font(CFFont.medium(14))
                                        .foregroundColor(.cfGreen)
                                }
                                .padding(.vertical, 12)
                            } else if permissionDenied {
                                Text("Calendar access denied. Please enable it in Settings.")
                                    .font(CFFont.regular(13))
                                    .foregroundColor(.cfOrange)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, CFSpacing.lg)
                            } else {
                                CFPrimaryButton("Add to Device Calendar") {
                                    addNewAppointmentToDeviceCalendar()
                                }
                                .padding(.horizontal, CFSpacing.md)
                            }
                        }
                        .padding(.bottom, 48)
                    }
                    .padding(.top, CFSpacing.sm)
                }
            }

            // ── Success banner ──────────────────────────────────
            if showSuccessBanner {
                VStack {
                    HStack(spacing: 8) {
                        Image(systemName: "calendar.badge.checkmark")
                            .foregroundColor(.white)
                        Text("Appointment added to calendar")
                            .font(CFFont.semibold(14))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.sm)
                    .background(Color.cfGreen)
                    .cornerRadius(CFRadius.pill)
                    .shadow(color: Color.cfGreen.opacity(0.4), radius: 8)
                    .padding(.top, 60)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(), value: showSuccessBanner)
            }
        }
    }

    // MARK: Helpers

    private func generateMonthDates(for month: Date) -> [Date?] {
        let cal = Calendar.current
        let startOfMonth = cal.date(from: cal.dateComponents([.year, .month], from: month))!
        let firstWeekday = cal.component(.weekday, from: startOfMonth) - 1
        let daysInMonth  = cal.range(of: .day, in: .month, for: month)!.count
        var dates: [Date?] = Array(repeating: nil, count: firstWeekday)
        for day in 1...daysInMonth {
            dates.append(cal.date(byAdding: .day, value: day - 1, to: startOfMonth))
        }
        return dates
    }

    private func addNewAppointmentToDeviceCalendar() {
        guard let appt = newAppointment else { return }
        let store = EKEventStore()

        store.requestFullAccessToEvents { granted, _ in
            DispatchQueue.main.async {
                guard granted else { permissionDenied = true; return }

                let event       = EKEvent(eventStore: store)
                event.title     = "Appointment – \(appt.doctor.name)"
                event.notes     = "\(appt.doctor.specialty)\nToken: \(appt.tokenNumber)\n\(appt.location)"
                event.calendar  = store.defaultCalendarForNewEvents

                // Parse time string e.g. "10:00 AM"
                let fmt = DateFormatter()
                fmt.dateFormat = "h:mm a"
                let timeDate = fmt.date(from: appt.time)

                var startComps = Calendar.current.dateComponents([.year, .month, .day], from: appt.date)
                if let t = timeDate {
                    let tc = Calendar.current.dateComponents([.hour, .minute], from: t)
                    startComps.hour   = tc.hour
                    startComps.minute = tc.minute
                }
                event.startDate = Calendar.current.date(from: startComps) ?? appt.date
                event.endDate   = event.startDate.addingTimeInterval(3600) // 1 hr slot

                do {
                    try store.save(event, span: .thisEvent)
                    addedToDevice = true
                    showSuccessBanner = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        showSuccessBanner = false
                    }
                } catch {
                    permissionDenied = true
                }
            }
        }
    }
}

// MARK: - Calendar Appointment Row
struct CalendarAppointmentRow: View {
    let appointment: Appointment
    let isNew: Bool

    var body: some View {
        CFCard {
            HStack(spacing: CFSpacing.md) {
                // Date bubble
                VStack(spacing: 2) {
                    Text(appointment.date.formatted(.dateTime.month(.abbreviated)))
                        .font(CFFont.medium(11))
                        .foregroundColor(isNew ? .cfGreen : .cfAccentLight)
                    Text(appointment.date.formatted(.dateTime.day()))
                        .font(CFFont.bold(22))
                        .foregroundColor(.white)
                    Text(appointment.date.formatted(.dateTime.weekday(.abbreviated)))
                        .font(CFFont.medium(11))
                        .foregroundColor(.cfTextSecondary)
                }
                .frame(width: 48)
                .padding(.vertical, CFSpacing.sm)
                .background((isNew ? Color.cfGreen : Color.cfAccent).opacity(0.15))
                .cornerRadius(CFRadius.md)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(appointment.doctor.name)
                            .font(CFFont.semibold(15))
                            .foregroundColor(.white)
                        if isNew {
                            Text("NEW")
                                .font(CFFont.semibold(10))
                                .foregroundColor(.cfGreen)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Color.cfGreen.opacity(0.15))
                                .cornerRadius(CFRadius.pill)
                        }
                    }
                    Text(appointment.doctor.specialty)
                        .font(CFFont.regular(13))
                        .foregroundColor(.cfTextSecondary)
                    HStack(spacing: CFSpacing.md) {
                        Label(appointment.time, systemImage: "clock")
                        Label(appointment.location, systemImage: "mappin")
                    }
                    .font(CFFont.regular(12))
                    .foregroundColor(.cfTextSecondary)
                    .lineLimit(1)
                }

                Spacer()
            }
        }
    }
}

// MARK: - Legend Dot
struct LegendDot: View {
    let color: Color
    let label: String
    var body: some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(label).font(CFFont.regular(11)).foregroundColor(.cfTextSecondary)
        }
    }
}
