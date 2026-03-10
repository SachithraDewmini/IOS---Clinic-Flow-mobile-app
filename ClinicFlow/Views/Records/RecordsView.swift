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
    @StateObject private var vm           = RecordsViewModel()
    @State private var showLabResults     = false
    @State private var showPrescriptions  = false
    @State private var showMedicalHistory = false
    @State private var showDocuments      = false
    @State private var showVaccinations   = false
    @State private var searchText         = ""
    @State private var animateIn          = false

    private struct MenuItem {
        let icon: String; let title: String; let subtitle: String
        let color: Color; let gradient: [Color]
    }

    private var menuItems: [MenuItem] { [
        MenuItem(icon: "flask.fill",          title: "Lab Results",     subtitle: "12 reports available",  color: .cfTeal,        gradient: [Color(hex: "#00C6B8"), Color(hex: "#0099A8")]),
        MenuItem(icon: "pills.fill",          title: "Prescriptions",   subtitle: "8 Prescriptions",       color: .cfAccentLight,  gradient: [Color(hex: "#4B7BFF"), Color(hex: "#2D5BE3")]),
        MenuItem(icon: "list.clipboard.fill", title: "Medical History", subtitle: "Complete Timeline",     color: .cfOrange,       gradient: [Color(hex: "#FF6B35"), Color(hex: "#E84E0F")]),
        MenuItem(icon: "syringe.fill",        title: "Vaccinations",    subtitle: "5 Vaccines",            color: .cfGreen,        gradient: [Color(hex: "#2ECC71"), Color(hex: "#1BA857")]),
        MenuItem(icon: "doc.fill",            title: "Documents",       subtitle: DocumentStore.fileCount(), color: Color(hex: "#9B59B6"), gradient: [Color(hex: "#9B59B6"), Color(hex: "#7D3C98")]),
    ] }

    var body: some View {
        ZStack {
            Color(hex: "#080F1E").ignoresSafeArea()

            GeometryReader { geo in
                Circle().fill(Color(hex: "#00C6B8").opacity(0.15)).frame(width: 280, height: 280)
                    .blur(radius: 80).offset(x: geo.size.width - 80, y: -60)
                Circle().fill(Color(hex: "#1A3A8A").opacity(0.30)).frame(width: 300, height: 300)
                    .blur(radius: 90).offset(x: -80, y: 320)
            }.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.10), lineWidth: 1))
                    }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("Medical Records")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("Your health history")
                            .font(CFFont.regular(12))
                            .foregroundColor(.cfTextSecondary)
                    }
                    Spacer()
                    Spacer().frame(width: 40)
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, 60)
                .padding(.bottom, CFSpacing.md)

                // Search
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color(hex: "#4B7BFF"))
                    TextField("Search records, reports...", text: $searchText)
                        .font(CFFont.regular(15)).foregroundColor(.white)
                    if !searchText.isEmpty {
                        Button { searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill").foregroundColor(.cfTextSecondary)
                        }
                    }
                }
                .padding(.horizontal, CFSpacing.md)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: CFRadius.xl)
                        .fill(Color.white.opacity(0.06))
                        .overlay(RoundedRectangle(cornerRadius: CFRadius.xl).stroke(Color.white.opacity(0.10), lineWidth: 1))
                )
                .padding(.horizontal, CFSpacing.md)

                // Stats strip
                HStack(spacing: 0) {
                    MRStatPill(value: "34", label: "Total",    color: Color(hex: "#4B7BFF"))
                    MRStatPill(value: "3",  label: "This Month", color: Color(hex: "#00C6B8"))
                    MRStatPill(value: "2",  label: "Pending",  color: Color(hex: "#FF6B35"))
                }
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.04))
                .cornerRadius(CFRadius.lg)
                .overlay(RoundedRectangle(cornerRadius: CFRadius.lg).stroke(Color.white.opacity(0.07), lineWidth: 1))
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(menuItems.indices, id: \.self) { i in
                            let item = menuItems[i]
                            MRMenuCard(
                                icon: item.icon, title: item.title, subtitle: item.subtitle,
                                color: item.color, gradient: item.gradient, index: i, animateIn: animateIn
                            ) {
                                switch i {
                                case 0: showLabResults = true
                                case 1: showPrescriptions = true
                                case 2: showMedicalHistory = true
                                case 3: showVaccinations = true
                                case 4: showDocuments = true
                                default: break
                                }
                            }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.top, CFSpacing.md)
                    .padding(.bottom, 48)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $showLabResults)     { LabResultsView()     }
        .navigationDestination(isPresented: $showPrescriptions)  { PrescriptionsView()  }
        .navigationDestination(isPresented: $showMedicalHistory) { MedicalHistoryView() }
        .navigationDestination(isPresented: $showDocuments)      { DocumentsView()      }
        .navigationDestination(isPresented: $showVaccinations)   { VaccinationsView()   }
        .onAppear { withAnimation(.easeOut(duration: 0.5).delay(0.1)) { animateIn = true } }
    }
}

