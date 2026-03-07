//
//  MainTabView.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var homeVM = HomeViewModel()
    @StateObject private var appointmentVM = AppointmentViewModel()
    @StateObject private var queueVM = QueueViewModel()
    @StateObject private var recordsVM = RecordsViewModel()
    @StateObject private var profileVM = ProfileViewModel()
    
    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .environmentObject(homeVM)
                .environmentObject(appointmentVM)
                .environmentObject(appState)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            // ── Services tab — needs a NavigationStack to drive the full flow ──
            NavigationStack {
                ServiceSelectionView()
            }
            .environmentObject(queueVM)
            .environmentObject(appState)
            .tabItem {
                Label("Services", systemImage: "list.bullet.rectangle")
            }
            .tag(1)
            
            // ── Progress tab ──────────────────────────────────────────────────
            NavigationStack {
                QueueStatusView()
                    .environmentObject(queueVM)
                    .environmentObject(appState)
            }
            .tabItem {
                Label("Progress", systemImage: "clock.fill")
            }
            .tag(2)
            
            ProfileView()
                .environmentObject(profileVM)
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
