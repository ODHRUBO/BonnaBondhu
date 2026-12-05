# BonnaBondhu — Flood Rescue Agent (Turbo Prolog 2.0)

> **NOTICE:** Educational simulation and decision-support prototype, **NOT** a real emergency rescue system.

**Author:** Omar Faruk (`ID: 23701071`, Department of CSE, 7th Semester)  
**Instructor:** Dr. Mohammad Shahadat Hossain (`AI Lab — PROLOG Project`)

**BonnaBondhu** ("Friend in Flood") is a Wumpus-World style knowledge-based rescue agent written in classic **Borland Turbo Prolog 2.0** ([`FLOOD.PRO`](FLOOD.PRO)) for DOS / DOSBox. The agent operates on an 8×8 flooded grid modeled after Bangladesh flood zones (Haor floodplain, Jamuna river bank, and coastal cyclone surge), inferring safe cells from local percepts, avoiding strong currents (`deep`) and broken structures (`collapsed`), planning shortest safe paths via IDDFS without `findall`, and rescuing stranded survivors (`child`, `elder`, `adult`) to flood shelters using a capacity-2 boat.

---

## Repository Structure

```text
BonnaBondhu/
├── FLOOD.PRO                          # Complete Turbo Prolog 2.0 source code (698 lines)
├── README.md                          # Project overview, architecture, rules, and Viva Q&A
├── docs/
│   ├── LIVE_DEMO.md                   # DOSBox / Turbo Prolog 2.0 step-by-step live walkthrough
│   └── images/                        # Architecture diagrams, 8x8 map, benchmarks & screenshots
├── presentation/
│   ├── BONNABONDHU_SLIDES.html        # Interactive 12-slide HTML deck (with 30s animated demo)
│   └── BONNABONDHU_SLIDES.pptx        # 12-slide PowerPoint presentation
└── submissions/                       # Separate AI Lab course deliverables (Items 1–8)
    ├── 01_Project_Title.{docx,pdf}
    ├── 02_Problem_Statement_Aims_Objectives.{docx,pdf}
    ├── 03_Project_Design.{docx,pdf}
    ├── 04_FLOOD.PRO
    ├── 05_Project_Report.{docx,pdf}
    ├── 06_Project_Poster.{docx,png,pdf}
    ├── 07_Presentation_Slides.{pptx,pdf}
    └── 08_Five_Minute_Presentation_Script.{docx,pdf}
```

![BonnaBondhu System Architecture](docs/images/architecture.png)

---

## 1. How to Compile and Run (Turbo Prolog 2.0 in DOSBox)

### Setup (Portable D-Drive or Workspace Mount)
1. Place [`FLOOD.PRO`](FLOOD.PRO) inside a working directory mounted in DOSBox (for example `D:\BONNA\FLOOD.PRO`, alongside Turbo Prolog in `D:\TPROLOG`).
2. Launch DOSBox and mount your drive/folder:
   ```text
   mount d d:\
   d:
   cd \BONNA
   \TPROLOG\PROLOG.EXE
   ```
   See [`docs/LIVE_DEMO.md`](docs/LIVE_DEMO.md) for annotated Turbo Prolog 2.0 screenshots.

### Option A: Run inside the Turbo Prolog 2.0 IDE
1. Start `PROLOG`.
2. Press **F3** (or select **Files → Load**) and enter `FLOOD.PRO`.
3. Press **Alt+C** (or **Compile → Compile to Memory**) to check for zero errors/warnings.
4. Press **Alt+R** (**Run**) — the `goal run.` section launches automatically.
5. Choose a scenario (`1` for MVP fixed map; `2`, `3`, `4` for V2 rising-water scenarios; `5` for V3 unreliable clues comparing **Cautious** vs **Fast**) and choose `[S]` (step-by-step) or `[A]` (auto-run).

### Option B: Compile to Standalone DOS `.EXE`
1. In Turbo Prolog 2.0 IDE, select **Options → Compile → .EXE File**.
2. Press **Alt+C** to produce `FLOOD.EXE`.
3. Quit the IDE (**Alt+X**) and run `FLOOD.EXE` directly from the DOS prompt.
4. *Memory tip:* If Turbo Prolog reports a stack limit in deep search, open **Options → Miscellaneous → Stack size** and increase it (e.g., from `600` to `2000` paragraphs).

