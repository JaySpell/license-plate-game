// Linux verification harness for the model layer.
//
// Not part of the iOS target: it lives outside PlateState/ so the Xcode
// file-system-synchronized group never picks it up.
//
//   ./verify.sh            # compiles the model + this harness with swiftc and runs it

import Foundation

// MARK: - Tiny test harness

var failures: [String] = []
var checks = 0

func check(_ condition: Bool, _ label: String) {
    checks += 1
    if !condition {
        failures.append(label)
        print("FAIL  \(label)")
    }
}

func checkEqual<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    checks += 1
    if actual != expected {
        failures.append(label)
        print("FAIL  \(label)\n        expected: \(expected)\n        actual:   \(actual)")
    }
}

func section(_ title: String) {
    print("\n== \(title)")
}

// Deterministic dates so ordering tests never flake.
let day: TimeInterval = 86_400
let base = Date(timeIntervalSince1970: 1_767_225_600) // 2026-01-01T00:00:00Z
func date(_ offsetDays: Int) -> Date { base.addingTimeInterval(Double(offsetDays) * day) }

let scratch = URL(fileURLWithPath: NSTemporaryDirectory())
    .appendingPathComponent("platstate-verify-\(UUID().uuidString)", isDirectory: true)

// MARK: - Catalog

section("Catalog")
checkEqual(PlateCatalog.plates.count, 51, "catalog holds 50 states + DC")
checkEqual(PlateCatalog.totalCount, 51, "totalCount matches catalog")
checkEqual(Set(PlateCatalog.plates.map(\.code)).count, 51, "no duplicate plate codes")
checkEqual(Set(PlateCatalog.plates.map(\.name)).count, 51, "no duplicate plate names")
check(PlateCatalog.plates.allSatisfy { $0.code.count == 2 && $0.code == $0.code.uppercased() },
      "every code is two upper-case letters")
for required in ["AK", "HI", "DC", "TX", "CA", "NY", "FL"] {
    check(PlateCatalog.isKnown(required), "catalog contains \(required)")
}
check(!PlateCatalog.isKnown("ZZ"), "unknown code is rejected")
check(!PlateCatalog.isKnown(""), "empty code is rejected")
checkEqual(PlateCatalog.plates(in: .district).map(\.code), ["DC"], "DC region has one plate")
checkEqual(PlateCatalog.plates.map { $0.region }.filter { $0 != .district }.count, 50,
           "50 state plates outside DC")

// Sanity: region totals match the US Census groupings.
let northeast = PlateCatalog.plates(in: .northeast).count
let midwest = PlateCatalog.plates(in: .midwest).count
let south = PlateCatalog.plates(in: .south).count
let west = PlateCatalog.plates(in: .west).count
checkEqual(northeast, 9, "9 northeast states")
checkEqual(midwest, 12, "12 midwest states")
checkEqual(south, 16, "16 south states")
checkEqual(west, 13, "13 west states")
checkEqual(northeast + midwest + south + west + 1, 51, "regions + DC cover the catalog")

checkEqual(PlateCatalog.sanitized(["tx", "ZZ", "CA", "tx"]), ["TX", "CA"], "sanitize drops unknown + upper-cases")

// MARK: - Points

section("Points")
checkEqual(PlatePoints.unassigned(), [], "every catalog plate has a point value")
check(PlateCatalog.plates.allSatisfy { (1...5).contains($0.points) },
      "every plate is worth 1 to 5 points")
checkEqual(PlatePoints.points(for: "AK"), 5, "Alaska is the top tier")
checkEqual(PlatePoints.points(for: "HI"), 5, "Hawaii is the top tier")
checkEqual(PlateCatalog.plates.map(\.points).max(), 5, "nothing is worth more than Alaska/Hawaii")
check(PlateCatalog.plates.allSatisfy { $0.points <= PlatePoints.points(for: "HI") },
      "no plate outranks Hawaii")