private struct MRStatPill: View {
    let value: String; let label: String; let color: Color
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(CFFont.bold(20)).foregroundColor(color)
            Text(label).font(CFFont.regular(11)).foregroundColor(.cfTextSecondary)
        }.frame(maxWidth: .infinity)
    }
}

private struct MRMenuCard: View {
    let icon: String; let title: String; let subtitle: String
    let color: Color; let gradient: [Color]; let index: Int
    let animateIn: Bool; let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: CFSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 54, height: 54)
                        .shadow(color: color.opacity(0.35), radius: 8, y: 4)
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(CFFont.semibold(16)).foregroundColor(.white)
                    Text(subtitle).font(CFFont.regular(13)).foregroundColor(.cfTextSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(color.opacity(0.8))
                    .frame(width: 28, height: 28)
                    .background(color.opacity(0.12))
                    .clipShape(Circle())
            }
            .padding(CFSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: CFRadius.xl)
                    .fill(Color.white.opacity(0.05))
                    .overlay(RoundedRectangle(cornerRadius: CFRadius.xl).stroke(color.opacity(0.18), lineWidth: 1))
            )
            .overlay(
                HStack {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(LinearGradient(colors: gradient, startPoint: .top, endPoint: .bottom))
                        .frame(width: 3).padding(.vertical, 14)
                    Spacer()
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: CFRadius.xl))
            .scaleEffect(pressed ? 0.97 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.easeInOut(duration: 0.1)) { pressed = true } }
                .onEnded   { _ in withAnimation(.easeInOut(duration: 0.15)) { pressed = false } }
        )
        .opacity(animateIn ? 1 : 0)
        .offset(x: animateIn ? 0 : 28)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.07), value: animateIn)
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
        .navigationBarHidden(true)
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
        .navigationBarHidden(true)
    }
}

struct PrescriptionCard: View {
    let prescription: Prescription
    @State private var isExpanded     = false
    @State private var showShareSheet = false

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

                        if isExpanded {
                            VStack(alignment: .leading, spacing: 6) {
                                Divider().background(Color.cfDivider)
                                PrescriptionDetailRow(label: "Dosage",       value: med.name)
                                PrescriptionDetailRow(label: "Frequency",    value: med.frequency)
                                PrescriptionDetailRow(label: "Duration",     value: med.duration)
                                if let instructions = med.instructions {
                                    PrescriptionDetailRow(label: "Instructions", value: instructions)
                                }
                                PrescriptionDetailRow(label: "Prescribed by", value: prescription.doctorName)
                                PrescriptionDetailRow(label: "Date",          value: prescription.date.formatted(date: .long, time: .omitted))
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding(CFSpacing.sm)
                    .background(Color.cfDivider)
                    .cornerRadius(CFRadius.sm)
                }

                CFPrimaryButton(isExpanded ? "Hide Prescription" : "View Full Prescription") {
                    withAnimation(.spring(response: 0.35)) { isExpanded.toggle() }
                }
            }
        }
    }
}

