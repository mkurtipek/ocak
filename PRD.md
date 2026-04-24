# OCAK — A Janissary Deck Builder

**Product Requirements Document · MVP · v0.1 (Planning)**

> *"Kul, Kanun, Kazan."* — *"The Sultan's servant, the Code, the Cauldron."*
> The three pillars of the Ocak: loyalty, law, and the shared meal.

---

## 1. Overview

**OCAK** is a single-player, run-based deck-building roguelike set in the Ottoman Janissary corps (the *Ocak*) from its founding under Murad I through the 1529 siege of Vienna. The player commands a single *Ağa* (commander) and a starting hand of Solak archers, acquiring new cards, relics, and battle scars as they march a 10-node campaign from Bursa to the gates of Vienna.

Genre: *Slay the Spire* lineage — deterministic turn-based combat, energy-gated card play, permanent death, light meta-rewards between runs. Visually: neobrutalist — thick black strokes, hard-offset shadows, flat Ottoman-miniature-inspired illustration, parchment-and-crimson palette.

**Platform:** iOS 18.0+ (iPhone, iPad). **Stack:** Swift 5.0, SwiftUI, `@Observable`. **Dependencies:** none (Apple frameworks only).

**Foundation:** OCAK forks selected foundations from the shipped iOS card game **SLAB** — the card model, neobrutalist theme system, `@Observable` + phase-state-machine architecture, `GameMechanics` static-method pattern, and the `MetaStore` persistence approach. SLAB is a local-multiplayer 2v2/1v1/FFA deck game; OCAK is single-player, turn-based combat with enemies. The game designs share nothing at the mechanics level, but the *shape of the code* transfers cleanly. See §15 for the reuse table.

**Target session:** 30–45 minutes per run.

**Why this game, why now.** Deck builders are a mature genre with underserved settings. Neobrutalism fits a small indie aesthetic that can ship on iOS without an art team. Ottoman history is visually gorgeous and almost entirely unmined by indie games. And we already have a proven SwiftUI neobrutalist card engine sitting in the next folder over.

---

## 2. Vision & Design Pillars

1. **Brutal clarity.** The UI tells you everything. No hidden stats, no mystery-meat tooltips. Neobrutalism enforces this: if it looks like a button, it is one. If a number is visible, it is the true number.
2. **Theme is mechanic.** Janissary lore is not window dressing. The **Kazan** (cauldron) heals — because overturning the cauldron was how Janissaries mutinied, it's the emotional centerpiece of their identity. The **Tuğra** (Sultan's seal) makes your first card free — discipline. The **Sancak** (banner) buffs the whole run. Every system cites a real institution.
3. **Tight loop, deep replay.** MVP ships one archetype (Solak), 25 cards, 8 relics, 10 nodes. Within that, no two runs play the same because of card draft, event branches, and enemy composition.
4. **Respect the history without a textbook.** Battles use real dates and foes. Flavor is short. No essays. The reward for engaging with the theme should be gameplay depth, not reading.
5. **Ship-ability over scope.** Every feature in the MVP must be cuttable if the SLAB foundation doesn't support it cheaply. When a design choice conflicts with reuse, reuse wins.

---

## 3. MVP Scope

### In scope

- One playable archetype: **Solak Ortası** (Archer Company)
- **25 unique cards** (including the 10-card starter deck)
- **8 relics** (Sancak — banners and tokens)
- **8 regular enemies + 2 elites + 2 bosses**
- **10-node linear campaign map** (Bursa → Vienna)
- 3 non-combat node types: **Rest** (*Kervansaray*), **Shop** (*Kapalıçarşı*), **Event**
- **4 event templates** (randomly selected at event nodes)
- Card upgrades (single-tier, `+` suffix)
- Run-based permadeath; one meta-currency (**Şöhret**) accrues between runs
- Local save (in-progress run + run history) via `UserDefaults` + `Codable`
- Full neobrutalist visual theme, iPhone + iPad layouts
- Minimum-viable SFX (8 sounds); no music in MVP

### Out of scope (explicitly cut, listed so scope-creep can't sneak them back)

- Additional archetypes (Silahdar, Sekban, Bostancı) — post-MVP
- Branching map paths — linear for MVP, map data shape supports branching
- Ascension / difficulty tiers — post-MVP
- Account system, iCloud save, Game Center leaderboards — post-MVP
- Animations beyond card-draw/play/damage-shake/phase-transition — post-MVP polish
- Original mehter-band music — post-MVP
- Localization — English + Turkish bilingual UI from day one (card names are Turkish, body text English); additional languages post-MVP
- macOS / iPadOS-specific pointer affordances — touch only for MVP (iPad works via iOS touch)
- In-app purchases, ads, analytics — post-MVP business decisions

---

## 4. Theme & Setting

The player is an **Ağa** of a newly-raised Solak *orta* (archer company, roughly 100 men). The campaign marches them through two centuries of Ottoman expansion, condensed into 10 engagements, ending at **Vienna in 1529** — the farthest west the empire ever pushed.

The world is grounded: no magic, no supernatural enemies. Relics are banners, prayer beads, cauldrons, felt hats — real Janissary artifacts. Events feel real: a dervish blesses your standard, a bazaar merchant cheats you, a fellow Ağa gambles you for a card. Enemies are historical: Serbian knights, Hungarian hussars, Hospitaller knights, Qizilbash cavalry, Habsburg landsknechts.

The tone is **proud, fatalistic, and a little dry**. Janissary humor, not Hollywood Ottoman.

---

## 5. Visual Design System

OCAK extends SLAB's `Theme.swift` palette. New colors sit alongside SLAB's existing `Palette` cases.

### 5.1 Palette (locked)

| Token | Hex | Use |
|---|---|---|
| `parchment` (bg) | `#F5EBD6` | Default canvas. Replaces SLAB's `paper` for OCAK scenes. |
| `ink` | `#0A0A0A` | Borders, text, shadows. (Shared with SLAB.) |
| `crimson` | `#C8102E` | Primary accent. Player HP, attack cards, defeat states. |
| `deepGreen` | `#006847` | Secondary accent. Block, defense cards, healing. |
| `sultanGold` | `#FFB81C` | Rewards, shop, relics, Akçe, Şöhret. |
| `indigo` | `#1E2A5E` | Rare / mystical. Imam, prayer beads, skill cards, power cards. |
| `alertRed` | `#D64933` | Enemy indicators only. Never a background. |
| `mutedStone` | `#A89F8E` | Disabled states, completed nodes, muted text. |

