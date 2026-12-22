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
    /// <Application Support>/PlateTrip/library.json
    let fileURL: URL
    private let fileManager: FileManager

    init(fileURL: URL, fileManager: FileManager = .default) {
        self.fileURL = fileURL
        self.fileManager = fileManager
    }

    /// The real location on device. Sandboxed apps get their own container, so
    /// this never touches another app's data and needs no permissions.
    static func defaultFileURL(fileManager: FileManager = .default) throws -> URL {
        let support = try fileManager.url(for: .applicationSupportDirectory,
                                          in: .userDomainMask,
                                          appropriateFor: nil,
                                          create: true)
        let folder = support.appendingPathComponent("PlateTrip", isDirectory: true)
        if !fileManager.fileExists(atPath: folder.path) {
            try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        return folder.appendingPathComponent("library.json", isDirectory: false)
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
            let library = try JSONDecoder.plateTrip.decode(TripLibrary.self, from: data)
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
        let data = try JSONEncoder.plateTrip.encode(library)
        try data.write(to: fileURL, options: [.atomic])
    }
}

extension JSONEncoder {
    static var plateTrip: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

extension JSONDecoder {
    static var plateTrip: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
