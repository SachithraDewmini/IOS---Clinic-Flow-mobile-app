import SwiftUI

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var authVM:         AuthViewModel
    @EnvironmentObject var profileVM:      ProfileViewModel
    @EnvironmentObject var appointmentVM:  AppointmentViewModel
    @EnvironmentObject var appState:       AppState
    @State private var showEditProfile   = false
    @State private var showFamilyMembers = false
    @State private var showSettings      = false
    @State private var showHelpSupport   = false

    /// First letters of first + last name, e.g. "John Doe" → "JD"
    private var initials: String {
        let parts = profileVM.user.fullName
            .split(separator: " ")
            .compactMap { $0.first.map { String($0).uppercased() } }
        return parts.prefix(2).joined()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.cfPrimaryGradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // ── Top bar ───────────────────────────────
                        HStack {
                            Text("Profile")
                                .font(CFFont.bold(22))
                                .foregroundColor(.white)
                            Spacer()
                            Button { showEditProfile = true } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "pencil")
                                        .font(.system(size: 13, weight: .semibold))
                                    Text("Edit")
                                        .font(CFFont.medium(14))
                                }
                                .foregroundColor(.cfAccentLight)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.cfAccent.opacity(0.15))
                                .cornerRadius(CFRadius.pill)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, 60)
                        .padding(.bottom, CFSpacing.md)

                        // ── Profile hero card ─────────────────────
                        VStack(spacing: CFSpacing.md) {

                            // Avatar + name
                            HStack(spacing: CFSpacing.md) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient.cfAccentGradient)
                                        .frame(width: 70, height: 70)
                                    Text(initials.isEmpty ? "?" : initials)
                                        .font(.system(size: 26, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                }
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(profileVM.user.fullName.isEmpty ? "—" : profileVM.user.fullName)
                                        .font(CFFont.bold(19))
                                        .foregroundColor(.white)
                                    Label(profileVM.user.email.isEmpty ? "No email" : profileVM.user.email,
                                          systemImage: "envelope.fill")
                                        .font(CFFont.regular(12))
                                        .foregroundColor(.cfTextSecondary)
                                    Label(profileVM.user.phone.isEmpty ? "No phone" : profileVM.user.phone,
                                          systemImage: "phone.fill")
                                        .font(CFFont.regular(12))
                                        .foregroundColor(.cfTextSecondary)
                                }
                                Spacer()
                            }

                            Divider().background(Color.cfDivider)

                            // Info grid
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                ProfileInfoChip(icon: "drop.fill",
                                                label: "Blood Group",
                                                value: profileVM.user.bloodGroup.isEmpty ? "—" : profileVM.user.bloodGroup,
                                                color: .cfRed)
                                ProfileInfoChip(icon: "calendar",
                                                label: "Date of Birth",
                                                value: profileVM.user.dateOfBirth.isEmpty ? "—" : profileVM.user.dateOfBirth,
                                                color: .cfTeal)
                                ProfileInfoChip(icon: "creditcard.fill",
                                                label: "NIC / Passport",
                                                value: profileVM.user.nicPassport.isEmpty ? "—" : profileVM.user.nicPassport,
                                                color: Color(hex: "#8B5CF6"))
                                ProfileInfoChip(icon: "person.2.fill",
                                                label: "Family Members",
                                                value: "\(profileVM.familyMembers.count)",
                                                color: .cfAccentLight)
                            }

                            // Emergency contact (full width if filled)
                            if !profileVM.user.emergencyContactName.isEmpty {
                                HStack(spacing: 10) {
                                    Image(systemName: "staroflife.fill")
                                        .font(.system(size: 13))
                                        .foregroundColor(.cfOrange)
                                        .frame(width: 20)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Emergency Contact")
                                            .font(CFFont.regular(11))
                                            .foregroundColor(.cfTextSecondary)
                                        Text("\(profileVM.user.emergencyContactName)  ·  \(profileVM.user.emergencyContactPhone)")
                                            .font(CFFont.medium(13))
                                            .foregroundColor(.white)
                                    }
                                    Spacer()
                                }
                                .padding(12)
                                .background(Color.cfOrange.opacity(0.08))
                                .cornerRadius(CFRadius.md)
                                .overlay(RoundedRectangle(cornerRadius: CFRadius.md)
                                    .stroke(Color.cfOrange.opacity(0.18), lineWidth: 1))
                            }
                        }
                        .padding(CFSpacing.md)
                        .background(Color.cfCardBG)
                        .cornerRadius(CFRadius.lg)
                        .padding(.horizontal, CFSpacing.md)

                        // ── Menu items ────────────────────────────
                        VStack(spacing: 1) {
                            ProfileMenuItem(icon: "person.2.fill",           title: "Family Members")  { showFamilyMembers = true }
                            ProfileMenuItem(icon: "gearshape.fill",          title: "Settings")        { showSettings      = true }
                            ProfileMenuItem(icon: "questionmark.circle.fill",title: "Help & Support")  { showHelpSupport   = true }
                            ProfileMenuItem(icon: "doc.text.fill",           title: "Terms & Privacy") {}
                        }
                        .background(Color.cfCardBG)
                        .cornerRadius(CFRadius.lg)
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, CFSpacing.lg)

                        Button { authVM.signOut() } label: {
                            HStack {
                                Image(systemName: "arrow.right.square.fill").foregroundColor(.cfRed)
                                Text("Sign Out").font(CFFont.semibold(15)).foregroundColor(.cfRed)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.cfRed.opacity(0.1))
                            .cornerRadius(CFRadius.lg)
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, CFSpacing.md)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationDestination(isPresented: $showEditProfile) {
                EditProfileView()
                    .environmentObject(profileVM)
            }
            .navigationDestination(isPresented: $showFamilyMembers) {
                FamilyMembersView()
                    .environmentObject(profileVM)
                    .environmentObject(appointmentVM)
                    .environmentObject(appState)
            }
            .navigationDestination(isPresented: $showSettings)    { SettingsView().environmentObject(profileVM) }
            .navigationDestination(isPresented: $showHelpSupport) { HelpSupportView() }
        }
    }
}

