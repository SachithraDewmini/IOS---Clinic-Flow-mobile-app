import SwiftUI

@main
struct ClinicFlowApp: App {
    @StateObject private var authVM   = AuthViewModel()
    @StateObject private var appState = AppState()
    // ProfileViewModel must live here (not inside body) so it survives SwiftUI re-renders.
    // We init lazily via a helper so authVM is already created before profileVM is built.
    @StateObject private var profileVM: ProfileViewModel

    init() {
        let auth = AuthViewModel()
        _authVM    = StateObject(wrappedValue: auth)
        _appState  = StateObject(wrappedValue: AppState())
        _profileVM = StateObject(wrappedValue: ProfileViewModel(authVM: auth))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authVM)
                .environmentObject(appState)
                .environmentObject(profileVM)
        }
    }
}