Crimson, deepGreen, and sultanGold are the Ottoman triad and dominate. Indigo is reserved. AlertRed is enemies only.

### 5.2 Borders, shadows, geometry

OCAK inherits SLAB's `neoBlock()` view modifier and `NeoButtonStyle`, with these OCAK-specific tunings:

- **Borders:** 3pt solid `ink` on cards, buttons, and panels. 4pt on modal/dialog frames. 2pt on dense UI (enemy intent bubble, status badges).
- **Drop shadows:** `offset(x: 6, y: 6)` with zero blur on interactive elements. `offset(x: 4, y: 4)` on cards. On press, shadow collapses to `(2,2)` then `(0,0)` (pressed down). Implement as a dedicated `ShadowStyle` enum so SLAB and OCAK can keep their values distinct.
- **Corner radius:** 6pt cards, 4pt buttons, 0pt panels and map. Neobrutalism leans sharp; the card radius is a small concession.
- **No gradients. No blurs** except modal backdrops (`Color.ink.opacity(0.4)`).

### 5.3 Typography

| Use | Font | Weight |
|---|---|---|
| Display / titles | Rampart One or Bungee | Regular |
| UI / body | Space Grotesk | 500 / 700 |
| Card names | Archivo Black | 900 |
| Card body text | Space Grotesk | 500 |
| Numeric (HP, damage, energy) | Archivo Black | 900 — always |
| Accent / Ottoman titles | Amiri | Regular, sparingly |

All numbers on screen are Archivo Black. Numbers should feel like hammered metal. Fonts loaded via `UIFont` registration in `AppDelegate`-equivalent SwiftUI lifecycle; TTFs bundled as Xcode resources.

### 5.4 Card anatomy (standard)

```
┌────────────────────────────┐
│ ⚡1                    [A] │  energy cost (top-left), type glyph (top-right)
│                            │
│    ┌──────────────────┐    │
│    │                  │    │
│    │   [SVG art]      │    │  flat illustration, 3 colors + black outline
│    │                  │    │
│    └──────────────────┘    │
│                            │
│   OK                       │  card name — Archivo Black 900
│   Arrow                    │  English subtitle — Space Grotesk 500
│                            │
│   Deal 6 damage.           │  body text
│                            │
│ [Common]          [Solak]  │  rarity + archetype tags
└────────────────────────────┘
   3pt border, 4pt shadow
```

Card type glyphs (top-right, SF Symbols fallback in parentheses):

- **[A] Attack** — crossed swords (`sparkles` fallback)
- **[D] Defense** — shield (`shield.fill`)
- **[S] Skill** — scroll (`scroll`)
- **[P] Power** — flame (`flame.fill`)

Implementation: single reusable `OcakCardView` SwiftUI view, size-parameterized like SLAB's `CardView`. Takes a `Card` struct and an optional `preview: Bool` flag for shop/reward thumbnails.

### 5.5 Illustration style

Flat SVG, 3 colors + black outline, inspired by Ottoman miniature painting. Figures front-facing or three-quarter, geometric, unshaded. Strong silhouettes so they read at thumbnail size on the map.

Asset pipeline for MVP:
- **Alpha build:** SF Symbols + crimson/black tint, via `Image(systemName:)`. Placeholder but shippable.
- **Beta build:** Commissioned SVGs exported as `.pdf` (SwiftUI renders vector PDFs losslessly); bundled as asset-catalog image sets with `Preserve Vector Data` enabled.
- **Ship build:** Same SVG-to-PDF pipeline, final art pass.

Total asset budget: **~55 illustrations** (25 cards + 12 enemies + 8 relics + 10 map nodes). See §17.

---

## 6. Core Game Loop

```
┌──────────────────┐
│  Main Menu       │
│  (Yeni Sefer /   │
│   Devam / …)     │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│  Run Start       │
│  (pick Ağa name) │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│  Node Map        │◀─────────────────┐
│  (10 nodes)      │                  │
└────────┬─────────┘                  │
         │ pick next node             │
         ▼                            │
┌──────────────────┐                  │
│  Enter Node      │                  │
│  (combat/rest/   │                  │
│   shop/event)    │                  │
└────────┬─────────┘                  │
         │                            │
         ▼                            │
┌──────────────────┐                  │
│  Resolve Node    │                  │
│  (win/lose/      │                  │
│   choose)        │                  │
└────────┬─────────┘                  │
         │                            │
         ├── if win ──▶ Reward ───────┤
         │   (card pick, Akçe,        │
         │    maybe relic)            │
         │                            │
         └── if lose ──▶ Game Over ──▶ Şöhret payout ──▶ Main Menu
```

A **run** = ~10 nodes, 20–40 minutes. Each node is either combat (~3–6 turns) or a short text/shop interaction. State machine encoded as `OcakPhase` enum (see §15.4), following SLAB's `GamePhase` pattern exactly.

---

## 7. Combat System

### 7.1 Resources

| Resource | Starts at | Notes |
|---|---:|---|
| **Can** (HP) | 75 | Carries between battles. Restored at Rest nodes. |
| **Güç** (Energy) | 3 / turn | Refills each turn. Spent to play cards. |
| **Akçe** (Gold) | 0 | Earned from combat. Spent at Shops. |
| **Şöhret** (Renown) | 0 | Meta-currency. Earned on run end. Used between runs. |

### 7.2 Turn structure

1. **Start of turn.** Draw 5 cards (up to hand max of 10). Güç refills to `3 + relicBonus`. Apply start-of-turn effects (*İmam Tesbihi* heal, *Ocak Ruhu* block gen, burn tick on enemies, etc.).
2. **Player phase.** Play any number of cards whose total Güç cost ≤ available Güç. End turn at any time via the bottom-right button.
3. **End of turn.** Remaining hand goes to discard unless a card has `Retain`. Block (armor) from cards expires unless marked `Persistent`.
4. **Enemy phase.** Each enemy executes its telegraphed intent (icon + exact number above the sprite).
5. **Enemy end-of-turn.** They roll their next intent (revealed immediately). Loop to 1.

### 7.3 Damage, block, and status