// MARK: - Profile Info Chip
private struct ProfileInfoChip: View {
    let icon:  String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 28, height: 28)
                .background(color.opacity(0.12))
                .cornerRadius(7)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(CFFont.regular(10))
                    .foregroundColor(.cfTextSecondary)
                Text(value)
                    .font(CFFont.semibold(13))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(10)
        .background(Color.white.opacity(0.05))
        .cornerRadius(CFRadius.md)
        .overlay(RoundedRectangle(cornerRadius: CFRadius.md)
            .stroke(Color.white.opacity(0.07), lineWidth: 1))
    }
}

// MARK: - Profile Menu Item
struct ProfileMenuItem: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CFSpacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.cfAccentLight)
                    .frame(width: 24)
                Text(title).font(CFFont.medium(15)).foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13))
                    .foregroundColor(.cfTextSecondary)
            }
            .padding(.horizontal, CFSpacing.md)
            .padding(.vertical, CFSpacing.md)
        }
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var profileVM: ProfileViewModel

    @State private var fullName       = ""
    @State private var email          = ""
    @State private var phone          = ""
    @State private var dob            = ""
    @State private var bloodGroup     = "O+"
    @State private var nicPassport    = ""
    @State private var emergencyName  = ""
    @State private var emergencyPhone = ""

    let bloodGroups = ["O+","O-","A+","A-","B+","B-","AB+","AB-"]

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    LinearGradient.cfPrimaryGradient
                    VStack {
                        CFNavBar(title: "Edit Profile", isDark: true, onBack: { dismiss() })
                        Spacer()
                    }
                }
                .frame(height: 80)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {
                        CFTextField(placeholder: "Full Name",    text: $fullName)
                        CFTextField(placeholder: "Email",        text: $email,        keyboardType: .emailAddress)
                        CFTextField(placeholder: "Phone Number", text: $phone,        keyboardType: .phonePad)
                        CFTextField(placeholder: "Date of Birth (yyyy-MM-dd)", text: $dob)
                        CFTextField(placeholder: "NIC / Passport Number",     text: $nicPassport)

                        HStack {
                            Text("Blood Group")
                                .font(CFFont.medium(14))
                                .foregroundColor(.cfTextSecondary)
                            Spacer()
                            Picker("Blood Group", selection: $bloodGroup) {
                                ForEach(bloodGroups, id: \.self) { Text($0) }
                            }
                            .pickerStyle(.menu)
                        }
                        .padding()
                        .background(Color.cfInputBG)
                        .cornerRadius(CFRadius.md)

                        CFTextField(placeholder: "Emergency Contact Name",  text: $emergencyName)
                        CFTextField(placeholder: "Emergency Contact Phone", text: $emergencyPhone, keyboardType: .phonePad)
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.md)
                }

                CFPrimaryButton("Save Changes") {
                    // Write edits back into the VM (which persists via authVM)
                    profileVM.user.fullName              = fullName
                    profileVM.user.email                 = email
                    profileVM.user.phone                 = phone
                    profileVM.user.dateOfBirth           = dob
                    profileVM.user.bloodGroup            = bloodGroup
                    profileVM.user.nicPassport           = nicPassport
                    profileVM.user.emergencyContactName  = emergencyName
                    profileVM.user.emergencyContactPhone = emergencyPhone
                    profileVM.saveChanges()
                    dismiss()
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            fullName       = profileVM.user.fullName
            email          = profileVM.user.email
            phone          = profileVM.user.phone
            dob            = profileVM.user.dateOfBirth
            bloodGroup     = profileVM.user.bloodGroup.isEmpty ? "O+" : profileVM.user.bloodGroup
            nicPassport    = profileVM.user.nicPassport
            emergencyName  = profileVM.user.emergencyContactName
            emergencyPhone = profileVM.user.emergencyContactPhone
        }
        .navigationBarHidden(true)
    }
}

