# Project Vision & Design Handoff: *The Black Bloom*
**Document Type:** Internal Design & Engineering White Sheet (v1.0)  
**Genre:** Co-op Tactical Dungeon Crawler / Extraction & Logistics RPG  
**Reference Touchstones:** *For Honor* (Directional Stance Combat), *Dark and Darker* (Oppressive Dark-Fantasy Atmosphere & Light Economy), *Payday* (Stealth "Casing" & Escalation), *Slay the Spire / FTL* (Branching Node Topology)

---

## 1. High-Concept & Elevator Pitch
*The Black Bloom* is a gritty, low-fantasy cooperative dungeon crawler that merges deliberate, directional melee combat with oppressive torch-lit exploration, stealth reconnaissance ("casing"), and expedition squad management. 

Players act as the **vanguard**—charting non-linear, branching node dungeons, negotiating with or sneaking past intelligent denizens, and engaging in high-stakes directional duels when stealth fails. Behind them, players manage a vulnerable **support crew** (**Porters, Guards, Engineers, and Scribes**) who fortify checkpoints, identify cursed relics, guard rest camps, and haul loot and supplies along exposed supply lines. Every hour spent underground burns light, escalates the dungeon's reactive **Tension** meter, and tests **Crew Morale**—forcing players to push their luck right up to the breaking point without triggering a collapse or mutiny.

---

## 2. Core Design Pillars
1. **Deliberate, Directional Combat:** Every swing, block, and parry carries weight. Survival depends on reading enemy stances, spacing, stamina/posture management, and respecting tight corridor geometry rather than button-mashing.
2. **Branching Nodes & Push-Your-Luck Checkpoints:** Dungeons are non-linear webs of diverging branches, elevation shifts, and dead ends. Players anchor checkpoints at key junctions to probe a branch, fall back, pivot elsewhere, or extract.
3. **Reactive Motif & Escalating Tension:** Each dungeon follows a thematic motif whose instability scales with depth and **Tension**. *The Black Bloom*—a dark, unnatural miasma—actively reacts to intrusion by warping room layouts, deploying deadlier traps, and driving out rational creatures in favor of bloodthirsty monsters.
4. **Casing, Parley & Beastcraft Over Pure Slaughter:** Combat is lethal and raises Tension. Scouting ("casing"), bribing/parleying with intelligent foes, intimidating patrols, or bonding with beasts/aberrations as a **Ranger** keeps Tension low and preserves squad resources.
5. **Tip-of-the-Spear Logistics & Morale Management:** Players clear paths and hold ground so their support crew can operate behind them—creating constant trade-offs around route garrisons, Porter pacing, cargo trust, haul splits, and crew morale.

---

## 3. Core Gameplay Loop & Node Topology

### 3.1 Non-Linear Node Map Structure
* **Divergent Junctions:** Inspired by *Slay the Spire* and *FTL*, each dungeon area is a discrete **Node**, but paths branch outward in multiple directions from central hubs rather than strictly moving forward.
* **Verticality & Dead Ends:** Nodes unpredictably shift elevation (floors going up and down) and terminate in high-risk dead ends, requiring squads to clear pockets and backtrack to anchor junctions.

```text
                [Node B1: Dead End / High-Risk Cache]
               /
[Entrance] --- [Node A: Junction / Checkpoint] --- [Node C: Elevation Shift] ---> [Deeper Depths]
               \
                [Node B2: Intelligent Encampment / Parley Opportunity]
```

### 3.2 The Expedition & Checkpoint Loop
1. **Preparation:** Assemble vanguard loadouts, hire support crew, pack provisions/light sources, and determine initial haul-split contracts.
2. **Vanguard Advance (Casing & Breach):** Scout ahead into unknown nodes to mark traps, patrols, and secret doors; resolve encounters via stealth, parley, or directional combat.
3. **Checkpoint Establishment:** At strategic or divergent nodes, pause to decide: **Extract with secured haul** or **Push Deeper**.
4. **Triage & Resource Allocation:** Spend building materials, assign crew garrisons, rest (guarded or self-watched), and run supply lines before pushing down a new branch.