check(PlatePoints.points(for: "AK") > PlatePoints.points(for: "CA"), "Alaska pays more than California")
check(PlatePoints.points(for: "HI") > PlatePoints.points(for: "TX"), "Hawaii pays more than Texas")
check(PlatePoints.points(for: "DC") > PlatePoints.points(for: "NY"), "DC pays more than New York")
checkEqual(PlatePoints.points(for: "VT"), 4, "Vermont is tier four")
checkEqual(PlatePoints.points(for: "WY"), 4, "Wyoming is tier four")
for easy in ["CA", "TX", "FL", "NY", "PA", "OH", "IL"] {
    checkEqual(PlatePoints.points(for: easy), 1, "\(easy) is an everyday plate")
}
checkEqual(PlatePoints.points(for: "tx"), 1, "points lookup is case-insensitive")
checkEqual(PlatePoints.points(for: "ZZ"), 0, "unknown code is worth nothing")
check(PlatePoints.tier(for: "HI") == .onceInATrip, "Hawaii sits in the last tier")
check(PlatePoints.tier(for: "ZZ") == nil, "unknown code has no tier")

let tierCounts = PlatePoints.Tier.allCases.map { PlatePoints.plates(in: $0).count }
checkEqual(tierCounts, [24, 13, 9, 3, 2], "24/13/9/3/2 plates per tier")
checkEqual(tierCounts.reduce(0, +), 51, "tiers cover all 51 plates")
checkEqual(PlatePoints.maxPoints, 99, "a full set is 99 points")
checkEqual(PlatePoints.total(for: ["AK", "HI"]), 10, "the two islands are 10 together")
checkEqual(PlatePoints.total(for: ["TX", "ZZ"]), 1, "unknown codes add nothing")
checkEqual(PlatePoints.total(for: []), 0, "no plates, no points")

// MARK: - Trip

section("Trip")
var trip = Trip(name: "Test", startedOn: date(0), plates: ["TX", "ZZ", "ca"])
checkEqual(trip.plates, ["TX", "CA"], "init filters unknown codes and normalises case")
checkEqual(trip.spottedCount, 2, "spottedCount counts plates")
checkEqual(trip.points, 2, "two everyday plates score two points")
check(trip.hasSpotted("tx"), "hasSpotted is case-insensitive")
check(!trip.isComplete, "2 of 51 is not complete")
checkEqual(trip.percentText, "4%", "percent text rounds")

trip.plates = Set(PlateCatalog.plates.map(\.code))
check(trip.isComplete, "full set is complete")
checkEqual(trip.completion, 1.0, "full set is 100%")
checkEqual(trip.points, PlatePoints.maxPoints, "a full set scores max points")

// MARK: - Library basics

section("Library basics")
var library = TripLibrary()
checkEqual(library.count, 0, "starts empty")
checkEqual(library.remainingSlots, 10, "ten slots free")
check(!library.isFull, "not full while empty")

let added = library.addTrip(name: "  Road Trip  ", startedOn: date(1))
checkEqual(added.trip.name, "Road Trip", "name is trimmed")
check(added.evicted == nil, "no eviction on first trip")
checkEqual(library.count, 1, "one trip stored")
checkEqual(library.trips.first?.name, "Road Trip", "newest first")

let backdated = library.addTrip(name: "Older", startedOn: date(-5))
checkEqual(library.count, 2, "old trip added")
checkEqual(library.trips.map(\.name), ["Road Trip", "Older"], "sorted newest-first by start date")
checkEqual(library.trips.last?.id, backdated.trip.id, "older trip sorts to the bottom")

library.addTrip(name: "   ", startedOn: date(2))
checkEqual(library.trips.first?.name, "Jan 3 trip", "blank name falls back to a dated name")

// Toggling
let target = library.trips.first!.id
checkEqual(library.toggle(code: "tx", in: target), true, "toggle spots a plate")
checkEqual(library.trip(id: target)?.plates, ["TX"], "plate recorded upper-cased")
checkEqual(library.trip(id: target)?.points, 1, "spotting a plate adds its points")
checkEqual(library.toggle(code: "TX", in: target), false, "toggle again un-spots it")
checkEqual(library.trip(id: target)?.plates, [], "plate removed on second toggle")
checkEqual(library.trip(id: target)?.points, 0, "un-spotting takes the points back off")
check(library.toggle(code: "ZZ", in: target) == nil, "unknown code does not toggle")
check(library.toggle(code: "TX", in: UUID()) == nil, "unknown trip does not toggle")