private struct PrescriptionDetailRow: View {
    let label: String
    let value: String
    var body: some View {
        HStack {
            Text(label)
                .font(CFFont.regular(12))
                .foregroundColor(.cfTextSecondary)
            Spacer()
            Text(value)
                .font(CFFont.medium(12))
                .foregroundColor(.white)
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
        .navigationBarHidden(true)
    }
}

// MARK: - PDF Generator
struct PDFGenerator {
    /// Generates a lab-result PDF and saves it to the app's Documents directory.
    /// Returns the saved file URL, or nil on failure.
    static func generateLabResult(_ result: LabResult) -> URL? {
        let pageWidth:  CGFloat = 595   // A4 pt width
        let pageHeight: CGFloat = 842   // A4 pt height
        let margin:     CGFloat = 48

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            var y: CGFloat = margin

            // ── Header bar ──────────────────────────────────────
            let headerRect = CGRect(x: 0, y: 0, width: pageWidth, height: 70)
            UIColor(red: 0.04, green: 0.09, blue: 0.16, alpha: 1).setFill()
            UIBezierPath(rect: headerRect).fill()

            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 22, weight: .bold),
                .foregroundColor: UIColor.white
            ]
            "ClinicFlow".draw(at: CGPoint(x: margin, y: 22), withAttributes: titleAttrs)

            let subAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11),
                .foregroundColor: UIColor(white: 0.7, alpha: 1)
            ]
            "Lab Result Report".draw(at: CGPoint(x: margin, y: 46), withAttributes: subAttrs)
            y = 90

            // ── Test name ────────────────────────────────────────
            let nameAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 18, weight: .semibold),
                .foregroundColor: UIColor(red: 0.17, green: 0.36, blue: 0.89, alpha: 1)
            ]
            result.testName.draw(at: CGPoint(x: margin, y: y), withAttributes: nameAttrs)
            y += 28

            let metaAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11),
                .foregroundColor: UIColor.gray
            ]
            let dateStr = result.date.formatted(date: .long, time: .omitted)
            "Date: \(dateStr)   |   Location: \(result.location)   |   Status: \(result.status.rawValue)"
                .draw(at: CGPoint(x: margin, y: y), withAttributes: metaAttrs)
            y += 30

            // ── Divider ──────────────────────────────────────────
            UIColor.lightGray.setStroke()
            let div = UIBezierPath()
            div.move(to: CGPoint(x: margin, y: y))
            div.addLine(to: CGPoint(x: pageWidth - margin, y: y))
            div.lineWidth = 0.5
            div.stroke()
            y += 16

            // ── Results table ────────────────────────────────────
            if result.results.isEmpty {
                let emptyAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.italicSystemFont(ofSize: 13),
                    .foregroundColor: UIColor.gray
                ]
                "Results not yet available.".draw(at: CGPoint(x: margin, y: y), withAttributes: emptyAttrs)
                y += 20
            } else {
                // Table header
                let hdrAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 11, weight: .semibold),
                    .foregroundColor: UIColor.darkGray
                ]
                "TEST".draw(at: CGPoint(x: margin,        y: y), withAttributes: hdrAttrs)
                "VALUE".draw(at: CGPoint(x: 280,          y: y), withAttributes: hdrAttrs)
                "REFERENCE".draw(at: CGPoint(x: 380,      y: y), withAttributes: hdrAttrs)
                "STATUS".draw(at: CGPoint(x: pageWidth - margin - 50, y: y), withAttributes: hdrAttrs)
                y += 20

                UIColor.lightGray.setStroke()
                let hdrDiv = UIBezierPath()
                hdrDiv.move(to: CGPoint(x: margin, y: y))
                hdrDiv.addLine(to: CGPoint(x: pageWidth - margin, y: y))
                hdrDiv.lineWidth = 0.3
                hdrDiv.stroke()
                y += 10

                for item in result.results {
                    let rowAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 12),
                        .foregroundColor: UIColor.black
                    ]
                    let statusColor = item.isNormal
                        ? UIColor(red: 0.18, green: 0.80, blue: 0.44, alpha: 1)
                        : UIColor(red: 0.91, green: 0.30, blue: 0.24, alpha: 1)
                    let statusAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
                        .foregroundColor: statusColor
                    ]
                    item.name.draw(at: CGPoint(x: margin, y: y), withAttributes: rowAttrs)
                    (item.value + " " + item.unit).draw(at: CGPoint(x: 280, y: y), withAttributes: rowAttrs)
                    item.referenceRange.draw(at: CGPoint(x: 380, y: y), withAttributes: rowAttrs)
                    (item.isNormal ? "Normal" : "Abnormal")
                        .draw(at: CGPoint(x: pageWidth - margin - 60, y: y), withAttributes: statusAttrs)
                    y += 22
                }
            }

            // ── Footer ───────────────────────────────────────────
            let footerY = pageHeight - 40
            UIColor.lightGray.setStroke()
            let footDiv = UIBezierPath()
            footDiv.move(to: CGPoint(x: margin, y: footerY))
            footDiv.addLine(to: CGPoint(x: pageWidth - margin, y: footerY))
            footDiv.lineWidth = 0.3
            footDiv.stroke()

            let footAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 9),
                .foregroundColor: UIColor.gray
            ]
            "Generated by ClinicFlow  •  \(Date().formatted(date: .abbreviated, time: .shortened))"
                .draw(at: CGPoint(x: margin, y: footerY + 8), withAttributes: footAttrs)
            "Confidential — For patient use only"
                .draw(at: CGPoint(x: pageWidth - margin - 170, y: footerY + 8), withAttributes: footAttrs)
        }

        // Save to Documents
        let filename = result.testName.replacingOccurrences(of: " ", with: "_") + "_LabResult.pdf"
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url  = docs.appendingPathComponent(filename)
        try? data.write(to: url)
        return url
    }
}

