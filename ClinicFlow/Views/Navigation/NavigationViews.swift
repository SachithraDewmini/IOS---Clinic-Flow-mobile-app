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

// MARK: ═══════════════════════════════════════════════════
// MARK: - VISIT PROGRESS VIEW  (Modernised)
// MARK: ═══════════════════════════════════════════════════
struct VisitProgressView: View {
    @Environment(\.dismiss) var dismiss

    /// Pass `true` when this view is the root of a NavigationStack tab
    /// so the back button is hidden (there is nowhere to go back to).
    var isTabRoot: Bool = false

    // Live state – in a real app these come from a ViewModel
    @State private var steps: [VisitStep] = SampleData.visitSteps
    @State private var revealedCount: Int = 0
    @State private var showAlert: Bool    = true
    @State private var alertSlideIn: Bool = false
    @State private var headerIn: Bool     = false
    @State private var cardIn: Bool       = false

    // Progress computed from steps
    private var completedCount: Int {
        steps.filter { $0.status == .completed }.count
    }
    private var progressFraction: Double {
        Double(completedCount) / Double(steps.count)
    }
    private var currentStepIndex: Int {
        steps.firstIndex { $0.status == .inProgress } ?? completedCount
    }

    var body: some View {
        ZStack(alignment: .bottom) {

            // ── Background ──────────────────────────────────────────
            LinearGradient(
                colors: [Color(hex: "#0C0E2B"), Color(hex: "#0A1628"), Color(hex: "#101C38")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Subtle ambient orb top-right
            Circle()
                .fill(RadialGradient(
                    colors: [Color.cfAccent.opacity(0.25), Color.clear],
                    center: .center, startRadius: 0, endRadius: 160))
                .frame(width: 320, height: 320)
                .offset(x: 120, y: -180)
                .ignoresSafeArea()

            // Fine dot-grid texture
            Canvas { ctx, size in
                let sp: CGFloat = 22
                var x: CGFloat = 0
                while x < size.width {
                    var y: CGFloat = 0
                    while y < size.height {
                        ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 1.5, height: 1.5)),
                                 with: .color(.white.opacity(0.04)))
                        y += sp
                    }
                    x += sp
                }
            }
            .ignoresSafeArea()

            // ── Main content ────────────────────────────────────────
            VStack(spacing: 0) {

                // ── Header ───────────────────────────────────────────
                VStack(spacing: 0) {
                    HStack {
                        // Back button — hidden when this is the tab root
                        if isTabRoot {
                            Spacer().frame(width: 40)
                        } else {
                            Button { dismiss() } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 40, height: 40)
                                    .background(Color.white.opacity(0.10))
                                    .clipShape(Circle())
                            }
                        }
                        Spacer()
                        VStack(spacing: 2) {
                            Text("Visit Progress")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Text(todayString)
                                .font(CFFont.regular(12))
                                .foregroundColor(Color(hex: "#7A95C2"))
                        }
                        Spacer()
                        // Live indicator
                        HStack(spacing: 5) {
                            VPPulsingDot()
                            Text("Live")
                                .font(CFFont.semibold(11))
                                .foregroundColor(.cfGreen)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.cfGreen.opacity(0.12))
                        .cornerRadius(CFRadius.pill)
                    }
                    .padding(.horizontal, CFSpacing.lg)
                    .padding(.top, 60)
                    .padding(.bottom, CFSpacing.md)
                }
                .opacity(headerIn ? 1 : 0)
                .offset(y: headerIn ? 0 : -16)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.05), value: headerIn)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.lg) {

                        // ── Progress Overview Card ──────────────────
                        VStack(spacing: CFSpacing.md) {

                            // Patient + token row
                            HStack(spacing: CFSpacing.md) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient(
                                            colors: [Color.cfAccent, Color.cfAccentLight],
                                            startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 48, height: 48)
                                    Text("JD")
                                        .font(CFFont.bold(17))
                                        .foregroundColor(.white)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("John Doe")
                                        .font(CFFont.semibold(15))
                                        .foregroundColor(.white)
                                    HStack(spacing: 6) {
                                        Image(systemName: "ticket.fill")
                                            .font(.system(size: 11))
                                            .foregroundColor(Color.cfAccentLight)
                                        Text("Token A42  ·  Cardiology")
                                            .font(CFFont.regular(12))
                                            .foregroundColor(Color(hex: "#7A95C2"))
                                    }
                                }
                                Spacer()
                                // Step counter badge
                                VStack(spacing: 2) {
                                    Text("\(completedCount)/\(steps.count)")
                                        .font(CFFont.bold(16))
                                        .foregroundColor(.white)
                                    Text("Done")
                                        .font(CFFont.regular(10))
                                        .foregroundColor(Color(hex: "#7A95C2"))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.white.opacity(0.07))
                                .cornerRadius(CFRadius.md)
                            }

                            // Segmented progress bar
                            VPSegmentedProgressBar(
                                total: steps.count,
                                completed: completedCount,
                                inProgress: currentStepIndex < steps.count ? 1 : 0
                            )

                            // Eta row
                            HStack {
                                Label("Check-in: 9:15 AM", systemImage: "clock.fill")
                                    .font(CFFont.regular(12))
                                    .foregroundColor(Color(hex: "#7A95C2"))
                                Spacer()
                                HStack(spacing: 4) {
                                    Image(systemName: "hourglass")
                                        .font(.system(size: 11))
                                        .foregroundColor(Color.cfOrange)
                                    Text("Est. ~25 min remaining")
                                        .font(CFFont.medium(12))
                                        .foregroundColor(Color.cfOrange)
                                }
                            }
                        }
                        .padding(CFSpacing.lg)
                        .background(
                            RoundedRectangle(cornerRadius: CFRadius.xl)
                                .fill(Color.white.opacity(0.07))
                                .overlay(
                                    RoundedRectangle(cornerRadius: CFRadius.xl)
                                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal, CFSpacing.md)
                        .scaleEffect(cardIn ? 1 : 0.94)
                        .opacity(cardIn ? 1 : 0)
                        .animation(.spring(response: 0.65, dampingFraction: 0.8).delay(0.18), value: cardIn)

                        // ── Timeline ────────────────────────────────
                        VStack(spacing: 0) {
                            ForEach(steps.indices, id: \.self) { idx in
                                VPStepRow(
                                    step: steps[idx],
                                    isLast: idx == steps.count - 1,
                                    index: idx,
                                    revealed: idx < revealedCount
                                )
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)

                        Spacer().frame(height: showAlert ? 120 : 40)
                    }
                    .padding(.top, CFSpacing.md)
                }
            }

            // ── Floating Doctor Alert Banner ────────────────────────
            if showAlert {
                VPDoctorAlertBanner(onDismiss: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        showAlert = false
                    }
                })
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 28)
                .offset(y: alertSlideIn ? 0 : 120)
                .animation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.9), value: alertSlideIn)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            headerIn  = true
            cardIn    = true
            alertSlideIn = true
            // Stagger-reveal timeline rows
            for i in 0..<steps.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.30 + Double(i) * 0.10) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) {
                        revealedCount = i + 1
                    }
                }
            }
        }
    }

    private var todayString: String {
        let f = DateFormatter(); f.dateFormat = "EEEE, MMM d"
        return f.string(from: Date())
    }
}

