//
//  ContentView.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-02-28.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authVM: AuthViewModel
    
    var body: some View {
        Group {
            if authVM.isAuthenticated {
                MainTabView()
            } else {
                WelcomeView()
            }
        }
        .animation(.easeInOut, value: authVM.isAuthenticated)
    }
}
