# Plate State

A stand-alone iPhone game: start a trip, tap each US license plate you spot along
the way, and watch the grid fill up. 50 states plus DC. No accounts, no network,
no analytics — the whole game state is one small JSON file inside the app's own
container on the phone.

## Rules the app enforces

- One trip = one grid of 51 plates. Tap to spot, tap again to undo a mis-tap.
- Spotting a plate opens its fact card — nickname, motto, state bird, capital,
  statehood, the presidents born there and two factoids. Long-press a tile, or
  use the trip's ••• menu, to read the facts again without toggling.
- **Ten trips maximum.** Starting an eleventh drops the oldest one, and the app
  says which trip it dropped instead of silently deleting it.
- **Every plate pays points, 1 to 5, by how hard it is to find.** Hawaii and
  Alaska are worth 5, DC, Wyoming and Vermont 4, and the big states you see on
  any highway 1 — a full set is 99 points. Points come from the plates on the
  trip, so un-spotting a plate takes its points back off; the all-time figure
  counts each plate once however many trips it turns up on. The trip menu's
  "How points work" screen lists every tier.
- All-time tally is the union of every stored trip's plates.
- A trip is "complete" when all 51 are spotted (green banner + haptic).
- Delete a trip from the list by swiping; that is permanent (no undo).

## Size and storage

- ~2,800 lines of Swift, zero third-party dependencies, no bundled data — the
  51-plate list and the 51 fact sheets are compile-time constants. SwiftUI only,
  no networking code anywhere (no URLSession, no WebKit, no CloudKit, no
  analytics SDK).
- State: `Library/Application Support/PlateState/library.json`, written
  atomically. The app was called *Plate Trip* while it was being built, so on
  first launch a save found under the old `PlateTrip/` folder is moved across
  once — the rename does not read as a wiped trip history. Real payload is ~1–3 KB for ten full trips; the app shows the
  actual size on the home screen footer.
- A corrupt or unreadable file is moved aside to
  `library.json.damaged-<timestamp>` and the app starts empty instead of
  crashing or wiping history.
- Deleting the app deletes the data. There is no cloud copy — that is the point.

## Building it

You need a Mac with Xcode (any 15.x/16.x) and an iPhone.

1. Copy this folder to the Mac.
2. `open PlateState.xcodeproj`
3. Select the `PlateState` target → Signing & Capabilities → pick your personal
   team (a free Apple ID works; the app then runs for 7 days per signing, so
   re-run from Xcode when it expires). Bundle id `com.local.platstate` is a
   placeholder — change it to something unique before signing.
4. Plug in the phone, pick it as the run destination, press Run.

If the hand-written project file ever fails to open, regenerate it:

```
brew install xcodegen
xcodegen generate
```

`project.yml` holds the same settings.

## Layout

```
PlateState.xcodeproj/      hand-written, Xcode 16 format, sync'd folder group
project.yml               XcodeGen recovery path
PlateState/
  App/PlateStateApp.swift  @main + environment injection
  App/GameStore.swift     ObservableObject wrapper, owns the save
  Model/PlateCatalog.swift  51 plates + Census regions
  Model/StateFacts.swift    51 fact sheets: motto, bird, capital, statehood,
                            presidents born there, factoids
  Model/PlatePoints.swift   1–5 point value per plate, tiered by rarity
  Model/Trip.swift          one trip (id, name, date, Set of plate codes)
  Model/TripLibrary.swift   ordering, ten-trip cap, stats
  Model/TripStorage.swift   atomic JSON file, corrupt-file quarantine
  UI/StateFactsView.swift   the fact card (shown on check-off) + its rows
  UI/StateFactsIndexView.swift  browse/search all 51 fact sheets
  UI/PointsLegendView.swift the tier table, from the trip menu
  UI/                       TripListView, TripDetailView, PlateTile,
                            NewTripSheet, Theme, Haptics
tools/make_icon.py        renders the app icon, stdlib only
tools/verify/main.swift   Linux test harness (not in the app target)
verify.sh                 compile + run the model, parse the UI, check the project
```

`PlateState/` is a file-system-synchronized group, so adding a `.swift` file to
that folder is enough — no project file edit.

## What is verified, and what is not

Run `./verify.sh` (works on Linux with a Swift toolchain, no Xcode needed):

- **Model layer: compiled and executed.** 679 checks covering the 51-plate
  catalog, region totals, plate sanitising, the points table (every plate
  scored, tier counts, 99 for a full set, HI/AK outranking everything),
  new/backdated/evicted trips, the ten-trip cap, stats, the rename migration
  (old save carried across once, never overwriting a newer one), and JSON
  round-tripping — including a corrupt file, a hand-written legacy file,
  missing keys, and saving into a missing directory.
  The fact sheets are checked too: one per plate, codes matching the catalog,
  no empty fields, plausible statehood years, and the presidents-by-birth-state
  totals (Virginia 8, Ohio 7, New York 5, Massachusetts 4, 45 in all).
- **SwiftUI layer: parsed, not compiled.** No iOS SDK exists on this host, so
  the views have never been typechecked against SwiftUI or run on a device.
  `swiftc -frontend -parse` proves syntax only. Expect the first Xcode build to
  turn up, at most, small API nits.
- **Project structure:** duplicate declarations, pbxproj object IDs, brace
  balance and synchronized-group membership are checked by
  `check_swift_project.py`.

## Known gaps

- The fact sheets are hand-curated, one screenful each. Mottoes and state birds
  follow the state-symbol lists on Wikipedia; presidents are counted by
  **state of birth**, with Andrew Jackson as South Carolina (as he did). If a
  claim here needs to be authoritative, cite each field individually before
  shipping — the tests check shape and the well-known totals, not every fact.
- The fact card opens on every check-off. If that gets tiring on a long drive,
  the one-line change is to only present it from the menu/long-press: drop the
  `factsRoute = .plate(...)` line at the end of `toggle` in `TripDetailView`.

- The app icon is generated by `tools/make_icon.py` (Python stdlib only, no
  Pillow): a 3x5 block of miniature plates, each with a state band and letters,
  the middle one (HI, the rarest tier) checked off with a green tick. Edit
  `GRID`, `GLYPHS`, the palette or the geometry there and re-run it to
  regenerate `AppIcon-1024.png`.
- No undo after a delete, and no export/backup. Both were left out to keep the
  app local and small; say the word and they can be added without networking.
- Trips are ordered by start date, and the oldest start date is what gets
  evicted at the cap.
