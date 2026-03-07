//
//  Models.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import Foundation

// MARK: - User
struct User: Identifiable, Codable {
    var id: String = UUID().uuidString
    var fullName: String
    var email: String
    var phone: String
    var dateOfBirth: String
    var bloodGroup: String
    var nicPassport: String
    var emergencyContactName: String
    var emergencyContactPhone: String
    var profileImageName: String?
    var familyMembers: [FamilyMember] = []
}

struct FamilyMember: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var relation: String
    var age: Int
}

// MARK: - Doctor
struct Doctor: Identifiable, Codable, Hashable {
    var id: String = UUID().uuidString
    var name: String
    var specialty: String
    var experience: Int
    var rating: Double
    var reviewCount: Int
    var consultationFee: Int
    var serviceCharge: Int
    var qualifications: [String]
    var about: String
    var availableToday: Bool
    var imageName: String?
    var initials: String
    var initialsColor: String
    
    var totalFee: Int { consultationFee + serviceCharge }
}

// MARK: - Appointment
struct Appointment: Identifiable, Codable, Hashable {
    var id: String = UUID().uuidString
    var doctor: Doctor
    var date: Date
    var time: String
    var location: String
    var room: String
    var tokenNumber: String
    var status: AppointmentStatus
    var paymentStatus: PaymentStatus
    var consultationFee: Int
    var serviceCharge: Int
    var isAddedToCalendar: Bool = false

    var totalAmount: Int { consultationFee + serviceCharge }
}

enum AppointmentStatus: String, Codable, CaseIterable {
    case upcoming = "Upcoming"
    case past = "Past"
    case cancelled = "Cancelled"
}

enum PaymentStatus: String, Codable {
    case paid = "Paid"
    case pending = "Pending"
    case refunded = "Refunded"
}

// MARK: - Queue Token
struct QueueToken: Identifiable, Codable {
    var id: String = UUID().uuidString
    var tokenNumber: String
    var service: String
    var checkInTime: String
    var estimatedWaitTime: String
    var aheadCount: Int
    var minWait: Int
    var serving: String
    var status: QueueStatus
    var currentlyServing: [String] = []
}

enum QueueStatus: String, Codable {
    case waiting = "Waiting"
    case inProgress = "In Progress"
    case completed = "Completed"
    case yourTurn = "Your Turn"
}

// MARK: - Time Slot
struct TimeSlot: Identifiable {
    var id: String = UUID().uuidString
    var time: String
    var isAvailable: Bool
    var isSelected: Bool = false
}

// MARK: - Medical Record
struct MedicalRecord: Identifiable, Codable {
    var id: String = UUID().uuidString
    var type: RecordType
    var title: String
    var date: Date
    var doctor: String
    var details: String
    var followUp: String?
}

enum RecordType: String, Codable {
    case generalCheckup = "General Checkup"
    case labTest = "Lab Test"
    case cardiology = "Cardiology Consultation"
    case prescription = "Prescription"
}

// MARK: - Prescription
struct Prescription: Identifiable, Codable {
    var id: String = UUID().uuidString
    var doctorName: String
    var date: Date
    var status: PrescriptionStatus
    var medications: [Medication]
}

enum PrescriptionStatus: String, Codable {
    case active = "Active"
    case completed = "Completed"
}

struct Medication: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var dosage: String
    var frequency: String
    var duration: String
    var instructions: String?
}

// MARK: - Lab Result
struct LabResult: Identifiable, Codable {
    var id: String = UUID().uuidString
    var testName: String
    var date: Date
    var location: String
    var status: LabStatus
    var results: [LabResultItem]
}

enum LabStatus: String, Codable {
    case new = "New"
    case reviewed = "Reviewed"
}

struct LabResultItem: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var value: String
    var unit: String
    var referenceRange: String
    var isNormal: Bool
}

// MARK: - Notification
struct CFNotification: Identifiable, Codable {
    var id: String = UUID().uuidString
    var type: NotificationType
    var title: String
    var message: String
    var time: String
    var isRead: Bool
}

enum NotificationType: String, Codable {
    case doctorRunningLate
    case yourTurnSoon
    case labResultsReady
    case appointmentReminder
    case prescriptionReady
    case doctorRequestedLabTests
}

// MARK: - Service
struct ClinicService: Identifiable {
    var id: String = UUID().uuidString
    var name: String
    var category: ServiceCategory
    var iconName: String
    var color: String
    var isEmergency: Bool = false

