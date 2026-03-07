//
//  ViewModels.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI
import Combine

// MARK: - App State
class AppState: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var showNotifications = false
    /// Controls the NavigationStack path inside AppointmentsListView.
    /// Set to NavigationPath() from anywhere to pop back to the appointments root.
    @Published var appointmentsNavigationPath = NavigationPath()
    /// Controls the NavigationStack path inside the Services tab.
    /// Push AppointmentsListView onto this to deep-link from confirmation.
    @Published var servicesNavigationPath = NavigationPath()
}

// MARK: - Auth ViewModel
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User = SampleData.currentUser
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let userDefaultsKey = "cf_registered_user"

    init() {
        // Restore persisted user on launch
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let saved = try? JSONDecoder().decode(User.self, from: data) {
            currentUser     = saved
            isAuthenticated = true
        }
    }

    func signIn(email: String, password: String) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isLoading = false
            if !email.isEmpty && !password.isEmpty {
                // In a real app, fetch user from backend here.
                // For now, restore persisted user or keep currentUser.
                if let data = UserDefaults.standard.data(forKey: self.userDefaultsKey),
                   let saved = try? JSONDecoder().decode(User.self, from: data) {
                    self.currentUser = saved
                }
                self.isAuthenticated = true
            } else {
                self.errorMessage = "Invalid credentials"
            }
        }
    }

    func signUp(fullName: String, email: String, phone: String, dob: String, password: String) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isLoading = false
            let newUser = User(
                fullName:              fullName,
                email:                 email,
                phone:                 phone,
                dateOfBirth:           dob,
                bloodGroup:            "O+",
                nicPassport:           "",
                emergencyContactName:  "",
                emergencyContactPhone: ""
            )
            self.currentUser     = newUser
            self.persistUser(newUser)
            self.isAuthenticated = true
        }
    }

    func signOut() {
        isAuthenticated = false
    }

    func sendResetPassword(email: String) { /* Simulate reset */ }

    /// Call after editing profile so changes survive app restarts
    func updateUser(_ user: User) {
        currentUser = user
        persistUser(user)
    }

    private func persistUser(_ user: User) {
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        }
    }
}

// MARK: - Home ViewModel
class HomeViewModel: ObservableObject {
    @Published var upcomingAppointments: [Appointment] = []
    @Published var services = SampleData.services
    
    init() {
        loadAppointments()
    }
    
    private func loadAppointments() {
        upcomingAppointments = [
            Appointment(
                doctor: SampleData.doctors[1],
                date: Date().addingTimeInterval(86400),
                time: "10:00 AM",
                location: "Room 203",
                room: "203",
                tokenNumber: "A42",
                status: .upcoming,
                paymentStatus: .paid,
                consultationFee: 1500,
                serviceCharge: 100
            )
        ]
    }
}

// MARK: - Appointment ViewModel
class AppointmentViewModel: ObservableObject {
    @Published var appointments: [Appointment] = []
    @Published var selectedDoctor: Doctor?
    @Published var selectedDate: Date = Date()
    @Published var selectedTimeSlot: TimeSlot?
    /// Name of the person being booked for — empty means booking for self
    @Published var bookingForName: String = ""
    /// Service name that triggered the booking — drives doctor specialty filter
    @Published var bookingServiceName: String = ""
    @Published var availableDoctors = SampleData.doctors
    @Published var specialtyFilter = "All Specialties"
    @Published var timeSlots: [[TimeSlot]] = []
    @Published var isBookingConfirmed = false
    @Published var currentFilter: AppointmentStatus = .upcoming
    
    init() {
        loadAppointments()
        generateTimeSlots()
    }
    
    var filteredAppointments: [Appointment] {
        appointments.filter { $0.status == currentFilter }
    }
    
