import SwiftUI

// MARK: - Navigation Guide View
struct NavigationGuideView: View {
    @Environment(\.dismiss) var dismiss
    @State private var currentStep = 0
    var destination: String = "General OPD - Room 203"

    let steps = [
        "Start at Main Lobby",
        "Turn right towards Building B corridor",
        "Take elevator to 2nd Floor",
        "Room 203 on your left",
    ]

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Navigation", onBack: { dismiss() })

                CFCard {
                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                        Text("Navigating to")
                            .font(CFFont.regular(13))
                            .foregroundColor(.cfTextSecondary)
                        Text(destination.isEmpty ? "General OPD - Room 203" : destination)
                            .font(CFFont.semibold(16))
                            .foregroundColor(.white)

                        HStack(spacing: CFSpacing.xl) {
                            VStack {
                                Text("2 min").font(CFFont.bold(22)).foregroundColor(.white)
                                Text("Estimated time").font(CFFont.regular(11)).foregroundColor(.cfTextSecondary)
                            }
                            VStack {
                                Text("150 m").font(CFFont.bold(22)).foregroundColor(.white)
                                Text("Distance").font(CFFont.regular(11)).foregroundColor(.cfTextSecondary)
                            }
                        }
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                // Map placeholder
                ZStack {
                    Color.cfCardBG
                    VStack {
                        Image(systemName: "map.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.cfDivider)
                        Text("Indoor Map")
                            .font(CFFont.medium(15))
                            .foregroundColor(.cfTextSecondary)
                    }
                    VStack {
                        Spacer()
                        HStack {
                            Circle()
                                .fill(Color.cfAccent)
                                .frame(width: 16, height: 16)
                                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                            Text("You are here - Main Lobby")
                                .font(CFFont.medium(12))
                                .foregroundColor(.cfAccentLight)
                            Spacer()
                        }
                        .padding()
                    }
                }
                .frame(height: 200)
                .cornerRadius(CFRadius.lg)
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                CFCard {
                    VStack(alignment: .leading, spacing: CFSpacing.sm) {
                        Text("• Current Step")
                            .font(CFFont.semibold(14))
                            .foregroundColor(.cfGreen)

                        ForEach(steps.indices, id: \.self) { idx in
                            HStack(spacing: CFSpacing.sm) {
                                Circle()
                                    .fill(idx <= currentStep ? Color.cfAccent : Color.cfDivider)
                                    .frame(width: 8, height: 8)
                                Text(steps[idx])
                                    .font(CFFont.regular(14))
                                    .foregroundColor(idx == currentStep ? .white : .cfTextSecondary)
                            }
                        }
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                Spacer()

                CFPrimaryButton("End Navigation") { dismiss() }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 48)
            }
        }
    }
}

// MARK: - Clinic Map View
// MARK: - Department Model
struct Department: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let floor: String
    let room: String
    let description: String
}

// MARK: - Clinic Map View
struct ClinicMapView: View {
    @Environment(\.dismiss) var dismiss
    @State private var searchText        = ""
    @State private var selectedDept: Department? = nil
    @State private var showDetail        = false
    @State private var showNavigation    = false
    @FocusState private var searchFocused: Bool

