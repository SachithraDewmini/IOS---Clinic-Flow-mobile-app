//
//  ServiceSelectionView.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Service Selection View
struct ServiceSelectionView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authVM: AuthViewModel
    @State private var searchText    = ""
    @State private var selectedService: ClinicService?
    @State private var showCheckIn   = false

    let services = SampleData.services

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Select Service", onBack: { dismiss() })

                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.cfTextSecondary)
                    TextField("Search Services, doctors...", text: $searchText)
                        .font(CFFont.regular(15))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, CFSpacing.md)
                .frame(height: 48)
                .background(Color.cfDivider)
                .cornerRadius(CFRadius.md)
                .padding(.horizontal, CFSpacing.md)
                .padding(.vertical, CFSpacing.md)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: CFSpacing.lg) {

                        // General Services
                        VStack(alignment: .leading, spacing: CFSpacing.sm) {
                            SectionHeader(title: ServiceCategory.general.rawValue)
                            HStack(spacing: CFSpacing.md) {
                                ForEach(services.filter { $0.category == .general }) { svc in
                                    GeneralServiceCard(service: svc) {
                                        selectedService = svc
                                        showCheckIn = true
                                    }
                                }
                            }
                            .padding(.horizontal, CFSpacing.md)
                        }

                        ServiceCategorySection(
                            title: ServiceCategory.specialized.rawValue,
                            services: services.filter { $0.category == .specialized }
                        ) { svc in
                            selectedService = svc; showCheckIn = true
                        }

                        ServiceCategorySection(
                            title: ServiceCategory.diagnostic.rawValue,
                            services: services.filter { $0.category == .diagnostic }
                        ) { svc in
                            selectedService = svc; showCheckIn = true
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
        }
        .navigationDestination(isPresented: $showCheckIn) {
            CheckInTypeView(service: selectedService ?? services[0])
                .environmentObject(appState)
                .environmentObject(authVM)
        }
    }
}

// MARK: - General Service Card
struct GeneralServiceCard: View {
    let service: ClinicService
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                Image(systemName: service.iconName)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 48, height: 48)
                    .background(Color(hex: service.color))
                    .cornerRadius(CFRadius.md)

                Text(service.name)
                    .font(CFFont.semibold(14))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)

                if service.isEmergency {
                    Text("Always Open 24/7")
                        .font(CFFont.regular(11))
                        .foregroundColor(Color.cfRed)
                } else {
                    Text("Walk in Floor 1")
                        .font(CFFont.regular(11))
                        .foregroundColor(.cfTextSecondary)
                }
            }
            .padding(CFSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(service.isEmergency ? Color.cfRed.opacity(0.2) : Color.cfCardBG)
            .cornerRadius(CFRadius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: CFRadius.lg)
                    .stroke(service.isEmergency ? Color.cfRed.opacity(0.5) : Color.clear, lineWidth: 1)
            )
        }
    }
}

// MARK: - Service Category Section
struct ServiceCategorySection: View {
    let title: String
    let services: [ClinicService]
    let onSelect: (ClinicService) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: CFSpacing.sm) {
            SectionHeader(title: title)
            VStack(spacing: 1) {
                ForEach(services) { svc in
                    Button { onSelect(svc) } label: {
                        HStack(spacing: CFSpacing.md) {
                            Image(systemName: svc.iconName)
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: svc.color))
                                .frame(width: 36, height: 36)
                                .background(Color(hex: svc.color).opacity(0.15))
                                .cornerRadius(CFRadius.sm)

                            Text(svc.name)
                                .font(CFFont.medium(15))
                                .foregroundColor(.white)

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 13))
                                .foregroundColor(.cfTextSecondary)
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.vertical, CFSpacing.sm)
                        .background(Color.cfCardBG)
                    }
                }
            }
            .cornerRadius(CFRadius.lg)
            .padding(.horizontal, CFSpacing.md)
        }
    }
}

