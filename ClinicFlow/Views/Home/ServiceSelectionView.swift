import SwiftUI

// MARK: ═══════════════════════════════════════════════════
// MARK: - SERVICE SELECTION VIEW  (Modernised)
// MARK: ═══════════════════════════════════════════════════
struct ServiceSelectionView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState:      AppState
    @EnvironmentObject var appointmentVM: AppointmentViewModel

    @State private var searchText        = ""
    @State private var selectedService:  ClinicService?
    @State private var showCheckIn       = false
    @State private var headerVisible     = false
    @State private var contentVisible    = false

    let services = SampleData.services

    private var filtered: [ClinicService] {
        guard !searchText.isEmpty else { return services }
        return services.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    private func filtered(by category: ServiceCategory) -> [ClinicService] {
        filtered.filter { $0.category == category }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#0C0E2B"), Color(hex: "#0A1628"), Color(hex: "#101C38")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            Circle()
                .fill(RadialGradient(
                    colors: [Color.cfAccent.opacity(0.22), Color.clear],
                    center: .center, startRadius: 0, endRadius: 180))
                .frame(width: 360, height: 360)
                .offset(x: 120, y: -200)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Header ──────────────────────────────────────────
                VStack(spacing: CFSpacing.md) {
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 40, height: 40)
                                .background(Color.white.opacity(0.10))
                                .clipShape(Circle())
                        }
                        Spacer()
                        VStack(spacing: 2) {
                            Text("Services")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Text("Select a service to get started")
                                .font(CFFont.regular(12))
                                .foregroundColor(Color(hex: "#7A95C2"))
                        }
                        Spacer()
                        Spacer().frame(width: 40)
                    }

                    // Search bar
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#7A95C2"))
                        TextField("Search services...", text: $searchText)
                            .font(CFFont.regular(14))
                            .foregroundColor(.white)
                            .tint(.cfAccentLight)
                        if !searchText.isEmpty {
                            Button { searchText = "" } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(Color(hex: "#7A95C2"))
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .frame(height: 46)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(CFRadius.pill)
                    .overlay(RoundedRectangle(cornerRadius: CFRadius.pill)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1))
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.top, 60)
                .padding(.bottom, CFSpacing.lg)
                .opacity(headerVisible ? 1 : 0)
                .offset(y: headerVisible ? 0 : -16)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.05), value: headerVisible)

                // ── Content ─────────────────────────────────────────
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: CFSpacing.xl) {

                        if filtered.isEmpty {
                            VStack(spacing: 14) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 36))
                                    .foregroundColor(Color(hex: "#4A6080"))
                                Text("No services found")
                                    .font(CFFont.semibold(15))
                                    .foregroundColor(Color(hex: "#7A95C2"))
                                Text("Try a different search term")
                                    .font(CFFont.regular(13))
                                    .foregroundColor(Color(hex: "#4A6080"))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 60)
                        } else {

                            // General (2-column tile grid)
                            if !filtered(by: .general).isEmpty {
                                SSSection(title: "General", icon: "cross.case.fill", color: .cfAccentLight) {
                                    LazyVGrid(
                                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                                        spacing: 12
                                    ) {
                                        ForEach(filtered(by: .general)) { svc in
                                            GeneralServiceTile(service: svc) {
                                                selectedService = svc
                                                showCheckIn     = true
                                            }
                                        }
                                    }
                                }
                                .opacity(contentVisible ? 1 : 0)
                                .offset(y: contentVisible ? 0 : 20)
                                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15), value: contentVisible)
                            }

                            // Specialised (list rows)
                            if !filtered(by: .specialized).isEmpty {
                                SSSection(title: "Specialised", icon: "stethoscope", color: Color(hex: "#8B5CF6")) {
                                    VStack(spacing: 8) {
                                        ForEach(filtered(by: .specialized)) { svc in
                                            ServiceListRow(service: svc) {
                                                selectedService = svc
                                                showCheckIn     = true
                                            }
                                        }
                                    }
                                }
                                .opacity(contentVisible ? 1 : 0)
                                .offset(y: contentVisible ? 0 : 20)
                                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.22), value: contentVisible)
                            }

                            // Diagnostic (list rows)
                            if !filtered(by: .diagnostic).isEmpty {
                                SSSection(title: "Diagnostic", icon: "flask.fill", color: .cfTeal) {
                                    VStack(spacing: 8) {
                                        ForEach(filtered(by: .diagnostic)) { svc in
                                            ServiceListRow(service: svc) {
                                                selectedService = svc
                                                showCheckIn     = true
                                            }
                                        }
                                    }
                                }
                                .opacity(contentVisible ? 1 : 0)
                                .offset(y: contentVisible ? 0 : 20)
                                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.29), value: contentVisible)
                            }
                        }

                        Spacer().frame(height: 40)
                    }
                    .padding(.horizontal, CFSpacing.md)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            headerVisible  = true
            contentVisible = true
        }
        .navigationDestination(isPresented: $showCheckIn) {
            if let svc = selectedService {
                CheckInTypeView(service: svc)
                    .environmentObject(appState)
                    .environmentObject(appointmentVM)
            }
        }
    }
}