### 3.3 Core Checkpoint Dilemmas
* **Fortify Now vs. Save Ahead:** Spend scarce building materials to lock down a multi-branch hub now, or hold them for a better defensive choke point deeper down?
* **Crew Size vs. Haul Split:** Bring more **Guards** to protect rest cycles and supply lines, or keep watch yourselves so the final haul is split among fewer mouths?
* **Cargo Trust (Porter vs. Player Pack):** Trust Porters with high-value relics and vital supplies—or only minor loot—while weighing down player packs with essentials?

---

## 4. Systems Specification

### 4.1 Directional Melee & Stance System (Combat)
* **Three-Guard Stance Triangle:** Combatants attack and defend across three angles (**Top**, **Left**, **Right**). Matching an incoming attack's angle blocks it; timing a heavy input just before impact executes a **Parry**, staggering the attacker for a riposte.
* **Stamina & Posture Economy:** Blocking drains stamina; taking hits while exhausted triggers a guard break. Heavy armor mitigates glancing blows, while light/agile builds rely on dodges and deflects.
* **Spatial & Environmental Constraints:** Tight corridors punish wide horizontal swings (causing weapon deflection off walls), favoring thrusting weapons (spears, rapiers) in hallways and cleaving weapons in open chambers. Friendly fire requires disciplined positioning.

### 4.2 Casing, Tension & *The Black Bloom*
* **Casing (Stealth Reconnaissance):** Entering a node undetected allows Rogues and scouts to map patrol paths, spot tripwires/noise traps, uncover secret doors, and identify ambush angles before initiating combat.
* **The Tension Meter:** A dynamic dungeon-wide threat gauge driven by player behavior and elapsed time:
  * **Lowers / Maintains Tension:** Sneaking past encounters, resolving threats via parley/tribute, intimidating foes into retreating cleanly.
  * **Raises Tension:** Triggering noise traps, fighting long drawn-out battles, leaving trails of corpses, and spending hours underground.
* **Escalation Effects:**
  * **Creature Behavior:** At low Tension, intelligent creatures are open to negotiation. As Tension rises, adrenaline spikes and *The Black Bloom* drives away rational creatures, leaving only bloodthirsty monsters immune to diplomacy.
  * **Environmental Distortion:** *The Black Bloom* actively alters room geometry/connections between nodes, arms deadlier traps, and increases ambush frequency.
  * **Reward Scaling:** Higher Tension directly increases loot rarity and value for squads capable of surviving the escalation.

### 4.3 Non-Combat Creature Interaction
* **Intelligent Creatures (Skill-Based):**
  * **Parley & Tribute:** Intelligent foes accept coin and strongly favor items already present in their own **loot table** as tribute in exchange for granting safe passage to both PCs and Porters.
  * **Intimidation:** Coercing enemies to flee avoids combat and clears the node before the dungeon reacts to an intrusion.
  * **Diplomacy & Recruitment:** Skilled diplomats can recruit creatures to guard Porters, attack rival monster groups elsewhere in the dungeon, or reveal traps and ambushes ahead.
* **Non-Intelligent Creatures & The Ranger:**
  * Beasts and monsters cannot be reasoned with verbally.
  * **Ranger Beast-Bonding:** Specialized Rangers can soothe and bond with beast-like creatures—notably including **aberrations**—expanding a roster of companions through heavy use of creature-specific **treats**.

---

## 5. Expedition Support Crew & Supply Line Logistics

### 5.1 Support Crew Roles
| Role | Primary Function | Operational Risk & Trade-Off |
| :--- | :--- | :--- |
| **Porters** | Ferry restock supplies forward from the entrance/caravan and haul loot out along cleared nodes. | Vulnerable on unguarded or warped routes; can be delayed, killed, trapped, or desert with loot if morale breaks. |
| **Guards** | Protect the vanguard during rest cycles, deter checkpoint raids, and secure/search supply lines. | Each hired Guard reduces the PCs' net cut of the expedition haul and consumes provisions. |
| **Engineers** | Spend building materials at checkpoints to erect barricades, doors, and traps—creating safe rally points. | Materials are finite; over-fortifying early nodes leaves deeper checkpoints exposed. |
| **Scribes** | Identify unknown scrolls, potions, trinkets, and artifacts; disenchant cursed items before they harm the party. | Non-combatants requiring protection; slow identification requires safe downtime at checkpoints. |

