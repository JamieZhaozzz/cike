import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: MomentStore
    @State private var selectedTab: AppTab = .home
    @State private var isComposing = false
    @State private var showPublishedToast = false
    @State private var publishedToastTask: Task<Void, Never>?

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                Color.cikePage
                    .ignoresSafeArea()

                Group {
                    switch selectedTab {
                    case .home:
                        HomeView {
                            isComposing = true
                        }
                    case .profile:
                        ProfileView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                if showPublishedToast {
                    ToastView(message: "已发布")
                        .padding(.bottom, 96)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                TabBar(selectedTab: $selectedTab, bottomSafeArea: proxy.safeAreaInsets.bottom)
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .animation(.spring(response: 0.28, dampingFraction: 0.9), value: showPublishedToast)
        .fullScreenCover(isPresented: $isComposing) {
            ComposerView {
                selectedTab = .home
                showPublishSuccess()
            }
        }
    }

    private func showPublishSuccess() {
        publishedToastTask?.cancel()
        showPublishedToast = true
        publishedToastTask = Task { @MainActor in
            do {
                try await Task.sleep(for: .seconds(1.6))
                showPublishedToast = false
            } catch {}
        }
    }
}

private struct ToastView: View {
    var message: String

    var body: some View {
        Text(message)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 18)
            .frame(height: 42)
            .background(Color.black.opacity(0.78))
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.18), radius: 14, y: 8)
    }
}

private struct TabBar: View {
    @Binding var selectedTab: AppTab
    var bottomSafeArea: CGFloat

    private let activeAreaHeight: CGFloat = 25
    private let iconSize: CGFloat = 28
    private let iconLineWidth: CGFloat = 2.0
    private let minimumTapArea: CGFloat = 38
    private let selectedColor = Color.black
    private let inactiveColor = Color(red: 0.58, green: 0.58, blue: 0.6)

    private var containerHeight: CGFloat {
        activeAreaHeight + bottomSafeArea
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                tabButton(isSelected: selectedTab == .home) {
                    selectedTab = .home
                } icon: {
                    HomeTabIcon()
                }

                Spacer()

                tabButton(isSelected: selectedTab == .profile) {
                    selectedTab = .profile
                } icon: {
                    ProfileTabIcon()
                }
            }
            .padding(.horizontal, 46)
            .frame(maxWidth: .infinity)
            .frame(height: activeAreaHeight)

            Color.clear
                .frame(height: bottomSafeArea)
        }
        .frame(maxWidth: .infinity)
        .frame(height: containerHeight)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.black.opacity(0.1))
                .frame(height: 0.5)
        }
    }

    private func tabButton<Icon: Shape>(
        isSelected: Bool,
        action: @escaping () -> Void,
        @ViewBuilder icon: () -> Icon
    ) -> some View {
        Button(action: action) {
            icon()
                .stroke(
                    isSelected ? selectedColor : inactiveColor,
                    style: StrokeStyle(lineWidth: iconLineWidth, lineCap: .round, lineJoin: .round)
                )
                .frame(width: iconSize, height: iconSize)
                .offset(y: 12)
                .frame(width: minimumTapArea, height: minimumTapArea)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(width: 72, height: activeAreaHeight)
    }
}

private struct HomeTabIcon: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height

        var path = Path()
        path.move(to: CGPoint(x: 0.12 * w, y: 0.48 * h))
        path.addLine(to: CGPoint(x: 0.5 * w, y: 0.12 * h))
        path.addLine(to: CGPoint(x: 0.88 * w, y: 0.48 * h))
        path.addLine(to: CGPoint(x: 0.88 * w, y: 0.86 * h))
        path.addLine(to: CGPoint(x: 0.64 * w, y: 0.86 * h))
        path.addLine(to: CGPoint(x: 0.64 * w, y: 0.62 * h))
        path.addQuadCurve(to: CGPoint(x: 0.36 * w, y: 0.62 * h), control: CGPoint(x: 0.5 * w, y: 0.48 * h))
        path.addLine(to: CGPoint(x: 0.36 * w, y: 0.86 * h))
        path.addLine(to: CGPoint(x: 0.12 * w, y: 0.86 * h))
        path.closeSubpath()
        return path
    }
}