- **Block** absorbs damage 1-for-1, then expires at start of the next player turn (unless `Persistent`).
- **Armor** (*Zırh*) is persistent block; decays by 1 per turn.
- **Burn** (from flaming arrows): target takes X damage at start of their turn for Y turns.
- **Weak** (*Zayıf*): target deals 25% less damage (rounded down).
- **Vulnerable** (*Kırılgan*): target takes 50% more damage (rounded down).
- **Strength** (*Güçlü*): attacker deals `+X` per attack card.

Status effects are modeled as a `StatusEffect` struct with `kind` and `stacks`; ticks and duration decrement handled by a dedicated `StatusResolver` (see §15).

### 7.4 Deck zones

- **Draw pile** (shuffled)
- **Hand** (max 10)
- **Discard pile** (cards go here when played, unless exhausted)
- **Exhaust pile** (cards with `Exhaust` go here, removed from deck for the rest of the battle)

Reshuffle-on-empty logic follows SLAB's `GameMechanics.popDeck()` pattern exactly — when draw is empty, discard is shuffled into draw.

### 7.5 End of combat

- Remaining HP carries over.
- **Reward:** 1 card pick from 3 offerings (archetype-filtered), Akçe (10–25 normal, 25–40 elite, 50+ boss), and possibly a relic (guaranteed from elites and bosses).

---

## 8. Cards — Full MVP Card List

### Starter deck (10 cards, all Common, auto-assigned)

- 5× **Ok**
- 4× **Kalkan**
- 1× **Haykırış**

### 8.1 Attacks (10)

| # | Name | Subtitle | Cost | Rarity | Effect |
|---:|---|---|---:|---|---|
| 1 | **Ok** | Arrow | 1 | Common | Deal 6 damage. *(Starter.)* |
| 2 | **Çifte Ok** | Double Arrow | 1 | Common | Deal 4 damage twice. |
| 3 | **Ateşli Ok** | Flaming Arrow | 1 | Uncommon | Deal 8 damage. Apply 2 Burn. |
| 4 | **Kılıç** | Sword | 1 | Common | Deal 8 damage. |
| 5 | **Hançer** | Dagger | 0 | Uncommon | Deal 4 damage. Exhaust. |
| 6 | **Gürz** | Mace | 2 | Common | Deal 14 damage. |
| 7 | **Tüfek Atışı** | Musket Shot | 2 | Rare | Deal 22 damage. Exhaust. |
| 8 | **Yay Darbesi** | Bow Strike | 1 | Uncommon | Deal 6 damage. Draw 1. |
| 9 | **Balta** | Axe | 2 | Uncommon | Deal 12 damage to target, 3 damage to all others. |
| 10 | **Zülfikar** | The Split-Sword | 3 | Rare | Deal 30 damage. Apply 3 Vulnerable. |

### 8.2 Defenses (6)

| # | Name | Subtitle | Cost | Rarity | Effect |
|---:|---|---|---:|---|---|
| 11 | **Kalkan** | Shield | 1 | Common | Gain 5 Block. *(Starter.)* |
| 12 | **Zırh** | Armor | 1 | Common | Gain 8 Block. |
| 13 | **Kale Duvarı** | Fortress Wall | 2 | Uncommon | Gain 15 Block. |
| 14 | **Çelik Miğfer** | Steel Helm | 1 | Uncommon | Gain 6 Block. Gain 2 Armor. |
| 15 | **Geri Çekil** | Retreat | 0 | Common | Gain 4 Block. Draw 1. |
| 16 | **Siper** | Trench | 1 | Rare | Gain 3 Block per card in your hand. |

### 8.3 Skills (6)

| # | Name | Subtitle | Cost | Rarity | Effect |
|---:|---|---|---:|---|---|
| 17 | **Haykırış** | War Cry | 1 | Common | Draw 2. *(Starter.)* |
| 18 | **Talim** | Drill | 1 | Uncommon | Gain 2 Güç this turn. Exhaust. |
| 19 | **Rüştiye** | Cadet School | 2 | Rare | Upgrade a random card in your hand for this combat. |
| 20 | **İmam Duası** | Imam's Prayer | 1 | Uncommon | Heal 8 HP. |
| 21 | **Ganimet** | Looting | 1 | Common | Draw 3. Discard 1. |
| 22 | **Sancak** | Raise the Banner | 2 | Rare | Double your Block next turn. |

### 8.4 Powers (3)

| # | Name | Subtitle | Cost | Rarity | Effect |
|---:|---|---|---:|---|---|
| 23 | **Ocak Ruhu** | Spirit of the Hearth | 1 | Uncommon | At end of each turn, gain 2 Block. |
| 24 | **Kan Vergisi** | Blood Tax | 2 | Rare | Whenever an enemy dies, gain 1 Güç next turn. |
| 25 | **Disiplin** | Janissary Discipline | 2 | Uncommon | All attacks deal +2 damage. |

### 8.5 Upgrades (single tier, `+` suffix)

Every non-starter card has an upgraded form. Examples:

- **Ok+:** Deal 9 damage (was 6).
- **Kalkan+:** Gain 8 Block (was 5).
- **Gürz+:** Deal 18 damage (was 14).
- **İmam Duası+:** Heal 12 (was 8).
- **Ocak Ruhu+:** Gain 3 Block at end of turn (was 2).

Upgrades are obtained at Rest nodes (pick one card to upgrade) or from specific events. Modeled as a boolean `upgraded: Bool` on `Card` plus a computed `effects` property that branches on upgrade state — mirrors how SLAB handles card variants.

---

## 9. Relics — Sancak (Banners)

8 relics for MVP. All lore-faithful. Obtained from: elite kills (guaranteed), bosses (guaranteed), events (chance), shops (rare).

| # | Name | Subtitle | Rarity | Effect |
|---:|---|---|---|---|
| 1 | **Beyaz Sancak** | White Banner of the Ocak | Starter | Begin each combat with +1 Güç on turn 1. *(Given on run start.)* |
| 2 | **Tuğ** | Horsetail Standard | Common | Draw 1 additional card each turn. |
| 3 | **Kazan** | The Cauldron | Uncommon | Fully heal after every 3rd combat. |
| 4 | **Keçe** | Janissary Felt Hat | Common | Begin each combat with 5 Block. |
| 5 | **İmam Tesbihi** | Prayer Beads | Uncommon | Heal 2 HP at the start of each turn. |
| 6 | **Tuğra** | Sultan's Seal | Rare | The first card you play each combat costs 0. |
| 7 | **Akçe Kesesi** | Coin Purse | Common | Earn 50% more Akçe from combat. |
| 8 | **Yemin** | The Janissary Oath | Rare | If you would die, heal to 30 HP instead. Once per run. |

