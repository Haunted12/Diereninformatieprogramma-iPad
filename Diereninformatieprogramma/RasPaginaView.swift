//
//  RasPaginaView.swift
//  Diereninformatieprogramma
//

import SwiftUI

struct RasPaginaView: View {
    let group: AnimalGroup
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 32)
                .padding(.top, 28)

            Text(group.intro)
                .font(.system(size: 24))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 32)
                .padding(.top, 24)

            HStack(alignment: .top, spacing: 24) {
                traitGrid
                photoColumn
            }
            .padding(.horizontal, 32)
            .padding(.top, 28)

            Spacer(minLength: 16)
            rulesBar
        }
        .background(Color.white)
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden(true)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 20) {
            BackCircleButton {
                dismiss()
            }

            Text(group.name)
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(.black)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var traitGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 24),
            GridItem(.flexible(), spacing: 24),
        ]
        return LazyVGrid(columns: columns, spacing: 16) {
            lifeCard
            valueCard(icon: "FoodIcon", title: "Voeding", value: group.food)
            scoreCard(
                title: "Kindvriendelijkheid",
                value: group.childFriendly,
                caption: scoreLabel(group.childFriendly),
                highIsFriendly: true
            )
            valueCard(icon: "LitterIcon", title: "Jongen per keer", value: "\(group.litterSize)")
            scoreCard(title: "Status bedreigd", value: group.endangered, caption: scoreLabel(group.endangered))
            valueCard(icon: "OriginIcon", title: "Herkomst", value: group.origin)
        }
        .frame(maxWidth: .infinity)
    }

    private var lifeCard: some View {
        TraitCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Volwassen vanaf \(years(group.adultFrom))")
                    .font(.title3)
                    .foregroundStyle(.black)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                LifeScale(
                    adultFraction: fraction(group.adultFrom, of: lifeSpan),
                    lifeFraction: fraction(group.lifeExpectancy, of: lifeSpan)
                )
                Text("Levensverwachting \(years(group.lifeExpectancy))")
                    .font(.title3)
                    .foregroundStyle(.black)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
        }
    }

    private func valueCard(icon: String, title: String, value: String) -> some View {
        TraitCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                    Text(title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Text(value)
                    .font(.title2)
                    .foregroundStyle(.black)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func scoreCard(title: String, value: Int, caption: String, highIsFriendly: Bool = false) -> some View {
        TraitCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                ScoreScale(fraction: fraction(value, of: 100), highIsFriendly: highIsFriendly)
                Text(caption)
                    .font(.title3)
                    .foregroundStyle(.black)
            }
        }
    }

    /// 0–33 is Nee, 34–65 is Opzich wel, 66–100 is Ja.
    private func scoreLabel(_ value: Int) -> String {
        if value <= 33 {
            return "Nee"
        }
        if value < 66 {
            return "Opzich wel"
        }
        return "Ja"
    }

    private var photoColumn: some View {
        VStack(spacing: 16) {
            groupPhoto
                .frame(maxWidth: .infinity)
                .frame(height: 344)
                .clipped()
                .background(BeginschermPalette.photo)

            if !group.animals.isEmpty {
                NavigationLink {
                    DierenlijstView(group: group)
                } label: {
                    Text("Onze dieren")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(RasPalette.buttonFill, in: RoundedRectangle(cornerRadius: 23))
                        .overlay {
                            RoundedRectangle(cornerRadius: 23)
                                .strokeBorder(.black, lineWidth: 1.5)
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: 510)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var groupPhoto: some View {
        if let photoURL = group.photoURL {
            AsyncImage(url: photoURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    PhotoPlaceholder(text: "geen foto")
                default:
                    BeginschermPalette.photo
                }
            }
        } else {
            PhotoPlaceholder(text: "geen foto")
        }
    }

    private var rulesBar: some View {
        HStack(spacing: 0) {
            rule(
                icon: group.feeding ? "FoodIcon" : "NoFeedIcon",
                text: group.feeding ? "Voeren toegestaan" : "Niet voeren zonder toezicht"
            )
            divider
            rule(
                icon: "NoEntryIcon",
                text: group.entrance ? "Betreden toegestaan" : "Verblijf niet betreden"
            )
            divider
            rule(
                icon: "PetIcon",
                text: group.petting ? "Aaien wel toegestaan" : "Aaien niet toegestaan",
                slashed: !group.petting
            )
        }
        .padding(.horizontal, 24)
        .frame(height: 120)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(RasPalette.divider)
                .frame(height: 1)
        }
    }

    private func rule(icon: String, text: String, slashed: Bool = false) -> some View {
        HStack(spacing: 16) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
                .overlay {
                    if slashed {
                        Rectangle()
                            .fill(.black)
                            .frame(width: 3, height: 64)
                            .rotationEffect(.degrees(-45))
                    }
                }
            Text(text)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.black)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var divider: some View {
        Rectangle()
            .fill(RasPalette.divider)
            .frame(width: 1, height: 80)
            .padding(.horizontal, 12)
    }

    private var lifeSpan: Int {
        max(group.lifeExpectancy, group.adultFrom, 1)
    }

    private func fraction(_ value: Int, of total: Int) -> CGFloat {
        guard total > 0 else { return 0 }
        return CGFloat(min(max(value, 0), total)) / CGFloat(total)
    }

    private func years(_ value: Int) -> String {
        value == 1 ? "1 jaar" : "\(value) jaar"
    }
}

private struct TraitCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 128, alignment: .topLeading)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 23))
            .overlay {
                RoundedRectangle(cornerRadius: 23)
                    .strokeBorder(BeginschermPalette.cardBorder, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.05), radius: 7.5, y: 5)
    }
}