private struct ProfileTabIcon: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height

        var path = Path()
        path.addEllipse(in: CGRect(x: 0.34 * w, y: 0.1 * h, width: 0.32 * w, height: 0.32 * h))
        path.move(to: CGPoint(x: 0.14 * w, y: 0.88 * h))
        path.addLine(to: CGPoint(x: 0.86 * w, y: 0.88 * h))
        path.addCurve(
            to: CGPoint(x: 0.14 * w, y: 0.88 * h),
            control1: CGPoint(x: 0.86 * w, y: 0.58 * h),
            control2: CGPoint(x: 0.14 * w, y: 0.58 * h)
        )
        return path
    }
}

struct HomeView: View {
    var openComposer: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.86, green: 0.92, blue: 1.0),
                    Color(red: 0.98, green: 0.86, blue: 0.92),
                    Color(red: 1.0, green: 0.95, blue: 0.9),
                    Color(red: 0.94, green: 0.94, blue: 0.97)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay {
                RadialGradient(
                    colors: [Color(red: 0.94, green: 0.48, blue: 0.7).opacity(0.28), .clear],
                    center: .topTrailing,
                    startRadius: 40,
                    endRadius: 250
                )
            }
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Spacer(minLength: 0)

                Text(Date().homeLabel)
                    .foregroundStyle(Color(red: 0.53, green: 0.54, blue: 0.58))
                    .font(.system(size: 18, weight: .bold))
                    .padding(.horizontal, 46)
                    .padding(.bottom, 8)

                Text("此刻，说你想说的话～")
                    .foregroundStyle(Color.cikeInk)
                    .font(.system(size: 34, weight: .heavy))
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                    .padding(.horizontal, 46)
                    .padding(.bottom, 28)

                Button(action: openComposer) {
                    HStack(alignment: .top, spacing: 5) {
                        Caret()
                        Text("我想说...")
                            .font(.system(size: 22))
                            .foregroundStyle(Color(red: 0.78, green: 0.79, blue: 0.83))
                        Spacer()
                    }
                    .padding(.top, 28)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, minHeight: 340, alignment: .topLeading)
                    .background(Color.white.opacity(0.96))
                    .clipShape(.rect(topLeadingRadius: 26, topTrailingRadius: 26))
                    .padding(.horizontal, 24)
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 76)
        }
    }
}

struct ComposerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: MomentStore
    @State private var text = ""
    @State private var images: [UIImage] = []
    @State private var showPicker = false
    @FocusState private var isFocused: Bool

    var onPublish: () -> Void

    private var canPublish: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !images.isEmpty
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 5) {
                    Caret()
                    TextEditor(text: $text)
                        .focused($isFocused)
                        .scrollContentBackground(.hidden)
                        .font(.system(size: 20))
                        .frame(minHeight: 220)
                        .overlay(alignment: .topLeading) {
                            if text.isEmpty {
                                Text("我想说...")
                                    .foregroundStyle(Color(red: 0.77, green: 0.78, blue: 0.82))
                                    .font(.system(size: 20))
                                    .padding(.top, 8)
                                    .padding(.leading, 5)
                                .allowsHitTesting(false)
                            }
                        }
                }
                .padding(.horizontal, 28)
                .padding(.top, 310)

                Spacer(minLength: 0)
            }
            .ignoresSafeArea(.container, edges: .top)
            .ignoresSafeArea(.keyboard, edges: .bottom)

            composerHeader
        }
        .ignoresSafeArea(.container, edges: .top)
        .statusBarHidden(true)
        .onAppear { isFocused = true }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            imageTray
        }
        .sheet(isPresented: $showPicker) {
            ImagePicker(selectionLimit: max(1, 9 - images.count)) { picked in
                images.append(contentsOf: picked.prefix(9 - images.count))
            }
        }
    }

    private var composerHeader: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color.cikeInk)
                    .frame(width: 38, height: 38)
                    .background(Color(red: 0.95, green: 0.95, blue: 0.96))
                    .clipShape(Circle())
            }

            Spacer()

            Button {
                store.addMoment(text: text, images: images)
                dismiss()
                onPublish()
            } label: {
                Text("发布")
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundStyle(canPublish ? Color.white : Color(red: 0.56, green: 0.57, blue: 0.6))
                    .padding(.horizontal, 17)
                    .frame(height: 38)
                    .background(canPublish ? Color.cikePink : Color(red: 0.94, green: 0.94, blue: 0.95))
                    .clipShape(Capsule())
            }
            .disabled(!canPublish)
        }
        .padding(.horizontal, 26)
        .padding(.top, 22)
        .frame(maxWidth: .infinity, alignment: .top)
    }

    private var imageTray: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button {
                    showPicker = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 44, weight: .ultraLight))
                        .foregroundStyle(Color(red: 0.54, green: 0.55, blue: 0.58))
                        .frame(width: 106, height: 106)
                        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)

                ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 106, height: 106)
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        Button {
                            images.remove(at: index)
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Color.white)
                                .frame(width: 24, height: 24)
                                .background(Color.black.opacity(0.48))
                                .clipShape(Circle())
                        }
                        .padding(5)
                    }
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 8)
        }
        .background(Color.white)
    }
}

