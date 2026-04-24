# OCAK

## Project

OCAK is a single-player, run-based deck-building roguelike for iOS, set in the Ottoman Janissary corps (the *Ocak*) from its founding under Murad I through the 1529 siege of Vienna. Slay-the-Spire-lineage combat, neobrutalist visuals, Turkish-primary bilingual UI.

Current state: **Phase 0 — Planning.** No code yet. PRD and planning docs drafted.

## GSD Workflow

This project follows the same GSD workflow as the sibling SLAB project.

- **PRD**: `PRD.md` — full product requirements document, single source of truth.
- **Roadmap**: `.planning/ROADMAP.md` — 6 phases from Foundation to Playtesting.
- **Requirements**: `.planning/REQUIREMENTS.md` — 23 numbered v1 requirements + NFRs + non-goals.
- **State**: `.planning/STATE.md` — current progress, decisions log, risks.
- **Research**: `.planning/research/` — domain research (empty for now).

Every change to scope updates `REQUIREMENTS.md` (append only — never renumber). Every working session updates `STATE.md`.

## Relationship to SLAB

OCAK **forks** selected foundations from SLAB — it does **not** depend on SLAB as a library. Files copied and adapted:

- `Theme.swift` (palette extended with crimson / sultanGold / indigo / deepGreen / alertRed / mutedStone / parchment).
- `neoBlock()` view modifier.
- `NeoButtonStyle`.
- `MetaStore.swift` → `OcakMetaStore.swift` (namespaced `ocak.*` keys).
- `@Observable` + `GamePhase` state-machine pattern (OCAK's is `OcakPhase`).
- `GameMechanics` static-pure-function pattern (OCAK's is `CombatMechanics`).
- Apple `Testing` framework (`@Test`, `#expect`) for unit tests.

See `PRD.md` §15.1 for the full reuse table.

## Technology Stack

- **Language:** Swift 5.0
- **UI:** SwiftUI with `@Observable` state management
- **Target:** iOS 18.0+ (iPhone, iPad)
- **Dependencies:** none (all Apple frameworks)
- **Testing:** Apple `Testing` framework (not XCTest)
- **Build:** Xcode 16+

## Conventions

- **Neobrutalist visual language:** hard borders (3pt `ink`), hard shadows (`offset(4,4)` zero blur), flat color, chunky type.
- **Zero external dependencies policy.** No SPM, no CocoaPods.
- **Turkish primary, English secondary** on all player-facing strings. Code identifiers are English ASCII.
- **Pure game logic in `Engine/` and `Catalog/`**, fully unit-tested. Views not unit-tested.
- **`@Observable`** for state, not Combine or TCA.
- **Card effects resolved by catalog functions**, not stored on `Card`. Keeps `Card` small and `Codable`-friendly; lets upgrade state branch cheaply.
- **Seeded RNG** per run (`rngSeed: UInt64` on `RunManager`) for reproducibility.
- **Persistence:** `UserDefaults` + `Codable`; no SwiftData (matches SLAB's stability decision).
- **Haptics:** wrap `UIImpactFeedbackGenerator` in a `Haptics` helper. `.light` on UI, `.medium` on play/damage, `.heavy` on death / phase change / victory.

## Out of scope for v1

Don't accept work in these areas without an explicit scope change:

- Additional archetypes (Silahdar, Sekban, Bostancı).
- Branching map.
- Ascension difficulty tiers.
- Accounts, iCloud, Game Center.
- Original music.
- Additional languages beyond Turkish/English.
- IAP, ads, analytics.

See `.planning/REQUIREMENTS.md` → "Explicit non-goals" for the full list.