### 5.2 Hourly Supply Lines & Off-Screen Porter Simulation
* **Routing & Speed:** Porters travel the **shortest known path** through previously visited nodes between the dungeon entrance and the PCs' active node at a base rate of **1 node per hour**.
* **Pace Orders & ETA:** PCs can instruct Porters to move faster (e.g., running) and are immediately given an **Expected Return Time (ETA)**. Faster pacing lowers Porter awareness, increasing trap and ambush vulnerability.
* **Hourly Attrition:** Every hour elapsed in the dungeon burns light sources and rolls against increasing **Tension**.
* **Per-Node Risk Evaluation:** Each time a Porter enters a node during transit, the simulation calculates node risk based on:
  1. **Clearance Completeness:** Were all monsters and traps in the node cleared?
  2. **Adjacent / Secret Connections:** Do uncleared nodes or undiscovered **secret doors** connect into the transit node?
  3. **Tension Geometry Shifts:** Has *The Black Bloom* altered the node's layout since the PCs passed through?
* **Off-Screen Event Resolution:** If a node risk check triggers an event, the system resolves one of several outcomes:
  * **Delayed / Self-Resolved:** Encountered trouble, survived it, and arrives behind schedule.
  * **Lost or Stuck:** Disoriented by elevation shifts or layout changes.
  * **Trap Triggered:** Hit a trap the PCs missed during their pass.
  * **Killed in Transit:** Ambushed and slain; cargo/remains stay in that node unless recovered.
  * **Morale Desertion:** Bolted with the loot due to low morale (lost for the run, though the deserter may potentially be tracked down in town later).
* **Overdue Response Options:** When a Porter misses their ETA, players receive an alert and can **Wait**, **Dispatch Guards** to search, **Backtrack Personally**, or **Press On** and accept the potential loss (unrecovered items are permanently lost).

### 5.3 Crew Morale, Provisions & Charisma
* **Independent Metric:** Morale is tracked separately from dungeon Tension and governs crew loyalty and reliability.
* **Morale Drivers:**
  * *Positive:* Fair/generous pay, adequate food, strong Guard protection, victorious combat encounters.
  * *Negative:* Crew casualties, forced retreats, unpaid/underpaid shares, starvation, and high dungeon Tension.
* **Charisma & Breaking Points:** Party **Charisma** determines how hard and how far the crew will push themselves under stress. If pushed past their breaking point, crew members may **abandon the expedition** or **mutiny** and turn hostile at camp.

---

## 6. Technical & Design Priorities for Prototyping

### 6.1 Engineering & Systems Priorities
1. **Directional Melee Prototype:** Low-latency hit/parry/block detection across the 3-angle guard triangle, stamina/posture state machine, and wall-collision weapon deflection checks.
2. **Node Graph & Supply Line Simulator:** Graph data structure supporting branching paths, elevation tags, secret door edges, clearance states, and hourly tick resolution for Porter movement and event probability checks.
3. **Tension & Layout Mutation Hooks:** Tag-based modular room system allowing *The Black Bloom* to swap connectors, spawn traps, and alter encounter tables dynamically as Tension crosses thresholds.

### 6.2 Open Design Questions for Sprint 1
* **Pace Tiers:** Define exact speed multipliers and awareness penalties for Porter movement orders (e.g., *Cautious*, *Standard*, *Forced Run*).
* **Mutiny Resolution:** Determine exact thresholds and behaviors when low morale triggers a mutiny (e.g., stealing checkpoint stockpiles vs. direct combat ambush during rest).
* **Recruited Ally Scope:** Define duration and control rules for creatures recruited via Diplomacy or bonded via Ranger treats across node transitions.