// MARK: - Check-In Type View
struct CheckInTypeView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authVM: AuthViewModel
    let service: ClinicService
    @State private var selectedType: CheckInType = .walking
    @State private var showPatientInfo = false

    enum CheckInType { case walking, appointment }

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Check In", onBack: { dismiss() })

                Text("How would you like to wait today?")
                    .font(CFFont.regular(15))
                    .foregroundColor(.cfTextSecondary)
                    .padding(.top, CFSpacing.lg)

                VStack(spacing: CFSpacing.md) {
                    CheckInTypeCard(
                        icon: "figure.walk",
                        title: "Walking Queue",
                        subtitle: "For walk-in patients and emergencies",
                        points: ["No appointments needed", "Immediate check in", "First come, first served"],
                        badge: "~25 min wait",
                        badgeColor: .cfAccent,
                        isSelected: selectedType == .walking
                    ) { selectedType = .walking }

                    CheckInTypeCard(
                        icon: "calendar.badge.checkmark",
                        title: "Appointment Queue",
                        subtitle: "For patients with scheduled appointments",
                        points: ["Skip the lines", "Reserved Time slot", "Priority Service"],
                        badge: nil,
                        badgeColor: .cfGreen,
                        isSelected: selectedType == .appointment
                    ) { selectedType = .appointment }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.lg)

                Spacer()

                CFPrimaryButton("Continue") { showPatientInfo = true }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 48)
            }
        }
        .navigationDestination(isPresented: $showPatientInfo) {
            PatientInfoView(serviceName: service.name, checkInType: selectedType)
                .environmentObject(appState)
                .environmentObject(authVM)
        }
    }
}

// MARK: - Check-In Type Card
struct CheckInTypeCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let points: [String]
    let badge: String?
    let badgeColor: Color
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundColor(isSelected ? .cfAccentLight : .white)
                    Text(title)
                        .font(CFFont.semibold(16))
                        .foregroundColor(.white)
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.cfAccentLight)
                    }
                }

                Text(subtitle)
                    .font(CFFont.regular(13))
                    .foregroundColor(.cfTextSecondary)

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(points, id: \.self) { pt in
                        HStack(spacing: 6) {
                            Circle().fill(Color.cfTextSecondary).frame(width: 4, height: 4)
                            Text(pt).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                        }
                    }
                }

                if let badge = badge {
                    Text(badge)
                        .font(CFFont.medium(12))
                        .foregroundColor(badgeColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(badgeColor.opacity(0.15))
                        .cornerRadius(CFRadius.pill)
                }
            }
            .padding(CFSpacing.md)
            .background(Color.cfCardBG)
            .cornerRadius(CFRadius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: CFRadius.lg)
                    .stroke(isSelected ? Color.cfAccentLight : Color.clear, lineWidth: 2)
            )
        }
    }
}

// MARK: - Patient Info View
struct PatientInfoView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authVM: AuthViewModel

    let serviceName: String
    let checkInType: CheckInTypeView.CheckInType

    @State private var fullName    = ""
    @State private var phone       = ""
    @State private var nic         = ""
    @State private var dob         = ""
    @State private var complaint   = ""
    @State private var showConfirm = false

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    LinearGradient.cfPrimaryGradient
                    VStack {
                        CFNavBar(title: "Patient Details", isDark: true, onBack: { dismiss() })
                        Spacer()
                    }
                }
                .frame(height: 80)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.lg) {

                        // ── Auto-filled notice ─────────────────────
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.cfGreen)
                                .font(.system(size: 15))
                            Text("Details auto-filled from your profile")
                                .font(CFFont.medium(13))
                                .foregroundColor(.cfGreen)
                            Spacer()
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.vertical, 10)
                        .background(Color.cfGreen.opacity(0.08))
                        .cornerRadius(CFRadius.md)
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, CFSpacing.md)

                        // ── Fields ─────────────────────────────────
                        VStack(spacing: CFSpacing.md) {
                            CFTextField(placeholder: "Full Name",      text: $fullName)
                            CFTextField(placeholder: "Phone Number",   text: $phone, keyboardType: .phonePad)
                            CFTextField(placeholder: "NIC / Passport", text: $nic)
                            CFTextField(placeholder: "Date of Birth",  text: $dob)

                            // Service Type (read-only, pre-filled)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Service Type")
                                    .font(CFFont.medium(13))
                                    .foregroundColor(.cfTextSecondary)
                                HStack {
                                    Image(systemName: "staroflife.fill")
                                        .font(.system(size: 13))
                                        .foregroundColor(.cfAccent)
                                    Text(serviceName)
                                        .font(CFFont.regular(15))
                                        .foregroundColor(Color.cfTextDark)
                                    Spacer()
                                    StatusBadge(text: checkInType == .walking ? "Walk-in" : "Appointment", color: .cfAccent)
                                }
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                                .background(Color.cfInputBG)
                                .cornerRadius(CFRadius.md)
                            }

                            // Chief Complaint
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Chief Complaint (Optional)")
                                    .font(CFFont.medium(13))
                                    .foregroundColor(.cfTextSecondary)
                                TextField("Brief description of your symptoms...",
                                          text: $complaint, axis: .vertical)
                                    .font(CFFont.regular(15))
                                    .foregroundColor(Color.cfTextDark)
                                    .lineLimit(3...5)
                                    .padding(16)
                                    .background(Color.cfInputBG)
                                    .cornerRadius(CFRadius.md)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                    }
                    .padding(.bottom, CFSpacing.xl)
                }

                CFPrimaryButton("Confirm & Get Token") { showConfirm = true }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 48)
                    .padding(.top, CFSpacing.md)
            }
        }
        .onAppear { prefillFromProfile() }
        .navigationDestination(isPresented: $showConfirm) {
            PatientConfirmationView(
                fullName:    fullName,
                phone:       phone,
                nic:         nic,
                dob:         dob,
                serviceName: serviceName,
                checkInType: checkInType == .walking ? "Walk-in Queue" : "Appointment Queue",
                complaint:   complaint
            )
            .environmentObject(appState)
        }
    }

    private func prefillFromProfile() {
        let u = authVM.currentUser
        fullName = u.fullName
        phone    = u.phone
        nic      = u.nicPassport
        dob      = u.dateOfBirth
    }
}

