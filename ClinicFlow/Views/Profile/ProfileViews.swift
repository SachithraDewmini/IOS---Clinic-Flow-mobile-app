//
//  ProfileViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var profileVM: ProfileViewModel
    @State private var showEditProfile   = false
    @State private var showFamilyMembers = false
    @State private var showSettings      = false
    @State private var showHelpSupport   = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.cfPrimaryGradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        HStack {
                            Text("Profile")
                                .font(CFFont.bold(22))
                                .foregroundColor(.white)
                            Spacer()
                            Button { showEditProfile = true } label: {
                                Text("Edit")
                                    .font(CFFont.medium(15))
                                    .foregroundColor(.cfAccentLight)
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, 60)

                        CFCard {
                            HStack(spacing: CFSpacing.md) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient.cfAccentGradient)
                                        .frame(width: 70, height: 70)
                                    Text("JD")
                                        .font(CFFont.bold(24))
                                        .foregroundColor(.white)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(profileVM.user.fullName)
                                        .font(CFFont.bold(20))
                                        .foregroundColor(.white)
                                    Text(profileVM.user.email)
                                        .font(CFFont.regular(13))
                                        .foregroundColor(.cfTextSecondary)
                                    Text(profileVM.user.phone)
                                        .font(CFFont.regular(13))
                                        .foregroundColor(.cfTextSecondary)
                                }
                                Spacer()
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.top, CFSpacing.lg)

                        VStack(spacing: 1) {
                            ProfileMenuItem(icon: "person.2.fill",       title: "Family Members") { showFamilyMembers = true }
                            ProfileMenuItem(icon: "gearshape.fill",      title: "Settings")       { showSettings      = true }
                            ProfileMenuItem(icon: "questionmark.circle.fill", title: "Help & Support") { showHelpSupport = true }
                            ProfileMenuItem(icon: "doc.text.fill",       title: "Terms & Privacy") {}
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
            .navigationDestination(isPresented: $showEditProfile)   { EditProfileView().environmentObject(profileVM).environmentObject(authVM)  }
            .navigationDestination(isPresented: $showFamilyMembers) { FamilyMembersView().environmentObject(profileVM) }
            .navigationDestination(isPresented: $showSettings)      { SettingsView().environmentObject(profileVM)     }
            .navigationDestination(isPresented: $showHelpSupport)   { HelpSupportView()                              }
        }
    }
}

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
    @EnvironmentObject var authVM: AuthViewModel
    @State private var fullName      = ""
    @State private var email         = ""
    @State private var phone         = ""
    @State private var dob           = ""
    @State private var bloodGroup    = "O+"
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
                        // Avatar
                        ZStack {
                            Circle()
                                .fill(LinearGradient.cfAccentGradient)
                                .frame(width: 72, height: 72)
                            Text(authVM.currentUser.fullName
                                    .split(separator: " ")
                                    .prefix(2)
                                    .compactMap { $0.first.map(String.init) }
                                    .joined())
                                .font(CFFont.bold(26))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, CFSpacing.sm)

                        CFTextField(placeholder: "Full Name",    text: $fullName)
                        CFTextField(placeholder: "Email",        text: $email, keyboardType: .emailAddress)
                        CFTextField(placeholder: "Phone Number", text: $phone, keyboardType: .phonePad)
                        CFTextField(placeholder: "Date of Birth",text: $dob)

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
                    authVM.currentUser.fullName = fullName
                    authVM.currentUser.email    = email
                    authVM.currentUser.phone    = phone
                    authVM.currentUser.dateOfBirth = dob
                    authVM.currentUser.bloodGroup  = bloodGroup
                    authVM.currentUser.emergencyContactName  = emergencyName
                    authVM.currentUser.emergencyContactPhone = emergencyPhone
                    profileVM.saveChanges()
                    dismiss()
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            fullName    = authVM.currentUser.fullName
            email       = authVM.currentUser.email
            phone       = authVM.currentUser.phone
            dob         = authVM.currentUser.dateOfBirth
            bloodGroup  = authVM.currentUser.bloodGroup
            emergencyName  = authVM.currentUser.emergencyContactName
            emergencyPhone = authVM.currentUser.emergencyContactPhone
        }
    }
}

// MARK: - Family Members View
struct FamilyMembersView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var profileVM: ProfileViewModel

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Family Members", onBack: { dismiss() })

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {
                        ForEach(profileVM.familyMembers) { member in
                            CFCard {
                                HStack {
                                    ZStack {
                                        Circle().fill(Color.cfAccent.opacity(0.2)).frame(width: 44, height: 44)
                                        Text(String(member.name.prefix(1)))
                                            .font(CFFont.bold(18))
                                            .foregroundColor(.cfAccentLight)
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(member.name)
                                            .font(CFFont.semibold(15))
                                            .foregroundColor(.white)
                                        Text("\(member.relation) · \(member.age) years")
                                            .font(CFFont.regular(13))
                                            .foregroundColor(.cfTextSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundColor(.cfTextSecondary)
                                }
                            }
                        }

                        Button {} label: {
                            VStack(spacing: CFSpacing.md) {
                                Image(systemName: "person.badge.plus")
                                    .font(.system(size: 36))
                                    .foregroundColor(.cfAccentLight)
                                Text("Add Family Members")
                                    .font(CFFont.semibold(16))
                                    .foregroundColor(.white)
                                Text("Book Appointments for your family members")
                                    .font(CFFont.regular(13))
                                    .foregroundColor(.cfTextSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(CFSpacing.xl)
                            .background(Color.cfCardBG)
                            .cornerRadius(CFRadius.lg)
                            .overlay(
                                RoundedRectangle(cornerRadius: CFRadius.lg)
                                    .stroke(Color.cfDivider, lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.md)
                }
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