**Key relic: Kazan lore hook.** The Janissaries famously overturned the cauldron as the signal of mutiny. Post-MVP: if the player reaches 0 HP while holding Kazan, the cauldron flips and the run ends in revolt against the Sultan — alt-ending narrative hook for v2. Not implemented in MVP but the relic data shape reserves the hook.

Implementation pattern: each relic exposes event hooks (`onCombatStart`, `onTurnStart`, `onEnemyDeath`, `onFatalDamage`) resolved by a `RelicResolver` during combat flow. Hooks are pure functions over `CombatState`. Matches SLAB's `Relic` + `RelicEffect` pattern already proven in `RelicEffectTests`.

---

## 10. Enemies — Full Bestiary

**Scaling note.** All numbers are for Act 1 baseline. For MVP's single-act 10-node structure, we use a gradual ramp: nodes 1–3 baseline, 4–6 `+15%` HP/damage, 7–9 `+30%`. Bosses are hand-tuned.

### 10.1 Regular enemies (8)

| # | Name | Subtitle | HP | Intents / behavior |
|---:|---|---|---:|---|
| 1 | **Eşkıya** | Bandit | 12 | Attack 6 / Attack 6 / Block 5. Simple rotation. |
| 2 | **Köylü Milis** | Peasant Militia | 18 | Attack 8 or Block 6 (50/50). |
| 3 | **Sırp Şövalye** | Serbian Knight | 30 | Attack 10 / Heavy Attack 16 (telegraphed 2 turns). Has 3 Armor. |
| 4 | **Macar Hüsar** | Hungarian Hussar | 22 | Charge: Attack 5 turn 1, 14 turn 2. Resets. |
| 5 | **Haçlı Piyadesi** | Crusader Footman | 32 | Attack 9 + Block 6 same turn. |
| 6 | **Kızılbaş Süvari** | Qizilbash Cavalry | 26 | Multi-hit: Attack 3×3 or Attack 5×2. |
| 7 | **Wallach Korucusu** | Wallachian Ranger | 20 | Ranged Attack 7 + Apply 2 Weak. |
| 8 | **Akkoyunlu Okçusu** | Akkoyunlu Archer | 18 | Attack 6 or Attack 4 + Vulnerable 1. |

### 10.2 Elites (2)

| # | Name | Subtitle | HP | Intents / behavior |
|---:|---|---|---:|---|
| 9 | **Hospitalier Şövalyesi** | Knight Hospitaller | 65 | Attack 14 / Block 12 + Attack 8 / Counter-Stance (next attack against it reflects 8). |
| 10 | **Venedik Arkebüzcüsü** | Venetian Arquebusier | 55 | Turn 1: Reload (Block 20). Turn 2: Attack 24. Loop. |

### 10.3 Bosses (2 — one mid-run mini-boss, one final)

| # | Name | Subtitle | HP | Phases |
|---:|---|---|---:|---|
| 11 | **Konstantinos XI** | Last Emperor of Byzantium | 140 | **Mini-boss · Node 7 (Constantinople).** P1 (100→50%): Attack 12 / Block 15 / Summon Varangian Guard (18 HP, Atk 10). P2 (50→0%): Attack 18 / Wall of Theodosius (Block 25) / Final Charge (3-turn telegraph, 40 dmg). |
| 12 | **Karl V'in Muhafızı** | Guard of Charles V | 220 | **Final boss · Node 10 (Vienna).** P1: Pike formation — 3 pikes, Attack 8 each. P2 (66% HP): Summons 2 Landsknecht (25 HP, Atk 12). P3 (33% HP): Imperial Volley — 4 Vulnerable + Attack 35 on telegraph. |

### 10.4 Intent telegraph icons

- **⚔ + number** — incoming attack + damage
- **🛡 + number** — incoming block
- **✴** — debuff incoming
- **❓** — unknown (used rarely, for flavor / boss P1 reveals)
- **⏳** — charging (multi-turn attack, shows countdown)

SF Symbol equivalents: `sword.fill` (custom), `shield.fill`, `sparkles`, `questionmark.circle.fill`, `hourglass`. Custom glyphs replace SF Symbols at the art pass.

---

## 11. Campaign Path — 10 Nodes, Fully Specified

Linear for MVP. Map renders as a stylized path across Anatolia → Balkans → Central Europe. Each node is tappable once unlocked.

| # | Name | Year | Type | Content |
|---:|---|---:|---|---|
| 1 | **Bursa** | 1326 | Combat (Tutorial) | 1× Eşkıya. Overlays teach play, block, end turn. Reward: card pick from 3. |
| 2 | **Edirne Yolu** | — | Shop *(Kapalıçarşı)* | 3 cards for sale (10/25/50 Akçe). 1 relic for 75 Akçe. 1 card-removal service (50 Akçe). Player may have 0 Akçe on first run — intentional; the shop teaches pricing. |
| 3 | **Kosovo** | 1389 | Combat | 2× Sırp Şövalye. Heavy reward: card pick + 20 Akçe. |
| 4 | **Niğbolu** (Nikopolis) | 1396 | Elite | 1× Hospitalier Şövalyesi. Reward: card pick + 30 Akçe + guaranteed relic. |
| 5 | **Varna** | 1444 | Combat | 1× Haçlı Piyadesi + 2× Macar Hüsar. Reward: card pick + 25 Akçe. |
| 6 | **Kervansaray** | — | Rest | Choose: Heal 30 HP / Upgrade one card / Remove one card from deck. |
| 7 | **Konstantiniyye** (Constantinople) | 1453 | Mini-Boss | Konstantinos XI. Reward: rare-weighted card pick + 50 Akçe + guaranteed relic. |
| 8 | **Çaldıran** (Chaldiran) | 1514 | Event **or** Combat (random) | Event: *Dervish's Blessing* — lose 10 HP, gain a random Rare card. **Or** combat: 3× Kızılbaş Süvari. |
| 9 | **Mohaç** (Mohács) | 1526 | Elite | 1× Venedik Arkebüzcüsü + 2× Macar Hüsar. Reward: card pick + 40 Akçe + guaranteed relic. |
| 10 | **Viyana** (Vienna) | 1529 | Final Boss | Karl V'in Muhafızı. Run ends on victory or defeat. |