library.setPlate(code: "CA", seen: true, in: target)
library.setPlate(code: "CA", seen: true, in: target)
checkEqual(library.trip(id: target)?.plates, ["CA"], "setPlate is idempotent")
library.setPlate(code: "CA", seen: false, in: target)
checkEqual(library.trip(id: target)?.plates, [], "setPlate false removes")

// Rename
library.renameTrip(id: target, to: "  Pacific Coast  ")
checkEqual(library.trip(id: target)?.name, "Pacific Coast", "rename trims whitespace")
library.renameTrip(id: target, to: "   ")
checkEqual(library.trip(id: target)?.name, "Pacific Coast", "blank rename is ignored")
library.renameTrip(id: UUID(), to: "Ghost")
checkEqual(library.trips.count, 3, "renaming an unknown trip is a no-op")

// MARK: - Ten-trip cap

section("Ten-trip cap")
var capLibrary = TripLibrary()
for i in 0..<10 {
    let result = capLibrary.addTrip(name: "Trip \(i)", startedOn: date(i))
    check(result.evicted == nil, "trip \(i) fits without eviction")
}
checkEqual(capLibrary.count, 10, "ten trips stored")
check(capLibrary.isFull, "library reports full")
checkEqual(capLibrary.remainingSlots, 0, "no slots left")

let idsBefore = Set(capLibrary.trips.map(\.id))
let eleventh = capLibrary.addTrip(name: "Trip 10", startedOn: date(10))
checkEqual(capLibrary.count, 10, "still ten trips after the eleventh")
check(eleventh.evicted != nil, "eleventh reports an eviction")
checkEqual(eleventh.evicted?.name, "Trip 0", "oldest trip is the one evicted")
check(!capLibrary.trips.contains { $0.id == eleventh.evicted?.id }, "evicted trip is gone")
checkEqual(capLibrary.trips.first?.name, "Trip 10", "new trip is at the top")
checkEqual(Set(capLibrary.trips.map(\.id)).count, 10, "ids stay unique")
check(idsBefore.subtracting(Set(capLibrary.trips.map(\.id))).count == 1, "exactly one trip dropped")

// Backdated trip: the new trip must survive, the oldest gets evicted instead.
let backdatedResult = capLibrary.addTrip(name: "1998 Reunion", startedOn: date(-1_000))
checkEqual(capLibrary.count, 10, "still ten after backdated add")
checkEqual(backdatedResult.evicted?.name, "Trip 1", "backdated add evicts the oldest stored trip")
check(capLibrary.trips.contains { $0.id == backdatedResult.trip.id }, "backdated trip is kept")
checkEqual(capLibrary.trips.first?.name, "Trip 10", "ordering still newest-first")

// Delete
let doomed = capLibrary.trips[3].id
capLibrary.deleteTrip(id: doomed)
checkEqual(capLibrary.count, 9, "delete removes the trip")
check(!capLibrary.trips.contains { $0.id == doomed }, "deleted trip is gone")
capLibrary.deleteTrip(id: UUID())
checkEqual(capLibrary.count, 9, "deleting an unknown id is a no-op")
checkEqual(capLibrary.remainingSlots, 1, "slot freed up")

// MARK: - Stats

