# OCAK — Requirements (v1)

> Numbered, traceable requirements. Every requirement ties to a PRD section and a Roadmap phase. Do not add unnumbered items; if scope changes, add R24+.

| # | Requirement | PRD § | Phase |
|---:|---|---|---|
| R1 | iOS 18+ Xcode project scaffolded with zero SPM dependencies. | §1, §15.3 | P1 |
| R2 | Extended `Palette` (crimson, sultanGold, indigo, deepGreen, alertRed, mutedStone, parchment, ink) and `neoBlock()` modifier available. | §5.1, §5.2 | P1 |
| R3 | `Card`, `Enemy`, `Relic`, `MapNode`, `OcakPhase`, `RunState` types are `Codable` with passing round-trip tests. | §15.4 | P1 |
| R4 | `RunManager` state machine implements all `OcakPhase` transitions documented in §15.6. | §15.6 | P2 |
| R5 | Güç (energy) refills at turn start, gates card plays, supports relic bonuses. | §7.1, §7.2 | P2 |
| R6 | Turn loop executes in documented order (start → player → end → enemy → end → start). | §7.2 | P2 |
| R7 | HP / Block / damage resolution is correct: Block absorbs 1:1, expires on turn start; Armor persists and decays. | §7.3 | P2 |
| R8 | All 25 cards from §8 are implemented in `CardCatalog` with correct effects. | §8 | P3 |
| R9 | Every non-starter card has an upgrade variant; upgrade toggles computed effects. | §8.5 | P3 |
| R10 | All 8 regular enemies + 2 elites from §10 are implemented with documented intent behavior. | §10 | P3 |
| R11 | Burn, Weak, Vulnerable, Strength status effects are applied, decayed, and resolved correctly. | §7.3 | P3 |
| R12 | Campaign map renders all 10 nodes from §11 with correct types, unlocked-state logic, and linear progression. | §11 | P4 |
| R13 | Reward screen offers 3 archetype-filtered cards with skip option; grants Akçe per §7.5 tiers; grants relic on elite/boss. | §7.5 | P4 |
| R14 | Rest node offers Dinlen / Ustalaş / Unut with documented effects. | §12.1 | P4 |
| R15 | Shop node offers 3 cards + 1 relic + card-removal service with documented prices, escalating removal cost. | §12.2 | P4 |
| R16 | All 4 event templates from §12.3 are implemented and randomly selected at event nodes. | §12.3 | P4 |
| R17 | All 8 relics from §9 resolve correctly against their hook events (`onCombatStart`, `onTurnStart`, `onEnemyDeath`, `onFatalDamage`). | §9, §15.4 | P4 |
| R18 | `RunState` persists to `UserDefaults` on every node transition. "Devam" on main menu restores mid-run. | §13, §15.4 | P4 |
| R19 | Konstantinos XI mini-boss implemented with 2 phases and summons per §10.3. | §10.3 | P5 |
| R20 | Karl V'in Muhafızı final boss implemented with 3 phases, summons, multi-turn telegraph per §10.3. | §10.3 | P5 |
| R21 | Art pass complete: 25 card illustrations, 12 enemy portraits, 8 relic icons, 10 node icons, Ağa portrait, map background, UI glyphs. | §17 | P5 |
| R22 | 8 SFX wired to card draw, card play, damage, block, enemy death, victory, defeat, UI button. | §17 | P5 |
| R23 | Şöhret accrues per §13 rules and displays on main menu; unlocks cosmetic starter-banner variants at fixed thresholds. | §13 | P6 |

---

## Non-functional requirements (NFR)

| # | Requirement | Notes |
|---:|---|---|
| NFR1 | App launches to main menu in <1s on iPhone 14 and later. | Profile on device. |
| NFR2 | `RunState` save operation completes in <50ms. | `UserDefaults` + `Codable` is safely within this. |
| NFR3 | Combat screen holds 60fps during normal play; drops permitted during damage-shake keyframes. | Use Instruments. |
| NFR4 | All player-facing strings use Turkish primary + English secondary; no hardcoded strings outside a `Strings` catalog. | Enables post-MVP localization. |
| NFR5 | VoiceOver announces card name, cost, and effect for every card in hand. | Accessibility baseline. |
| NFR6 | Test coverage ≥80% for `Engine/` and `Catalog/` modules. | Views exempt, matches SLAB policy. |
| NFR7 | Zero external dependencies. No SPM, no CocoaPods, no Carthage. | Matches SLAB convention. |

---

## Explicit non-goals (the "no" list)

To protect scope, these are **explicitly out**:

- NG1. No additional archetypes beyond Solak in v1.
- NG2. No branching map paths in v1 (data model supports it; UI does not).
- NG3. No ascension / difficulty tiers in v1.
- NG4. No accounts, iCloud, Game Center, or leaderboards in v1.
- NG5. No original music in v1.
- NG6. No animations beyond card draw/play, damage shake, and phase transitions.
- NG7. No macOS / iPadOS pointer affordances; touch-only interaction.
- NG8. No in-app purchases, ads, or analytics in v1.

---

## Open questions (not blockers)

| # | Question | Owner | Due |
|---:|---|---|---|
| Q1 | Hand layout on iPhone SE 4.7" — fan overlap or scroll? | Design | Phase 3 |
| Q2 | VoiceOver copy pass for all 25 cards + 12 enemies + 8 relics. | Design | Phase 5 |
| Q3 | Landscape iPad map layout — worth the effort? | Design | Phase 5 |
| Q4 | App Store category — Card Games vs. Role Playing? | Product | Phase 6 |
