# OCAK — Roadmap

> 6 phases, ~6 weeks solo. Each phase produces a shippable build and has exit criteria tied to numbered requirements in `REQUIREMENTS.md`.

## Phase 0 — Planning (current)

**Status:** in progress
**Goal:** PRD locked, requirements numbered, architecture sketched.

- Draft PRD.md
- Draft REQUIREMENTS.md
- Decide: new repo vs. fork-in-place. **Decision:** new `/ocak` folder, sibling to `/ios` SLAB project.
- Decide: language pair. **Decision:** Turkish primary, English secondary from day one.

**Exit criteria:** PRD reviewed, no open P0 questions, first commit landed.

---

## Phase 1 — Foundation (Week 1)

**Goal:** Xcode project exists, card renders at the right feel, state is Codable.

- Scaffold `OCAK.xcodeproj` with iOS 18 target.
- Fork `Theme.swift` and `MetaStore.swift` pattern from SLAB. Extend palette (crimson, sultanGold, indigo, deepGreen).
- Register Google fonts (Rampart One, Space Grotesk, Archivo Black, Amiri).
- Implement core models: `Card`, `Enemy`, `Relic`, `MapNode`, `OcakPhase`, `RunState`.
- `Codable` round-trip test passes for `RunState`.
- Render `OcakCardView` for one card with real typography + shadows.

**Exit criteria:** R1, R2, R3 met. `CardCatalogTests` passes with one fixture card. Screenshot review.

---

## Phase 2 — Combat MVP (Week 2)

**Goal:** One enemy, one card loop, full turn machine.

- `RunManager` + `OcakPhase` state machine scaffolded (`.title → .runStart → .map → .combat`).
- `CombatMechanics` (pure static): `playCard`, `startTurn`, `endTurn`, `resolveIntent`.
- Güç system: refill, cost-gate, insufficient-Güç feedback.
- Eşkıya enemy with rotating intent (Attack 6 / Attack 6 / Block 5).
- HP / Block numbers on screen, damage shake on hit.
- Victory / defeat resolution screens (stubs).

**Exit criteria:** R4, R5, R6, R7 met. `CombatMechanicsTests` green. Beat Eşkıya end-to-end.

---

## Phase 3 — Content pass 1 (Week 3)

**Goal:** All MVP content types playable against varied enemies.

- All 25 cards in `CardCatalog` with upgrade variants.
- All 8 regular + 2 elite enemies in `EnemyCatalog`.
- `StatusResolver` with Burn / Weak / Vulnerable / Strength.
- Enemy intent telegraph UI polished (icon + number + countdown for charges).
- Multi-enemy combat (3× Kızılbaş).

**Exit criteria:** R8, R9, R10, R11 met. Ad-hoc combat against every enemy works.

---

## Phase 4 — Map & progression (Week 4)

**Goal:** A full run, minus bosses, can be played.

- Campaign map with 10 nodes (linear).
- Reward screen (card pick from 3, Akçe, relic drop hook).
- Rest node UI (Dinlen / Ustalaş / Unut).
- Shop node UI (3 cards + 1 relic + removal service).
- Event nodes + all 4 event templates.
- All 8 relics with hook resolution.
- `RunState` Codable persistence; "Devam" on main menu restores mid-run.

**Exit criteria:** R12–R18 met. Play Bursa → Node 9 without crashing. Save/restore round-trip passes.

---

## Phase 5 — Bosses + polish (Week 5)

**Goal:** Complete run is playable end-to-end, shippable art.

- Konstantinos XI mini-boss (2 phases, summons).
- Karl V'in Muhafızı final boss (3 phases, summons, multi-turn telegraph).
- Full art pass: 25 cards, 12 enemies, 8 relics, 10 nodes, 1 Ağa, 1 map background.
- 8 SFX wired via `Sfx` helper.
- Damage shake, card-play animations, phase transitions.

**Exit criteria:** R19, R20, R21 met. Complete a full Bursa → Vienna run. Art review signoff.

---

## Phase 6 — Playtesting & balance (Week 6)

**Goal:** Balance tuned for target completion rate, TestFlight build out.

- 20+ end-to-end runs by dev. Log HP curves, run length, card-pick biases.
- Spreadsheet-driven balance pass (card damage, enemy HP/damage, reward Akçe, shop prices).
- Bug fix list worked to zero.
- Game over + victory summary screens final.
- Şöhret display on main menu.
- TestFlight submission.

**Exit criteria:** R22, R23 met. Completion rate 20–35% on dev runs. TestFlight build uploaded.

---

## Post-MVP (v1.1 and beyond)

Not scheduled, ordered by likely priority:

1. Localization pass (Turkish → English toggle, full).
2. 3 additional archetypes (Silahdar, Sekban, Bostancı).
3. Branching map (3 paths per act).
4. Ascension difficulty (1–20).
5. Meta-progression tree.
6. Daily challenge (fixed seed).
7. Original mehter music.
8. Kazan mutiny alt-ending.
9. iCloud save + Game Center leaderboards.