// MARK: - Document Store (reads app Documents directory)
struct DocumentStore {
    static var docsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static func allPDFs() -> [URL] {
        (try? FileManager.default.contentsOfDirectory(
            at: docsURL, includingPropertiesForKeys: [.creationDateKey],
            options: .skipsHiddenFiles
        ))?.filter { $0.pathExtension == "pdf" }
          .sorted { ($0.creationDate ?? .distantPast) > ($1.creationDate ?? .distantPast) }
        ?? []
    }

    static func fileCount() -> String {
        let n = allPDFs().count
        return n == 0 ? "No files yet" : "\(n) file\(n == 1 ? "" : "s")"
    }

    static func delete(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}

extension URL {
    var creationDate: Date? {
        (try? resourceValues(forKeys: [.creationDateKey]))?.creationDate
    }
    var fileSize: String {
        guard let bytes = (try? resourceValues(forKeys: [.fileSizeKey]))?.fileSize else { return "" }
        return ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
    }
}

// MARK: - Documents View
struct DocumentsView: View {
    @Environment(\.dismiss) var dismiss
    @State private var files: [URL]      = []
    @State private var previewURL: URL?  = nil
    @State private var showPreview       = false
    @State private var showDeleteConfirm = false
    @State private var fileToDelete: URL? = nil

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Documents", onBack: { dismiss() })