    private func loadAppointments() {
        appointments = [
            // ── Upcoming ────────────────────────────────────────────────
            Appointment(
                doctor: SampleData.doctors[1],
                date: Date().addingTimeInterval(86400 * 2),
                time: "10:00 AM",
                location: "Room 203 - General OPD",
                room: "203",
                tokenNumber: "A42",
                status: .upcoming,
                paymentStatus: .paid,
                consultationFee: 1500,
                serviceCharge: 100
            ),
            Appointment(
                doctor: SampleData.doctors[2],
                date: Date().addingTimeInterval(86400 * 5),
                time: "10:30 AM",
                location: "Room 215 - Pediatrics",
                room: "215",
                tokenNumber: "A43",
                status: .upcoming,
                paymentStatus: .pending,
                consultationFee: 2000,
                serviceCharge: 100
            ),
            Appointment(
                doctor: SampleData.doctors[0],
                date: Date().addingTimeInterval(86400 * 9),
                time: "11:00 AM",
                location: "Room 203 - Cardiology",
                room: "203",
                tokenNumber: "A50",
                status: .upcoming,
                paymentStatus: .pending,
                consultationFee: 1500,
                serviceCharge: 100
            ),

            // ── Past ────────────────────────────────────────────────────
            Appointment(
                doctor: SampleData.doctors[0],
                date: Date().addingTimeInterval(-86400 * 7),
                time: "09:00 AM",
                location: "Room 101 - Cardiology",
                room: "101",
                tokenNumber: "A30",
                status: .past,
                paymentStatus: .paid,
                consultationFee: 1500,
                serviceCharge: 100
            ),
            Appointment(
                doctor: SampleData.doctors[1],
                date: Date().addingTimeInterval(-86400 * 14),
                time: "02:00 PM",
                location: "Room 203 - General OPD",
                room: "203",
                tokenNumber: "B12",
                status: .past,
                paymentStatus: .paid,
                consultationFee: 1500,
                serviceCharge: 100
            ),
            Appointment(
                doctor: SampleData.doctors[2],
                date: Date().addingTimeInterval(-86400 * 30),
                time: "11:30 AM",
                location: "Room 215 - Pediatrics",
                room: "215",
                tokenNumber: "C08",
                status: .past,
                paymentStatus: .paid,
                consultationFee: 2000,
                serviceCharge: 100
            ),

            // ── Cancelled ───────────────────────────────────────────────
            Appointment(
                doctor: SampleData.doctors[1],
                date: Date().addingTimeInterval(-86400 * 3),
                time: "03:00 PM",
                location: "Room 203 - General OPD",
                room: "203",
                tokenNumber: "A38",
                status: .cancelled,
                paymentStatus: .refunded,
                consultationFee: 1500,
                serviceCharge: 100
            ),
            Appointment(
                doctor: SampleData.doctors[0],
                date: Date().addingTimeInterval(-86400 * 10),
                time: "10:00 AM",
                location: "Room 101 - Cardiology",
                room: "101",
                tokenNumber: "A22",
                status: .cancelled,
                paymentStatus: .pending,
                consultationFee: 1500,
                serviceCharge: 100
            ),
        ]
    }
    
    func generateTimeSlots() {
        let morning = ["9:00 AM","9:30 AM","10:00 AM","10:30 AM","11:00 AM","11:30 AM"].enumerated().map { i, t in
            TimeSlot(time: t, isAvailable: i != 2, isSelected: i == 2)
        }
        let afternoon = ["7:00 PM","7:30 PM","8:00 PM","8:30 PM","9:00 PM","9:30 PM"].enumerated().map { i, t in
            TimeSlot(time: t, isAvailable: true, isSelected: false)
        }
        timeSlots = [morning, afternoon]
    }
    
    func selectTimeSlot(_ slot: TimeSlot, section: Int) {
        for s in 0..<timeSlots.count {
            for i in 0..<timeSlots[s].count {
                timeSlots[s][i].isSelected = false
            }
        }
        if let idx = timeSlots[section].firstIndex(where: { $0.id == slot.id }) {
            timeSlots[section][idx].isSelected = true
            selectedTimeSlot = timeSlots[section][idx]
        }
    }
    