---

## 2. Architecture Explanation

`FLOOD.PRO` follows strict classic Turbo Prolog 2.0 section ordering (`domains` → `database` → `predicates` → `clauses` → `goal`) with strong static typing and zero `findall`/`bagof`/`setof`/`;`/`->` constructs.

### Layer 1: Knowledge Base & Dynamic World (`database`)
- **Hidden True World:** `terrain(X, Y, Type)` (`land`, `shallow`, `deep`, `collapsed`, `shelter`) and `survivor(X, Y, Type)` (`child`, `elder`, `adult`). Stored in `database` so V2 rising water (`assert`/`retract`) and survivor pickups can mutate them at runtime.
- **Agent Epistemic State:** `visited(X, Y)`, `safe_cell(X, Y)`, `hazard_cell(X, Y)`, `has_warning(X, Y)`, and `seen_survivor(X, Y, Type)` (`H` on the map).
- **Boat & Mission State:** `carrying(Slot, Type)` (`Slot` in `{1, 2}`), `boat_load(N)`, `rescued_count(Type, N)`, `step_count(S)`, `scen_mode(ScenId, FloodInterval)`, `flood_tick(T)`, and `flood_plan(ScenId, Tick, X, Y)`.

### Layer 2: Percepts & Logical Inference (Rules 1–3)
At every cell `(X, Y)` via `sense_and_infer/2`:
1. **Percept Extraction (`get_percepts/5`):** Checks 4 orthogonal neighbours (`nbr/4`) for `deep` (`current_sound`), `collapsed` (`debris`), and `survivor` (`help_call`).
2. **Rule 1 (`ensure_visited`, `ensure_safe`):** Any visited cell is marked safe.
3. **Rule 2 (`apply_percept_rules/4`):** If `current_sound = no` and `debris = no`, all in-bounds orthogonal neighbours are asserted into `safe_cell/2` and a `WHY: [Rule 2]` explanation is printed.
4. **Rule 3 (`scan_rule3/2`):** Scans all visited cells that have `has_warning(VX, VY)`. Using `count_unsafe_nbrs/5`, if **all but one** valid neighbour is in `safe_cell/2`, the remaining neighbour `(HX, HY)` is proven to be a hazard (`hazard_cell(HX, HY)`) and `WHY: [Rule 3]` is logged.

### Layer 3: Safe Path Planner (Rule 4 & Rule 5)
- `find_safe_path/6` implements **Depth-Limited Iterative-Deepening Search (IDDFS)** (`iddfs_loop/7` + `dfs_find/9`) from depth `MaxD = 1..64`.
- Only transitions into cells satisfying `safe_cell(NX, NY)` are allowed; `PathVis` (`cell_list`) prevents cycles on the current path, and `id_seen(X, Y, Depth)` (cleared per depth iteration via `retract`/`fail` loops) prunes redundant slower re-entries into the same cell so 8×8 search stays instant on DOS.
- `id_hit_limit(1)` stops IDDFS immediately when an iteration exhausts the entire reachable safe component without hitting `MaxD`.
- If no target is reachable (Rule 5), `mission_loop` fails cleanly into the final clause and prints `WHY: [Rule 5] No reachable unvisited safe cell -> no safe move.`

### Layer 4: Rescue & V2 Extensions (Rule 6, Rising Water, Triage, 3 Scenarios)
- **Triage & Boat Capacity 2 (`handle_pickup/2`, `handle_dropoff/2`):** On reaching survivors, `pick_best_type/3` picks `child` before `elder` before `adult` while `boat_load < 2`. Any leftover survivor at a full boat (`2/2`) is recorded in `seen_survivor/3` (`H`).
- **Move Priority (`choose_next_move/6`):**
  1. Boat full (`Load >= 2`) → IDDFS to nearest known `shelter`.
  2. Boat has space (`Load < 2`) and a `seen_survivor` exists → IDDFS in triage order (`seen_child` → `seen_elder` → `seen_adult`).
  3. Otherwise → IDDFS to nearest unvisited `safe_cell`.
  4. Exploration finished with `Load > 0` → IDDFS to nearest `shelter`.
  5. Otherwise → Rule 5 halt and print Mission Report.