private struct ScoreScale: View {
    var fraction: CGFloat
    var highIsFriendly = false

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .leading) {
                ScaleSegments(highIsFriendly: highIsFriendly)
                    .frame(height: 10)
                    .frame(maxHeight: .infinity, alignment: .center)
                ScaleMarker()
                    .offset(x: markerOffset(in: width))
            }
        }
        .frame(height: 20)
    }

    private func markerOffset(in width: CGFloat) -> CGFloat {
        let x = min(max(fraction, 0), 1) * width
        return min(max(x - 10, 0), max(width - 20, 0))
    }
}

private struct LifeScale: View {
    var adultFraction: CGFloat
    var lifeFraction: CGFloat

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .leading) {
                RasPalette.scaleBlue
                    .frame(height: 10)
                    .frame(maxHeight: .infinity, alignment: .center)
                marker(fraction: adultFraction, width: width, stemUp: true)
                marker(fraction: lifeFraction, width: width, stemUp: false)
            }
        }
        .frame(height: 36)
    }

    private func marker(fraction: CGFloat, width: CGFloat, stemUp: Bool) -> some View {
        let x = min(max(fraction, 0), 1) * width
        let offset = min(max(x - 10, 0), max(width - 20, 0))
        return ZStack(alignment: .top) {
            Rectangle()
                .fill(.black)
                .frame(width: 2, height: stemUp ? 14 : 12)
                .offset(y: stemUp ? -8 : 16)
            ScaleMarker()
        }
        .offset(x: offset)
    }
}

private struct ScaleSegments: View {
    var highIsFriendly = false

    var body: some View {
        HStack(spacing: 0) {
            if highIsFriendly {
                RasPalette.scaleRed
                RasPalette.scaleYellow
                RasPalette.scaleGreen
            } else {
                RasPalette.scaleGreen
                RasPalette.scaleYellow
                RasPalette.scaleRed
            }
        }
    }
}

private struct ScaleMarker: View {
    var body: some View {
        Circle()
            .fill(.white)
            .overlay {
                Circle().stroke(.black, lineWidth: 3)
            }
            .frame(width: 20, height: 20)
    }
}

struct BackCircleButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(RasPalette.arrowFill)
                BackChevron()
                    .stroke(.black, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .frame(width: 28, height: 28)
            }
            .frame(width: 56, height: 56)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Terug")
    }
}

private struct BackChevron: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 18, y: 4))
        path.addLine(to: CGPoint(x: 8, y: 14))
        path.addLine(to: CGPoint(x: 18, y: 24))
        return path
    }
}

enum RasPalette {
    static let arrowFill = Color(red: 246 / 255, green: 246 / 255, blue: 246 / 255)
    static let buttonFill = Color(red: 240 / 255, green: 240 / 255, blue: 240 / 255)
    static let divider = Color(red: 204 / 255, green: 204 / 255, blue: 204 / 255)
    static let scaleGreen = Color(red: 148 / 255, green: 184 / 255, blue: 156 / 255)
    static let scaleYellow = Color(red: 235 / 255, green: 201 / 255, blue: 122 / 255)
    static let scaleRed = Color(red: 204 / 255, green: 135 / 255, blue: 128 / 255)
    static let scaleBlue = Color(red: 79 / 255, green: 143 / 255, blue: 224 / 255)
}

#Preview("Ras-pagina") {
    // NavigationStack {
    //     RasPaginaView(group: AnimalGroup(
    //         id: 1,
    //         name: "Border Collie",
    //         photoURL: nil,
    //         intro: "De Border Collie is een slimme herdershond uit de grensstreek van Schotland en Engeland.",
    //         food: "Brokken en vlees",
    //         origin: "Schotland en Engeland",
    //         litterSize: 6,
    //         childFriendly: 80,
    //         endangered: 0,
    //         adultFrom: 2,
    //         lifeExpectancy: 13,
    //         petting: true,
    //         animals: [GroupAnimal(id: 1, name: "Max")]
    //     ))
    // }
}
