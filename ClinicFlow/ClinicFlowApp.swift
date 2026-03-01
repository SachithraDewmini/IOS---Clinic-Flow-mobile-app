//
//  ClinicFlowApp.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-02-28.
//

import SwiftUI

@main
struct ClinicFlowApp: App {
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authVM)
                .environmentObject(appState)
        }
    }
}
