import SwiftUI

// MARK: - Appointments List
struct AppointmentsListView: View {
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @State private var showBookAppointment  = false
    @State private var selectedAppointment: Appointment?
    @State private var showCancelConfirm    = false
    @State private var appointmentToCancel: Appointment?

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.cfPrimaryGradient.ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        Text("My Appointments")
                            .font(CFFont.bold(22))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, 60)

                    // Filter tabs
                    HStack(spacing: 0) {
                        ForEach(AppointmentStatus.allCases, id: \.self) { status in
                            Button {
                                appointmentVM.currentFilter = status
                            } label: {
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
                                            AppointmentCard(appointment: appt, onTap: {
                                                selectedAppointment = appt
                                            }, onCancel: {
                                                appointmentToCancel = appt
                                                showCancelConfirm = true
                                            })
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

                // FAB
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
                BookAppointmentView().environmentObject(appointmentVM)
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

// MARK: - Appointment Card
struct AppointmentCard: View {
    let appointment: Appointment
    let onTap: () -> Void
    let onCancel: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    DoctorAvatar(initials: appointment.doctor.initials,
                                 color: appointment.doctor.initialsColor, size: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(appointment.doctor.name)
                            .font(CFFont.semibold(15))
                            .foregroundColor(.white)
                        Text(appointment.doctor.specialty)
                            .font(CFFont.regular(13))
                            .foregroundColor(.cfTextSecondary)
                        Text("\(appointment.doctor.experience) years experience")
                            .font(CFFont.regular(12))
                            .foregroundColor(.cfTextSecondary)
                    }
                    Spacer()
                    StatusBadge(
                        text: appointment.status.rawValue,
                        color: appointment.status == .upcoming ? .cfGreen : .cfTextSecondary
                    )
                }

                Divider()
                    .background(Color.cfDivider)
                    .padding(.vertical, CFSpacing.sm)

                HStack {
                    Label(appointment.time,          systemImage: "clock")
                    Spacer()
                    Label("Room \(appointment.room)", systemImage: "location")
                }
                .font(CFFont.regular(13))
                .foregroundColor(.cfTextSecondary)

                if appointment.status == .upcoming {
                    HStack(spacing: CFSpacing.md) {
                        Button {} label: {
                            Text("Get Directions")
                                .font(CFFont.medium(13))
                                .foregroundColor(.cfAccentLight)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.cfAccent.opacity(0.15))
                                .cornerRadius(CFRadius.sm)
                        }

                        Button(action: onCancel) {
                            Text("Cancel")
                                .font(CFFont.medium(13))
                                .foregroundColor(.cfRed)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.cfRed.opacity(0.1))
                                .cornerRadius(CFRadius.sm)
                        }
                    }
                    .padding(.top, CFSpacing.sm)
                }
            }
            .padding(CFSpacing.md)
            .background(Color.cfCardBG)
            .cornerRadius(CFRadius.lg)
        }
    }
}

// MARK: - Appointment Detail View
struct AppointmentDetailView: View {
    let appointment: Appointment
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showCancel = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    CFNavBar(title: "Appointment Details", onBack: { dismiss() })

                    Text("Upcoming Appointment")
                        .font(CFFont.medium(13))
                        .foregroundColor(.cfTextSecondary)
                        .padding(.top, CFSpacing.md)

                    Text(appointment.date.formatted(date: .long, time: .omitted))
                        .font(CFFont.bold(20))
                        .foregroundColor(.white)
                        .padding(.top, 4)

                    CFCard {
                        VStack(alignment: .leading, spacing: CFSpacing.md) {
                            Text("Doctor Information")
                                .font(CFFont.semibold(15))
                                .foregroundColor(.white)
                            HStack {
                                DoctorAvatar(initials: appointment.doctor.initials,
                                             color: appointment.doctor.initialsColor, size: 50)
                                VStack(alignment: .leading) {
                                    Text(appointment.doctor.name)
                                        .font(CFFont.semibold(15))
                                        .foregroundColor(.white)
                                    Text(appointment.doctor.specialty)
                                        .font(CFFont.regular(13))
                                        .foregroundColor(.cfTextSecondary)
                                    Text("\(appointment.doctor.experience) years experience")
                                        .font(CFFont.regular(12))
                                        .foregroundColor(.cfTextSecondary)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)

                    CFCard {
                        VStack(alignment: .leading, spacing: CFSpacing.sm) {
                            Text("Location").font(CFFont.semibold(15)).foregroundColor(.white)
                            HStack {
                                Image(systemName: "location.fill").foregroundColor(.cfAccentLight)
                                Text(appointment.location)
                                    .font(CFFont.regular(14))
                                    .foregroundColor(.cfTextSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)

                    CFCard {
                        VStack(alignment: .leading, spacing: CFSpacing.sm) {
                            Text("Appointment Details")
                                .font(CFFont.semibold(15))
                                .foregroundColor(.white)
                            InfoRow(label: "Token Number",    value: appointment.tokenNumber)
                            InfoRow(label: "Time",            value: appointment.time)
                            InfoRow(label: "Consultation Fee",value: "Rs. \(appointment.consultationFee)")
                            InfoRow(label: "Payment Status",  value: appointment.paymentStatus.rawValue,
                                    valueColor: appointment.paymentStatus == .paid ? .cfGreen : .cfOrange)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)

                    CFCard {
                        VStack(alignment: .leading, spacing: CFSpacing.sm) {
                            Text("Cancellation Policy")
                                .font(CFFont.semibold(15))
                                .foregroundColor(.white)
                            PolicyRow(text: "Free cancellation up to 24 hours before")
                            PolicyRow(text: "50% Refund within 24 hours")
                            PolicyRow(text: "No refund within 2 hours")
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)

                    VStack(spacing: CFSpacing.md) {
                        CFPrimaryButton("Get Directions") {}
                        Button { dismiss() } label: {
                            Text("Add to Calendar")
                                .font(CFFont.medium(15))
                                .foregroundColor(.cfTextSecondary)
                        }
                        CFPrimaryButton("Cancel Appointment", style: .destructive) {
                            showCancel = true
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

// MARK: - Cancel Appointment View
struct CancelAppointmentView: View {
    let appointment: Appointment
    let onConfirm: () -> Void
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
                        .font(.system(size: 44))
                        .foregroundColor(.cfOrange)
                }

                Text("Cancel Appointment?")
                    .font(CFFont.bold(22))
                    .foregroundColor(.white)

                Text("Are you sure you want to cancel this appointment?")
                    .font(CFFont.regular(15))
                    .foregroundColor(.cfTextSecondary)
                    .multilineTextAlignment(.center)

                CFCard {
                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                        InfoRow(label: "Upcoming Appointment",
                                value: appointment.date.formatted(date: .abbreviated, time: .omitted))
                        InfoRow(label: "Time",   value: appointment.time)
                        InfoRow(label: "Doctor", value: appointment.doctor.name)
                        InfoRow(label: "Consultation Fee", value: "Rs. \(appointment.consultationFee)")
                    }
                }
                .padding(.horizontal, CFSpacing.md)

                Spacer()

                VStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("Yes, Cancel Appointment", style: .destructive, action: onConfirm)
                    CFPrimaryButton("No, Keep Appointment", style: .outline) { dismiss() }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
    }
}
