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
            PatientInfoView()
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
    @State private var fullName  = ""
    @State private var phone     = ""
    @State private var nic       = ""
    @State private var dob       = ""
    @State private var serviceType = "General OPD"
    @State private var complaint = ""
    @State private var showTokenGenerated = false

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
                    VStack(spacing: CFSpacing.md) {
                        CFTextField(placeholder: "Full Name",     text: $fullName)
                        CFTextField(placeholder: "Phone Number",  text: $phone, keyboardType: .phonePad)
                        CFTextField(placeholder: "NIC / Passport",text: $nic)
                        CFTextField(placeholder: "mm/dd/yyyy",    text: $dob)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Service Type")
                                .font(CFFont.medium(13))
                                .foregroundColor(.cfTextSecondary)
                            HStack {
                                Text(serviceType)
                                    .font(CFFont.regular(15))
                                    .foregroundColor(Color.cfTextDark)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.cfTextSecondary)
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 50)
                            .background(Color.cfInputBG)
                            .cornerRadius(CFRadius.md)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Chief Complaint (Optional)")
                                .font(CFFont.medium(13))
                                .foregroundColor(.cfTextSecondary)
                            TextField("Brief description of your symptoms...",
                                      text: $complaint, axis: .vertical)
                                .font(CFFont.regular(15))
                                .lineLimit(3...5)
                                .padding(16)
                                .background(Color.cfInputBG)
                                .cornerRadius(CFRadius.md)
                        }
                    }
                    .padding(CFSpacing.md)
                }

                CFPrimaryButton("Get Queue Token") { showTokenGenerated = true }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 48)
                    .padding(.top, CFSpacing.md)
            }
        }
        .navigationDestination(isPresented: $showTokenGenerated) {
            TokenGeneratedView()
        }
    }
}