// MARK: ═══════════════════════════════════════════════════
// MARK: - FAMILY MEMBERS VIEW  (Modernised)
// MARK: ═══════════════════════════════════════════════════
struct FamilyMembersView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var profileVM:     ProfileViewModel
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState:      AppState

    @State private var selectedMember: FamilyMember? = nil
    @State private var showDetail   = false
    @State private var showAddSheet = false
    @State private var rowsVisible  = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "#0C0E2B"), Color(hex: "#0A1628"), Color(hex: "#101C38")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Ambient orb
            Circle()
                .fill(RadialGradient(
                    colors: [Color.cfAccent.opacity(0.20), Color.clear],
                    center: .center, startRadius: 0, endRadius: 180))
                .frame(width: 360, height: 360)
                .offset(x: 100, y: -200)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Header ─────────────────────────────────────────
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
                        Text("Family Members")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("\(profileVM.familyMembers.count) member\(profileVM.familyMembers.count == 1 ? "" : "s")")
                            .font(CFFont.regular(12))
                            .foregroundColor(Color(hex: "#7A95C2"))
                    }
                    Spacer()
                    // Add button
                    Button { showAddSheet = true } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Color.cfAccent)
                            .clipShape(Circle())
                            .shadow(color: Color.cfAccent.opacity(0.45), radius: 8, y: 3)
                    }
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.top, 60)
                .padding(.bottom, CFSpacing.lg)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {

                        // ── Existing members ───────────────────────
                        ForEach(profileVM.familyMembers.indices, id: \.self) { idx in
                            let member = profileVM.familyMembers[idx]
                            FamilyMemberCard(member: member) {
                                selectedMember = member
                                showDetail     = true
                            }
                            .opacity(rowsVisible ? 1 : 0)
                            .offset(x: rowsVisible ? 0 : 30)
                            .animation(
                                .spring(response: 0.5, dampingFraction: 0.78)
                                    .delay(Double(idx) * 0.08),
                                value: rowsVisible
                            )
                        }

                        // ── Add new card ───────────────────────────
                        Button { showAddSheet = true } label: {
                            HStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(Color.cfAccent.opacity(0.15))
                                        .frame(width: 50, height: 50)
                                    Image(systemName: "person.badge.plus")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(Color.cfAccentLight)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Add Family Member")
                                        .font(CFFont.semibold(15))
                                        .foregroundColor(.white)
                                    Text("Book appointments for your family")
                                        .font(CFFont.regular(12))
                                        .foregroundColor(Color(hex: "#7A95C2"))
                                }
                                Spacer()
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(Color.cfAccent.opacity(0.6))
                            }
                            .padding(CFSpacing.md)
                            .background(
                                RoundedRectangle(cornerRadius: CFRadius.lg)
                                    .fill(Color.white.opacity(0.05))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: CFRadius.lg)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [Color.cfAccent.opacity(0.4), Color.cfAccentLight.opacity(0.15)],
                                                    startPoint: .topLeading, endPoint: .bottomTrailing),
                                                lineWidth: 1.2
                                            )
                                    )
                            )
                        }
                        .opacity(rowsVisible ? 1 : 0)
                        .offset(y: rowsVisible ? 0 : 20)
                        .animation(
                            .spring(response: 0.55, dampingFraction: 0.8)
                                .delay(Double(profileVM.familyMembers.count) * 0.08 + 0.05),
                            value: rowsVisible
                        )

                        Spacer().frame(height: 40)
                    }
                    .padding(.horizontal, CFSpacing.md)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear { rowsVisible = true }
        // ── Detail sheet ──────────────────────────────────────────
        .sheet(isPresented: $showDetail) {
            if let member = selectedMember {
                FamilyMemberDetailSheet(
                    member: member,
                    onDelete: {
                        profileVM.familyMembers.removeAll { $0.id == member.id }
                        showDetail = false
                    }
                )
                .environmentObject(appointmentVM)
                .environmentObject(appState)
            }
        }
        // ── Add sheet ─────────────────────────────────────────────
        .sheet(isPresented: $showAddSheet) {
            AddFamilyMemberSheet { newMember in
                withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) {
                    profileVM.addFamilyMember(newMember)
                }
                showAddSheet = false
            }
        }
    }
}

