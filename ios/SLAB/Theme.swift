import SwiftUI

nonisolated enum Palette {
    static let paper = Color(red: 0.96, green: 0.945, blue: 0.91)
    static let ink = Color.black
    static let red = Color(red: 0.90, green: 0.22, blue: 0.27)
    static let yellow = Color(red: 1.00, green: 0.84, blue: 0.04)
    static let blue = Color(red: 0.13, green: 0.47, blue: 0.95)
    static let green = Color(red: 0.16, green: 0.72, blue: 0.45)
    static let cardBlack = Color(red: 0.10, green: 0.10, blue: 0.10)
    static let teamA = red
    static let teamB = blue
}

extension View {
    func neoBlock(fill: Color = Palette.paper, radius: CGFloat = 6, shadow: CGFloat = 6, border: CGFloat = 4) -> some View {
        self
            .background(RoundedRectangle(cornerRadius: radius).fill(fill))
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(Palette.ink, lineWidth: border)
            )
            .background(
                RoundedRectangle(cornerRadius: radius)
                    .fill(Palette.ink)
                    .offset(x: shadow, y: shadow)
            )
    }
}

struct NeoButtonStyle: ButtonStyle {
    var fill: Color = Palette.yellow
    var foreground: Color = Palette.ink
    var radius: CGFloat = 6
    var shadow: CGFloat = 6
    var hPad: CGFloat = 28
    var vPad: CGFloat = 18

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: radius)
                .fill(Palette.ink)
                .offset(x: shadow, y: shadow)
            configuration.label
                .font(.system(size: 20, weight: .heavy, design: .default))
                .textCase(.uppercase)
                .kerning(1.5)
                .foregroundStyle(foreground)
                .padding(.horizontal, hPad)
                .padding(.vertical, vPad)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: radius).fill(fill))
                .overlay(RoundedRectangle(cornerRadius: radius).stroke(Palette.ink, lineWidth: 4))
                .offset(x: pressed ? shadow : 0, y: pressed ? shadow : 0)
        }
        .compositingGroup()
        .animation(.easeOut(duration: 0.08), value: pressed)
    }
}

extension ButtonStyle where Self == NeoButtonStyle {
    static func neo(fill: Color = Palette.yellow, foreground: Color = Palette.ink) -> NeoButtonStyle {
        NeoButtonStyle(fill: fill, foreground: foreground)
    }
}