section("Stats")
var stats = TripLibrary()
let a = stats.addTrip(name: "A", startedOn: date(1)).trip
let b = stats.addTrip(name: "B", startedOn: date(2)).trip
stats.setPlate(code: "TX", seen: true, in: a.id)
stats.setPlate(code: "CA", seen: true, in: a.id)
stats.setPlate(code: "TX", seen: true, in: b.id)
checkEqual(stats.allTimeCount, 2, "all-time count unions trips")
checkEqual(stats.allTimePoints, 2, "all-time points count a repeat plate once")
checkEqual(stats.allTimePlates, ["TX", "CA"], "all-time plates are the union")
checkEqual(stats.bestTrip?.name, "A", "best trip is the one with most plates")
checkEqual(stats.completedTripCount, 0, "no completed trips yet")
for code in PlateCatalog.plates.map(\.code) {
    stats.setPlate(code: code, seen: true, in: b.id)
}
checkEqual(stats.completedTripCount, 1, "completed trip counted")
checkEqual(stats.allTimePoints, PlatePoints.maxPoints, "all-time points reach the full 99")
checkEqual(stats.allTimeCount, 51, "all-time reaches 51")

// MARK: - State facts

section("State facts")
checkEqual(StateFactsCatalog.count, 51, "one fact sheet per plate")
checkEqual(StateFactsCatalog.all.map(\.code).sorted(),
           PlateCatalog.plates.map(\.code).sorted(),
           "fact codes match the plate catalog exactly")
checkEqual(Set(StateFactsCatalog.all.map(\.nickname)).count, 51, "nicknames are distinct")
checkEqual(StateFactsCatalog.all.reduce(0) { $0 + $1.presidents.count }, 45,
           "45 presidencies accounted for by birth state")

for facts in StateFactsCatalog.all {
    check(!facts.nickname.isEmpty, "\(facts.code) has a nickname")
    check(!facts.motto.isEmpty, "\(facts.code) has a motto")
    check(!facts.bird.isEmpty, "\(facts.code) has a state bird")
    check(!facts.capital.isEmpty, "\(facts.code) has a capital")
    check(!facts.summary.isEmpty && facts.summary.count <= 130, "\(facts.code) summary is a sentence")
    check(facts.factoids.count >= 2, "\(facts.code) has at least two factoids")
    check(facts.factoids.allSatisfy { $0.count >= 20 && $0.count <= 220 },
          "\(facts.code) factoids are readable lengths")
    check(facts.motto.count <= 80, "\(facts.code) motto fits on screen")
    check(facts.mottoTranslation.count <= 120, "\(facts.code) motto gloss is short")
    if facts.isDistrict {
        checkEqual(facts.admitted, 1790, "\(facts.code) district founding year")
    } else {
        check((1787...1959).contains(facts.admitted), "\(facts.code) statehood year is plausible")
    }
}

// Presidents are counted by birth state; these are the figures that would
// look wrong to a reader first, so pin them.
checkEqual(StateFactsCatalog.facts(for: "VA")?.presidents.count, 8, "Virginia: 8 presidents born")
checkEqual(StateFactsCatalog.facts(for: "OH")?.presidents.count, 7, "Ohio: 7 presidents born")
checkEqual(StateFactsCatalog.facts(for: "NY")?.presidents.count, 5, "New York: 5 presidents born")
checkEqual(StateFactsCatalog.facts(for: "MA")?.presidents.count, 4, "Massachusetts: 4 presidents born")
check(StateFactsCatalog.facts(for: "DE")?.presidents.isEmpty == true, "Delaware: none born")
check(StateFactsCatalog.facts(for: "DC")?.presidents.isEmpty == true, "DC: none born")
check(StateFactsCatalog.facts(for: "VA")?.presidents.contains("George Washington") == true,
      "Virginia lists Washington")

// Lookup is case-insensitive and tolerant of junk.
checkEqual(StateFactsCatalog.facts(for: "tx")?.code, "TX", "lookup is case-insensitive")
checkEqual(StateFactsCatalog.facts(for: "Ca")?.capital, "Sacramento", "lookup resolves the right state")
check(StateFactsCatalog.facts(for: "ZZ") == nil, "unknown code has no fact sheet")
check(StateFactsCatalog.facts(for: "") == nil, "empty code has no fact sheet")

// Display helpers.
checkEqual(StateFactsCatalog.facts(for: "TX")?.admissionText, "State since 1845", "statehood text")
checkEqual(StateFactsCatalog.facts(for: "DC")?.admissionText, "Federal district since 1790", "district text")
checkEqual(StateFactsCatalog.facts(for: "VT")?.presidentText,
           "Presidents born here: Chester A. Arthur, Calvin Coolidge.",
           "plural president text lists names")