// MARK: - Family Member Card
private struct FamilyMemberCard: View {
    let member: FamilyMember
    let onTap: () -> Void

    // Generate consistent color from name
    private var avatarColor: Color {
        let colors: [Color] = [.cfAccent, .cfTeal, Color(hex: "#8B5CF6"),
                                Color(hex: "#F59E0B"), Color(hex: "#EF4444"), Color(hex: "#10B981")]
        let idx = abs(member.name.hashValue) % colors.count
        return colors[idx]
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(avatarColor.opacity(0.18))
                        .frame(width: 50, height: 50)
                    Text(String(member.name.prefix(1)).uppercased())
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(avatarColor)
                }

                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(member.name)
                        .font(CFFont.semibold(15))
                        .foregroundColor(.white)
                    HStack(spacing: 6) {
                        Text(member.relation)
                            .font(CFFont.regular(12))
                            .foregroundColor(Color(hex: "#7A95C2"))
                        Circle()
                            .fill(Color(hex: "#7A95C2"))
                            .frame(width: 3, height: 3)
                        Text("\(member.age) years")
                            .font(CFFont.regular(12))
                            .foregroundColor(Color(hex: "#7A95C2"))
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(hex: "#4A6080"))
            }
            .padding(.horizontal, CFSpacing.md)
            .padding(.vertical, CFSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: CFRadius.lg)
                    .fill(Color.white.opacity(0.07))
                    .overlay(
                        RoundedRectangle(cornerRadius: CFRadius.lg)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: ═══════════════════════════════════════════════════
// MARK: - FAMILY MEMBER DETAIL SHEET
// MARK: ═══════════════════════════════════════════════════
struct FamilyMemberDetailSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appointmentVM: AppointmentViewModel
    @EnvironmentObject var appState:      AppState

    let member: FamilyMember
    let onDelete: () -> Void

    @State private var showDeleteConfirm  = false
    @State private var showBooking        = false

    private var avatarColor: Color {
        let colors: [Color] = [.cfAccent, .cfTeal, Color(hex: "#8B5CF6"),
                                Color(hex: "#F59E0B"), Color(hex: "#EF4444"), Color(hex: "#10B981")]
        return colors[abs(member.name.hashValue) % colors.count]
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#0C0E2B"), Color(hex: "#0A1628")],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            // Ambient orb behind avatar
            Circle()
                .fill(RadialGradient(
                    colors: [avatarColor.opacity(0.20), Color.clear],
                    center: .center, startRadius: 0, endRadius: 100))
                .frame(width: 200, height: 200)
                .offset(y: -180)

            VStack(spacing: 0) {
                // Handle bar
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 40, height: 4)
                    .padding(.top, CFSpacing.md)

                // Title row
                HStack {
                    Spacer()
                    Text("Member Details")
                        .font(CFFont.semibold(16))
                        .foregroundColor(.white)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color.white.opacity(0.5))
                            .frame(width: 30, height: 30)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.top, CFSpacing.md)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.lg) {

                        // ── Avatar ─────────────────────────────────
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(avatarColor.opacity(0.18))
                                    .frame(width: 90, height: 90)
                                Circle()
                                    .stroke(avatarColor.opacity(0.35), lineWidth: 2)
                                    .frame(width: 90, height: 90)
                                Text(String(member.name.prefix(1)).uppercased())
                                    .font(.system(size: 36, weight: .bold, design: .rounded))
                                    .foregroundColor(avatarColor)
                            }
                            .padding(.top, CFSpacing.lg)

                            Text(member.name)
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(.white)

                            HStack(spacing: 8) {
                                DetailPill(icon: "person.fill",       text: member.relation, color: avatarColor)
                                DetailPill(icon: "birthday.cake.fill", text: "\(member.age) yrs", color: .cfTeal)
                            }
                        }

                        // ── Info card ──────────────────────────────
                        VStack(spacing: 0) {
                            FMDetailRow(icon: "person.text.rectangle.fill",
                                        label: "Full Name",    value: member.name)
                            Divider().background(Color.white.opacity(0.07))
                            FMDetailRow(icon: "heart.fill",
                                        label: "Relationship", value: member.relation)
                            Divider().background(Color.white.opacity(0.07))
                            FMDetailRow(icon: "calendar",
                                        label: "Age",          value: "\(member.age) years old")
                        }
                        .background(
                            RoundedRectangle(cornerRadius: CFRadius.lg)
                                .fill(Color.white.opacity(0.06))
                                .overlay(
                                    RoundedRectangle(cornerRadius: CFRadius.lg)
                                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal, CFSpacing.md)

                        // ── Actions ────────────────────────────────
                        VStack(spacing: 10) {

                            // ── BOOK APPOINTMENT ───────────────────
                            Button {
                                // Reset VM state so booking starts fresh
                                appointmentVM.selectedDoctor    = nil
                                appointmentVM.selectedDate      = Date()
                                appointmentVM.selectedTimeSlot  = nil
                                appointmentVM.generateTimeSlots()
                                appointmentVM.bookingServiceName = ""   // no service filter
                                // Store who we're booking for (picked up in BookAppointmentView header)
                                appointmentVM.bookingForName = member.name
                                showBooking = true
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "calendar.badge.plus")
                                        .font(.system(size: 16, weight: .semibold))
                                    Text("Book Appointment")
                                        .font(CFFont.semibold(15))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(LinearGradient(
                                    colors: [Color(hex: "#2D5BE3"), Color(hex: "#4B7BFF")],
                                    startPoint: .leading, endPoint: .trailing))
                                .cornerRadius(CFRadius.pill)
                                .shadow(color: Color.cfAccent.opacity(0.4), radius: 12, y: 4)
                            }

                            // ── REMOVE MEMBER ──────────────────────
                            Button { showDeleteConfirm = true } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "trash.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                    Text("Remove Member")
                                        .font(CFFont.semibold(15))
                                }
                                .foregroundColor(.cfRed)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color.cfRed.opacity(0.10))
                                .cornerRadius(CFRadius.pill)
                                .overlay(
                                    RoundedRectangle(cornerRadius: CFRadius.pill)
                                        .stroke(Color.cfRed.opacity(0.25), lineWidth: 1)
                                )
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)

                        Spacer().frame(height: 40)
                    }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        // ── Booking flow (full-screen cover over the sheet) ────────
        .fullScreenCover(isPresented: $showBooking) {
            NavigationStack {
                BookAppointmentView()
                    .environmentObject(appointmentVM)
                    .environmentObject(appState)
            }
        }
        // ── Delete confirmation ────────────────────────────────────
        .confirmationDialog(
            "Remove \(member.name)?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Remove", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently remove this family member.")
        }
    }
}

