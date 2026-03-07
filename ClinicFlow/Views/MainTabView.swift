//
//  MainTabView.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var homeVM = HomeViewModel()
    @StateObject private var appointmentVM = AppointmentViewModel()
    @StateObject private var queueVM = QueueViewModel()
    @StateObject private var recordsVM = RecordsViewModel()
    @StateObject private var profileVM = ProfileViewModel()
    
    var body: some View {
        TabView(selection: $appState.selectedTab) {
            
            // ── Tab 0: Home ───────────────────────────────────────────────────
            HomeView()
                .environmentObject(homeVM)
                .environmentObject(appointmentVM)
                .environmentObject(appState)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            // ── Tab 1: Services ───────────────────────────────────────────────
            NavigationStack {
                ServiceSelectionView()
            }
            .environmentObject(queueVM)
            .environmentObject(appState)
            .environmentObject(authVM)
            .tabItem {
                Label("Services", systemImage: "list.bullet.rectangle")
            }
            .tag(1)
            
            // ── Tab 2: Progress ───────────────────────────────────────────────
            NavigationStack {
                QueueStatusView()
                    .environmentObject(queueVM)
                    .environmentObject(appState)
            }
            .tabItem {
                Label("Progress", systemImage: "clock.fill")
            }
            .tag(2)
            
            // ── Tab 3: Profile ────────────────────────────────────────────────
            ProfileView()
                .environmentObject(profileVM)
                .environmentObject(authVM)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(3)
        }
        .accentColor(.cfAccentLight)
        .onAppear {
            let tabBarAppearance = UITabBarAppearance()
            tabBarAppearance.configureWithOpaqueBackground()
            tabBarAppearance.backgroundColor = UIColor(Color.cfPrimary)
            UITabBar.appearance().standardAppearance = tabBarAppearance
            UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        }
    }
}