checkEqual(StateFactsCatalog.facts(for: "MO")?.presidentText, "Harry S. Truman was born here.",
           "singular president text")
checkEqual(StateFactsCatalog.facts(for: "DE")?.presidentText, "No U.S. president was born here.",
           "empty president text")

// MARK: - Persistence

section("Persistence")
try? FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: true)
let fileURL = scratch.appendingPathComponent("library.json")
let storage = TripStorage(fileURL: fileURL)
let storage2 = TripStorage(fileURL: fileURL)

checkEqual(storage.load().count, 0, "missing file loads as an empty library")
check(!storage.exists, "file does not exist before first save")

var toSave = TripLibrary()
let savedTrip = toSave.addTrip(name: "Blue Ridge", startedOn: date(3)).trip
toSave.setPlate(code: "NC", seen: true, in: savedTrip.id)
toSave.setPlate(code: "VA", seen: true, in: savedTrip.id)
do {
    try storage.save(toSave)
} catch {
    check(false, "save throws: \(error)")
}
check(storage.exists, "file exists after save")

let reloaded = storage2.load()
checkEqual(reloaded.count, 1, "reload restores the trip count")
checkEqual(reloaded.trips.first?.name, "Blue Ridge", "reload restores the name")
checkEqual(reloaded.trips.first?.plates, ["NC", "VA"], "reload restores the plates")
checkEqual(reloaded.trips.first?.points, 2, "points are recomputed on load, not stored")
checkEqual(reloaded.trips.first?.startedOn, date(3), "dates survive ISO-8601 round-trip")
checkEqual(reloaded, toSave, "library round-trips exactly")

let bytes = storage.byteCount
check(bytes > 0 && bytes < 8_192, "state file stays tiny (\(bytes) bytes)")

// Overwrite keeps a single file, not an append log.
var bigger = toSave
for i in 0..<9 { bigger.addTrip(name: "Extra \(i)", startedOn: date(10 + i)) }
try? storage.save(bigger)
checkEqual(storage2.load().count, 10, "overwrite replaces the file contents")
checkEqual(try? FileManager.default.contentsOfDirectory(atPath: scratch.path).count, 1,
           "exactly one file in the state directory (no stray temp files)")

// Corrupt file: start empty, do not crash, keep the damaged copy.
let damagedDir = scratch.appendingPathComponent("damaged", isDirectory: true)
try? FileManager.default.createDirectory(at: damagedDir, withIntermediateDirectories: true)
let damagedURL = damagedDir.appendingPathComponent("library.json")
try? Data("{ this is not json".utf8).write(to: damagedURL)
let damagedStorage = TripStorage(fileURL: damagedURL)
let recovered = damagedStorage.load()
checkEqual(recovered.count, 0, "corrupt file loads as empty without crashing")
let leftovers = (try? FileManager.default.contentsOfDirectory(atPath: damagedDir.path)) ?? []
check(leftovers.contains { $0.contains("damaged") }, "corrupt file is quarantined, not deleted")
check(!leftovers.contains("library.json"), "corrupt file moved out of the way")

// Unknown codes in a file are dropped rather than displayed.
let legacyDir = scratch.appendingPathComponent("legacy", isDirectory: true)
try? FileManager.default.createDirectory(at: legacyDir, withIntermediateDirectories: true)
let legacyURL = legacyDir.appendingPathComponent("library.json")
let legacyJSON = """
{"version":1,"trips":[{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","name":"Legacy","startedOn":"2026-03-04T05:06:07Z","plates":["TX","ZZ","ca"]}]}
"""
try? Data(legacyJSON.utf8).write(to: legacyURL)
let legacy = TripStorage(fileURL: legacyURL).load()
checkEqual(legacy.count, 1, "hand-written legacy file loads")
checkEqual(legacy.trips.first?.plates, ["TX", "CA"], "unknown code dropped on load, case normalised")