    let allDepartments: [Department] = [
        Department(name: "General OPD",  icon: "cross.circle.fill",   color: .cfAccent,      floor: "Floor 1", room: "Room 101", description: "Walk-in general consultations. No appointment needed."),
        Department(name: "Laboratory",   icon: "flask.fill",           color: .cfTeal,        floor: "Floor 1", room: "Room 115", description: "Blood tests, urinalysis, and diagnostic lab work."),
        Department(name: "Pharmacy",     icon: "pills.fill",           color: .cfGreen,       floor: "Ground",  room: "Room G02", description: "Prescription pickup and over-the-counter medicines."),
        Department(name: "Emergency",    icon: "cross.fill",           color: .cfRed,         floor: "Ground",  room: "Room G01", description: "24/7 emergency care. Always open."),
        Department(name: "Cardiology",   icon: "heart.fill",           color: .cfRed,         floor: "Floor 2", room: "Room 203", description: "Heart and cardiovascular specialist consultations."),
        Department(name: "Neurology",    icon: "brain.head.profile",   color: Color(hex: "#9B59B6"), floor: "Floor 2", room: "Room 210", description: "Brain, spine, and nervous system specialist care."),
        Department(name: "Orthopedics",  icon: "figure.walk",          color: Color(hex: "#3498DB"), floor: "Floor 3", room: "Room 305", description: "Bone, joint, and muscle specialist consultations."),
        Department(name: "Pediatrics",   icon: "figure.child",         color: Color(hex: "#F39C12"), floor: "Floor 2", room: "Room 215", description: "Child health and development specialist care."),
        Department(name: "Radiology",    icon: "rays",                 color: Color(hex: "#8E44AD"), floor: "Floor 1", room: "Room 120", description: "X-ray, MRI, CT scan, and imaging services."),
    ]

    let quickNavNames = ["General OPD", "Laboratory", "Pharmacy", "Emergency"]

    var quickNavDepts: [Department] {
        allDepartments.filter { quickNavNames.contains($0.name) }
    }