    /// Maps this service to the matching Doctor.specialty string.
    /// Returns nil when any specialty is valid (general / diagnostic services).
    var doctorSpecialty: String? {
        switch name {
        case "Cardiology":   return "Cardiologist"
        case "Neurology":    return "Neurologist"
        case "Orthopedics":  return "Orthopedic"
        case "Pediatrics":   return "Pediatrician"
        case "General OPD",
             "Emergency":    return "General Physician"
        default:             return nil   // Laboratory, Radiology, Pharmacy → show all
        }
    }
}

enum ServiceCategory: String {
    case general = "GENERAL SERVICES"
    case specialized = "SPECIALIZED SERVICES"
    case diagnostic = "DIAGNOSTIC SERVICES"
}

// MARK: - Visit Progress Step
struct VisitStep: Identifiable {
    var id: String = UUID().uuidString
    var title: String
    var time: String?
    var status: StepStatus
    var detail: String?
}

enum StepStatus {
    case completed, inProgress, pending
}

// MARK: - Sample Data
struct SampleData {
    static let doctors = [
        // ── Cardiologist ──────────────────────────────────────────────
        Doctor(name: "Dr. Jhon Thomes",   specialty: "Cardiologist",      experience: 15, rating: 4.8, reviewCount: 245,
               consultationFee: 1500, serviceCharge: 100,
               qualifications: ["MBBS - University of Colombo", "MS Cardiology", "Fellow of Royal College of Physicians"],
               about: "Dr. Jhon Thomes is a board-certified cardiologist with 15 years of experience, specialising in preventive cardiology and chronic heart disease management.",
               availableToday: true,  initials: "JT", initialsColor: "#1A6B8A"),
        Doctor(name: "Dr. Priya Mendis",  specialty: "Cardiologist",      experience: 10, rating: 4.7, reviewCount: 180,
               consultationFee: 1800, serviceCharge: 100,
               qualifications: ["MBBS", "MD Cardiology", "European Board of Cardiology"],
               about: "Dr. Priya Mendis specialises in interventional cardiology and echocardiography with a decade of clinical experience.",
               availableToday: false, initials: "PM", initialsColor: "#2D5BE3"),

        // ── General Physician ─────────────────────────────────────────
        Doctor(name: "Dr. Sara Johnson",  specialty: "General Physician",  experience: 12, rating: 4.6, reviewCount: 189,
               consultationFee: 1500, serviceCharge: 100,
               qualifications: ["MBBS", "MD General Medicine"],
               about: "Dr. Sara Johnson specialises in general medicine with a focus on preventive care and chronic disease management.",
               availableToday: true,  initials: "SJ", initialsColor: "#2ECC71"),
        Doctor(name: "Dr. Amal Perera",   specialty: "General Physician",  experience: 7,  rating: 4.5, reviewCount: 132,
               consultationFee: 1200, serviceCharge: 100,
               qualifications: ["MBBS - University of Kelaniya", "Diploma in Family Medicine"],
               about: "Dr. Amal Perera focuses on family medicine, providing holistic primary care to patients of all ages.",
               availableToday: true,  initials: "AP", initialsColor: "#00C6B8"),
        Doctor(name: "Dr. Nisha Fernando", specialty: "General Physician", experience: 9,  rating: 4.4, reviewCount: 97,
               consultationFee: 1300, serviceCharge: 100,
               qualifications: ["MBBS", "MRCGP"],
               about: "Dr. Nisha Fernando is experienced in acute illness management and long-term condition care.",
               availableToday: false, initials: "NF", initialsColor: "#8B5CF6"),

        // ── Pediatrician ──────────────────────────────────────────────
        Doctor(name: "Dr. Anne Lee",      specialty: "Pediatrician",       experience: 8,  rating: 4.7, reviewCount: 312,
               consultationFee: 2000, serviceCharge: 100,
               qualifications: ["MBBS", "DCH", "MD Pediatrics"],
               about: "Dr. Anne Lee is a dedicated pediatrician with expertise in child health and developmental assessments.",
               availableToday: false, initials: "AN", initialsColor: "#8B5E3C"),
        Doctor(name: "Dr. Kavya Raj",     specialty: "Pediatrician",       experience: 6,  rating: 4.6, reviewCount: 204,
               consultationFee: 1800, serviceCharge: 100,
               qualifications: ["MBBS", "MD Pediatrics", "Neonatal Care Certificate"],
               about: "Dr. Kavya Raj specialises in neonatal and child health, with special interest in childhood nutrition.",
               availableToday: true,  initials: "KR", initialsColor: "#FF6B35"),

        // ── Dermatologist ─────────────────────────────────────────────
        Doctor(name: "Dr. Layla Hassan",  specialty: "Dermatologist",      experience: 11, rating: 4.9, reviewCount: 421,
               consultationFee: 2500, serviceCharge: 100,
               qualifications: ["MBBS", "MD Dermatology", "FRCP Dermatology"],
               about: "Dr. Layla Hassan is a leading dermatologist specialising in medical and cosmetic dermatology including acne, eczema, and skin cancer screening.",
               availableToday: true,  initials: "LH", initialsColor: "#E74C3C"),
        Doctor(name: "Dr. Rohan Silva",   specialty: "Dermatologist",      experience: 5,  rating: 4.5, reviewCount: 88,
               consultationFee: 2000, serviceCharge: 100,
               qualifications: ["MBBS", "Diploma in Clinical Dermatology"],
               about: "Dr. Rohan Silva provides evidence-based dermatological care for both adults and children.",
               availableToday: false, initials: "RS", initialsColor: "#F59E0B"),

        // ── Orthopedic ────────────────────────────────────────────────
        Doctor(name: "Dr. Sunil Wijesena", specialty: "Orthopedic",        experience: 18, rating: 4.8, reviewCount: 310,
               consultationFee: 2500, serviceCharge: 100,
               qualifications: ["MBBS", "MS Orthopedics", "Fellowship in Joint Replacement"],
               about: "Dr. Sunil Wijesena is a senior orthopaedic surgeon specialising in joint replacement, sports injuries, and spine disorders.",
               availableToday: true,  initials: "SW", initialsColor: "#1A6B8A"),
        Doctor(name: "Dr. Mira Cooray",   specialty: "Orthopedic",         experience: 9,  rating: 4.6, reviewCount: 174,
               consultationFee: 2200, serviceCharge: 100,
               qualifications: ["MBBS", "MS Orthopedics", "Diploma in Sports Medicine"],
               about: "Dr. Mira Cooray specialises in sports injuries and minimally invasive orthopaedic procedures.",
               availableToday: false, initials: "MC", initialsColor: "#10B981"),

        // ── Neurologist ───────────────────────────────────────────────
        Doctor(name: "Dr. Faisal Ameen",  specialty: "Neurologist",        experience: 14, rating: 4.7, reviewCount: 195,
               consultationFee: 3000, serviceCharge: 100,
               qualifications: ["MBBS", "MD Neurology", "Fellowship in Epilepsy"],
               about: "Dr. Faisal Ameen is an experienced neurologist with expertise in epilepsy, stroke management, and neurodegenerative diseases.",
               availableToday: true,  initials: "FA", initialsColor: "#6366F1"),
        Doctor(name: "Dr. Thilini Dias",  specialty: "Neurologist",        experience: 8,  rating: 4.5, reviewCount: 112,
               consultationFee: 2800, serviceCharge: 100,
               qualifications: ["MBBS", "MD Neurology"],
               about: "Dr. Thilini Dias focuses on headache disorders, multiple sclerosis, and movement disorders.",
               availableToday: false, initials: "TD", initialsColor: "#8B5CF6"),
    ]
    
