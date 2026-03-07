//
//  RecordsView.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Medicle Records Home
struct MedicleRecordsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var vm = RecordsViewModel()
    @State private var showLabResults     = false
    @State private var showPrescriptions  = false
    @State private var showMedicalHistory = false

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Medicle Records", onBack: { dismiss() })

                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.cfTextSecondary)
                    Text("Search Services, doctors...")
                        .font(CFFont.regular(15))
                        .foregroundColor(.cfTextSecondary)
                    Spacer()
                }
                .padding(.horizontal, CFSpacing.md)
                .frame(height: 48)
                .background(Color.cfDivider)
                .cornerRadius(CFRadius.md)
                .padding(.horizontal, CFSpacing.md)
                .padding(.vertical, CFSpacing.md)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {
                        RecordMenuRow(icon: "flask.fill",         title: "Lab Results",     subtitle: "12 reports available", color: .cfTeal)         { showLabResults     = true }
                        RecordMenuRow(icon: "pills.fill",         title: "Prescriptions",   subtitle: "8 Prescriptions",      color: .cfAccentLight)  { showPrescriptions  = true }
                        RecordMenuRow(icon: "list.clipboard.fill",title: "Medicle History", subtitle: "Complete Timeline",    color: .cfOrange)        { showMedicalHistory = true }
                        RecordMenuRow(icon: "syringe.fill",       title: "Vaccinations",    subtitle: "5 Vaccines",           color: .cfGreen)         {}
                        RecordMenuRow(icon: "doc.fill",           title: "Documents",       subtitle: "15 Files",             color: .cfAccent)        {}
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.bottom, 32)
                }
            }
        }
        .navigationDestination(isPresented: $showLabResults)     { LabResultsView()     }
        .navigationDestination(isPresented: $showPrescriptions)  { PrescriptionsView()  }
        .navigationDestination(isPresented: $showMedicalHistory) { MedicalHistoryView() }
    }
}

struct RecordMenuRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CFSpacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .frame(width: 44, height: 44)
                    .background(color.opacity(0.15))
                    .cornerRadius(CFRadius.sm)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(CFFont.semibold(15)).foregroundColor(.white)
                    Text(subtitle).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundColor(.cfTextSecondary)
            }
            .padding(CFSpacing.md)
            .background(Color.cfCardBG)
            .cornerRadius(CFRadius.lg)
        }
    }
}

// MARK: - Medical History View
struct MedicalHistoryView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var vm = RecordsViewModel()

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Medical History", onBack: { dismiss() })

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {
                        ForEach(vm.medicalHistory) { record in
                            MedicalHistoryCard(record: record)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.md)
                }
            }
        }
    }
}

struct MedicalHistoryCard: View {
    let record: MedicalRecord

    var typeColor: Color {
        switch record.type {
        case .generalCheckup: return .cfOrange
        case .labTest:        return .cfTeal
        case .cardiology:     return .cfAccentLight
        case .prescription:   return .cfGreen
        }
    }

    var body: some View {
        CFCard {
            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                HStack {
                    Text(record.type.rawValue)
                        .font(CFFont.semibold(14))
                        .foregroundColor(typeColor)
                    Spacer()
                    Text(record.date.formatted(date: .abbreviated, time: .omitted))
                        .font(CFFont.regular(12))
                        .foregroundColor(.cfTextSecondary)
                }
                Text(record.doctor)
                    .font(CFFont.medium(13))
                    .foregroundColor(.cfTextSecondary)
                Text(record.details)
                    .font(CFFont.regular(13))
                    .foregroundColor(.cfTextSecondary)
                    .lineLimit(3)
            }
        }
    }
}

// MARK: - Prescriptions View
struct PrescriptionsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var vm = RecordsViewModel()

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Prescriptions", onBack: { dismiss() })

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {
                        ForEach(vm.prescriptions) { prescription in
                            PrescriptionCard(prescription: prescription)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.md)
                }
            }
        }
    }
}

struct PrescriptionCard: View {
    let prescription: Prescription

    var body: some View {
        CFCard {
            VStack(alignment: .leading, spacing: CFSpacing.md) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(prescription.doctorName)
                            .font(CFFont.semibold(15))
                            .foregroundColor(.white)
                        Text(prescription.date.formatted(date: .abbreviated, time: .omitted))
                            .font(CFFont.regular(13))
                            .foregroundColor(.cfTextSecondary)
                    }
                    Spacer()
                    StatusBadge(
                        text: prescription.status.rawValue,
                        color: prescription.status == .active ? .cfGreen : .cfTextSecondary
                    )
                }

                ForEach(prescription.medications) { med in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: "pills.fill")
                                .foregroundColor(.cfAccentLight)
                                .font(.system(size: 14))
                            Text(med.name).font(CFFont.semibold(14)).foregroundColor(.white)
                        }
                        HStack(spacing: CFSpacing.md) {
                            Text(med.frequency).font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                            Text(med.duration).font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                            if let instructions = med.instructions {
                                Text(instructions).font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
                            }
                        }
                    }
                    .padding(CFSpacing.sm)
                    .background(Color.cfDivider)
                    .cornerRadius(CFRadius.sm)
                }

                CFPrimaryButton("View Full Prescription") {}
            }
        }
    }
}

// MARK: - Lab Results View
struct LabResultsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var vm = RecordsViewModel()

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Lab Results", onBack: { dismiss() })

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.md) {
                        ForEach(vm.labResults) { result in
                            LabResultCard(result: result)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.md)
                }
            }
        }
    }
}

struct LabResultCard: View {
    let result: LabResult
    @State private var isExpanded = false

    var body: some View {
        CFCard {
            VStack(alignment: .leading, spacing: CFSpacing.sm) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(result.testName)
                            .font(CFFont.semibold(15))
                            .foregroundColor(.white)
                        Text(result.date.formatted(date: .abbreviated, time: .omitted) + " - " + result.location)
                            .font(CFFont.regular(12))
                            .foregroundColor(.cfTextSecondary)
                    }
                    Spacer()
                    StatusBadge(
                        text: result.status.rawValue,
                        color: result.status == .new ? .cfGreen : .cfTextSecondary
                    )
                }

                if !result.results.isEmpty && isExpanded {
                    ForEach(result.results) { item in
                        HStack {
                            Text(item.name)
                                .font(CFFont.regular(13))
                                .foregroundColor(.cfTextSecondary)
                            Spacer()
                            Text(item.value + " " + item.unit)
                                .font(CFFont.semibold(13))
                                .foregroundColor(.white)
                        }
                    }
                }

                HStack(spacing: CFSpacing.sm) {
                    Button { withAnimation { isExpanded.toggle() } } label: {
                        Text("View Results")
                            .font(CFFont.medium(13))
                            .foregroundColor(.cfAccentLight)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.cfAccent.opacity(0.15))
                            .cornerRadius(CFRadius.sm)
                    }

                    Button {} label: {
                        Text("Download PDF")
                            .font(CFFont.medium(13))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.cfAccent)
                            .cornerRadius(CFRadius.sm)
                    }
                }
            }
        }
    }
}