    func confirmBooking() {
        guard let doctor = selectedDoctor, let slot = selectedTimeSlot else { return }
        let newAppt = Appointment(
            doctor: doctor,
            date: selectedDate,
            time: slot.time,
            location: "Room 203 - General OPD",
            room: "203",
            tokenNumber: "A42",
            status: .upcoming,
            paymentStatus: .pending,
            consultationFee: doctor.consultationFee,
            serviceCharge: doctor.serviceCharge
        )
        appointments.append(newAppt)
        isBookingConfirmed = true
    }
    
    /// Marks an appointment as cancelled and triggers a SwiftUI update.
    func cancelAppointment(_ appointment: Appointment) {
        // Replace the whole array so @Published fires reliably for struct mutation
        appointments = appointments.map { appt in
            guard appt.id == appointment.id else { return appt }
            var updated = appt
            updated.status = .cancelled
            updated.paymentStatus = updated.paymentStatus == .paid ? .refunded : .pending
            return updated
        }
    }

    /// Marks an appointment as added-to-calendar so the badge shows in the list.
    func markCalendarAdded(appointmentId: String) {
        appointments = appointments.map { appt in
            guard appt.id == appointmentId else { return appt }
            var updated = appt
            updated.isAddedToCalendar = true
            return updated
        }
    }

    /// Convenience: marks the most recently confirmed appointment as calendar-added.
    func markLastBookingCalendarAdded() {
        guard let last = appointments.last else { return }
        markCalendarAdded(appointmentId: last.id)
    }
}

// MARK: - Queue ViewModel
class QueueViewModel: ObservableObject {
    @Published var currentToken: QueueToken? = SampleData.queueToken
    @Published var isYourTurn = false
    @Published var checkInType: CheckInType = .walkingQueue
    @Published var patientInfo = PatientInfo()
    
    enum CheckInType {
        case walkingQueue, appointmentQueue
    }
    
    struct PatientInfo {
        var fullName = ""
        var phone = ""
        var nic = ""
        var dob = ""
        var serviceType = "General OPD"
        var chiefComplaint = ""
    }
    
    func generateToken() {
        currentToken = QueueToken(
            tokenNumber: "A42",
            service: "Cardiology",
            checkInTime: "9:15 AM",
            estimatedWaitTime: "~15 minutes",
            aheadCount: 3,
            minWait: 8,
            serving: "A38",
            status: .waiting
        )
    }
    
    func simulateYourTurn() {
        isYourTurn = true
        currentToken?.status = .yourTurn
    }
}

// MARK: - Records ViewModel
class RecordsViewModel: ObservableObject {
    @Published var medicalHistory = SampleData.medicalHistory
    @Published var prescriptions = SampleData.prescriptions
    @Published var labResults = SampleData.labResults
    @Published var vaccinations: [String] = ["COVID-19 Vaccine", "Flu Shot", "Tetanus", "Hepatitis B", "MMR"]
    @Published var documents: [String] = Array(repeating: "Document", count: 15)
}

// MARK: - Profile ViewModel
class ProfileViewModel: ObservableObject {
    @Published var user: User
    @Published var familyMembers: [FamilyMember]
    @Published var notificationsEnabled = NotificationSettings()
    @Published var preferences          = UserPreferences()

    private weak var authVM: AuthViewModel?

    /// Initialise with the authenticated user's data
    init(authVM: AuthViewModel) {
        self.authVM        = authVM
        self.user          = authVM.currentUser
        self.familyMembers = authVM.currentUser.familyMembers.isEmpty
                             ? SampleData.familyMembers
                             : authVM.currentUser.familyMembers
    }

    struct NotificationSettings {
        var queueUpdates          = true
        var appointmentReminders  = true
        var labResults            = false
    }

    struct UserPreferences {
        var language = "English"
        var darkMode = false
    }

    /// Persist edits back to AuthViewModel (and UserDefaults via authVM.updateUser)
    func saveChanges() {
        var updated          = user
        updated.familyMembers = familyMembers
        authVM?.updateUser(updated)
        user = updated
    }

    func addFamilyMember(_ member: FamilyMember) {
        familyMembers.append(member)
        saveChanges()
    }
}
