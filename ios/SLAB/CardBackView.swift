import SwiftUI

struct CardBackView: View {
    let cosmeticID: String?
    let size: CGSize

    private var backColor: Color {
        switch cosmeticID {
        case "cardback_ink": return Palette.ink
        case "cardback_flame": return Palette.red
        case "cardback_ice": return Palette.blue
        default: return Palette.ink.opacity(0.8)
        }
    }

    private var pattern: String {
        switch cosmeticID {
        case "cardback_ink": return "circle.grid.3x3.fill"
        case "cardback_flame": return "flame.fill"
        case "cardback_ice": return "snowflake"
        default: return "square.grid.3x3.fill"
        }
    }

    var body: some View {
        ZStack {
            Rectangle()
                .fill(backColor)
            Image(systemName: pattern)
                .font(.system(size: size.width * 0.4, weight: .black))
                .foregroundStyle(.white.opacity(0.3))
            Text("SLAB")
                .font(.system(size: size.width * 0.2, weight: .black))
                .kerning(2)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(width: size.width, height: size.height)
        .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
    }
}