**Node flow note.** Node 2 (Shop) appears before Node 3's hard fight intentionally — players should feel "save or spend?" tension early. Node 6 (Rest) sits right before the mini-boss. These placements are tuned; don't randomize them for MVP.

---

## 12. Non-Combat Systems

### 12.1 Rest node *(Kervansaray)*

Three choices (pick one):

- **Dinlen** (Rest) — Heal 30 HP.
- **Ustalaş** (Master a card) — Upgrade one card in your deck permanently.
- **Unut** (Forget) — Remove one card from your deck permanently. *(Great for removing starter Oks late-game.)*

### 12.2 Shop node *(Kapalıçarşı)*

- 3 randomly-drawn cards priced 10 / 25 / 50 Akçe (tied to rarity).
- 1 randomly-drawn relic priced 75 Akçe.
- Card-removal service: 50 Akçe, price increases by 25 per use in the run.

### 12.3 Event templates (4, randomly selected for event nodes)

1. **The Dervish's Blessing.** *"A wandering dervish offers to bless your standard."*
   - Accept: Lose 10 HP, gain a random Rare card.
   - Refuse: `+15 Akçe` from a grateful merchant nearby.
2. **The Bazaar Cheat.** *"A merchant swears this ruby is real."*
   - Buy (30 Akçe): 50% chance Common relic, 50% nothing.
   - Walk away: nothing.
3. **The Ağa's Bet.** *"A rival Ağa challenges you to a game of dice."*
   - Wager a card: lose 1 random card from deck **or** gain a chosen Uncommon card (50/50).
   - Walk away: nothing.
4. **The Sultan's Messenger.** *"A rider from the Porte demands 20 Akçe tribute."*
   - Pay: `+1 max HP` permanently.
   - Refuse: `-5 HP` (morale blow), nothing gained.

Event node outcomes seed from the run's `RandomNumberGenerator` so replaying the same seed produces the same event outcomes — important for debugging and future daily-challenge mode.

---

## 13. Meta-progression (MVP-lite)

At the end of a run (win or lose), the player earns **Şöhret**:

- **1** per node cleared
- **5** for defeating the mini-boss
- **20** for defeating the final boss
- **5** for dying at the mini-boss or later (consolation)

For MVP, Şöhret is displayed on the main menu and unlocks **cosmetic variants of the starter banner** at fixed thresholds. The real meta-progression tree — unlocking cards, starting relics, archetypes — is v2.

Persistence: OCAK's `OcakMetaStore` follows SLAB's `MetaStore` pattern 1:1 — `@Observable`, `UserDefaults` + `Codable` JSON, sentinel-key validation, unlock sequence arrays. Keys are namespaced `ocak.*` to avoid collision if OCAK ever ships in the same app as SLAB.

---

## 14. UI Screens & Flows

Screens needed for MVP:

1. **Main Menu** — *Yeni Sefer* (New Run), *Devam* (Continue), *Galeri* (Card Gallery — post-run reward view), *Ayarlar* (Settings).
2. **Run Start** — pick Ağa name (prefilled with a random historical Turkish name), see starting deck, see starting relic (Beyaz Sancak), *Başla* button.
3. **Campaign Map** — 10-node path, current node highlighted, completed nodes dimmed (`mutedStone`), next node pulsing.
4. **Combat Screen** — enemy(s) top, player portrait + HP + block bottom-left, hand bottom-center, draw/discard piles bottom-corners, end-turn button bottom-right.
5. **Reward Screen** — 3 cards face-up, player picks one or skips; then Akçe / relic callout.
6. **Shop Screen** — horizontal shelves of cards + a relic + "remove a card" button.
7. **Rest Screen** — three chunky neobrutalist buttons.
8. **Event Screen** — flavor text, 2–3 choice buttons.
9. **Game Over / Victory** — run summary (nodes cleared, Şöhret earned, notable cards, final relic count), *Ana Menü* button.

**Input (iOS).** Touch-first. Tap to play cards; drag to play with target is acceptable for later polish but not required for MVP — a single-tap card + target-tap pattern is simpler. No hotkeys, no pointer-specific UI. On iPad, layout uses wider hand spread and larger reward card previews; same interaction model.

**Haptics.** Reuse SLAB's haptic pattern: `.light` on UI tap, `.medium` on card play / damage-taken, `.heavy` on enemy death / boss phase change / victory. Wrap `UIImpactFeedbackGenerator` in a `Haptics` helper as SLAB does.

---

## 15. Technical Architecture

OCAK is a **new iOS app target** sharing design DNA with SLAB but living in its own Xcode project. We fork selected files from SLAB rather than depending on SLAB as a library — the code is small and forking avoids versioning headaches for two divergent games.

### 15.1 What we reuse from SLAB (direct fork)

| SLAB file / concept | OCAK reuse | Notes |
|---|---|---|
| `Theme.swift` — `Palette`, `neoBlock()`, `NeoButtonStyle` | **Direct fork**, extended | Add OCAK palette cases; shadow offsets are tuned identically. |
| `Card` struct + `CardKind` / `CardColor` enums pattern | **Pattern only** | OCAK's `Card` has cost/effect/rarity; nothing transfers at the data level, but the `struct: Identifiable, Equatable, Sendable` discipline does. |
| `GameMechanics` — static pure functions | **Pattern** | OCAK's `CombatMechanics` mirrors it — static methods, no state, pure resolution. Easy to test. |
| `@Observable` `ClassicGameManager` / `CampaignGameManager` pattern | **Direct pattern** | OCAK's `RunManager` holds `phase: OcakPhase`, `player`, `currentNode`, `combatState?`. Views bind via `@Bindable`. |
| `GamePhase` enum as state machine | **Direct pattern** | OCAK's `OcakPhase` is the roguelike flow: `.title → .runStart → .map → .combat(state) → .reward(kind) → .rest / .shop / .event → .gameOver / .victory`. |
| `PassGateView` pattern | **Not reused** | Pass-and-play is SLAB-specific. |
| `GameTimer` view | **Optional** | Not needed for MVP (no turn timer). Available if daily-challenge mode wants it. |
| `DraftView` swipe gesture | **Not reused in MVP** | Could return for post-MVP "ikili seçim" (binary card-choice events). |
| `MetaStore.swift` — `@Observable` + `UserDefaults` + `Codable` + sentinel validation | **Direct fork** as `OcakMetaStore` | Keys re-namespaced `ocak.*`. |
| `NeoButtonStyle` + `effectBanner` transient UI pattern | **Direct fork** | The chunky button with pressed-down shadow animation is the same. |
| Apple `Testing` framework + `@Test` macro style | **Direct pattern** | OCAK's combat resolver has the same testability characteristics as `GameMechanics`. |
| Zero external dependencies policy | **Hard rule** | Same as SLAB. No SPM packages. |

