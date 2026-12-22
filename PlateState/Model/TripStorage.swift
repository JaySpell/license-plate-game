import Foundation

/// Local-only persistence: one small JSON file, written atomically.
///
/// Design notes:
/// - No UserDefaults: a JSON file is inspectable, survives app upgrades, and is
///   trivially removable by deleting the app.
/// - `load()` never throws. A corrupt or unreadable file is moved aside to
///   `library.json.damaged` so it can be recovered by hand, and the app starts
///   empty rather than crashing on launch.
/// - Writes are atomic, so a crash mid-save cannot leave a half-written file.
struct TripStorage {

    /// Full path of the state file, e.g.
    /// <Application Support>/PlateState/library.json
    let fileURL: URL
    private let fileManager: FileManager

    init(fileURL: URL, fileManager: FileManager = .default) {
        self.fileURL = fileURL
        self.fileManager = fileManager
    }

    /// Folder the save file lives in, under Application Support.
    static let folderName = "PlateState"

    /// Folder used before the app was renamed from Plate Trip. Read once, so a
    /// rename does not look like a wiped trip history.
    static let legacyFolderName = "PlateTrip"

    /// The real location on device. Sandboxed apps get their own container, so
    /// this never touches another app's data and needs no permissions.
    static func defaultFileURL(fileManager: FileManager = .default) throws -> URL {
        let support = try fileManager.url(for: .applicationSupportDirectory,
                                          in: .userDomainMask,
                                          appropriateFor: nil,
                                          create: true)
        let folder = support.appendingPathComponent(folderName, isDirectory: true)
        if !fileManager.fileExists(atPath: folder.path) {
            try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        migrateLegacySave(in: support, fileManager: fileManager)
        return folder.appendingPathComponent("library.json", isDirectory: false)
    }

    // MARK: - Rename migration

    /// Earlier builds filed the save under "PlateTrip/". Move it into the new
    /// folder once, and only when there is nothing there yet. Returns true when
    /// a save was carried across.
    @discardableResult
    static func migrateLegacySave(in support: URL,
                                 fileManager: FileManager = .default) -> Bool {
        let legacyFolder = support.appendingPathComponent(legacyFolderName, isDirectory: true)
        let legacyFile = legacyFolder.appendingPathComponent("library.json", isDirectory: false)
        let folder = support.appendingPathComponent(folderName, isDirectory: true)
        let target = folder.appendingPathComponent("library.json", isDirectory: false)

        guard fileManager.fileExists(atPath: legacyFile.path),
              !fileManager.fileExists(atPath: target.path) else { return false }

        if !fileManager.fileExists(atPath: folder.path) {
            try? fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        guard (try? fileManager.moveItem(at: legacyFile, to: target)) != nil else { return false }
        // Only tidy the old folder away if it is now empty (a quarantined
        // damaged copy may still live there and is worth keeping).
        if let leftovers = try? fileManager.contentsOfDirectory(atPath: legacyFolder.path),
           leftovers.isEmpty {
            try? fileManager.removeItem(at: legacyFolder)
        }
        return true
    }

    var exists: Bool {
        fileManager.fileExists(atPath: fileURL.path)
    }

    /// Bytes on disk, or 0. Used by the app to show how little it stores.
    var byteCount: Int {
        (try? fileManager.attributesOfItem(atPath: fileURL.path)[.size] as? Int) ?? 0
    }

    // MARK: - Load

    /// Reads the library. Never throws; returns an empty library when there is
    /// nothing to read or the file cannot be understood.
    func load() -> TripLibrary {
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return TripLibrary()
        }
        do {
            let data = try Data(contentsOf: fileURL)
            let library = try JSONDecoder.plateState.decode(TripLibrary.self, from: data)
            return library
        } catch {
            quarantineDamagedFile()
            return TripLibrary()
        }
    }

    private func quarantineDamagedFile() {
        let stamp = ISO8601DateFormatter().string(from: Date())
            .replacingOccurrences(of: ":", with: "-")
        let destination = fileURL
            .deletingLastPathComponent()
            .appendingPathComponent("library.json.damaged-\(stamp)")
        try? fileManager.moveItem(at: fileURL, to: destination)
    }

    // MARK: - Save

    func save(_ library: TripLibrary) throws {
        let directory = fileURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: directory.path) {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        let data = try JSONEncoder.plateState.encode(library)
        try data.write(to: fileURL, options: [.atomic])
    }
}

extension JSONEncoder {
    static var plateState: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

extension JSONDecoder {
    static var plateState: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
