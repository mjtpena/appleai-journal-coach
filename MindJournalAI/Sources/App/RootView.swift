import SwiftUI

struct RootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasOnboarded = false

    var body: some View {
        if hasOnboarded { MainTabView() }
        else { OnboardingView() }
    }
}