### 15.2 What we build new for OCAK

- **Energy (Güç) system** — cost gating on card plays, per-turn refill, relic-sourced bonuses.
- **Enemy intent system** — telegraph icon + number, intent pre-rolling (next N intents visible in debug), per-enemy behavior trees.
- **Block / Armor mechanics** — Block decays at start of turn, Armor persists and decays 1/turn.
- **Status effects** — `StatusEffect` struct with `kind` (Burn/Weak/Vulnerable/Strength) and `stacks`; `StatusResolver` for application, ticking, and decay.
- **Campaign map / node graph** — modeled as a graph even though MVP is linear. `MapNode` has `nextNodeIds: [NodeID]` so branching is a data change, not a code change.
- **Reward flow** — card pick (3 from rarity-weighted pool), Akçe payout, optional relic drop.
- **Relic hook system** — event-driven resolver firing `onCombatStart`, `onTurnStart`, `onTurnEnd`, `onEnemyDeath`, `onFatalDamage`. Extensible.
- **Rest / Shop / Event implementations** — each a small `@Observable` screen state with its own choice model.
- **Run state persistence** — `RunState` is `Codable`; serialized to `UserDefaults` on every node transition. Resume-on-launch from main menu's `Devam` button.
- **Card upgrade flow** — Rest-node selector, event-granted upgrades, in-combat `Rüştiye` temporary upgrades.

### 15.3 Suggested stack

- **Swift 5.0**, **iOS 18.0+** (matches SLAB).
- **SwiftUI** for all UI.
- **`@Observable`** (Swift Observation framework) for state.
- **Apple `Testing` framework** (`@Test`, `#expect`) for unit tests — matches SLAB.
- **No SPM dependencies.** Fonts bundled as TTF resources. Art as asset-catalog image sets (PDF-backed SVG).
- Xcode 16+.

### 15.4 Core data shapes (Swift)

```swift
// MARK: - Cards

enum CardType: String, Codable { case attack, defense, skill, power }
enum Rarity: String, Codable { case starter, common, uncommon, rare }
enum Archetype: String, Codable { case solak /* silahdar, sekban, bostanci in post-MVP */ }

struct Card: Identifiable, Equatable, Sendable, Codable {
    let id: UUID
    let catalogId: String         // "ok", "kalkan", "zulfikar"... stable across runs
    let name: String              // "Ok"
    let subtitle: String          // "Arrow"
    let type: CardType
    let cost: Int                 // -1 for X cost (post-MVP)
    let rarity: Rarity
    let archetype: Archetype
    let exhausts: Bool
    var upgraded: Bool
    // Effects are resolved by CardCatalog.effects(for:) — not stored inline,
    // so upgrade state can branch effects without duplicating the list.
}

// MARK: - Player

struct PlayerState: Codable {
    var hp: Int
    var maxHp: Int
    var block: Int
    var armor: Int
    var gucThisTurn: Int
    var gucMax: Int
    var statuses: [StatusEffect]
    var akce: Int
}

// MARK: - Enemies

enum IntentKind: Equatable, Codable {
    case attack(damage: Int, hits: Int)
    case block(amount: Int)
    case buff(status: StatusKind, stacks: Int)
    case debuff(status: StatusKind, stacks: Int)
    case charging(remaining: Int, next: Box<IntentKind>)
    case summon(enemyCatalogId: String)
    case unknown
}

struct Enemy: Identifiable, Equatable, Codable {
    let id: UUID
    let catalogId: String
    var hp: Int
    var maxHp: Int
    var block: Int
    var armor: Int
    var statuses: [StatusEffect]
    var intentQueue: [IntentKind]   // pre-rolled next N
}

// MARK: - Status effects

enum StatusKind: String, Codable {
    case burn, weak, vulnerable, strength
}

struct StatusEffect: Equatable, Codable {
    var kind: StatusKind
    var stacks: Int
}

// MARK: - Relics

enum RelicHookEvent {
    case combatStart
    case turnStart
    case turnEnd
    case enemyDeath(Enemy)
    case fatalDamage(incoming: Int)
    case cardPlayed(Card)
    case combatEnd(victory: Bool)
}

struct Relic: Identifiable, Equatable, Codable {
    let id: UUID
    let catalogId: String       // "beyaz_sancak", "kazan", "tugra"...
    let name: String
    let subtitle: String
    let rarity: Rarity
    // Effects resolved by RelicCatalog.resolve(catalogId:event:state:) — keeps
    // Relic Codable-friendly and relocates behavior to pure functions.
}

// MARK: - Map

typealias NodeID = String

enum NodeType: Codable, Equatable {
    case combat(enemyGroupId: String)
    case elite(enemyGroupId: String)
    case miniBoss(enemyGroupId: String)
    case finalBoss(enemyGroupId: String)
    case rest
    case shop
    case event
}

struct MapNode: Identifiable, Codable, Equatable {
    let id: NodeID
    let name: String            // "Bursa"
    let year: Int?              // 1326, nil for non-historical nodes
    let type: NodeType
    let nextNodeIds: [NodeID]   // linear for MVP: [next]; branching for v2
}

// MARK: - Run

struct CombatState: Codable {
    var enemies: [Enemy]
    var drawPile: [Card]
    var hand: [Card]
    var discardPile: [Card]
    var exhaustPile: [Card]
    var turn: Int
    var playerTurn: Bool
}

enum OcakPhase: Codable, Equatable {
    case title
    case runStart
    case map
    case combat
    case reward(kind: RewardKind)
    case rest
    case shop
    case event(templateId: String)
    case gameOver
    case victory
}

@Observable
final class RunManager {
    var phase: OcakPhase = .title
    var player: PlayerState
    var deck: [Card]                  // master deck, all cards owned
    var relics: [Relic]
    var currentNodeId: NodeID
    var mapNodes: [MapNode]
    var combatState: CombatState?
    var rngSeed: UInt64               // for reproducible events
    // ... plus helpers: save(), restore(), advance(), etc.
}
```