- **V2 Rising Water (`maybe_rise_water/2`):** Every `N` steps (`S mod FloodInterval = 0`), reads `flood_plan(ScenId, Tick, WX, WY)` and updates `terrain/3` via `retract` + `assert` (`land -> shallow`, or `shallow -> deep`). When a cell surges to `deep`, `retract_safe_if_any` and `retract_visited_if_any` invalidate stale safety knowledge so the agent must re-verify routes rather than stepping into new deep water.
- **V3 Unreliable Clues (`clue/4`, `v3_strategy/1`, `run_v3_comparison`):** Option `5` loads four clues (`(5,1)` confirmed hazard, `(4,2)` false hazard rumour, `(7,2)` false survivor rumour on `collapsed`, `(5,3)` confirmed survivor) onto the V2 Haor scenario and runs it under both `cautious` and `fast` strategies, printing a side-by-side comparison table (`Survivors Rescued`, `Total Steps Taken`, `Hazards Proven`, `Rumours Acted On`, `Hazard Incidents`).

---

## 3. Turbo Prolog 2.0 Compatibility Verification & Benchmarks

Tested directly on **Borland Turbo Prolog 2.0** (`PROLOG.EXE` + `TLINK.EXE` in DOSBox 0.74-3): [`FLOOD.PRO`](FLOOD.PRO) (698 lines) compiled and linked cleanly to `FLOOD.EXE` (`76,643` bytes), and all five menu modes ran to completion (`0` crashes, `0` unprovoked hazard hits across all 280 strict steps in Options 1–4). Three real Turbo Prolog 2.0 issues were discovered and fixed during live testing:

1. **`code = 3000` compiler directive (`FLOOD.PRO`):**
   - The default Turbo Prolog 2.0 code array overflows with `Error 610: Code array too small` once V2/V3 clauses are added. Adding `code = 3000` before `domains` resolves it cleanly.
2. **Unbound `Path` passed to `find_safe_path/6` (`FLOOD.PRO`):**
   - Passing a partially instantiated `[_, p(NX, NY)|_]` directly into `find_safe_path` caused `dfs_find(..., [], 0, 0)` at `MaxD = 1` to fail head unification before `set_hit_limit` could run. Binding `Path` first and matching `Path = [_, p(NX, NY)|_]` afterward fixed multi-step IDDFS completely.
3. **Tail-call cuts (`!`) before recursive calls (`FLOOD.PRO`):**
   - `database` predicate queries leave backtrack frames unless cut. Without a `!` after `execute_step` in `mission_loop`, DOS stack overflow (`Message 1002: Stack overflow`) occurred at Step 21. Adding cuts before tail recursion eliminated stack growth across 96+ steps.
4. **Remaining environment notes:**
   - `<=` / `>=`, `mod`, `_` inside `retract(...)`, and `cell = p(integer, integer)` / `cell_list = cell*` are all verified working in Turbo Prolog 2.0.
   - If you expand the grid beyond 8×8 or run in IDE memory mode with tracing (`Alt+T`) enabled, you may need to raise **Options → Miscellaneous → Stack size**.

![Benchmarks Across All 5 DOSBox Modes](docs/images/summary_chart.png)

![V3 Unreliable Clues Comparison: Cautious vs Fast](docs/images/v3_chart.png)

---

## 4. Two Hand-Traced Test Scenarios with Expected Output

### Test Scenario 1: MVP — Haor Floodplain (Choice `1`, Fixed Water, `FloodInterval = 0`)

