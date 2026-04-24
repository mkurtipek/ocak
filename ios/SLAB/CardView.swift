import SwiftUI

struct CardView: View {
    let card: Card
    var size: CGSize = CGSize(width: 220, height: 300)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Palette.ink)
                .offset(x: 6, y: 6)

            ZStack {
                RoundedRectangle(cornerRadius: 8).fill(card.color.swiftColor)
                if card.kind == .wild {
                    wildFace
                } else if card.kind.isSpecial {
                    specialFace
                } else {
                    standardFace
                }
            }
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Palette.ink, lineWidth: 4))
        }
        .frame(width: size.width, height: size.height)
    }

    private var fg: Color { card.color.textColor }

    @ViewBuilder
    private var standardFace: some View {
        VStack {
            HStack(alignment: .top) {
                Text(card.number.map(String.init) ?? "")
                    .font(.system(size: size.width * 0.32, weight: .black))
                    .foregroundStyle(fg)
                Spacer()
                Image(systemName: card.symbol.sfSymbol)
                    .font(.system(size: size.width * 0.10, weight: .black))
                    .foregroundStyle(fg)
            }
            Spacer()
            Image(systemName: card.symbol.sfSymbol)
                .font(.system(size: size.width * 0.55, weight: .black))
                .foregroundStyle(fg)
            Spacer()
            HStack(alignment: .bottom) {
                Image(systemName: card.symbol.sfSymbol)
                    .font(.system(size: size.width * 0.10, weight: .black))
                    .foregroundStyle(fg)
                Spacer()
                Text(card.number.map(String.init) ?? "")
                    .font(.system(size: size.width * 0.32, weight: .black))
                    .foregroundStyle(fg)
                    .rotationEffect(.degrees(180))
            }
        }
        .padding(size.width * 0.08)
    }

    @ViewBuilder
    private var specialFace: some View {
        VStack {
            HStack {
                Text(card.kind.label)
                    .font(.system(size: size.width * 0.13, weight: .black))
                    .kerning(1)
                    .foregroundStyle(fg)
                Spacer()
            }
            Spacer()
            Image(systemName: card.symbol.sfSymbol)
                .font(.system(size: size.width * 0.55, weight: .black))
                .foregroundStyle(fg)
            Spacer()
            HStack {
                Spacer()
                Text(card.kind.label)
                    .font(.system(size: size.width * 0.13, weight: .black))
                    .kerning(1)
                    .foregroundStyle(fg)
                    .rotationEffect(.degrees(180))
            }
        }
        .padding(size.width * 0.08)
    }

    @ViewBuilder
    private var wildFace: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Rectangle().fill(Palette.red)
                Rectangle().fill(Palette.yellow)
            }
            HStack(spacing: 0) {
                Rectangle().fill(Palette.blue)
                Rectangle().fill(Palette.green)
            }
        }
        .overlay(
            VStack {
                Spacer()
                Text("WILD")
                    .font(.system(size: size.width * 0.22, weight: .black))
                    .kerning(2)
                    .foregroundStyle(.white)
                    .padding(.horizontal, size.width * 0.12)
                    .padding(.vertical, size.width * 0.04)
                    .background(Palette.ink)
                Spacer()
            }
        )
    }
}

struct MiniCardBack: View {
    var size: CGSize = CGSize(width: 48, height: 66)
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4).fill(Palette.ink).offset(x: 3, y: 3)
            RoundedRectangle(cornerRadius: 4)
                .fill(Palette.paper)
                .overlay(
                    Text("SLAB")
                        .font(.system(size: size.width * 0.28, weight: .black))
                        .kerning(1)
                        .foregroundStyle(Palette.ink)
                )
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Palette.ink, lineWidth: 3))
        }
        .frame(width: size.width, height: size.height)
    }
}