                if files.isEmpty {
                    Spacer()
                    VStack(spacing: CFSpacing.md) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 52))
                            .foregroundColor(.cfTextSecondary)
                        Text("No Documents Yet")
                            .font(CFFont.semibold(18))
                            .foregroundColor(.white)
                        Text("Downloaded lab results and reports\nwill appear here.")
                            .font(CFFont.regular(14))
                            .foregroundColor(.cfTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: CFSpacing.sm) {
                            ForEach(files, id: \.self) { url in
                                DocumentRow(url: url) {
                                    previewURL = url
                                    showPreview = true
                                } onDelete: {
                                    fileToDelete = url
                                    showDeleteConfirm = true
                                }
                            }
                        }
                        .padding(.horizontal, CFSpacing.md)
                        .padding(.vertical, CFSpacing.md)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear { files = DocumentStore.allPDFs() }
        .sheet(isPresented: $showPreview) {
            if let url = previewURL { PDFPreviewView(url: url) }
        }
        .alert("Delete File", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                if let url = fileToDelete {
                    DocumentStore.delete(url)
                    files = DocumentStore.allPDFs()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently remove \"\(fileToDelete?.lastPathComponent ?? "")\" from your device.")
        }
    }
}

// MARK: - Document Row
struct DocumentRow: View {
    let url:      URL
    let onTap:    () -> Void
    let onDelete: () -> Void

    private var displayName: String {
        url.deletingPathExtension().lastPathComponent
            .replacingOccurrences(of: "_", with: " ")
    }

    private var dateString: String {
        guard let d = url.creationDate else { return "" }
        return d.formatted(date: .abbreviated, time: .shortened)
    }

    var body: some View {
        HStack(spacing: CFSpacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: CFRadius.sm)
                    .fill(Color.cfAccent.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "doc.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.cfAccentLight)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(displayName)
                    .font(CFFont.semibold(14))
                    .foregroundColor(.white)
                    .lineLimit(2)
                HStack(spacing: 8) {
                    Text(dateString)
                        .font(CFFont.regular(11))
                        .foregroundColor(.cfTextSecondary)
                    Text(url.fileSize)
                        .font(CFFont.regular(11))
                        .foregroundColor(.cfTextSecondary)
                }
            }

            Spacer()

            // Share button
            Button {
                let av = UIActivityViewController(activityItems: [url], applicationActivities: nil)
                UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .first?.windows.first?.rootViewController?
                    .present(av, animated: true)
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16))
                    .foregroundColor(.cfAccentLight)
                    .frame(width: 36, height: 36)
                    .background(Color.cfAccent.opacity(0.12))
                    .clipShape(Circle())
            }

            // Delete button
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 15))
                    .foregroundColor(.cfRed)
                    .frame(width: 36, height: 36)
                    .background(Color.cfRed.opacity(0.10))
                    .clipShape(Circle())
            }
        }
        .padding(CFSpacing.md)
        .background(Color.cfCardBG)
        .cornerRadius(CFRadius.lg)
        .onTapGesture { onTap() }
    }
}

// MARK: - PDF Preview (QuickLook)
import QuickLook
struct PDFPreviewView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> QLPreviewController {
        let vc = QLPreviewController()
        vc.dataSource = context.coordinator
        return vc
    }
    func updateUIViewController(_ vc: QLPreviewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(url: url) }
    class Coordinator: NSObject, QLPreviewControllerDataSource {
        let url: URL
        init(url: URL) { self.url = url }
        func numberOfPreviewItems(in controller: QLPreviewController) -> Int { 1 }
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            url as QLPreviewItem
        }
    }
}

struct LabResultCard: View {
    let result: LabResult
    @State private var isExpanded    = false
    @State private var isGenerating  = false
    @State private var showSavedToast = false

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

                if isExpanded {
                    if result.results.isEmpty {
                        HStack {
                            Image(systemName: "clock")
                                .font(.system(size: 12))
                                .foregroundColor(.cfTextSecondary)
                            Text("Results not yet available")
                                .font(CFFont.regular(13))
                                .foregroundColor(.cfTextSecondary)
                        }
                        .padding(.vertical, CFSpacing.sm)
                    } else {
                        ForEach(result.results) { item in
                            HStack {
                                Text(item.name)
                                    .font(CFFont.regular(13))
                                    .foregroundColor(.cfTextSecondary)
                                Spacer()
                                HStack(spacing: 4) {
                                    Text(item.value + " " + item.unit)
                                        .font(CFFont.semibold(13))
                                        .foregroundColor(item.isNormal ? .white : .cfRed)
                                    if !item.isNormal {
                                        Image(systemName: "exclamationmark.circle.fill")
                                            .font(.system(size: 11))
                                            .foregroundColor(.cfRed)
                                    }
                                }
                            }
                        }
                    }
                }