    static let currentUser = User(
        fullName: "John Doe",
        email: "john.doe@gmail.com",
        phone: "+94 71 234 5678",
        dateOfBirth: "1990-05-15",
        bloodGroup: "O+",
        nicPassport: "1234567V",
        emergencyContactName: "",
        emergencyContactPhone: ""
    )
    
    static let familyMembers = [
        FamilyMember(name: "Jane Dohn", relation: "Spouse", age: 32),
        FamilyMember(name: "Emma Doe", relation: "Daughter", age: 8)
    ]
    
    static let queueToken = QueueToken(
        tokenNumber: "A42",
        service: "Cardiology",
        checkInTime: "9:15 AM",
        estimatedWaitTime: "~15 minutes",
        aheadCount: 3,
        minWait: 8,
        serving: "A38",
        status: .waiting,
        currentlyServing: ["A35-A37", "A38", "A39-A41"]
    )
    
    static let services: [ClinicService] = [
        ClinicService(name: "General OPD", category: .general, iconName: "person.fill", color: "#2D5BE3"),
        ClinicService(name: "Emergency", category: .general, iconName: "cross.fill", color: "#E74C3C", isEmergency: true),
        ClinicService(name: "Cardiology", category: .specialized, iconName: "heart.fill", color: "#E74C3C"),
        ClinicService(name: "Neurology", category: .specialized, iconName: "brain.head.profile", color: "#9B59B6"),
        ClinicService(name: "Orthopedics", category: .specialized, iconName: "figure.walk", color: "#3498DB"),
        ClinicService(name: "Pediatrics", category: .specialized, iconName: "figure.child", color: "#F39C12"),
        ClinicService(name: "Laboratory", category: .diagnostic, iconName: "testtube.2", color: "#1ABC9C"),
        ClinicService(name: "Radiology", category: .diagnostic, iconName: "rays", color: "#8E44AD"),
        ClinicService(name: "Pharmacy", category: .diagnostic, iconName: "pills.fill", color: "#27AE60"),
    ]
    