struct ProfileView: View {
    @EnvironmentObject private var store: MomentStore
    @State private var showAvatarPicker = false
    @State private var editingName = false
    @State private var draftName = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                ProfileHero()

                VStack(spacing: 0) {
                    Button {
                        showAvatarPicker = true
                    } label: {
                        AvatarView(size: ProfileLayout.avatarSize)
                            .offset(y: -ProfileLayout.avatarOverlap)
                    }
                    .buttonStyle(.plain)
                    .frame(height: ProfileLayout.avatarOverlap)

                    Button {
                        draftName = store.profile.name
                        editingName = true
                    } label: {
                        Text(store.profile.name)
                            .font(.system(size: 30, weight: .heavy))
                            .foregroundStyle(Color.cikeInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 27)
                    .padding(.horizontal, ProfileLayout.horizontalPadding)
                    .padding(.bottom, ProfileLayout.nameToAlbumSpacing)

                    AlbumCard()
                        .padding(.horizontal, ProfileLayout.horizontalPadding)
                        .padding(.bottom, ProfileLayout.cardSpacing)

                    LazyVStack(spacing: 18) {
                        if store.moments.isEmpty {
                            Text("还没有发布内容")
                                .font(.system(size: 16))
                                .foregroundStyle(Color.cikeMuted)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(ProfileLayout.cardPadding)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: ProfileLayout.cardRadius))
                        } else {
                            ForEach(store.moments) { moment in
                                PostCard(moment: moment)
                            }
                        }
                    }
                    .padding(.horizontal, ProfileLayout.horizontalPadding)
                    .padding(.bottom, 104)
                }
                .background(Color.cikePage)
            }
        }
        .background(Color.cikePage)
        .ignoresSafeArea(edges: .top)
        .sheet(isPresented: $showAvatarPicker) {
            ImagePicker(selectionLimit: 1) { images in
                if let image = images.first {
                    store.updateAvatar(image)
                }
            }
        }
        .alert("修改昵称", isPresented: $editingName) {
            TextField("昵称", text: $draftName)
            Button("取消", role: .cancel) {}
            Button("保存") {
                let next = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !next.isEmpty {
                    store.profile.name = String(next.prefix(20))
                }
            }
        }
    }
}

private enum ProfileLayout {
    static let horizontalPadding: CGFloat = 18
    static let cardPadding: CGFloat = 18
    static let cardRadius: CGFloat = 26
    static let cardSpacing: CGFloat = 24
    static let avatarSize: CGFloat = 92
    static let avatarOverlap: CGFloat = 46
    static let nameToAlbumSpacing: CGFloat = 188
}

private struct ProfileHero: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.61, green: 0.57, blue: 0.49),
                    Color(red: 0.72, green: 0.68, blue: 0.6),
                    Color.cikePage
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            HStack(spacing: 24) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 92))
                    .foregroundStyle(Color.black.opacity(0.36))
                    .blur(radius: 5)

                RoundedRectangle(cornerRadius: 42)
                    .stroke(Color.black.opacity(0.22), lineWidth: 9)
                    .frame(width: 170, height: 78)
                    .blur(radius: 4)
                    .overlay(alignment: .leading) {
                        Circle()
                            .stroke(Color.black.opacity(0.16), lineWidth: 8)
                            .frame(width: 104, height: 104)
                            .offset(x: -4)
                            .blur(radius: 3)
                    }
            }
            .offset(y: -8)
        }
        .frame(height: 260)
    }
}