    var searchResults: [Department] {
        guard !searchText.isEmpty else { return [] }
        return allDepartments.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.room.localizedCaseInsensitiveContains(searchText) ||
            $0.floor.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.cfPrimaryGradient.ignoresSafeArea()

                VStack(spacing: 0) {
                    CFNavBar(title: "Clinic Map", onBack: { dismiss() })

                    // ── Search Bar ──────────────────────────────
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(.cfTextSecondary)
                        TextField("Search departments, rooms...", text: $searchText)
                            .font(CFFont.regular(15))
                            .foregroundColor(.white)
                            .focused($searchFocused)
                        if !searchText.isEmpty {
                            Button { searchText = ""; searchFocused = false } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.cfTextSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .frame(height: 48)
                    .background(Color.cfDivider)
                    .cornerRadius(CFRadius.md)
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, CFSpacing.md)

                    if !searchResults.isEmpty {
                        // ── Search Results ──────────────────────
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 1) {
                                ForEach(searchResults) { dept in
                                    Button {
                                        selectedDept = dept
                                        showDetail   = true
                                        searchFocused = false
                                    } label: {
                                        HStack(spacing: CFSpacing.md) {
                                            Image(systemName: dept.icon)
                                                .font(.system(size: 16))
                                                .foregroundColor(dept.color)
                                                .frame(width: 36, height: 36)
                                                .background(dept.color.opacity(0.15))
                                                .cornerRadius(CFRadius.sm)
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(dept.name)
                                                    .font(CFFont.semibold(14))
                                                    .foregroundColor(.white)
                                                Text("\(dept.floor) · \(dept.room)")
                                                    .font(CFFont.regular(12))
                                                    .foregroundColor(.cfTextSecondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 12))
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
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: CFSpacing.md) {

                                // ── Map Placeholder ─────────────────────
                                ZStack {
                                    Color.cfCardBG
                                    Image(systemName: "map.fill")
                                        .font(.system(size: 80))
                                        .foregroundColor(.cfDivider)

                                    // Map department tap zones
                                    VStack {
                                        HStack {
                                            Spacer()
                                            MapDeptPin(dept: allDepartments[4]) { d in
                                                selectedDept = d; showDetail = true
                                            } // Cardiology
                                        }
                                        .padding(.top, 24).padding(.trailing, 24)
                                        Spacer()
                                        HStack {
                                            MapDeptPin(dept: allDepartments[0]) { d in
                                                selectedDept = d; showDetail = true
                                            } // General OPD
                                            Spacer()
                                            MapDeptPin(dept: allDepartments[1]) { d in
                                                selectedDept = d; showDetail = true
                                            } // Laboratory
                                        }
                                        .padding(.bottom, 16).padding(.horizontal, 16)
                                    }

                                    // You are here
                                    VStack {
                                        Spacer()
                                        HStack {
                                            VStack(spacing: 2) {
                                                Image(systemName: "location.circle.fill")
                                                    .font(.system(size: 24))
                                                    .foregroundColor(.cfAccent)
                                                Text("You are here\nMain Lobby")
                                                    .font(CFFont.regular(10))
                                                    .foregroundColor(.cfTextSecondary)
                                                    .multilineTextAlignment(.center)
                                            }
                                            .padding(CFSpacing.sm)
                                            .background(Color.cfCardBG)
                                            .cornerRadius(CFRadius.sm)
                                            Spacer()
                                        }
                                        .padding()
                                    }
                                }
                                .frame(height: 250)
                                .cornerRadius(CFRadius.lg)
                                .padding(.horizontal, CFSpacing.md)

                                // ── Quick Navigation ────────────────────
                                Text("Quick Navigation")
                                    .font(CFFont.semibold(15))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, CFSpacing.md)

                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: CFSpacing.sm) {
                                    ForEach(quickNavDepts) { dept in
                                        Button {
                                            selectedDept = dept
                                            showDetail   = true
                                        } label: {
                                            VStack(spacing: 6) {
                                                Image(systemName: dept.icon)
                                                    .font(.system(size: 20))
                                                    .foregroundColor(dept.color)
                                                    .frame(width: 44, height: 44)
                                                    .background(dept.color.opacity(0.15))
                                                    .cornerRadius(CFRadius.sm)
                                                Text(dept.name)
                                                    .font(CFFont.regular(11))
                                                    .foregroundColor(.cfTextSecondary)
                                                    .multilineTextAlignment(.center)
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, CFSpacing.md)

                                // ── All Departments ─────────────────────
                                Text("All Departments")
                                    .font(CFFont.semibold(15))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, CFSpacing.md)
                                    .padding(.top, CFSpacing.sm)

                                VStack(spacing: 1) {
                                    ForEach(allDepartments) { dept in
                                        Button {
                                            selectedDept = dept
                                            showDetail   = true
                                        } label: {
                                            HStack(spacing: CFSpacing.md) {
                                                Image(systemName: dept.icon)
                                                    .font(.system(size: 16))
                                                    .foregroundColor(dept.color)
                                                    .frame(width: 36, height: 36)
                                                    .background(dept.color.opacity(0.15))
                                                    .cornerRadius(CFRadius.sm)
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(dept.name)
                                                        .font(CFFont.semibold(14))
                                                        .foregroundColor(.white)
                                                    Text("\(dept.floor) · \(dept.room)")
                                                        .font(CFFont.regular(12))
                                                        .foregroundColor(.cfTextSecondary)
                                                }
                                                Spacer()
                                                Image(systemName: "chevron.right")
                                                    .font(.system(size: 12))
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
                                .padding(.bottom, 32)
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $showDetail) {
                if let dept = selectedDept {
                    DepartmentDetailSheet(dept: dept, showNavigation: $showNavigation)
                }
            }
            .navigationDestination(isPresented: $showNavigation) {
                NavigationGuideView(destination: selectedDept?.name ?? "")
            }
        }
    }
}

// MARK: - Map Department Pin
struct MapDeptPin: View {
    let dept: Department
    let onTap: (Department) -> Void

    var body: some View {
        Button { onTap(dept) } label: {
            VStack(spacing: 2) {
                Image(systemName: dept.icon)
                    .font(.system(size: 12))
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(dept.color)
                    .cornerRadius(CFRadius.sm)
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: 6))
                    .foregroundColor(dept.color)
                    .offset(y: -2)
            }
        }
    }
}

// MARK: - Department Detail Sheet
struct DepartmentDetailSheet: View {
    @Environment(\.dismiss) var dismiss
    let dept: Department
    @Binding var showNavigation: Bool

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                // Handle bar
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.cfDivider)
                    .frame(width: 40, height: 4)
                    .padding(.top, CFSpacing.md)

                VStack(spacing: CFSpacing.lg) {
                    // Icon
                    Image(systemName: dept.icon)
                        .font(.system(size: 36))
                        .foregroundColor(dept.color)
                        .frame(width: 80, height: 80)
                        .background(dept.color.opacity(0.15))
                        .cornerRadius(CFRadius.xl)
                        .padding(.top, CFSpacing.md)

                    VStack(spacing: CFSpacing.sm) {
                        Text(dept.name)
                            .font(CFFont.bold(22))
                            .foregroundColor(.white)
                        Text(dept.description)
                            .font(CFFont.regular(14))
                            .foregroundColor(.cfTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, CFSpacing.lg)
                    }

                    // Info rows
                    CFCard {
                        VStack(spacing: CFSpacing.sm) {
                            InfoRow(label: "Location", value: dept.floor)
                            InfoRow(label: "Room",     value: dept.room)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)

                    Spacer()

                    // Buttons
                    VStack(spacing: CFSpacing.md) {
                        CFPrimaryButton("Get Directions") {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                showNavigation = true
                            }
                        }
                        CFPrimaryButton("Close", style: .outline) { dismiss() }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 48)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Notifications View
struct NotificationsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    let notifications = SampleData.notifications

    // Navigation destinations
    @State private var goYourTurn          = false
    @State private var goQueueStatus       = false
    @State private var goLabResults        = false
    @State private var goAppointment       = false
    @State private var goPrescriptions     = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.cfPrimaryGradient.ignoresSafeArea()

                VStack(spacing: 0) {
                    // ── Top Bar ──────────────────────────────────
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Color.cfDivider)
                                .clipShape(Circle())
                        }
                        Spacer()
                        Text("Notifications")
                            .font(CFFont.bold(20))
                            .foregroundColor(.white)
                        Spacer()
                        // balance spacer
                        Spacer().frame(width: 44)
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, 60)
                    .padding(.bottom, CFSpacing.md)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: CFSpacing.sm) {
                            ForEach(notifications) { notif in
                                NotificationRow(notification: notif) {
                                    route(notif)
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.bottom, 40)
                    }
                }
            }
            // ── Destinations ─────────────────────────────────────
            .navigationDestination(isPresented: $goYourTurn) {
                YourTurnAlertView()
            }
            .navigationDestination(isPresented: $goQueueStatus) {
                QueueStatusView()
                    .environmentObject(appState)
            }
            .navigationDestination(isPresented: $goLabResults) {
                LabResultsView()
            }
            .navigationDestination(isPresented: $goAppointment) {
                AppointmentDetailView(
                    appointment: Appointment(
                        doctor: SampleData.doctors[1],
                        date: Date().addingTimeInterval(86400),
                        time: "10:00 AM",
                        location: "Room 203 - General OPD",
                        room: "203",
                        tokenNumber: "A42",
                        status: .upcoming,
                        paymentStatus: .paid,
                        consultationFee: 1500,
                        serviceCharge: 100
                    )
                )
                .environmentObject(AppointmentViewModel())
            }
            .navigationDestination(isPresented: $goPrescriptions) {
                PrescriptionsView()
            }
        }
    }

    private func route(_ notif: CFNotification) {
        switch notif.type {
        case .yourTurnSoon:              goYourTurn      = true
        case .doctorRunningLate:         goQueueStatus   = true
        case .labResultsReady,
             .doctorRequestedLabTests:   goLabResults    = true
        case .appointmentReminder:       goAppointment   = true
        case .prescriptionReady:         goPrescriptions = true
        }
    }
}

