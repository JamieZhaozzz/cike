import SwiftUI
import UIKit

@MainActor
final class MomentStore: ObservableObject {
    @Published private(set) var moments: [Moment] = []
    @Published var profile = Profile() {
        didSet { saveProfile() }
    }

    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init() {
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        load()
    }

    var allImageNames: [String] {
        moments.flatMap(\.imageNames)
    }

    func addMoment(text: String, images: [UIImage]) {
        let names = images.compactMap { saveImage($0) }
        let moment = Moment(
            id: UUID(),
            text: text.trimmingCharacters(in: .whitespacesAndNewlines),
            imageNames: names,
            createdAt: Date()
        )
        moments.insert(moment, at: 0)
        saveMoments()
    }

    func deleteMoment(_ moment: Moment) {
        moments.removeAll { $0.id == moment.id }
        saveMoments()
        removeUnusedImages()
    }

    func updateAvatar(_ image: UIImage) {
        if let oldName = profile.avatarName {
            removeImage(named: oldName)
        }
        profile.avatarName = saveImage(image, prefix: "avatar")
    }

    func image(named name: String) -> UIImage? {
        UIImage(contentsOfFile: imagesDirectory.appendingPathComponent(name).path)
    }

    private func load() {
        createDirectories()

        if let data = try? Data(contentsOf: momentsURL),
           let savedMoments = try? decoder.decode([Moment].self, from: data) {
            moments = savedMoments.sorted { $0.createdAt > $1.createdAt }
        }

        if let data = try? Data(contentsOf: profileURL),
           let savedProfile = try? decoder.decode(Profile.self, from: data) {
            profile = savedProfile
        }
    }

    private func saveMoments() {
        createDirectories()
        guard let data = try? encoder.encode(moments) else { return }
        try? data.write(to: momentsURL, options: [.atomic])
    }

    private func saveProfile() {
        createDirectories()
        guard let data = try? encoder.encode(profile) else { return }
        try? data.write(to: profileURL, options: [.atomic])
    }

    private func saveImage(_ image: UIImage, prefix: String = "image") -> String? {
        createDirectories()
        let name = "\(prefix)-\(UUID().uuidString).jpg"
        let url = imagesDirectory.appendingPathComponent(name)
        guard let data = image.jpegData(compressionQuality: 0.82) else { return nil }
        do {
            try data.write(to: url, options: [.atomic])
            return name
        } catch {
            return nil
        }
    }

    private func removeUnusedImages() {
        let used = Set(allImageNames + [profile.avatarName].compactMap { $0 })
        guard let contents = try? fileManager.contentsOfDirectory(atPath: imagesDirectory.path) else { return }
        contents.filter { !used.contains($0) }.forEach(removeImage)
    }

    private func removeImage(named name: String) {
        try? fileManager.removeItem(at: imagesDirectory.appendingPathComponent(name))
    }

    private func createDirectories() {
        try? fileManager.createDirectory(at: appDirectory, withIntermediateDirectories: true)
        try? fileManager.createDirectory(at: imagesDirectory, withIntermediateDirectories: true)
    }

    private var appDirectory: URL {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Cike", isDirectory: true)
    }

    private var imagesDirectory: URL {
        appDirectory.appendingPathComponent("Images", isDirectory: true)
    }

    private var momentsURL: URL {
        appDirectory.appendingPathComponent("moments.json")
    }

    private var profileURL: URL {
        appDirectory.appendingPathComponent("profile.json")
    }
}
