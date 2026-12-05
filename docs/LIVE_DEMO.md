# Live Demo: Loading, Compiling, and Running BonnaBondhu in Turbo Prolog 2.0

This walkthrough was captured directly from **Borland Turbo Prolog 2.0** (`PROLOG.EXE` + `TLINK.EXE`) running in **DOSBox 0.74-3**.

---

## Screenshots Walkthrough (IDE Load → Compile → Run → V3 Comparison)

| 1. `FLOOD.PRO` Loaded in IDE | 2. Compile & Link to `FLOOD.EXE` |
| :---: | :---: |
| ![Step 1: FLOOD.PRO loaded in Turbo Prolog 2.0 Editor](images/demo1_loaded.png) | ![Step 2: Compile to EXE succeeded](images/demo2_compiled.png) |

| 3. Banner & 5-Option Menu | 4. Live Step-by-Step Trace (Step 5) |
| :---: | :---: |
| ![Step 3: BonnaBondhu Banner and Menu](images/demo3_menu.png) | ![Step 4: Step 5 WHY trace and 8x8 Grid](images/demo4_step5.png) |

| 5. Final Mission Report (MVP Haor) | 6. V3 Strategy Comparison (Cautious vs Fast) |
| :---: | :---: |
| ![Step 5: Mission Report and True Map Reveal](images/demo5_report.png) | ![Step 6: V3 Strategy Comparison](images/demo6_v3comp.png) |

---

## How to Run This Live Demo Yourself (Step-by-Step)

1. **Place [`FLOOD.PRO`](../FLOOD.PRO) in your DOSBox folder** (e.g., `D:\BONNA\FLOOD.PRO` with Turbo Prolog installed in `D:\TPROLOG`).
2. **Launch Turbo Prolog 2.0 in DOSBox** and press **Space** at the blue copyright screen.
3. **Load `FLOOD.PRO`:**
   - Press **F3** (**Files → Load**), type `FLOOD.PRO` (or `D:\BONNA\FLOOD.PRO`), and press **Enter**.
4. **Compile & Run:**
   - **Quick IDE run:** Press **Esc** → **F10** → **R** (**Run**) → **Run**.
   - **Standalone `.EXE` build:** Press **F10** → **C** (**Compile**) → **E** (**EXE file (auto link)**). When `Compilation successful` and `Execute (y/n):` appear, press **`y`**.
5. **Explore the Scenarios:**
   - Press **`1`** then **`S`** (Step-by-step) to walk through Rules 1–4, Rule 6 (`child > elder > adult`), and live `WHY` traces; or press **`A`** (Auto-run) to jump to the Mission Report.
   - Press **`2`**, **`3`**, or **`4`** with **`A`** to test **V2 Rising Water** (`land -> shallow -> deep`) across Haor, Jamuna River Bank, and Coastal Cyclone Surge maps.
   - Press **`5`** to run **V3 Unreliable Clues** and view the **Cautious vs Fast** comparison table.
   - Press **`Q`** at the menu to exit, then **`Alt+X`** to exit Turbo Prolog.