// MARK: - Segmented Progress Bar
private struct VPSegmentedProgressBar: View {
    let total: Int
    let completed: Int
    let inProgress: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<total, id: \.self) { i in
                RoundedRectangle(cornerRadius: 3)
                    .fill(segColor(i))
                    .frame(height: 6)
                    .animation(.easeInOut(duration: 0.4).delay(Double(i) * 0.06), value: completed)
            }
        }
    }

    private func segColor(_ i: Int) -> Color {
        if i < completed        { return Color.cfGreen }
        if i == completed       { return Color.cfAccentLight }
        return Color.white.opacity(0.12)
    }
}

// MARK: - Step Row
private struct VPStepRow: View {
    let step: VisitStep
    let isLast: Bool
    let index: Int
    let revealed: Bool

    private var dotColor: Color {
        switch step.status {
        case .completed:  return .cfGreen
        case .inProgress: return .cfAccentLight
        case .pending:    return Color.white.opacity(0.18)
        }
    }

    private var lineColor: Color {
        step.status == .completed ? Color.cfGreen.opacity(0.35) : Color.white.opacity(0.08)
    }

    private var cardBG: Color {
        switch step.status {
        case .completed:  return Color.cfGreen.opacity(0.07)
        case .inProgress: return Color.cfAccent.opacity(0.12)
        case .pending:    return Color.white.opacity(0.04)
        }
    }

    private var borderColor: Color {
        switch step.status {
        case .completed:  return Color.cfGreen.opacity(0.25)
        case .inProgress: return Color.cfAccentLight.opacity(0.40)
        case .pending:    return Color.white.opacity(0.06)
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {

            // ── Left spine ─────────────────────────────────────
            VStack(spacing: 0) {
                ZStack {
                    // Glow ring for inProgress
                    if step.status == .inProgress {
                        Circle()
                            .fill(Color.cfAccentLight.opacity(0.20))
                            .frame(width: 34, height: 34)
                    }
                    Circle()
                        .fill(dotColor)
                        .frame(width: step.status == .inProgress ? 22 : 18, height: step.status == .inProgress ? 22 : 18)

                    if step.status == .completed {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(.white)
                    } else if step.status == .inProgress {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 7, height: 7)
                    }
                }
                .frame(width: 34)

                if !isLast {
                    Rectangle()
                        .fill(lineColor)
                        .frame(width: 2)
                        .frame(minHeight: 36)
                }
            }

            // ── Right card ─────────────────────────────────────
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center, spacing: CFSpacing.sm) {

                    // Step icon
                    Image(systemName: stepIcon)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(iconColor)
                        .frame(width: 28, height: 28)
                        .background(iconColor.opacity(0.14))
                        .cornerRadius(7)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.title)
                            .font(.system(size: 14, weight: step.status == .pending ? .regular : .semibold,
                                          design: .rounded))
                            .foregroundColor(step.status == .pending
                                             ? Color.white.opacity(0.35)
                                             : .white)

                        // Subtitle
                        Group {
                            if let time = step.time {
                                Label(time, systemImage: "clock")
                                    .font(CFFont.regular(11))
                                    .foregroundColor(step.status == .completed
                                                     ? Color.cfGreen.opacity(0.85)
                                                     : Color(hex: "#7A95C2"))
                            } else if step.status == .inProgress, let detail = step.detail {
                                Text(detail)
                                    .font(CFFont.regular(11))
                                    .foregroundColor(Color.cfAccentLight)
                            } else {
                                Text("Pending")
                                    .font(CFFont.regular(11))
                                    .foregroundColor(Color.white.opacity(0.25))
                            }
                        }
                    }