// MARK: - Section wrapper
private struct SSSection<Content: View>: View {
    let title: String
    let icon:  String
    let color: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(color)
                    .frame(width: 26, height: 26)
                    .background(color.opacity(0.14))
                    .cornerRadius(6)
                Text(title.uppercased())
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .tracking(1.0)
                Spacer()
            }
            content()
        }
    }
}

// MARK: - General service tile (grid card)
private struct GeneralServiceTile: View {
    let service: ClinicService
    let onTap:   () -> Void
    private var accent: Color { Color(hex: service.color) }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(accent.opacity(0.18))
                        .frame(width: 48, height: 48)
                    Image(systemName: service.iconName)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(accent)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(service.name)
                        .font(CFFont.semibold(14))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    if service.isEmergency {
                        HStack(spacing: 4) {
                            Circle().fill(Color.cfRed).frame(width: 5, height: 5)
                            Text("24 / 7").font(CFFont.medium(11)).foregroundColor(.cfRed)
                        }
                    } else {
                        Text("Floor 1")
                            .font(CFFont.regular(11))
                            .foregroundColor(Color(hex: "#7A95C2"))
                    }
                }
                Spacer()
            }
            .padding(CFSpacing.md)
            .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: CFRadius.lg)
                    .fill(service.isEmergency ? Color.cfRed.opacity(0.12) : Color.white.opacity(0.07))
                    .overlay(
                        RoundedRectangle(cornerRadius: CFRadius.lg)
                            .stroke(
                                service.isEmergency ? Color.cfRed.opacity(0.35) : Color.white.opacity(0.09),
                                lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Service list row (specialised / diagnostic)
private struct ServiceListRow: View {
    let service: ClinicService
    let onTap:   () -> Void
    private var accent: Color { Color(hex: service.color) }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(accent.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: service.iconName)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(accent)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(service.name)
                        .font(CFFont.semibold(14))
                        .foregroundColor(.white)
                    Text("Appointment or Walk-in")
                        .font(CFFont.regular(11))
                        .foregroundColor(Color(hex: "#7A95C2"))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "#4A6080"))
            }
            .padding(.horizontal, CFSpacing.md)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: CFRadius.md)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: CFRadius.md)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: ═══════════════════════════════════════════════════
