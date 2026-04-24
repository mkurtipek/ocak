# OCAK — State

> Living doc. Update after every working session.

## Status (2026-04-24)

**Phase:** 0 — Planning
**Milestone:** PRD drafted, not yet reviewed.
**Build status:** no code yet.

## What's done

- `PRD.md` drafted (v0.1).
- `ROADMAP.md` drafted — 6 phases mapped, exit criteria per phase.
- `REQUIREMENTS.md` drafted — 23 v1 requirements + 7 NFRs + 8 explicit non-goals + 4 open questions.
- `.planning/` folder structure established, mirroring SLAB's GSD workflow layout.
- Architecture decided: iOS 18+ SwiftUI, fork-style reuse from SLAB (not a library dependency).
- Reuse surface identified: `Theme.swift`, `neoBlock()`, `NeoButtonStyle`, `@Observable` + phase-state-machine pattern, `MetaStore` pattern, Apple `Testing` framework discipline.

## What's next (Phase 1 — Foundation, Week 1)

1. PRD review pass.
2. Create `ocak/ios/OCAK.xcodeproj` with iOS 18 target.
3. Fork `Theme.swift` from SLAB; extend palette with OCAK colors.
4. Register fonts (Rampart One, Space Grotesk, Archivo Black, Amiri) as bundle resources.
5. Implement core models (`Card`, `Enemy`, `Relic`, `MapNode`, `OcakPhase`, `RunState`).
6. `Codable` round-trip test for `RunState`.
7. Build `OcakCardView`, render one card end-to-end with final typography + shadows.

## Decisions log

| Date | Decision | Rationale |
|---|---|---|
| 2026-04-24 | Platform: iOS, not web. | User directive; leverages shipped SLAB foundation. |
| 2026-04-24 | Repo layout: new `/ocak` folder, not a sub-target of SLAB's Xcode project. | Clean separation; SLAB is v1.0 shipped and shouldn't absorb OCAK code. |
| 2026-04-24 | Reuse style: fork source files, not library dependency. | Matches SLAB's zero-deps convention; avoids two-repo versioning headaches. |
| 2026-04-24 | Language pair: Turkish primary + English secondary, bilingual UI from day one. | Matches PRD vision pillar 4 (theme is mechanic); defers full localization to post-MVP. |
| 2026-04-24 | RNG: seeded per run (`rngSeed: UInt64` on `RunManager`). | Enables reproducible events for debugging; future daily-challenge mode. |
| 2026-04-24 | Persistence: `UserDefaults` + `Codable`, no SwiftData. | Matches SLAB convention; iOS 18 SwiftData still considered unstable per SLAB's earlier decision. |
| 2026-04-24 | Card effects: not stored inline on `Card`; resolved by `CardCatalog.effects(for:)`. | Keeps `Card` small, `Codable`-friendly, and lets upgrade state branch effects cheaply. |

## Risks

| # | Risk | Severity | Mitigation |
|---:|---|---|---|
| K1 | Scope creep from "just one more card / enemy". | High | `REQUIREMENTS.md` numbered; new asks become R24+ with explicit phase. |
| K2 | Art asset delays (55 SVGs). | Medium | Alpha ships with SF Symbols; art pass is Phase 5, can slip to Phase 6. |
| K3 | Balance tuning takes longer than Phase 6 allows. | Medium | Seeded RNG + dev replay script lets balancing be iterative. |
| K4 | Intent system gets complex for boss multi-turn telegraphs. | Medium | `IntentKind.charging(remaining, next)` is explicit in the data model; test per-boss-phase. |
| K5 | SwiftUI performance on older iPhones during big combat scenes. | Low | NFR3 monitored in Phase 6; simplify animations if needed. |

## Links

- PRD: [`../PRD.md`](../PRD.md)
- Roadmap: [`ROADMAP.md`](./ROADMAP.md)
- Requirements: [`REQUIREMENTS.md`](./REQUIREMENTS.md)
- SLAB reference: `../../.planning/` (SLAB's GSD docs)