private struct DetailPill: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(color)
            Text(text)
                .font(CFFont.medium(12))
                .foregroundColor(Color(hex: "#7A95C2"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(color.opacity(0.10))
        .cornerRadius(CFRadius.pill)
        .overlay(RoundedRectangle(cornerRadius: CFRadius.pill)
            .stroke(color.opacity(0.20), lineWidth: 1))
    }
}

private struct FMDetailRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.cfAccentLight)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(CFFont.regular(11))
                    .foregroundColor(Color(hex: "#7A95C2"))
                Text(value)
                    .font(CFFont.semibold(14))
                    .foregroundColor(.white)
            }
            Spacer()
        }
        .padding(.horizontal, CFSpacing.md)
        .padding(.vertical, 12)
    }
}

// MARK: ═══════════════════════════════════════════════════
// MARK: - ADD FAMILY MEMBER SHEET
// MARK: ═══════════════════════════════════════════════════
struct AddFamilyMemberSheet: View {
    @Environment(\.dismiss) var dismiss
    let onSave: (FamilyMember) -> Void

    @State private var name       = ""
    @State private var relation   = "Spouse"
    @State private var ageText    = ""
    @State private var showError  = false
    @State private var errorMsg   = ""
    @State private var savePressed = false

    let relations = ["Spouse", "Son", "Daughter", "Father", "Mother",
                     "Brother", "Sister", "Grandparent", "Other"]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#0C0E2B"), Color(hex: "#0A1628")],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Handle bar
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 40, height: 4)
                    .padding(.top, CFSpacing.md)

                // Header
                HStack {
                    Button { dismiss() } label: {
                        Text("Cancel")
                            .font(CFFont.medium(15))
                            .foregroundColor(Color(hex: "#7A95C2"))
                    }
                    Spacer()
                    Text("Add Member")
                        .font(CFFont.semibold(16))
                        .foregroundColor(.white)
                    Spacer()
                    // Balance
                    Text("Cancel").font(CFFont.medium(15)).opacity(0)
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.top, CFSpacing.md)
                .padding(.bottom, CFSpacing.lg)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.lg) {

                        // ── Avatar preview ─────────────────────────
                        ZStack {
                            Circle()
                                .fill(Color.cfAccent.opacity(0.18))
                                .frame(width: 80, height: 80)
                            Text(name.isEmpty ? "?" : String(name.prefix(1)).uppercased())
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(name.isEmpty ? Color(hex: "#4A6080") : Color.cfAccentLight)
                        }
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: name)

                        // ── Form card ──────────────────────────────
                        VStack(spacing: 0) {

                            // Name field
                            VStack(alignment: .leading, spacing: 6) {
                                Label("Full Name", systemImage: "person.fill")
                                    .font(CFFont.medium(12))
                                    .foregroundColor(Color(hex: "#7A95C2"))
                                TextField("Enter full name", text: $name)
                                    .font(CFFont.regular(15))
                                    .foregroundColor(.white)
                                    .autocapitalization(.words)
                                    .disableAutocorrection(true)
                            }
                            .padding(CFSpacing.md)

                            Divider().background(Color.white.opacity(0.07))

                            // Relation picker
                            VStack(alignment: .leading, spacing: 6) {
                                Label("Relationship", systemImage: "heart.fill")
                                    .font(CFFont.medium(12))
                                    .foregroundColor(Color(hex: "#7A95C2"))

                                // Scroll chip picker
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(relations, id: \.self) { r in
                                            Button { relation = r } label: {
                                                Text(r)
                                                    .font(CFFont.medium(13))
                                                    .foregroundColor(relation == r ? .white : Color(hex: "#7A95C2"))
                                                    .padding(.horizontal, 14)
                                                    .padding(.vertical, 7)
                                                    .background(relation == r
                                                                ? Color.cfAccent
                                                                : Color.white.opacity(0.07))
                                                    .cornerRadius(CFRadius.pill)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: CFRadius.pill)
                                                            .stroke(relation == r
                                                                    ? Color.clear
                                                                    : Color.white.opacity(0.08), lineWidth: 1)
                                                    )
                                                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: relation)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.horizontal, 2)
                                }
                            }
                            .padding(CFSpacing.md)

                            Divider().background(Color.white.opacity(0.07))

                            // Age field
                            VStack(alignment: .leading, spacing: 6) {
                                Label("Age", systemImage: "calendar")
                                    .font(CFFont.medium(12))
                                    .foregroundColor(Color(hex: "#7A95C2"))
                                TextField("Enter age", text: $ageText)
                                    .font(CFFont.regular(15))
                                    .foregroundColor(.white)
                                    .keyboardType(.numberPad)
                            }
                            .padding(CFSpacing.md)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: CFRadius.lg)
                                .fill(Color.white.opacity(0.06))
                                .overlay(
                                    RoundedRectangle(cornerRadius: CFRadius.lg)
                                        .stroke(Color.white.opacity(0.09), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal, CFSpacing.md)

                        // ── Error message ──────────────────────────
                        if showError {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(.cfOrange)
                                Text(errorMsg)
                                    .font(CFFont.regular(13))
                                    .foregroundColor(.cfOrange)
                            }
                            .padding(.horizontal, CFSpacing.lg)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        // ── Save button ────────────────────────────
                        Button {
                            guard validate() else { return }
                            let member = FamilyMember(
                                name: name.trimmingCharacters(in: .whitespaces),
                                relation: relation,
                                age: Int(ageText) ?? 0
                            )
                            onSave(member)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 17, weight: .semibold))
                                Text("Add Family Member")
                                    .font(CFFont.semibold(16))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "#2D5BE3"), Color(hex: "#4B7BFF")],
                                    startPoint: .leading, endPoint: .trailing)
                            )
                            .cornerRadius(CFRadius.pill)
                            .shadow(color: Color.cfAccent.opacity(0.45), radius: 14, y: 5)
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .scaleEffect(savePressed ? 0.97 : 1.0)
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in withAnimation(.easeInOut(duration: 0.1)) { savePressed = true  } }
                                .onEnded   { _ in withAnimation(.easeInOut(duration: 0.1)) { savePressed = false } }
                        )

                        Spacer().frame(height: 48)
                    }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
    }

    private func validate() -> Bool {
        withAnimation {
            if name.trimmingCharacters(in: .whitespaces).isEmpty {
                errorMsg  = "Please enter a full name."
                showError = true
                return false
            }
            if let age = Int(ageText), age > 0, age < 130 {
                showError = false
                return true
            } else {
                errorMsg  = "Please enter a valid age (1–129)."
                showError = true
                return false
            }
        }
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var profileVM: ProfileViewModel

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Settings", onBack: { dismiss() })

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: CFSpacing.lg) {
                        SectionHeader(title: "NOTIFICATIONS")
                        CFCard {
                            VStack(spacing: 0) {
                                SettingsToggleRow(title: "Queue Updates",
                                                  isOn: $profileVM.notificationsEnabled.queueUpdates)
                                Divider().background(Color.cfDivider)
                                SettingsToggleRow(title: "Appointment Reminders",
                                                  isOn: $profileVM.notificationsEnabled.appointmentReminders)
                                Divider().background(Color.cfDivider)
                                SettingsToggleRow(title: "Lab Results",
                                                  isOn: $profileVM.notificationsEnabled.labResults)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)

                        SectionHeader(title: "PREFERENCES")
                        CFCard {
                            VStack(spacing: 0) {
                                HStack {
                                    Text("Language").font(CFFont.medium(15)).foregroundColor(.white)
                                    Spacer()
                                    Text(profileVM.preferences.language)
                                        .font(CFFont.regular(14))
                                        .foregroundColor(.cfTextSecondary)
                                    Image(systemName: "chevron.right").foregroundColor(.cfTextSecondary)
                                }
                                .padding(CFSpacing.md)
                                Divider().background(Color.cfDivider)
                                SettingsToggleRow(title: "Dark Mode",
                                                  isOn: $profileVM.preferences.darkMode)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)

                        SectionHeader(title: "SECURITY")
                        CFCard {
                            VStack(spacing: 0) {
                                SettingsLinkRow(title: "Change Password")
                                Divider().background(Color.cfDivider)
                                SettingsLinkRow(title: "Face ID")
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                    }
                    .padding(.vertical, CFSpacing.md)
                    .padding(.bottom, 32)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct SettingsToggleRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(title).font(CFFont.medium(15)).foregroundColor(.white)
            Spacer()
            Toggle("", isOn: $isOn).tint(Color.cfAccent)
        }
        .padding(.horizontal, CFSpacing.md)
        .padding(.vertical, 12)
    }
}

struct SettingsLinkRow: View {
    let title: String

    var body: some View {
        HStack {
            Text(title).font(CFFont.medium(15)).foregroundColor(.white)
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(.cfTextSecondary)
        }
        .padding(.horizontal, CFSpacing.md)
        .padding(.vertical, CFSpacing.md)
    }
}

// MARK: - Help & Support View
struct HelpSupportView: View {
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""

    let faqs = [
        "How do I book an appointment?",
        "What is the cancellation policy?",
        "How do I view my lab results?",
    ]

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Help & Support", onBack: { dismiss() })

                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.cfTextSecondary)
                    TextField("Search For Help...", text: $searchText)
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
                        Text("FREQUENTLY ASKED")
                            .font(CFFont.semibold(12))
                            .foregroundColor(.cfTextSecondary)
                            .padding(.horizontal, CFSpacing.md)

                        CFCard {
                            VStack(spacing: 0) {
                                ForEach(faqs, id: \.self) { faq in
                                    HStack {
                                        Image(systemName: "questionmark.circle")
                                            .foregroundColor(.cfAccentLight)
                                        Text(faq)
                                            .font(CFFont.medium(14))
                                            .foregroundColor(.white)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.cfTextSecondary)
                                    }
                                    .padding(.vertical, 12)
                                    if faq != faqs.last {
                                        Divider().background(Color.cfDivider)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)

                        Text("CONTACT US")
                            .font(CFFont.semibold(12))
                            .foregroundColor(.cfTextSecondary)
                            .padding(.horizontal, CFSpacing.md)

                        CFCard {
                            VStack(spacing: 0) {
                                ContactRow(icon: "message.fill",  title: "Live Chat")
                                Divider().background(Color.cfDivider)
                                ContactRow(icon: "envelope.fill", title: "Email Support")
                                Divider().background(Color.cfDivider)
                                ContactRow(icon: "phone.fill",    title: "+94 71 200 1400")
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                    }
                    .padding(.bottom, 32)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct ContactRow: View {
    let icon: String
    let title: String

    var body: some View {
        HStack {
            Image(systemName: icon).foregroundColor(.cfAccentLight)
            Text(title).font(CFFont.medium(14)).foregroundColor(.white)
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(.cfTextSecondary)
        }
        .padding(.vertical, 12)
    }
}
