import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: MomentStore
    @State private var selectedTab: AppTab = .home
    @State private var isComposing = false

    var body: some View {
        ZStack(alignment: .bottom) {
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

            TabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .fullScreenCover(isPresented: $isComposing) {
            ComposerView {
                selectedTab = .profile
            }
        }
    }
}

private struct TabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack {
            Button {
                selectedTab = .home
            } label: {
                Image(systemName: "house")
                    .font(.system(size: 31, weight: .regular))
                    .symbolVariant(selectedTab == .home ? .fill : .none)
                    .frame(width: 72, height: 56)
            }

            Spacer()

            Button {
                selectedTab = .profile
            } label: {
                Image(systemName: "person")
                    .font(.system(size: 31, weight: .regular))
                    .symbolVariant(selectedTab == .profile ? .fill : .none)
                    .frame(width: 72, height: 56)
            }
        }
        .foregroundStyle(Color.cikeInk)
        .padding(.horizontal, 46)
        .padding(.top, 7)
        .padding(.bottom, 4)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.black.opacity(0.1))
                .frame(height: 0.5)
        }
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
        VStack(spacing: 0) {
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

            VStack(alignment: .leading, spacing: 38) {
                HStack(alignment: .top, spacing: 5) {
                    Caret()
                    TextEditor(text: $text)
                        .focused($isFocused)
                        .scrollContentBackground(.hidden)
                        .font(.system(size: 20))
                        .frame(minHeight: 125)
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

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 106), spacing: 10)], alignment: .leading, spacing: 10) {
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
            }
            .padding(.horizontal, 28)
            .padding(.top, 250)

            Spacer()
        }
        .background(Color.white)
        .onAppear { isFocused = true }
        .sheet(isPresented: $showPicker) {
            ImagePicker(selectionLimit: max(1, 9 - images.count)) { picked in
                images.append(contentsOf: picked.prefix(9 - images.count))
            }
        }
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
                        AvatarView(size: 92)
                            .offset(y: -46)
                    }
                    .buttonStyle(.plain)
                    .frame(height: 46)

                    Button {
                        draftName = store.profile.name
                        editingName = true
                    } label: {
                        Text(store.profile.name)
                            .font(.system(size: 31, weight: .heavy))
                            .foregroundStyle(Color.cikeInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 28)
                    .padding(.bottom, 188)

                    AlbumCard()
                        .padding(.horizontal, 18)
                        .padding(.bottom, 24)

                    LazyVStack(spacing: 18) {
                        if store.moments.isEmpty {
                            Text("还没有发布内容")
                                .font(.system(size: 16))
                                .foregroundStyle(Color.cikeMuted)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(20)
                                .background(Color.white.opacity(0.94))
                                .clipShape(RoundedRectangle(cornerRadius: 26))
                        } else {
                            ForEach(store.moments) { moment in
                                PostCard(moment: moment)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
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

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("相册")
                .font(.system(size: 22, weight: .heavy))

            if store.allImageNames.isEmpty {
                Text("上传过的图片会出现在这里")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.cikeMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: 6) {
                    ForEach(Array(store.allImageNames.prefix(4).enumerated()), id: \.offset) { index, name in
                        ZStack {
                            StoredImage(name: name)
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                                .clipShape(RoundedRectangle(cornerRadius: 8))

                            if index == 3 && store.allImageNames.count > 4 {
                                Color.black.opacity(0.38)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                Text("+\(store.allImageNames.count - 3)")
                                    .font(.system(size: 23, weight: .bold))
                                    .foregroundStyle(Color.white)
                            }
                        }
                    }
                }
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .shadow(color: Color.black.opacity(0.04), radius: 20, y: 12)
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
                    .lineSpacing(5)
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
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .shadow(color: Color.black.opacity(0.04), radius: 20, y: 12)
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