// MARK: - CHECK-IN TYPE VIEW
// MARK: ═══════════════════════════════════════════════════
struct CheckInTypeView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState:      AppState
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    let service: ClinicService

    @State private var selectedType: CheckInType = .walking
    @State private var showPatientInfo = false
    @State private var showBooking     = false

    enum CheckInType { case walking, appointment }

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()
            VStack(spacing: 0) {
                CFNavBar(title: "Check In", onBack: { dismiss() })

                // Service banner
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(hex: service.color).opacity(0.20))
                            .frame(width: 40, height: 40)
                        Image(systemName: service.iconName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: service.color))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(service.name).font(CFFont.semibold(14)).foregroundColor(.white)
                        Text("Select how you'd like to check in")
                            .font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                    }
                    Spacer()
                }
                .padding(CFSpacing.md)
                .background(Color.white.opacity(0.06))
                .cornerRadius(CFRadius.md)
                .overlay(RoundedRectangle(cornerRadius: CFRadius.md).stroke(Color.white.opacity(0.08), lineWidth: 1))
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                VStack(spacing: CFSpacing.md) {
                    CheckInTypeCard(
                        icon: "figure.walk", title: "Walking Queue",
                        subtitle: "For walk-in patients and emergencies",
                        points: ["No appointments needed", "Immediate check in", "First come, first served"],
                        badge: "~25 min wait", badgeColor: .cfAccent,
                        isSelected: selectedType == .walking
                    ) { selectedType = .walking }

                    CheckInTypeCard(
                        icon: "calendar.badge.checkmark", title: "Appointment Queue",
                        subtitle: "For patients with scheduled appointments",
                        points: ["Skip the lines", "Reserved time slot", "Priority service"],
                        badge: nil, badgeColor: .cfGreen,
                        isSelected: selectedType == .appointment
                    ) { selectedType = .appointment }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.lg)

                Spacer()

                CFPrimaryButton("Continue") {
                    if selectedType == .walking {
                        showPatientInfo = true
                    } else {
                        appointmentVM.selectedDoctor    = nil
                        appointmentVM.selectedDate      = Date()
                        appointmentVM.selectedTimeSlot  = nil
                        appointmentVM.generateTimeSlots()
                        appointmentVM.bookingForName    = ""
                        appointmentVM.bookingServiceName = service.name   // ← carry service context
                        showBooking = true
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
        .navigationDestination(isPresented: $showPatientInfo) {
            PatientInfoView(serviceName: service.name).environmentObject(appState)
        }
        .navigationDestination(isPresented: $showBooking) {
            BookAppointmentView(initialSpecialty: service.doctorSpecialty)
                .environmentObject(appointmentVM)
                .environmentObject(appState)
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Check-In Type Card
struct CheckInTypeCard: View {
    let icon:       String
    let title:      String
    let subtitle:   String
    let points:     [String]
    let badge:      String?
    let badgeColor: Color
    let isSelected: Bool
    let onTap:      () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                HStack {
                    Image(systemName: icon).font(.system(size: 22))
                        .foregroundColor(isSelected ? .cfAccentLight : .white)
                    Text(title).font(CFFont.semibold(16)).foregroundColor(.white)
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.cfAccentLight)
                    }
                }
                Text(subtitle).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(points, id: \.self) { pt in
                        HStack(spacing: 6) {
                            Circle().fill(Color.cfTextSecondary).frame(width: 4, height: 4)
                            Text(pt).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                        }
                    }
                }
                if let badge = badge {
                    Text(badge).font(CFFont.medium(12)).foregroundColor(badgeColor)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(badgeColor.opacity(0.15)).cornerRadius(CFRadius.pill)
                }
            }
            .padding(CFSpacing.md)
            .background(Color.cfCardBG)
            .cornerRadius(CFRadius.lg)
            .overlay(RoundedRectangle(cornerRadius: CFRadius.lg)
                .stroke(isSelected ? Color.cfAccentLight : Color.clear, lineWidth: 2))
        }
    }
}