private struct AvatarView: View {
    @EnvironmentObject private var store: MomentStore
    var size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.9, green: 0.88, blue: 0.84))

            if let name = store.profile.avatarName, let image = store.image(named: name) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(String(store.profile.name.prefix(1)).uppercased())
                    .font(.system(size: size * 0.42, weight: .heavy))
                    .foregroundStyle(Color(red: 0.49, green: 0.45, blue: 0.4))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.white.opacity(0.9), lineWidth: 2))
    }
}

private struct AlbumCard: View {
    @EnvironmentObject private var store: MomentStore
    private let slots = Array(0..<4)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("相册")
                .font(.system(size: 22, weight: .heavy))
                .foregroundStyle(Color(red: 0.18, green: 0.19, blue: 0.21))

            if store.allImageNames.isEmpty {
                Text("上传过的图片会出现在这里")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.cikeMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: 6) {
                    ForEach(slots, id: \.self) { index in
                        AlbumThumbnail(
                            name: store.allImageNames.indices.contains(index) ? store.allImageNames[index] : nil,
                            overflowCount: index == 3 && store.allImageNames.count > 4 ? store.allImageNames.count - 3 : nil
                        )
                    }
                }
            }
        }
        .padding(ProfileLayout.cardPadding)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: ProfileLayout.cardRadius))
        .shadow(color: Color.black.opacity(0.035), radius: 18, y: 10)
    }
}

private struct AlbumThumbnail: View {
    var name: String?
    var overflowCount: Int?

    var body: some View {
        ZStack {
            if let name {
                StoredImage(name: name)
                    .scaledToFill()
            } else {
                Color(red: 0.94, green: 0.94, blue: 0.96)
            }

            if let overflowCount {
                Color.black.opacity(0.38)
                Text("+\(overflowCount)")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(Color.white)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .clipped()
    }
}

private struct PostCard: View {
    @EnvironmentObject private var store: MomentStore
    var moment: Moment
    @State private var confirmDelete = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(moment.createdAt.postLabel)
                    .font(.system(size: 17))
                    .foregroundStyle(Color.cikeMuted)

                Spacer()

                Button {
                    confirmDelete = true
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color(red: 0.72, green: 0.73, blue: 0.76))
                        .frame(width: 40, height: 30)
                }
            }

            if !moment.text.isEmpty {
                Text(moment.text)
                    .font(.system(size: 20))
                    .lineSpacing(6)
                    .foregroundStyle(Color(red: 0.2, green: 0.21, blue: 0.24))
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !moment.imageNames.isEmpty {
                let columns = moment.imageNames.count == 1
                    ? [GridItem(.flexible())]
                    : [GridItem(.flexible(), spacing: 7), GridItem(.flexible(), spacing: 7)]

                LazyVGrid(columns: columns, spacing: 7) {
                    ForEach(moment.imageNames, id: \.self) { name in
                        StoredImage(name: name)
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .aspectRatio(moment.imageNames.count == 1 ? 1.45 : 1, contentMode: .fit)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .clipped()
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding(ProfileLayout.cardPadding)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: ProfileLayout.cardRadius))
        .shadow(color: Color.black.opacity(0.035), radius: 18, y: 10)
        .confirmationDialog("删除这条发布？", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                store.deleteMoment(moment)
            }
            Button("取消", role: .cancel) {}
        }
    }
}

private struct StoredImage: View {
    @EnvironmentObject private var store: MomentStore
    var name: String

    var body: some View {
        Group {
            if let image = store.image(named: name) {
                Image(uiImage: image)
                    .resizable()
            } else {
                Color(red: 0.92, green: 0.92, blue: 0.94)
            }
        }
    }
}

private struct Caret: View {
    var body: some View {
        Capsule()
            .fill(Color.cikePink)
            .frame(width: 3, height: 28)
            .padding(.top, 1)
    }
}

#Preview {
    RootView()
        .environmentObject(MomentStore())
}
