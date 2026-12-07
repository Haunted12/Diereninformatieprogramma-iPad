//
//  BeginschermView.swift
//  Diereninformatieprogramma
//

import SwiftUI

struct BeginschermView: View {
    @State private var store: GroupStore
    @State private var page = 0

    init(store: GroupStore = GroupStore()) {
        _store = State(initialValue: store)
    }

    private var pageCount: Int {
        GroupPages.pageCount(for: store.groups.count)
    }

    private var visibleGroups: [AnimalGroup] {
        GroupPages.groups(store.groups, on: page)
    }

    var body: some View {
        GeometryReader { geo in
            let metrics = BeginschermMetrics(size: geo.size)
            VStack(spacing: 0) {
                if store.groups.isEmpty {
                    Spacer()
                    statusMessage
                        .font(.title.weight(.semibold))
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 48)
                    Spacer()
                } else {
                    tileGrid(metrics: metrics)
                        .padding(.top, metrics.topInset)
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
        .statusBarHidden(true)
        .task {
            guard store.groups.isEmpty else { return }
            await store.load()
        }
        .onChange(of: store.groups.count) { _, _ in
            let lastPage = max(pageCount - 1, 0)
            if page > lastPage {
                page = lastPage
            }
        }
        .gesture(pageSwipe)
    }

    @ViewBuilder
    private var statusMessage: some View {
        if store.isLoading {
            ProgressView()
                .controlSize(.large)
        } else if store.loadFailed {
            Text("De groepen konden niet worden geladen")
        } else {
            Text("Nog geen dierengroepen")
        }
    }

    private func tileGrid(metrics: BeginschermMetrics) -> some View {
        ZStack {
            LazyVGrid(
                columns: Array(repeating: GridItem(.fixed(metrics.tileWidth), spacing: metrics.columnSpacing), count: 3),
                spacing: metrics.rowSpacing
            ) {
                ForEach(visibleGroups) { group in
                    NavigationLink {
                        RasPaginaView(group: group)
                    } label: {
                        GroupTile(group: group, size: metrics.tileSize)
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
                    .accessibilityLabel(dotLabel(index))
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

    private func dotLabel(_ index: Int) -> String {
        "Pagina \(index + 1) van \(pageCount)"
    }
}

private struct BeginschermMetrics {
    var tileWidth: CGFloat
    var tileHeight: CGFloat
    let columnSpacing: CGFloat = 20
    let rowSpacing: CGFloat = 24
    let gridInset: CGFloat = 88
    let arrowInset: CGFloat = 16
    let topInset: CGFloat = 28
    let bottomInset: CGFloat = 32

    var tileSize: CGSize {
        CGSize(width: tileWidth, height: tileHeight)
    }

    init(size: CGSize) {
        let chrome = topInset + bottomInset + 10 + 32
        let availableWidth = size.width - gridInset * 2 - columnSpacing * 2
        let availableHeight = size.height - chrome - rowSpacing
        let width = max(availableWidth / 3, 0)
        let heightLimit = max(availableHeight / 2, 0)
        let fittedWidth = min(width, heightLimit * (326 / 312))
        tileWidth = fittedWidth
        tileHeight = fittedWidth * (312 / 326)
    }
}

enum BeginschermPalette {
    static let photo = Color(red: 217 / 255, green: 217 / 255, blue: 217 / 255)
    static let cardBorder = Color(red: 230 / 255, green: 230 / 255, blue: 230 / 255)
    static let arrowFill = Color(red: 246 / 255, green: 246 / 255, blue: 246 / 255)
    static let dotOn = Color(red: 26 / 255, green: 26 / 255, blue: 26 / 255)
    static let dotOff = Color(red: 191 / 255, green: 191 / 255, blue: 191 / 255)
}

private struct GroupTile: View {
    let group: AnimalGroup
    let size: CGSize

    var body: some View {
        VStack(alignment: .leading, spacing: size.height * (20 / 312)) {
                photo
                    .frame(height: size.height * (210 / 312))
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .background(BeginschermPalette.photo)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                Text(group.name)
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
        .accessibilityLabel(group.name)
    }

    @ViewBuilder
    private var photo: some View {
        if let photoURL = group.photoURL {
            AsyncImage(url: photoURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .clipShape(RoundedRectangle(cornerRadius: 20))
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

struct PhotoPlaceholder: View {
    let text: String

    var body: some View {
        BeginschermPalette.photo
            .overlay {
                Text(text)
                    .font(.title2)
                    .foregroundStyle(.black)
                    .rotationEffect(.degrees(-45))
            }
    }
}

struct PageArrowButton: View {
    var pointsForward: Bool
    var isEnabled: Bool
    var label: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 28)
                    .fill(BeginschermPalette.arrowFill)
                ChevronShape(pointsForward: pointsForward)
                    .stroke(.black, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            }
            .frame(width: 56, height: 64)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.28)
        .accessibilityLabel(label)
    }
}

private struct ChevronShape: Shape {
    var pointsForward: Bool

    func path(in rect: CGRect) -> Path {
        let tip = pointsForward ? CGPoint(x: 32, y: 32) : CGPoint(x: 24, y: 32)
        let start = pointsForward ? CGPoint(x: 23, y: 22) : CGPoint(x: 33, y: 22)
        let end = pointsForward ? CGPoint(x: 23, y: 42) : CGPoint(x: 33, y: 42)
        var path = Path()
        path.move(to: start)
        path.addLine(to: tip)
        path.addLine(to: end)
        return path
    }
}

#Preview("Beginscherm") {
    BeginschermView(store: GroupStore(groups: [
        AnimalGroup(id: 1, name: "Border Collie", photoURL: nil),
        AnimalGroup(id: 2, name: "Katten", photoURL: nil),
    ]))
}
