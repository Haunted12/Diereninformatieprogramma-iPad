//
//  DierDetailView.swift
//  Diereninformatieprogramma
//

import SwiftUI

struct DierDetailView: View {
    let group: AnimalGroup
    @Environment(\.dismiss) private var dismiss
    @State private var animalID: Int
    @State private var photoIndex = 0

    init(group: AnimalGroup, animalID: Int) {
        self.group = group
        _animalID = State(initialValue: animalID)
    }

    private var animal: GroupAnimal? {
        group.animals.first { $0.id == animalID }
    }

    var body: some View {
        VStack(spacing: 0) {
            if let animal {
                header(animal)
                    .padding(.horizontal, 32)
                    .padding(.top, 28)

                HStack(alignment: .top, spacing: 32) {
                    familyColumn(animal)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    photoColumn(animal)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                .padding(.horizontal, 32)
                .padding(.top, 48)
                .frame(maxHeight: .infinity)

                rulesBar
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden(true)
        .onChange(of: animalID) { _, _ in
            photoIndex = 0
        }
    }

    private func header(_ animal: GroupAnimal) -> some View {
        HStack(alignment: .top, spacing: 20) {
            BackCircleButton {
                dismiss()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(animal.name)
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundStyle(.black)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                Text("Volgnummer \(animal.number)")
                    .font(.system(size: 22))
                    .foregroundStyle(.black)
                Text(group.name)
                    .font(.system(size: 24))
                    .foregroundStyle(.black)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func familyColumn(_ animal: GroupAnimal) -> some View {
        let mother = group.mother(of: animal)
        let offspring = group.offspring(of: animal)
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if !animal.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(animal.description)
                        .font(.system(size: 24))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Text("Familie")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.black)

                if let mother {
                    familyLink(title: "Moeder: \(mother.name)", animal: mother, tall: true)
                } else {
                    Text("Moeder onbekend")
                        .font(.system(size: 24))
                        .foregroundStyle(.black)
                }

                if offspring.isEmpty {
                    Text("Geen nakomelingen geregistreerd")
                        .font(.system(size: 24))
                        .foregroundStyle(.black)
                } else {
                    Text("Nakomelingen")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.black)
                    VStack(spacing: 16) {
                        ForEach(offspring) { child in
                            familyLink(title: "Nakomeling: \(child.name)", animal: child, tall: false)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.hidden)
    }

    private func familyLink(title: String, animal: GroupAnimal, tall: Bool) -> some View {
        Button {
            animalID = animal.id
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 24, weight: .semibold))
                        .underline()
                        .foregroundStyle(.black)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if animal.isDeceased {
                        Text("Overleden")
                            .font(.system(size: 20))
                            .foregroundStyle(.black)
                    }
                }
                Text("›")
                    .font(.system(size: 32))
                    .foregroundStyle(.black)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: animal.isDeceased || tall ? 80 : 68, alignment: .leading)
            .background(RasPalette.arrowFill, in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(animal.isDeceased ? "\(title), overleden" : title)
    }

    private func photoColumn(_ animal: GroupAnimal) -> some View {
        let urls = animal.galleryURLs
        return VStack(spacing: 16) {
            Group {
                if urls.isEmpty {
                    PhotoPlaceholder(text: "geen foto")
                } else {
                    RemoteFillPhoto(url: urls[min(photoIndex, urls.count - 1)])
                }
            }
            .frame(maxWidth: .infinity)
            .frame(maxHeight: 404)
            .frame(minHeight: 220)
            .clipped()
            .background(BeginschermPalette.photo)
            .gesture(photoSwipe(count: urls.count))

            if urls.count > 1 {
                HStack(spacing: 18) {
                    ForEach(urls.indices, id: \.self) { index in
                        Circle()
                            .fill(index == photoIndex ? BeginschermPalette.dotOn : BeginschermPalette.dotOff)
                            .frame(width: 10, height: 10)
                            .accessibilityLabel("Foto \(index + 1) van \(urls.count)")
                    }
                }
            }
        }
    }

    private func photoSwipe(count: Int) -> some Gesture {
        DragGesture(minimumDistance: 48)
            .onEnded { value in
                guard count > 1, abs(value.translation.width) > abs(value.translation.height) else { return }
                if value.translation.width < -40 {
                    changePhoto(by: 1, count: count)
                } else if value.translation.width > 40 {
                    changePhoto(by: -1, count: count)
                }
            }
    }

    private func changePhoto(by delta: Int, count: Int) {
        let next = photoIndex + delta
        guard next >= 0, next < count else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            photoIndex = next
        }
    }

    private var rulesBar: some View {
        HStack(spacing: 0) {
            rule(
                icon: group.feeding ? "FoodIcon" : "NoFeedIcon",
                text: group.feeding ? "Voeren toegestaan" : "Niet voeren zonder toezicht"
            )
            Rectangle()
                .fill(RasPalette.divider)
                .frame(width: 1, height: 80)
                .padding(.horizontal, 12)
            rule(
                icon: "NoEntryIcon",
                text: group.entrance ? "Betreden toegestaan" : "Verblijf niet betreden"
            )
        }
        .padding(.horizontal, 24)
        .frame(height: 120)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(RasPalette.divider)
                .frame(height: 1)
        }
    }

    private func rule(icon: String, text: String) -> some View {
        HStack(spacing: 16) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
            Text(text)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.black)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