                HStack(spacing: CFSpacing.sm) {
                    Button {
                        withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                .font(.system(size: 11, weight: .semibold))
                            Text(isExpanded ? "Hide Results" : "View Results")
                                .font(CFFont.medium(13))
                        }
                        .foregroundColor(.cfAccentLight)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.cfAccent.opacity(0.15))
                        .cornerRadius(CFRadius.sm)
                    }

                    Button {
                        isGenerating = true
                        DispatchQueue.global(qos: .userInitiated).async {
                            let _ = PDFGenerator.generateLabResult(result)
                            DispatchQueue.main.async {
                                isGenerating = false
                                showSavedToast = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                    showSavedToast = false
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            if isGenerating {
                                ProgressView().tint(.white).scaleEffect(0.8)
                            } else {
                                Image(systemName: "arrow.down.doc.fill")
                                    .font(.system(size: 11))
                            }
                            Text(isGenerating ? "Saving..." : "Download PDF")
                                .font(CFFont.medium(13))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(isGenerating ? Color.cfAccent.opacity(0.6) : Color.cfAccent)
                        .cornerRadius(CFRadius.sm)
                    }
                    .disabled(isGenerating)
                }
            }
        }
        .overlay(alignment: .bottom) {
            if showSavedToast {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.cfGreen)
                    Text("Saved to Documents")
                        .font(CFFont.semibold(13))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.vertical, 10)
                .background(Color.cfCardBG)
                .cornerRadius(CFRadius.pill)
                .overlay(RoundedRectangle(cornerRadius: CFRadius.pill).stroke(Color.cfGreen.opacity(0.4), lineWidth: 1))
                .padding(.bottom, 8)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(response: 0.4), value: showSavedToast)
            }
        }
    }
}


// MARK: - Vaccinations View
struct VaccinationRecord: Identifiable {
    let id = UUID()
    let name: String
    let date: String
    let nextDue: String?
    let provider: String
    let batchNo: String
    let status: VaccineStatus

    enum VaccineStatus { case upToDate, dueSoon, overdue }
}

struct VaccinationsView: View {
    @Environment(\.dismiss) var dismiss

    private let records: [VaccinationRecord] = [
        VaccinationRecord(name: "COVID-19 Vaccine",  date: "12 Jan 2023", nextDue: nil,          provider: "District Health", batchNo: "CV-2023-0441", status: .upToDate),
        VaccinationRecord(name: "Flu Shot",          date: "5 Oct 2024",  nextDue: "Oct 2025",   provider: "City Clinic",     batchNo: "FL-2024-1192", status: .dueSoon),
        VaccinationRecord(name: "Tetanus (Td)",      date: "18 Mar 2020", nextDue: "Mar 2030",   provider: "General Hospital",batchNo: "TD-2020-0078", status: .upToDate),
        VaccinationRecord(name: "Hepatitis B",       date: "22 Jun 2015", nextDue: nil,          provider: "City Clinic",     batchNo: "HB-2015-3301", status: .upToDate),
        VaccinationRecord(name: "MMR",               date: "8 Aug 2000",  nextDue: nil,          provider: "District Health", batchNo: "MM-2000-0029", status: .upToDate),
    ]

