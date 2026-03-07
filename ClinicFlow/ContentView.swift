import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authVM:    AuthViewModel
    @EnvironmentObject var profileVM: ProfileViewModel

    var body: some View {
        Group {
            if authVM.isAuthenticated {
                MainTabView()
            } else {
                WelcomeView()
            }
        }
        .animation(.easeInOut, value: authVM.isAuthenticated)
        // Whenever authVM.currentUser changes (after sign-up / sign-in),
        // push the fresh data into profileVM so the Profile tab shows it immediately.
        .onReceive(authVM.$currentUser) { updatedUser in
            profileVM.user = updatedUser
            if updatedUser.familyMembers.isEmpty == false {
                profileVM.familyMembers = updatedUser.familyMembers
            }
        }
    }
}