// MARK: - Patient Confirmation View
struct PatientConfirmationView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState

    let fullName:    String
    let phone:       String
    let nic:         String
    let dob:         String
    let serviceName: String
    let checkInType: String
    let complaint:   String

    @State private var showTokenGenerated = false

    var checkInTime: String {
        let f = DateFormatter(); f.timeStyle = .short
        return f.string(from: Date())
    }

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Confirm Details", onBack: { dismiss() })

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {

                        // ── Header icon ────────────────────────────
                        VStack(spacing: CFSpacing.sm) {
                            ZStack {
                                Circle().fill(Color.cfAccent.opacity(0.15)).frame(width: 80, height: 80)
                                Image(systemName: "person.text.rectangle.fill")
                                    .font(.system(size: 36))
                                    .foregroundColor(.cfAccentLight)
                            }
                            Text("Please confirm your details")
                                .font(CFFont.semibold(15))
                                .foregroundColor(.cfTextSecondary)
                        }
                        .padding(.top, CFSpacing.lg)

                        // ── Patient details card ───────────────────
                        CFCard {
                            VStack(alignment: .leading, spacing: CFSpacing.md) {
                                HStack {
                                    Image(systemName: "person.circle.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.cfAccentLight)
                                    Text("Patient Information")
                                        .font(CFFont.semibold(16))
                                        .foregroundColor(.white)
                                }

                                Divider().background(Color.cfDivider)

                                ConfirmRow(icon: "person.fill",       label: "Full Name",   value: fullName)
                                ConfirmRow(icon: "phone.fill",        label: "Phone",       value: phone)
                                ConfirmRow(icon: "creditcard.fill",   label: "NIC/Passport",value: nic.isEmpty ? "—" : nic)
                                ConfirmRow(icon: "calendar",          label: "Date of Birth",value: dob.isEmpty ? "—" : dob)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)

                        // ── Service details card ───────────────────
                        CFCard {
                            VStack(alignment: .leading, spacing: CFSpacing.md) {
                                HStack {
                                    Image(systemName: "staroflife.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.cfTeal)
                                    Text("Service Information")
                                        .font(CFFont.semibold(16))
                                        .foregroundColor(.white)
                                }

                                Divider().background(Color.cfDivider)

                                ConfirmRow(icon: "list.bullet.rectangle", label: "Service",    value: serviceName)
                                ConfirmRow(icon: "figure.walk",           label: "Queue Type", value: checkInType)
                                ConfirmRow(icon: "clock.fill",            label: "Check-in",   value: checkInTime)

                                if !complaint.isEmpty {
                                    Divider().background(Color.cfDivider)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Chief Complaint")
                                            .font(CFFont.medium(13))
                                            .foregroundColor(.cfTextSecondary)
                                        Text(complaint)
                                            .font(CFFont.regular(14))
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.bottom, CFSpacing.lg)
                    }
                }

                // ── Buttons ────────────────────────────────────
                VStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("Get Queue Token") {
                        showTokenGenerated = true
                    }
                    CFPrimaryButton("Edit Details", style: .outline) {
                        dismiss()
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
        .navigationDestination(isPresented: $showTokenGenerated) {
            QueueTokenGeneratedView(
                serviceName: serviceName,
                checkInTime: checkInTime
            )
            .environmentObject(appState)
        }
    }
}

// MARK: - Confirm Row
struct ConfirmRow: View {
    let icon:  String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: CFSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.cfAccentLight)
                .frame(width: 20)
            Text(label)
                .font(CFFont.regular(14))
                .foregroundColor(.cfTextSecondary)
            Spacer()
            Text(value)
                .font(CFFont.medium(14))
                .foregroundColor(.white)
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Token Generated View (Service flow version)
struct QueueTokenGeneratedView: View {
    @EnvironmentObject var appState: AppState
    let serviceName:  String
    let checkInTime:  String
    @State private var showQueueStatus = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                Text("Token Generated")
                    .font(CFFont.bold(28))
                    .foregroundColor(.white)
                    .padding(.bottom, CFSpacing.lg)

                // ── Success card ─────────────────────────────────
                VStack(spacing: CFSpacing.lg) {
                    ZStack {
                        Circle().stroke(Color.cfAccentLight.opacity(0.3), lineWidth: 4)
                            .frame(width: 110, height: 110)
                        Circle().stroke(Color.cfAccentLight, lineWidth: 3)
                            .frame(width: 82, height: 82)
                        Image(systemName: "checkmark")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundColor(.cfAccentLight)
                    }

                    VStack(spacing: 6) {
                        Text("Check-in Successful!")
                            .font(CFFont.bold(20)).foregroundColor(.white)
                        Text("You've been added to the queue")
                            .font(CFFont.regular(14)).foregroundColor(.cfTextSecondary)
                    }

                    VStack(spacing: 4) {
                        Text("Your Token Number")
                            .font(CFFont.medium(13)).foregroundColor(.cfTextSecondary)
                        Text("A42")
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, CFSpacing.md)
                            .background(Color.white.opacity(0.08))
                            .cornerRadius(CFRadius.md)
                            .padding(.horizontal, CFSpacing.xl)
                    }
                }
                .padding(CFSpacing.xl)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#2D5BE3").opacity(0.5), Color(hex: "#1A2B6D")],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(CFRadius.xl)
                .padding(.horizontal, CFSpacing.md)

                // ── Info rows ────────────────────────────────────
                VStack(spacing: CFSpacing.sm) {
                    tokenRow(label: "Service:",        value: serviceName)
                    tokenRow(label: "Check-in Time:",  value: checkInTime)
                    tokenRow(label: "Est. Wait Time:", value: "~15 minutes")
                }
                .padding(CFSpacing.md)
                .background(Color.cfCardBG)
                .cornerRadius(CFRadius.lg)
                .overlay(RoundedRectangle(cornerRadius: CFRadius.lg)
                    .stroke(Color.cfDivider, lineWidth: 1))
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.lg)

                Spacer()

                // ── Buttons ──────────────────────────────────────
                HStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("Queue Status") { showQueueStatus = true }

                    Button { showQueueStatus = true } label: {
                        Text("Department Map")
                            .font(CFFont.semibold(15)).foregroundColor(.cfAccentLight)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(Color.cfAccent.opacity(0.15))
                            .cornerRadius(CFRadius.pill)
                            .overlay(RoundedRectangle(cornerRadius: CFRadius.pill)
                                .stroke(Color.cfAccentLight, lineWidth: 1.5))
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $showQueueStatus) {
            QueueStatusView()
                .environmentObject(appState)
        }
    }

    private func tokenRow(label: String, value: String) -> some View {
        HStack {
            Text(label).font(CFFont.medium(14)).foregroundColor(.cfAccentLight)
            Spacer()
            Text(value).font(CFFont.semibold(14)).foregroundColor(.white)
        }
    }
}