- **Setup:** Start at Base Shelter `(1,1)` with Boat `0/2`. Survivors at `(3,2)` [`elder`], `(5,3)` [`child` + `adult`], `(3,6)` [`child`], `(7,7)` [`adult`].
- **Expected Trace Highlights:**
  - **Step 0 (Base `(1,1)`):**
    ```text
    Percepts at (1,1): current_sound=no, debris=no, help_call=no
    WHY: [Rule 2] No warnings at (1,1) -> neighbour (2,1) proven SAFE.
    WHY: [Rule 2] No warnings at (1,1) -> neighbour (1,2) proven SAFE.
    WHY: [Rule 1] Base shelter (1,1) visited and proven safe.
    Boat: 0/2 (none) | Rescued: 0 [C:0 E:0 A:0]
    ```
  - **Step 3 (Move to `(4,1)`):**
    ```text
    === Step 3: Move to (4,1) ===
    Percepts at (4,1): current_sound=yes, debris=no, help_call=no
    WHY: [Rule 4] Moving along proven safe path to nearest unvisited safe cell.
    ```
    Agent does NOT enter `(5,1)` because `(4,1)` has `current_sound=yes`.
  - **Step 5 (Move to `(3,2)`):**
    ```text
    === Step 5: Move to (3,2) ===
    Percepts at (3,2): current_sound=no, debris=no, help_call=no
    WHY: [Rule 2] No warnings at (3,2) -> neighbour (4,2) proven SAFE.
    WHY: [Rule 2] No warnings at (3,2) -> neighbour (3,3) proven SAFE.
    WHY: [Rule 3] Warning at (4,1) & other neighbours safe -> (5,1) is HAZARD!
    WHY: [Rule 6] Picked up elder at (3,2) [children first, boat 1/2].
    ```
    Map shows `X` at `(5,1)`, `A` at `(3,2)`, `B` at `(1,1)`.
  - **Step 10 (Move to `(5,3)`):**
    `(5,3)` has both `child` and `adult`; boat already holds `elder` (`1/2`), so triage picks `child` first and marks `adult` as `H`:
    ```text
    === Step 10: Move to (5,3) ===
    WHY: [Rule 6] Picked up child at (5,3) [children first, boat 2/2].
      [TRIAGE WAIT] Boat full (2/2): adult at (5,3) marked 'H'.
    Boat: 2/2 (elder, child) | Rescued: 0 [C:0 E:0 A:0]
    ```
  - **Step 16 (Return to Shelter `(1,1)`):**
    ```text
    === Step 16: Move to (1,1) ===
      [DROP-OFF] elder safely delivered to shelter (1,1).
      [DROP-OFF] child safely delivered to shelter (1,1).
    WHY: [Rule 6] Reached shelter (1,1) -> dropped off 2 survivor(s).
    WHY: [Rule 6 + Rule 4] Boat full (2/2); returning via safe path to shelter.
    ```
    Map shows `H` still visible at `(5,3)`.
  - **Step 22 (Triage Return to `(5,3)`):**
    ```text
    === Step 22: Move to (5,3) ===
    WHY: [Rule 6] Picked up adult at (5,3) [children first, boat 1/2].
    WHY: [Rule 6 + Rule 4] Triage: heading to seen ADULT via safe path.
    ```
  - **Final Mission Report (after Step 96, Rule 5 halt):**
    ```text
    WHY: [Rule 5] No reachable unvisited safe cell -> no safe move.
    Survivors Rescued   : 5 (Children: 2, Elders: 1, Adults: 2)
    Total Steps Taken   : 96
    Safe Cells Mapped   : 41 / 64
    Hazards Proven (R3) : 6
    Risky Moves Avoided : 14 (Proven hazards + unverified warned cells)
    Unrescued Remaining : 0
    ```

### Test Scenario 2: V2 — Coastal Cyclone Surge (Choice `4`, Rising Water every 4 steps)