                    Spacer()

                    // Status pill
                    statusPill
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 11)
            }
            .background(
                RoundedRectangle(cornerRadius: CFRadius.md)
                    .fill(cardBG)
                    .overlay(
                        RoundedRectangle(cornerRadius: CFRadius.md)
                            .stroke(borderColor, lineWidth: 1)
                    )
            )
            .padding(.bottom, isLast ? 0 : 6)
        }
        .opacity(revealed ? 1 : 0)
        .offset(x: revealed ? 0 : 28)
    }

    @ViewBuilder
    private var statusPill: some View {
        switch step.status {
        case .completed:
            Label("Done", systemImage: "checkmark.circle.fill")
                .font(CFFont.semibold(10))
                .foregroundColor(.cfGreen)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.cfGreen.opacity(0.12))
                .cornerRadius(CFRadius.pill)
        case .inProgress:
            Text("In Progress")
                .font(CFFont.semibold(10))
                .foregroundColor(Color.cfAccentLight)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.cfAccent.opacity(0.18))
                .cornerRadius(CFRadius.pill)
        case .pending:
            EmptyView()
        }
    }

    private var stepIcon: String {
        switch step.title {
        case _ where step.title.contains("Check"):    return "qrcode.viewfinder"
        case _ where step.title.contains("Reg"):      return "person.text.rectangle"
        case _ where step.title.contains("Consul"):   return "stethoscope"
        case _ where step.title.contains("Lab"):      return "flask.fill"
        case _ where step.title.contains("Pharm"):    return "pills.fill"
        case _ where step.title.contains("Payment"):  return "creditcard.fill"
        default:                                       return "circle.fill"
        }
    }

    private var iconColor: Color {
        switch step.status {
        case .completed:  return .cfGreen
        case .inProgress: return .cfAccentLight
        case .pending:    return Color.white.opacity(0.20)
        }
    }
}

// MARK: - Pulsing Dot
struct VPPulsingDot: View {
    @State private var pulse = false
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.cfGreen.opacity(0.30))
                .frame(width: 12, height: 12)
                .scaleEffect(pulse ? 1.7 : 1.0)
                .opacity(pulse ? 0 : 0.8)
            Circle()
                .fill(Color.cfGreen)
                .frame(width: 7, height: 7)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: false)) {
                pulse = true
            }
        }
    }
}

// MARK: - Doctor Alert Banner
struct VPDoctorAlertBanner: View {
    let onDismiss: () -> Void
    @State private var shine = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color.cfAccent.opacity(0.30), Color.cfAccentLight.opacity(0.15)],
                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 46, height: 46)
                Image(systemName: "flask.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(Color.cfAccentLight)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Doctor has requested Lab tests")
                    .font(CFFont.semibold(13))
                    .foregroundColor(.white)
                Text("Proceed to laboratory after consultation")
                    .font(CFFont.regular(12))
                    .foregroundColor(Color(hex: "#7A95C2"))
            }

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color.white.opacity(0.4))
                    .frame(width: 24, height: 24)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, CFSpacing.md)
        .padding(.vertical, CFSpacing.md)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: CFRadius.lg)
                    .fill(Color(hex: "#111C38"))
                RoundedRectangle(cornerRadius: CFRadius.lg)
                    .stroke(
                        LinearGradient(
                            colors: [Color.cfAccentLight.opacity(0.50), Color.cfAccent.opacity(0.20)],
                            startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1)
                // Shimmer sweep
                RoundedRectangle(cornerRadius: CFRadius.lg)
                    .fill(LinearGradient(
                        colors: [Color.clear, Color.white.opacity(0.04), Color.clear],
                        startPoint: shine ? .topLeading : .bottomTrailing,
                        endPoint:   shine ? .bottomTrailing : .topLeading))
            }
        )
        .shadow(color: Color.cfAccent.opacity(0.25), radius: 18, y: 6)
        .onAppear {
            withAnimation(.linear(duration: 2.5).repeatForever(autoreverses: false)) {
                shine = true
            }
        }
    }
}