// MARK: - Patient Info View
struct PatientInfoView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState

    /// Service name passed from CheckInTypeView — no need to show a picker
    var serviceName: String = "General OPD"

    @State private var fullName  = ""
    @State private var phone     = ""
    @State private var nic       = ""
    @State private var dob       = ""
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
                        // Show the pre-selected service as a read-only info row
                        HStack(spacing: 6) {
                            Image(systemName: "cross.case.fill")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.8))
                            Text(serviceName)
                                .font(CFFont.medium(13))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding(.horizontal, 12).padding(.vertical, 5)
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(CFRadius.pill)
                        .padding(.bottom, 10)
                        Spacer()
                    }
                }
                .frame(height: 110)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {
                        CFTextField(placeholder: "Full Name",                  text: $fullName)
                        CFTextField(placeholder: "Phone Number",               text: $phone,    keyboardType: .phonePad)
                        CFTextField(placeholder: "NIC / Passport",             text: $nic)
                        CFTextField(placeholder: "Date of Birth (mm/dd/yyyy)", text: $dob)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Chief Complaint (Optional)").font(CFFont.medium(13)).foregroundColor(.cfTextSecondary)
                            TextField("Brief description of your symptoms...", text: $complaint, axis: .vertical)
                                .font(CFFont.regular(15)).lineLimit(3...5)
                                .padding(16).background(Color.cfInputBG).cornerRadius(CFRadius.md)
                        }
                    }
                    .padding(CFSpacing.md)
                }

                CFPrimaryButton("Get Queue Token") { showTokenGenerated = true }
                    .padding(.horizontal, CFSpacing.md).padding(.bottom, 48).padding(.top, CFSpacing.md)
            }
        }
        .navigationDestination(isPresented: $showTokenGenerated) {
            QueueTokenGeneratedView(
                serviceName: serviceName,
                checkInTime: {
                    let f = DateFormatter(); f.timeStyle = .short; return f.string(from: Date())
                }()
            )
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Queue Token Generated View
struct QueueTokenGeneratedView: View {
    @EnvironmentObject var appState: AppState
    let serviceName: String
    let checkInTime: String
    @State private var showQueueStatus = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer()
                Text("Token Generated").font(CFFont.bold(28)).foregroundColor(.white).padding(.bottom, CFSpacing.lg)

                VStack(spacing: CFSpacing.lg) {
                    ZStack {
                        Circle().stroke(Color.cfAccentLight.opacity(0.3), lineWidth: 4).frame(width: 110, height: 110)
                        Circle().stroke(Color.cfAccentLight, lineWidth: 3).frame(width: 82, height: 82)
                        Image(systemName: "checkmark").font(.system(size: 38, weight: .bold)).foregroundColor(.cfAccentLight)
                    }
                    VStack(spacing: 6) {
                        Text("Check-in Successful!").font(CFFont.bold(20)).foregroundColor(.white)
                        Text("You've been added to the queue").font(CFFont.regular(14)).foregroundColor(.cfTextSecondary)
                    }
                    VStack(spacing: 4) {
                        Text("Your Token Number").font(CFFont.medium(13)).foregroundColor(.cfTextSecondary)
                        Text("A42")
                            .font(.system(size: 64, weight: .bold, design: .rounded)).foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, CFSpacing.md)
                            .background(Color.white.opacity(0.08)).cornerRadius(CFRadius.md)
                            .padding(.horizontal, CFSpacing.xl)
                    }
                }
                .padding(CFSpacing.xl)
                .background(LinearGradient(
                    colors: [Color(hex: "#2D5BE3").opacity(0.5), Color(hex: "#1A2B6D")],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .cornerRadius(CFRadius.xl).padding(.horizontal, CFSpacing.md)

                VStack(spacing: CFSpacing.sm) {
                    tokenRow(label: "Service:",        value: serviceName)
                    tokenRow(label: "Check-in Time:",  value: checkInTime)
                    tokenRow(label: "Est. Wait Time:", value: "~15 minutes")
                }
                .padding(CFSpacing.md).background(Color.cfCardBG).cornerRadius(CFRadius.lg)
                .overlay(RoundedRectangle(cornerRadius: CFRadius.lg).stroke(Color.cfDivider, lineWidth: 1))
                .padding(.horizontal, CFSpacing.md).padding(.top, CFSpacing.lg)

                Spacer()

                HStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("Queue Status") { showQueueStatus = true }
                    Button { showQueueStatus = true } label: {
                        Text("Department Map").font(CFFont.semibold(15)).foregroundColor(.cfAccentLight)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(Color.cfAccent.opacity(0.15)).cornerRadius(CFRadius.pill)
                            .overlay(RoundedRectangle(cornerRadius: CFRadius.pill).stroke(Color.cfAccentLight, lineWidth: 1.5))
                    }
                }
                .padding(.horizontal, CFSpacing.md).padding(.bottom, 48)
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $showQueueStatus) {
            QueueStatusView().environmentObject(appState)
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