// MARK: - Notification Row  (tappable)
struct NotificationRow: View {
    let notification: CFNotification
    let onTap: () -> Void

    var bgColor: Color {
        switch notification.type {
        case .doctorRunningLate:         return Color.cfOrange.opacity(0.15)
        case .yourTurnSoon:              return Color.cfGreen.opacity(0.15)
        case .labResultsReady:           return Color.cfAccent.opacity(0.15)
        case .appointmentReminder:       return Color.cfTeal.opacity(0.15)
        case .prescriptionReady:         return Color.cfAccentLight.opacity(0.15)
        case .doctorRequestedLabTests:   return Color.cfOrange.opacity(0.15)
        }
    }

    var iconColor: Color {
        switch notification.type {
        case .doctorRunningLate:         return .cfOrange
        case .yourTurnSoon:              return .cfGreen
        case .labResultsReady:           return .cfAccentLight
        case .appointmentReminder:       return .cfTeal
        case .prescriptionReady:         return .cfAccentLight
        case .doctorRequestedLabTests:   return .cfOrange
        }
    }

    var iconName: String {
        switch notification.type {
        case .doctorRunningLate:         return "clock.badge.exclamationmark.fill"
        case .yourTurnSoon:              return "bell.badge.fill"
        case .labResultsReady:           return "flask.fill"
        case .appointmentReminder:       return "calendar.badge.clock"
        case .prescriptionReady:         return "pills.fill"
        case .doctorRequestedLabTests:   return "testtube.2"
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: CFSpacing.md) {
                // Icon
                Circle()
                    .fill(iconColor.opacity(0.2))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: iconName)
                            .font(.system(size: 17))
                            .foregroundColor(iconColor)
                    )

                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(notification.title)
                        .font(CFFont.semibold(14))
                        .foregroundColor(.white)
                    Text(notification.message)
                        .font(CFFont.regular(13))
                        .foregroundColor(.cfTextSecondary)
                        .lineLimit(2)
                    if !notification.time.isEmpty {
                        Text(notification.time)
                            .font(CFFont.regular(11))
                            .foregroundColor(.cfTextSecondary.opacity(0.7))
                            .padding(.top, 1)
                    }
                }

                Spacer()

                // Right side: unread dot + chevron
                VStack(alignment: .trailing, spacing: 6) {
                    if !notification.isRead {
                        Circle()
                            .fill(Color.cfAccent)
                            .frame(width: 8, height: 8)
                    }
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.cfTextSecondary.opacity(0.5))
                }
                .padding(.top, 2)
            }
            .padding(CFSpacing.md)
            .background(bgColor)
            .cornerRadius(CFRadius.md)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Visit Progress View