    var body: some View {
        ZStack {
            LinearGradient.cfPrimaryGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                CFNavBar(title: "Vaccinations", onBack: { dismiss() })

                // Summary strip
                HStack(spacing: 0) {
                    VaccineStat(value: "\(records.count)",                                    label: "Total",    color: .cfAccentLight)
                    VaccineStat(value: "\(records.filter { $0.status == .upToDate }.count)",  label: "Up to date", color: .cfGreen)
                    VaccineStat(value: "\(records.filter { $0.status == .dueSoon }.count)",   label: "Due soon", color: .cfOrange)
                    VaccineStat(value: "\(records.filter { $0.status == .overdue }.count)",   label: "Overdue",  color: .cfRed)
                }
                .padding(.horizontal, CFSpacing.md)
                .padding(.vertical, CFSpacing.sm)
                .background(Color.cfCardBG)
                .cornerRadius(CFRadius.lg)
                .padding(.horizontal, CFSpacing.md)
                .padding(.top, CFSpacing.md)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: CFSpacing.sm) {
                        ForEach(records) { record in
                            VaccinationCard(record: record)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .padding(.vertical, CFSpacing.md)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

private struct VaccineStat: View {
    let value: String
    let label: String
    let color: Color
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(CFFont.bold(20)).foregroundColor(color)
            Text(label).font(CFFont.regular(11)).foregroundColor(.cfTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct VaccinationCard: View {
    let record: VaccinationRecord
    @State private var isExpanded = false

    private var statusColor: Color {
        switch record.status {
        case .upToDate: return .cfGreen
        case .dueSoon:  return .cfOrange
        case .overdue:  return .cfRed
        }
    }

    private var statusLabel: String {
        switch record.status {
        case .upToDate: return "Up to Date"
        case .dueSoon:  return "Due Soon"
        case .overdue:  return "Overdue"
        }
    }

    private var statusIcon: String {
        switch record.status {
        case .upToDate: return "checkmark.shield.fill"
        case .dueSoon:  return "exclamationmark.shield.fill"
        case .overdue:  return "xmark.shield.fill"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Main row — tappable
            Button { withAnimation(.spring(response: 0.35)) { isExpanded.toggle() } } label: {
                HStack(spacing: CFSpacing.md) {
                    // Icon
                    ZStack {
                        RoundedRectangle(cornerRadius: CFRadius.sm)
                            .fill(statusColor.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: "syringe.fill")
                            .font(.system(size: 18))
                            .foregroundColor(statusColor)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(record.name)
                            .font(CFFont.semibold(14))
                            .foregroundColor(.white)
                        Text("Given: \(record.date)")
                            .font(CFFont.regular(12))
                            .foregroundColor(.cfTextSecondary)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: statusIcon)
                                .font(.system(size: 11))
                                .foregroundColor(statusColor)
                            Text(statusLabel)
                                .font(CFFont.medium(11))
                                .foregroundColor(statusColor)
                        }
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(statusColor.opacity(0.12))
                        .cornerRadius(CFRadius.pill)

                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.cfTextSecondary)
                    }
                }
                .padding(CFSpacing.md)
            }
            .buttonStyle(.plain)

            // Expanded detail
            if isExpanded {
                VStack(spacing: 0) {
                    Divider().background(Color.cfDivider).padding(.horizontal, CFSpacing.md)

                    VStack(spacing: 8) {
                        VaccineDetailRow(label: "Provider",   value: record.provider)
                        VaccineDetailRow(label: "Batch No.",  value: record.batchNo)
                        VaccineDetailRow(label: "Date Given", value: record.date)
                        if let next = record.nextDue {
                            VaccineDetailRow(label: "Next Due", value: next, valueColor: .cfOrange)
                        } else {
                            VaccineDetailRow(label: "Next Due", value: "Not required", valueColor: .cfGreen)
                        }
                    }
                    .padding(CFSpacing.md)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.cfCardBG)
        .cornerRadius(CFRadius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: CFRadius.lg)
                .stroke(isExpanded ? statusColor.opacity(0.35) : Color.clear, lineWidth: 1.5)
        )
    }
}

private struct VaccineDetailRow: View {
    let label:      String
    let value:      String
    var valueColor: Color = .white

    var body: some View {
        HStack {
            Text(label)
                .font(CFFont.regular(13))
                .foregroundColor(.cfTextSecondary)
            Spacer()
            Text(value)
                .font(CFFont.medium(13))
                .foregroundColor(valueColor)
        }
    }
}