    static let notifications = [
        CFNotification(type: .doctorRunningLate, title: "Doctor Running Late", message: "Dr. Sarah John is running behind schedule.", time: "1 min ago", isRead: false),
        CFNotification(type: .yourTurnSoon, title: "Your Turn Soon", message: "Only 2 patients ahead. Estimated wait: 5 minutes.", time: "1 hr ago", isRead: false),
        CFNotification(type: .labResultsReady, title: "Lab Results Ready", message: "Your Lab results are ready. Tap to view.", time: "1 hr ago", isRead: true),
        CFNotification(type: .appointmentReminder, title: "Appointment Reminder", message: "Tomorrow at 10 AM with DrAhad.", time: "2 hrs ago", isRead: true),
        CFNotification(type: .prescriptionReady, title: "Prescription Ready", message: "Your medication is ready for pickup at the pharmacy.", time: "", isRead: true),
        CFNotification(type: .doctorRequestedLabTests, title: "Lab Tests Requested", message: "Doctor has requested Lab tests.", time: "", isRead: true),
    ]
    
    static let visitSteps = [
        VisitStep(title: "Check-in Complete", time: "6:19 AM", status: .completed),
        VisitStep(title: "Registration", time: "9:15 AM", status: .completed),
        VisitStep(title: "Consultation", time: nil, status: .inProgress, detail: "In Progress..."),
        VisitStep(title: "Laboratory Test", time: nil, status: .pending),
        VisitStep(title: "Pharmacy", time: nil, status: .pending),
        VisitStep(title: "Payment & Checkout", time: nil, status: .pending),
    ]
    
    static let medicalHistory = [
        MedicalRecord(type: .generalCheckup, title: "General Checkup", date: Date(), doctor: "Dr. Sarah Johnson - Lahore", details: "Routine checkup. Blood Pressure, Body Mass. Prescribed written for blood test."),
        MedicalRecord(type: .labTest, title: "Lab Tests", date: Date(), doctor: "Laboratory", details: "Complete Blood Count (CBC) completed. All values within normal range."),
        MedicalRecord(type: .cardiology, title: "Cardiology Consultation", date: Date(), doctor: "Dr. Sarah Johnson", details: "Follow up on elevated cholesterol management."),
    ]
    
    static let prescriptions = [
        Prescription(doctorName: "Dr. Sarah Johnson", date: Date(), status: .active, medications: [
            Medication(name: "Amoxillan 500mg", dosage: "500mg", frequency: "Daily", duration: "7 days", instructions: "Take with food"),
        ]),
        Prescription(doctorName: "Dr. Michael Patel", date: Date(), status: .completed, medications: [
            Medication(name: "Atorvastatin 20mg", dosage: "20mg", frequency: "Daily", duration: "30 days", instructions: "Take at bedtime"),
        ]),
    ]
    
    static let labResults = [
        LabResult(testName: "Complete Blood Count (CBC)", date: Date(), location: "Laboratory", status: .new, results: []),
        LabResult(testName: "Lipid Profile", date: Date(), location: "Laboratory", status: .reviewed, results: [
            LabResultItem(name: "Total Cholesterol", value: "185", unit: "mg/dL", referenceRange: "<200", isNormal: true),
            LabResultItem(name: "HDL", value: "55", unit: "mg/dL", referenceRange: ">40", isNormal: true),
        ]),
        LabResult(testName: "Blood Glucose", date: Date(), location: "Laboratory", status: .reviewed, results: [
            LabResultItem(name: "Fasting Glucose", value: "92", unit: "mg/dL", referenceRange: "70-100", isNormal: true),
        ]),
    ]
}