struct VisitProgressView: View {
    @Environment(\.dismiss) var dismiss
    let steps = SampleData.visitSteps

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Visit Progress", onBack: { dismiss() })

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(steps.indices, id: \.self) { idx in
                            HStack(alignment: .top, spacing: CFSpacing.md) {
                                VStack(spacing: 0) {
                                    Circle()
                                        .fill(stepColor(steps[idx].status))
                                        .frame(width: 16, height: 16)
                                    if idx < steps.count - 1 {
                                        Rectangle()
                                            .fill(Color.cfDivider)
                                            .frame(width: 2)
                                            .frame(maxHeight: .infinity)
                                    }
                                }
                                .frame(width: 16)

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(steps[idx].title)
                                            .font(CFFont.semibold(15))
                                            .foregroundColor(.white)
                                        Spacer()
                                        if let time = steps[idx].time {
                                            Text(time)
                                                .font(CFFont.regular(12))
                                                .foregroundColor(.cfTextSecondary)
                                        }
                                    }
                                    if let detail = steps[idx].detail {
                                        Text(detail)
                                            .font(CFFont.regular(13))
                                            .foregroundColor(stepColor(steps[idx].status))
                                    } else if steps[idx].status == .pending {
                                        Text("Pending")
                                            .font(CFFont.regular(13))
                                            .foregroundColor(.cfTextSecondary)
                                    }
                                }
                                .padding(.bottom, CFSpacing.lg)
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.md)
                }
            }
        }
    }

    func stepColor(_ status: StepStatus) -> Color {
        switch status {
        case .completed:  return .cfGreen
        case .inProgress: return .cfAccentLight
        case .pending:    return .cfTextSecondary
        }
    }
}
