import SwiftUI
import UIKit

private func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
    Color(uiColor: UIColor { traits in
        let v = traits.userInterfaceStyle == .dark ? dark : light
        return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                       blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    })
}

enum Theme {
    static let cobalt = dynamic(0x1F3FA6, 0x9DB4FF)
    static let page = dynamic(0xF7F5EF, 0x0E1524)
    static let tile = dynamic(0xFFFFFF, 0x182238)
    static let napkin = dynamic(0xEEF1FB, 0x1D2945)
    static let lemon = dynamic(0xF2C230, 0xF2C230)
    static let onLemon = dynamic(0x2A2000, 0x2A2000)
    static let onCobalt = dynamic(0xFFFFFF, 0x0E1524)
}

struct Card: ViewModifier {
    var fill = Theme.tile
    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.cobalt.opacity(0.25), lineWidth: 1))
    }
}

extension View {
    func card(_ fill: Color = Theme.tile) -> some View { modifier(Card(fill: fill)) }
}

struct BigButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .foregroundStyle(Theme.onCobalt)
            .padding(.vertical, 14)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity)
            .background(Theme.cobalt, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