// A file missing newer keys still loads (forward compatibility).
let sparseDir = scratch.appendingPathComponent("sparse", isDirectory: true)
try? FileManager.default.createDirectory(at: sparseDir, withIntermediateDirectories: true)
let sparseURL = sparseDir.appendingPathComponent("library.json")
try? Data(#"{"trips":[{"name":"No ID"}]}"#.utf8).write(to: sparseURL)
let sparse = TripStorage(fileURL: sparseURL).load()
checkEqual(sparse.count, 1, "file without version/id/dates still loads")
checkEqual(sparse.trips.first?.plates, [], "missing plates defaults to empty")

// Saving into a directory that does not exist yet must not fail.
let deepURL = scratch
    .appendingPathComponent("a/b/c", isDirectory: true)
    .appendingPathComponent("library.json")
do {
    try TripStorage(fileURL: deepURL).save(toSave)
    check(FileManager.default.fileExists(atPath: deepURL.path), "save creates missing directories")
} catch {
    check(false, "save into missing directories threw: \(error)")
}

try? FileManager.default.removeItem(at: scratch)

// MARK: - Rename migration

// The app was called Plate Trip before release. Its save lived in
// Application Support/PlateTrip/; the rename must not look like a wipe.
section("Rename migration")
let supportDir = URL(fileURLWithPath: NSTemporaryDirectory())
    .appendingPathComponent("platstate-rename-\(UUID().uuidString)", isDirectory: true)
try? FileManager.default.createDirectory(at: supportDir, withIntermediateDirectories: true)

checkEqual(TripStorage.folderName, "PlateState", "save folder is named for the new app")
checkEqual(TripStorage.legacyFolderName, "PlateTrip", "legacy folder name is remembered")

let legacyFolder = supportDir.appendingPathComponent(TripStorage.legacyFolderName, isDirectory: true)
let legacyFile = legacyFolder.appendingPathComponent("library.json")
try? FileManager.default.createDirectory(at: legacyFolder, withIntermediateDirectories: true)
var legacyLibrary = TripLibrary()
let oldTrip = legacyLibrary.addTrip(name: "Old Name", startedOn: date(4)).trip
legacyLibrary.setPlate(code: "AK", seen: true, in: oldTrip.id)
try? TripStorage(fileURL: legacyFile).save(legacyLibrary)

check(TripStorage.migrateLegacySave(in: supportDir), "legacy save is carried across")
let migratedFile = supportDir
    .appendingPathComponent(TripStorage.folderName, isDirectory: true)
    .appendingPathComponent("library.json")
let migrated = TripStorage(fileURL: migratedFile).load()
checkEqual(migrated.trips.first?.name, "Old Name", "migrated save keeps the trips")
checkEqual(migrated.trips.first?.points, 5, "migrated save keeps the score")
check(!FileManager.default.fileExists(atPath: legacyFolder.path), "emptied legacy folder is removed")
check(!TripStorage.migrateLegacySave(in: supportDir), "migration is a no-op the second time")

// A newer save already in place must win; a stale legacy file is left alone.
try? FileManager.default.createDirectory(at: legacyFolder, withIntermediateDirectories: true)
var staleLibrary = TripLibrary()
staleLibrary.addTrip(name: "Stale", startedOn: date(5))
try? TripStorage(fileURL: legacyFile).save(staleLibrary)
check(!TripStorage.migrateLegacySave(in: supportDir), "existing save blocks the migration")
checkEqual(TripStorage(fileURL: migratedFile).load().trips.first?.name, "Old Name",
           "existing save is not overwritten")
check(FileManager.default.fileExists(atPath: legacyFile.path), "stale legacy file is left for the user")

try? FileManager.default.removeItem(at: supportDir)

// MARK: - Summary

print("\n\(checks - failures.count)/\(checks) checks passed")
if failures.isEmpty {
    print("OK — model layer verified")
    exit(0)
} else {
    print("FAILED \(failures.count) check(s):")
    for failure in failures { print("  - \(failure)") }
    exit(1)
}
