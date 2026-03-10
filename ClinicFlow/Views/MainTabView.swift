import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState:     AppState
    @EnvironmentObject var authVM:       AuthViewModel
    @EnvironmentObject var profileVM:    ProfileViewModel
    @StateObject private var homeVM        = HomeViewModel()
    @StateObject private var appointmentVM = AppointmentViewModel()
    @StateObject private var recordsVM     = RecordsViewModel()

    var body: some View {
        TabView(selection: $appState.selectedTab) {

            HomeView()
                .environmentObject(homeVM)
                .environmentObject(appointmentVM)
                .tabItem { Label("Home",     systemImage: "house.fill") }
                .tag(0)

            // ── Services tab → Service Selection → Check-in or Booking ─
            NavigationStack(path: $appState.servicesNavigationPath) {
                ServiceSelectionView()
                    .environmentObject(appState)
                    .environmentObject(appointmentVM)
                    .navigationDestination(for: String.self) { route in
                        if route == "appointments" {
                            AppointmentsListContent(isStandalone: true)
                                .environmentObject(appointmentVM)
                                .environmentObject(appState)
                        }
                    }
            }
            .tabItem { Label("Services", systemImage: "calendar") }
            .tag(1)

            // ── Progress tab → Visit Progress tracking screen ─────
            NavigationStack {
                VisitProgressView(isTabRoot: true)
                    .environmentObject(authVM)
                    .environmentObject(appointmentVM)
            }
            .tabItem { Label("Progress", systemImage: "clock.fill") }
            .tag(2)

            ProfileView()
                .environmentObject(profileVM)
                .environmentObject(appointmentVM)
                .environmentObject(appState)
                .tabItem { Label("Profile",  systemImage: "person.fill") }
                .tag(3)
        }
        .accentColor(.cfAccentLight)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color.cfPrimary)
            UITabBar.appearance().standardAppearance   = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

// MARK: - PatientProgressView alias (kept for any references elsewhere)
typealias PatientProgressView = VisitProgressView

// MARK: - Token Stat (used by QueueStatusView)
struct TokenStatView: View {
    let value: String
    let label: String
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(CFFont.bold(20)).foregroundColor(.white)
            Text(label).font(CFFont.regular(12)).foregroundColor(.cfTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
