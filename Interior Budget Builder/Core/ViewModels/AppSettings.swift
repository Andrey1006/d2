import Combine
import Foundation
import SwiftUI

enum AppCurrency {
    static let code = "USD"
}

@MainActor
final class AppSettings: ObservableObject {
    @AppStorage("ibb.hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
}