- **Setup:** Start at `(1,1)` with `FloodInterval = 4`. Survivors at `(4,2)` [`elder`], `(5,4)` [`child` + `adult`], `(3,5)` [`child`], `(5,7)` [`elder`].
- **Expected Trace Highlights:**
  - **Step 4 (`(5,1)`):** `[V2 WATER RISE] Cell (2,1) flooded: land -> shallow.` (Passable; agent continues).
  - **Step 8 (`(6,2)`):** `[V2 WATER RISE] Cell (2,2) surged: shallow -> deep (HAZARD!).` Boat has `elder` (`1/2`) from `(4,2)`; `(2,2)` is retracted from `safe_cell` and turns back to `.` until re-inferred!
  - **Step 12 (`(5,3)`):** `Percepts at (5,3): current_sound=no, debris=no, help_call=yes` (hearing the `child` and `adult` at `(5,4)`).
  - **Step 16 (`(5,1)` returning to shelter):** `[V2 WATER RISE] Cell (6,2) surged: shallow -> deep (HAZARD!).` Earlier at Step 13 (`(5,4)`), agent picked up `child` over `adult`, marking `(5,4)` as `H`, and now returns `2/2` (`elder, child`) safely along known-safe cells.
  - **Step 20 (`(1,1)`):** Drops off `elder` and `child` (`Rescued: 2`). By now `(2,2)` is re-proven `X` by Rule 3 from `(1,2)`/`(2,1)`/`(3,2)`.
  - **Final Mission Report (after Step 72, Rule 5 halt):**
    ```text
    WHY: [Rule 5] No reachable unvisited safe cell -> no safe move.
    Survivors Rescued   : 5 (Children: 2, Elders: 2, Adults: 1)
    Total Steps Taken   : 72
    Safe Cells Mapped   : 33 / 64
    Hazards Proven (R3) : 8
    Risky Moves Avoided : 16 (Proven hazards + unverified warned cells)
    Unrescued Remaining : 0
    ```

---

## 5. 10-Question Viva Q&A

1. **Q: Why is BonnaBondhu modeled after Wumpus World?**
   **A:** Like Wumpus World, the agent starts with partial observability, receives local 4-neighbour percepts (`current_sound`, `debris`, `help_call`), infers hidden hazards (`deep`, `collapsed`) using sound deductive rules, and never steps into unproven cells.
2. **Q: Why are `terrain/3` and `survivor/3` in the `database` section instead of static `clauses`?**
   **A:** In Turbo Prolog 2.0, only `database` predicates can be modified at runtime via `assert`/`retract`. Because survivors are picked up (`retract`) and V2 rising water converts `land -> shallow -> deep`, both must live in `database` and be populated by `load_scenario/1`.
3. **Q: Why does Turbo Prolog 2.0 forbid `findall` in this assignment, and how did you avoid it?**
   **A:** Classic Turbo Prolog 2.0 uses `findall` only as a non-standard/memory-heavy extension and encourages pure recursion or `assert`/`fail` collection. In `FLOOD.PRO`, Rule 3 scans the fixed 8×8 grid deterministically (`scan_rule3/2`), and pathfinding uses depth-limited IDDFS with `id_seen/3` facts cleared per depth iteration via `retract(id_seen(_,_,_)), fail.`
4. **Q: How does Rule 3 guarantee a cell is a hazard without guessing?**
   **A:** If a visited cell `(VX, VY)` has an active warning (`current_sound` or `debris`), at least one orthogonal neighbour must be a hazard. If every valid neighbour except one `(HX, HY)` is already proven in `safe_cell/2`, then by elimination `(HX, HY)` must be hazardous (`hazard_cell(HX, HY)`).
5. **Q: Why can't the agent always discover all 64 cells on the map?**
   **A:** Because conservative Wumpus-World reasoning refuses to step onto unprovable cells. If two unknown cells both neighbour a warned cell and no alternative un-warned route wraps around them, neither can be proven safe, so Rule 5 stops safely with `"no safe move"`.
6. **Q: Why use Iterative-Deepening DFS (`iddfs_loop`) instead of plain DFS?**
   **A:** Plain DFS can return arbitrarily long winding paths across the safe region, wasting steps while water is rising. IDDFS increases `MaxD = 1, 2, 3, ...`, guaranteeing the shortest safe path (fewest moves) with minimal memory overhead.
7. **Q: How does `id_seen(X, Y, Depth)` prevent exponential blowup in IDDFS without missing shortest paths?**
   **A:** Within a single `MaxD` pass, if `(X, Y)` was already reached at depth `PrevG <= G`, any continuation from `(X, Y)` at depth `G` has strictly less remaining depth budget and cannot beat a prefix of length `PrevG`. So pruning `PrevG <= G` keeps 8×8 search instantaneous while remaining optimal.