### 15.5 File layout (proposed)

```
ocak/
├── ios/
│   └── OCAK.xcodeproj
│       └── OCAK/
│           ├── App/
│           │   ├── OCAKApp.swift
│           │   └── AppRoute.swift           (matches SLAB's AppRoute pattern)
│           ├── Theme/
│           │   ├── Palette.swift
│           │   ├── Modifiers.swift          (neoBlock, shadows)
│           │   ├── Typography.swift
│           │   └── ButtonStyles.swift
│           ├── Model/
│           │   ├── Card.swift
│           │   ├── Enemy.swift
│           │   ├── Relic.swift
│           │   ├── Map.swift
│           │   ├── PlayerState.swift
│           │   └── Phase.swift              (OcakPhase)
│           ├── Catalog/
│           │   ├── CardCatalog.swift        (25 cards + upgrade variants)
│           │   ├── EnemyCatalog.swift       (12 enemies + groups)
│           │   ├── RelicCatalog.swift       (8 relics + hook logic)
│           │   └── MapCatalog.swift         (10-node linear map)
│           ├── Engine/
│           │   ├── RunManager.swift
│           │   ├── CombatMechanics.swift    (pure static functions)
│           │   ├── StatusResolver.swift
│           │   └── IntentResolver.swift
│           ├── Persistence/
│           │   └── OcakMetaStore.swift
│           ├── Views/
│           │   ├── MainMenu/
│           │   ├── Map/
│           │   ├── Combat/
│           │   ├── Reward/
│           │   ├── Shop/
│           │   ├── Rest/
│           │   ├── Event/
│           │   └── Common/
│           │       └── OcakCardView.swift
│           └── Resources/
│               ├── Fonts/                   (TTFs)
│               └── Assets.xcassets
└── OCAKTests/
    ├── CombatMechanicsTests.swift
    ├── StatusResolverTests.swift
    ├── IntentResolverTests.swift
    ├── RelicCatalogTests.swift
    ├── CardCatalogTests.swift
    ├── MapCatalogTests.swift
    ├── RunManagerTests.swift
    └── OcakMetaStoreTests.swift
```

### 15.6 State machine (authoritative)

```
                   ┌─────────┐
                   │ .title  │
                   └────┬────┘
                        │ tap "Yeni Sefer"
                        ▼
                   ┌─────────┐
                   │.runStart│  pick name → save run
                   └────┬────┘
                        │
                        ▼
             ┌──────► ┌───────┐ ◄────────────┐
             │        │ .map  │              │
             │        └───┬───┘              │
             │            │ tap node         │
             │            ▼                  │
             │   ┌────────┴────────┐         │
             │   │                 │         │
             │ combat/elite/     rest/     event
             │ boss              shop
             │   │                 │         │
             │   ▼                 ▼         ▼
             │ .combat          .rest /    .event
             │   │              .shop        │
             │   │ victory        │          │ resolve
             │   │                │ resolve  │
             │   ▼                ▼          │
             │ .reward ───────────┴──────────┘
             │ (card+gold+relic?)
             │   │
             └───┘  node advances; back to .map
                   │
                   ▼ final boss defeated
               .victory ──▶ Şöhret payout ──▶ .title

          (at any point, HP ≤ 0 in combat) ──▶ .gameOver ──▶ Şöhret ──▶ .title
```

---

## 16. Testing & Quality

Mirror SLAB's testing discipline: **pure logic is thoroughly unit-tested; views are not**.

| Layer | Coverage target |
|---|---|
| `CombatMechanics` | 100% of public functions. Attack resolution, block, armor, status application, card effects. |
| `StatusResolver` | All status kinds, edge cases (Burn at 0 HP, Vulnerable + Weak stacking). |
| `IntentResolver` | Each enemy's intent rotation. |
| `RelicCatalog` | Each of 8 relics, each hook event. |
| `CardCatalog` | All 25 cards + 24 upgraded variants produce correct effect descriptors. |
| `MapCatalog` | 10-node linear path, reward tables, event template pool. |
| `RunManager` | Phase transitions, save/restore round-trip, victory/defeat detection. |
| `OcakMetaStore` | Şöhret accrual, unlock sequence, sentinel validation. |

Run completion test: an integration test that drives a synthetic `RunManager` through all 10 nodes, making deterministic choices, asserting no crashes and a valid end state. Seed-locked for reproducibility.

---

## 17. Asset List

**SVG illustrations needed for MVP**

- 25 card illustrations
- 12 enemy portraits
- 8 relic icons
- 10 map-node icons (stylized city/battlefield marks)
- 1 player Ağa portrait (reused across runs for MVP; customization v2)
- 1 map background (Anatolia → Vienna, stylized, flat)
- UI icons: Güç (flame), Can (heart/shield), Akçe (coin), Şöhret (star), 4 card-type glyphs

**Total: ~57 SVGs.** Budget estimate: `$15–25/icon × 57 ≈ $900–1,400`. Alpha ships with SF Symbols placeholders — reskinned crimson/black.

**Fonts** (Google Fonts, free):

- Rampart One (display)
- Space Grotesk (UI)
- Archivo Black (numbers, card names)
- Amiri (Ottoman flourish, sparingly)

**SFX** (8, from Freesound + low-pass filter):

- Card draw (paper snap)
- Card play (hard thud)
- Damage taken (wooden crack)
- Block applied (metallic clink)
- Enemy death (short drum hit)
- Victory (short brass fanfare — mehter sample)
- Defeat (single low drum)
- UI button (bass click)

Audio layer: wrap `AVAudioPlayer` (or `AVAudioEngine` for overlap) in a tiny `Sfx` helper. SLAB does not currently have an audio layer, so this is a greenfield file.

---

## 18. Build Milestones (6-week solo plan)

