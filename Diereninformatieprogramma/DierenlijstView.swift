//
//  DierenlijstView.swift
//  Diereninformatieprogramma
//

import SwiftUI

struct DierenlijstView: View {
    let group: AnimalGroup
    @Environment(\.dismiss) private var dismiss
    @State private var page = 0

    private var pageCount: Int {
        GroupPages.pageCount(for: group.animals.count)
    }

    private var visibleAnimals: [GroupAnimal] {
        GroupPages.items(group.animals, on: page)
    }

    var body: some View {
        GeometryReader { geo in
            let metrics = DierenlijstMetrics(size: geo.size)
            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 32)
                    .padding(.top, 28)

                if group.animals.isEmpty {
                    Spacer()
                    Text("Nog geen dieren")
                        .font(.title.weight(.semibold))
                        .foregroundStyle(.black)
                    Spacer()
                } else {
                    tileGrid(metrics: metrics)
                        .padding(.top, 28)
                    Spacer(minLength: 16)
                    if pageCount > 1 {
                        pageDots
                            .padding(.bottom, metrics.bottomInset)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .background(Color.white)
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden(true)
        .gesture(pageSwipe)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 20) {
            BackCircleButton {
                dismiss()
            }
            Text(group.name)
                .font(.title.weight(.semibold))
                .foregroundStyle(.black)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func tileGrid(metrics: DierenlijstMetrics) -> some View {
        ZStack {
            LazyVGrid(
                columns: Array(repeating: GridItem(.fixed(metrics.tileWidth), spacing: metrics.columnSpacing), count: 3),
                spacing: metrics.rowSpacing
            ) {
                ForEach(visibleAnimals) { animal in
                    NavigationLink {
                        DierDetailView(group: group, animalID: animal.id)
                    } label: {
                        AnimalTile(animal: animal, size: metrics.tileSize)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, metrics.gridInset)

            if pageCount > 1 {
                HStack {
                    if page > 0 {
                        PageArrowButton(pointsForward: false, isEnabled: true, label: "Vorige pagina") {
                            changePage(by: -1)
                        }
                    }
                    Spacer()
                    PageArrowButton(
                        pointsForward: true,
                        isEnabled: page < pageCount - 1,
                        label: "Volgende pagina"
                    ) {
                        changePage(by: 1)
                    }
                }
                .padding(.horizontal, metrics.arrowInset)
            }
        }
    }

    private var pageDots: some View {
        HStack(spacing: 18) {
            ForEach(0..<pageCount, id: \.self) { index in
                Circle()
                    .fill(index == page ? BeginschermPalette.dotOn : BeginschermPalette.dotOff)
                    .frame(width: 10, height: 10)
                    .accessibilityLabel("Pagina \(index + 1) van \(pageCount)")
            }
        }
    }

    private var pageSwipe: some Gesture {
        DragGesture(minimumDistance: 48)
            .onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                if value.translation.width < -40 {
                    changePage(by: 1)
                } else if value.translation.width > 40 {
                    changePage(by: -1)
                }
            }
    }

    private func changePage(by delta: Int) {
        let next = page + delta
        guard next >= 0, next < pageCount else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            page = next
        }
    }
}

private struct DierenlijstMetrics {
    var tileWidth: CGFloat
    var tileHeight: CGFloat
    let columnSpacing: CGFloat = 20
    let rowSpacing: CGFloat = 24
    let gridInset: CGFloat = 88
    let arrowInset: CGFloat = 16
    let bottomInset: CGFloat = 32

    var tileSize: CGSize {
        CGSize(width: tileWidth, height: tileHeight)
    }

    init(size: CGSize) {
        let header: CGFloat = 28 + 56 + 28
        let chrome = header + bottomInset + 10 + 32
        let availableWidth = size.width - gridInset * 2 - columnSpacing * 2
        let availableHeight = size.height - chrome - rowSpacing
        let width = max(availableWidth / 3, 0)
        let heightLimit = max(availableHeight / 2, 0)
        let fittedWidth = min(width, heightLimit * (326 / 312))
        tileWidth = fittedWidth
        tileHeight = fittedWidth * (312 / 326)
    }
}

private struct AnimalTile: View {
    let animal: GroupAnimal
    let size: CGSize

    var body: some View {
        VStack(alignment: .leading, spacing: size.height * (20 / 312)) {
            RemoteFillPhoto(url: animal.photoURL)
                .frame(height: size.height * (210 / 312))
                .frame(maxWidth: .infinity)
                .clipped()
                .background(BeginschermPalette.photo)
                .clipShape(RoundedRectangle(cornerRadius: 20))
            Text(animal.name)
                .font(.title.weight(.semibold))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(size.width * (16 / 326))
        .frame(width: size.width, height: size.height, alignment: .top)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 23))
        .overlay {
            RoundedRectangle(cornerRadius: 23)
                .strokeBorder(BeginschermPalette.cardBorder, lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.05), radius: 7.5, y: 5)
        .accessibilityLabel(animal.name)
    }
}

struct RemoteFillPhoto: View {
    let url: URL?

    var body: some View {
        if let url {
            AsyncImage(url: url) { phase in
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
}
