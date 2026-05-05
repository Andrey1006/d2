import SwiftUI

extension View {
    func ibbHidesTabBarWhenPushed() -> some View {
        toolbar(.hidden, for: .tabBar)
    }
}