Mirrors SLAB's phase-based GSD workflow. Each phase produces a shippable build; each phase has exit criteria in `REQUIREMENTS.md`.

**Phase 1 — Foundation (Week 1)**
- Scaffold `OCAK.xcodeproj`. Fork `Theme.swift`, `MetaStore.swift` pattern into OCAK. Palette extension, fonts registered.
- Core data types: `Card`, `Enemy`, `Relic`, `MapNode`, `OcakPhase`, `RunState`. Codable round-trip tests.
- `OcakCardView` rendering a single card end-to-end. *The feel of the card must be right before anything else.*
- Exit criteria: `OcakCardView` renders all 25 cards from fixture data; `CardCatalogTests` passes.

**Phase 2 — Combat MVP (Week 2)**
- `RunManager` + `OcakPhase` state machine (title → runStart → map → combat stubs).
- `CombatMechanics`: energy, play-a-card, draw/discard, victory/defeat.
- One enemy (Eşkıya) with one intent. HP / Block / Güç working.
- `IntentResolver` v1, enemy phase, intent telegraphs.
- Exit criteria: beat Eşkıya end-to-end; `CombatMechanicsTests` passes.

**Phase 3 — Content pass 1 (Week 3)**
- All 25 cards implemented in `CardCatalog`.
- All 8 regular enemies + 2 elites implemented in `EnemyCatalog`.
- `StatusResolver`: Burn, Weak, Vulnerable, Strength.
- Enemy intent telegraph UI polished.
- Exit criteria: all card / enemy / status tests passing; ad-hoc combat against each enemy works.

**Phase 4 — Map & progression (Week 4)**
- Campaign map screen with 10 nodes (linear).
- Reward screen (card pick from 3).
- Rest and Shop nodes with full UI.
- Event nodes + 4 event templates.
- All 8 relics with hook resolution.
- `RunState` Codable persistence + "Devam" on main menu.
- Exit criteria: play from Bursa to node 9 without crashing; `RelicCatalogTests` passes; save/restore round-trip test passes.

**Phase 5 — Bosses + polish (Week 5)**
- Konstantinos XI (mini-boss, multi-phase).
- Karl V'in Muhafızı (final boss, 3 phases + summons).
- Full art pass (replace SF Symbol placeholders with commissioned SVGs).
- 8 SFX wired in.
- Damage shake, card play animations, map transitions.
- Exit criteria: complete a full Bursa → Vienna run, win or lose.

**Phase 6 — Playtesting & balance (Week 6)**
- 20+ end-to-end runs by the developer.
- Spreadsheet-driven number balance pass.
- Bug fixes.
- Game over screen, Şöhret display, run summary.
- Exit criteria: TestFlight build ready.

**Ship.**

---

## 19. Success Metrics

For an indie iOS MVP, signal matters more than aggregate numbers. Watch for:

- **Run completion rate** (reach Vienna) **> 25%** — difficulty is tuned.
- **Median run length 25–40 min** — pacing is right.
- **Second-run rate after win or loss > 60%** — the loop hooks.
- **"More archetypes?" in feedback** — green light for v2.
- **Developer replay desire** — after shipping, do *you* want to start another run? That's the real metric.

No analytics in MVP. Metrics gathered via TestFlight survey and personal play logs.

---

## 20. Post-MVP Roadmap

Not for this build, but the architecture keeps the door open:

- **3 additional archetypes:** Silahdar (red, heavy infantry, strength/armor focus), Sekban (blue, musketeer, discard-synergy), Bostancı (purple, elite guard, retain-card focus). `Archetype` enum is already extensible.
- **Branching map** (3 paths per act, pick route). `MapNode.nextNodeIds: [NodeID]` is already a list.
- **Ascension levels** (1–20, each adds a modifier). `RunConfig` already envisioned as a variant-carrier à la SLAB's `GameConfig`.
- **Meta-tree** spending Şöhret — unlock cards, starting relics, new Ağas.
- **Daily challenge runs** with fixed seed. RNG is already seedable (`rngSeed: UInt64` on `RunManager`).
- **Original mehter-band music** — most underused video game music genre in existence.
- **Mutiny mechanic** using the Kazan relic — overturning the cauldron as an alt-ending.
- **Multiplayer draft mode** — shared card pool, divergent decks. Brings SLAB's `DraftView` back into play.
- **iCloud save**, **Game Center leaderboards**, **TestFlight A/B for balance**.

---

## Appendix A — Historical accuracy notes

- **Ranks:** Ağa (commander), Orta (regiment), Solak (archer bodyguard of the Sultan), Silahdar (weapons-bearer), Peyk (courier), Sekban (later musketeer corps), Bostancı (gardener/guard elite).
- All battle dates are historically accurate.
- The **Beyaz Sancak** (White Banner) was a genuine Janissary standard.
- The **Kazan-as-mutiny-signal** is historically documented and intentionally central to the relic design (v2 alt-ending hook).
- The 1529 Vienna siege is historically an Ottoman failure. In OCAK, the player wins it — this is an alternate-history flourish. Flavor text should nod to it: *"History will say you turned back. The orta knows what happened."*

## Appendix B — Naming conventions

- Turkish names are primary titles on cards, enemies, nodes.
- English subtitles below Turkish titles; English body text.
- UI labels: Turkish primary (e.g., *Dinlen*, *Ustalaş*, *Unut*), English secondary in smaller type or tooltip.
- No Arabic-script rendering for MVP (add in post-MVP Turkish localization pass).
- File names, code identifiers, and data-model fields are English ASCII (`Card`, `enemyCatalogId`, `akce`) — never Turkish. Only UI strings carry the Turkish.

## Appendix C — Open questions for later

Not blockers, but don't forget them:

1. **iPad hand layout** — does 10-card hand fit comfortably on iPhone SE's 4.7" width? Fallback to overlapped fan layout?
2. **VoiceOver support** — accessibility pass before ship. All cards must have `.accessibilityLabel` derived from name + subtitle + body text.
3. **Landscape iPad** — does the map look better horizontal? Probably yes. Phase 5 polish.
4. **Haptics on iPad** — iPads prior to 2024 lack Taptic; gracefully degrade.
5. **App Store category** — "Card Games" vs. "Role Playing"? Research closer to submission.

---

**End of PRD.** Hand to implementation.