8. **Q: How does Rule 6 implement boat capacity and triage priority?**
   **A:** `pickup_loop/2` runs only while `boat_load < 2` and calls `pick_best_type/3`, which checks `child`, then `elder`, then `adult` via cuts (`!`). Any remaining survivor at a full boat is saved in `seen_survivor/3` (`H`), and after shelter drop-off, `choose_triage_target/5` sends the agent back to `seen_child` before `seen_elder` before `seen_adult`.
9. **Q: What happens to the knowledge base when water rises from `shallow` to `deep` in V2?**
   **A:** `flood_cell_step/3` retracts `terrain(WX, WY, shallow)`, asserts `terrain(WX, WY, deep)`, and retracts `safe_cell(WX, WY)` and `visited(WX, WY)`. Thus, the agent's path planner immediately treats `(WX, WY)` as unknown/untrusted and will not step into it unless re-proven safe (which fails because neighbours now perceive `current_sound`).
10. **Q: Why did we write helper predicates like `any_survivor_at(X, Y)` instead of `not(survivor(X, Y, _))`?**
    **A:** Turbo Prolog 2.0's strict flow analyzer can reject free/anonymous variables inside `not(...)`. Wrapping `survivor(X, Y, _), !.` inside `any_survivor_at(X, Y)` makes `not(any_survivor_at(X, Y))` purely ground `(i, i)`, avoiding compiler flow errors.

---

## 6. How to Extend: Rising Water, Triage, and V3 Uncertainty

### Extending Rising Water (Dynamic Wavefront)
- Currently `flood_plan(ScenId, Tick, X, Y)` triggers one cell every `N` steps. To simulate a **flood wave spreading from rivers/deep cells**, replace `flood_plan` lookup with a dynamic `spread_flood/0` predicate that scans the 8×8 grid (`1..8`), collects `shallow` cells orthogonally adjacent to `deep` cells into a temporary `database` queue `pending_flood(X, Y)`, and promotes them `shallow -> deep` (and `land -> shallow` adjacent to `shallow`) via `retract` + `assert`, re-evaluating `has_warning/2` on all visited cells afterward.

### Extending Triage (Urgency + Distance Score)
- Beyond static `child > elder > adult`, you can add a vulnerability weight (`child = 100`, `elder = 70`, `adult = 40`, plus `+30` if standing on `shallow` water adjacent to `deep`) and subtract path distance `Dist` computed by `find_safe_path`. Pick the reachable `seen_survivor` maximizing `Score = Weight - 2 * Dist` via a `best_target(Score, X, Y)` database accumulator.

### Extending to V3: Unreliable Clues (`confirmed` vs `rumour`, Cautious vs Fast Strategy)
1. **Database extension:** Add `clue(X, Y, Kind, Reliability)` where `Kind` is `hazard` or `survivor`, and `Reliability` is `confirmed` or `rumour`.
   - Sensor percepts (`current_sound`, `debris`) and Rule 3 proofs assert `confirmed` facts.
   - Local villagers' phone/radio tips assert `rumour` facts (some true, some false/outdated).
2. **Two selectable strategies in `choose_next_move`:**
   - **Cautious Strategy:** Treats every `rumour` hazard cell as unsafe (never enters unless Rule 2 disproves it from an adjacent un-warned cell) and ignores `rumour` survivor cells until nearby safe exploration confirms `help_call`. Zero deaths, fewer cells risked, possibly fewer rescues under fast rising water.
   - **Fast (Risk-Tolerant) Strategy:** Prioritizes `rumour` survivor clues first and allows stepping into a cell with a `rumour` hazard *only if* local percepts at adjacent cells show no matching warning or if `confirmed` safe paths are exhausted. Rescues more survivors quickly under steep rising water, at the risk of encountering a true hazard.
3. **Comparison Report:** Run the same scenario under both `cautious` and `fast` modes and print a side-by-side table comparing `Rescued`, `Steps`, `Risky Moves Taken/Avoided`, and `Survival Rate`.
