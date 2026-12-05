/* ============================================================================
   BonnaBondhu (Flood Rescue Agent) - Classic Turbo Prolog 2.0
   Wumpus-World style knowledge-based rescue simulation on an 8x8 flooded grid.
   NOTE: Educational simulation and decision-support prototype,
         NOT a real rescue system.

   MVP Core: Fixed map (Scenario 1), 4-neighbour percepts, Rules 1-6, IDDFS
     over safe_cell, rescue & shelter drop-off, WHY trace, ASCII map, report.
   V2: 3 Bangladesh flood scenarios (Haor, Jamuna River, Coastal Surge),
     rising water every N steps via assert/retract, boat cap 2, triage.
   V3: Unreliable clues (confirmed vs rumour) comparing cautious vs fast.
   ============================================================================ */

code = 3000

domains
    cell = p(integer, integer)
    cell_list = cell*

database
    terrain(integer, integer, symbol)
    survivor(integer, integer, symbol)
    agent_pos(integer, integer)
    safe_cell(integer, integer)
    visited(integer, integer)
    hazard_cell(integer, integer)
    seen_survivor(integer, integer, symbol)
    has_warning(integer, integer)
    carrying(integer, symbol)
    boat_load(integer)
    rescued_count(symbol, integer)
    step_count(integer)
    scen_mode(integer, integer)
    flood_tick(integer)
    flood_plan(integer, integer, integer, integer)
    id_seen(integer, integer, integer)
    id_hit_limit(integer)
    step_pause(symbol)
    clue(integer, integer, symbol, symbol)
    v3_strategy(symbol)
    v3_incidents(integer)
    v3_rumours_used(integer)
    v3_summary(symbol, integer, integer, integer, integer, integer)

predicates
    run
    menu_loop
    handle_menu(char)
    ask_pause_mode
    set_pause_from_char(char)
    maybe_pause
    wait_key
    print_banner
    start_mission(integer, integer, symbol)
    run_v3_comparison
    run_v3_one(symbol)
    load_v3_clues(symbol)
    apply_confirmed_clues
    print_v3_comparison
    clear_all_db
    clear_terrain
    clear_survivor
    clear_agent_pos
    clear_safe_cell
    clear_visited
    clear_hazard_cell
    clear_seen_survivor
    clear_has_warning
    clear_carrying
    clear_boat_load
    clear_rescued_count
    clear_step_count
    clear_scen_mode
    clear_flood_tick
    clear_flood_plan
    clear_id_seen
    clear_id_seen_cell(integer, integer)
    clear_hit_limit
    clear_step_pause
    clear_clue
    clear_v3_strategy
    clear_v3_incidents
    clear_v3_rumours
    clear_v3_summary
    load_scenario(integer)
    load_haor_map
    load_river_map
    load_coastal_map
    row_terrains(integer, symbol, symbol, symbol, symbol, symbol, symbol, symbol, symbol)
    in_bounds(integer, integer)
    nbr(integer, integer, integer, integer)
    member_cell(cell, cell_list)
    any_survivor_at(integer, integer)
    has_current_sound(integer, integer)
    has_debris(integer, integer)
    has_help_call(integer, integer)
    sound_flag(integer, integer, symbol)
    debris_flag(integer, integer, symbol)
    help_flag(integer, integer, symbol)
    get_percepts(integer, integer, symbol, symbol, symbol)
    ensure_visited(integer, integer)
    ensure_safe(integer, integer)
    ensure_warning(integer, integer)
    ensure_hazard(integer, integer)
    clear_warn_if_exists(integer, integer)
    retract_safe_if_any(integer, integer)
    retract_visited_if_any(integer, integer)
    inc_v3_incidents
    inc_v3_rumours
    sense_and_infer(integer, integer)
    apply_percept_rules(integer, integer, symbol, symbol)
    mark_one_safe(integer, integer, integer, integer)
    scan_rule3(integer, integer)
    check_rule3_cell(integer, integer)
    count_unsafe_nbrs(integer, integer, integer, integer, integer)
    check_nbr_unsafe(integer, integer, integer, integer, integer, integer, integer, integer)
    assert_new_hazard(integer, integer, integer, integer)
    find_safe_path(symbol, integer, integer, cell_list, integer, integer)
    iddfs_loop(symbol, integer, integer, integer, cell_list, integer, integer)
    dfs_find(symbol, integer, integer, integer, integer, cell_list, cell_list, integer, integer)
    is_target_cell(symbol, integer, integer)
    better_id_seen(integer, integer, integer)
    record_id_seen(integer, integer, integer)
    has_unseen_safe_nbr(integer, integer, integer, cell_list)
    set_hit_limit
    mission_loop
    handle_dropoff(integer, integer)
    drop_all_passengers(integer, integer)
    inc_rescued(symbol)
    handle_pickup(integer, integer)
    pickup_loop(integer, integer)
    pick_best_type(integer, integer, symbol)
    retract_seen_if_any(integer, integer, symbol)
    mark_remaining_seen(integer, integer)
    mark_seen_scan(integer, integer, symbol)
    ensure_seen(integer, integer, symbol)
    choose_next_move(integer, integer, integer, integer, integer, string)
    choose_triage_target(integer, integer, integer, integer, string)
    fast_rumour_move(integer, integer, integer, integer)
    execute_step(integer, integer, string)
    resolve_step_terrain(integer, integer, integer, integer, symbol, string)
    is_hazard_terrain(symbol)
    retract_rumour_if_any(integer, integer)
    show_carrying_list(integer)
    maybe_rise_water(integer, integer)
    apply_flood_tick(integer, integer)
    flood_cell_step(integer, integer, symbol)
    print_step_view(string)
    print_agent_map
    print_map_rows(integer)
    print_map_cols(integer, integer)
    cell_symbol(integer, integer, char)
    print_true_map
    print_true_rows(integer)
    print_true_cols(integer, integer)
    true_symbol(integer, integer, char)
    terrain_char(symbol, char)
    print_report
    count_grid_stats(integer, integer, integer, integer, integer, integer, integer, integer)
    classify_stat_cell(integer, integer, integer, integer, integer, integer, integer, integer)
    adj_visited_warning(integer, integer)
    count_remaining_survivors(integer, integer)

clauses
    /* --- ENTRY POINT & MENU --- */
    run :- print_banner, menu_loop.

    print_banner :-
        clearwindow,
        write("================================================================"), nl,
        write("        BonnaBondhu - Flood Rescue Agent (Turbo Prolog 2.0)     "), nl,
        write("     8x8 Wumpus-World Knowledge-Based Rescue Simulation (BD)    "), nl,
        write("----------------------------------------------------------------"), nl,
        write(" NOTICE: Educational simulation and decision-support prototype, "), nl,
        write("         NOT a real rescue system.                              "), nl,
        write("================================================================"), nl, nl.

    menu_loop :-
        write("Select Mission Scenario:"), nl,
        write("  1. MVP - Haor Floodplain (Fixed water, Rules 1-6)"), nl,
        write("  2. V2  - Haor Floodplain (Rising water every 5 steps)"), nl,
        write("  3. V2  - Jamuna River Bank (Rising water every 5 steps)"), nl,
        write("  4. V2  - Coastal Cyclone Surge (Rising water every 4 steps)"), nl,
        write("  5. V3  - Unreliable Clues: Compare Cautious vs Fast"), nl,
        write("  Q. Quit | Choice: "), readchar(C), write(C), nl, nl, handle_menu(C).

    handle_menu('q') :- !. handle_menu('Q') :- !.
    handle_menu('1') :- !, start_mission(1, 0, strict), !, print_banner, menu_loop.
    handle_menu('2') :- !, start_mission(1, 5, strict), !, print_banner, menu_loop.
    handle_menu('3') :- !, start_mission(2, 5, strict), !, print_banner, menu_loop.
    handle_menu('4') :- !, start_mission(3, 4, strict), !, print_banner, menu_loop.
    handle_menu('5') :- !, run_v3_comparison, !, print_banner, menu_loop.
    handle_menu(_) :- write("Invalid choice. Press 1-5 or Q."), nl, nl, menu_loop.

    ask_pause_mode :-
        write("Run mode: [S] Step-by-step or [A] Auto-run? "),
        readchar(C), write(C), nl, set_pause_from_char(C).

    set_pause_from_char('s') :- !, assert(step_pause(yes)).
    set_pause_from_char('S') :- !, assert(step_pause(yes)).
    set_pause_from_char(_) :- assert(step_pause(no)).
    maybe_pause :- step_pause(yes), !, write("Press any key for next step..."), readchar(_), nl.
    maybe_pause.
    wait_key :- nl, write("Press any key to continue..."), readchar(_), nl.

    /* --- INITIALIZATION & DATABASE CLEANUP --- */
    start_mission(ScenId, FloodInterval, Strat) :-
        clear_all_db, ask_pause_mode,
        assert(v3_strategy(Strat)), assert(v3_incidents(0)), assert(v3_rumours_used(0)),
        assert(scen_mode(ScenId, FloodInterval)), assert(flood_tick(1)),
        assert(agent_pos(1, 1)), assert(boat_load(0)), assert(step_count(0)),
        assert(rescued_count(child, 0)), assert(rescued_count(elder, 0)),
        assert(rescued_count(adult, 0)),
        load_scenario(ScenId),
        load_v3_clues(Strat),
        assert(visited(1, 1)), assert(safe_cell(1, 1)),
        nl, write("--- Mission Started at Base Shelter (1,1) [", Strat, "] ---"), nl,
        sense_and_infer(1, 1),
        print_step_view("WHY: [Rule 1] Base shelter (1,1) visited and proven safe."),
        maybe_pause, mission_loop, print_report, wait_key.

    run_v3_comparison :-
        clear_v3_summary,
        write("=== V3: CAUTIOUS vs FAST UNDER UNRELIABLE CLUES ==="), nl,
        run_v3_one(cautious),
        run_v3_one(fast),
        print_v3_comparison,
        wait_key.

    run_v3_one(Strat) :-
        start_mission(1, 5, Strat),
        rescued_count(child, RC), rescued_count(elder, RE), rescued_count(adult, RA),
        TotR = RC + RE + RA, step_count(Steps),
        count_grid_stats(1, 1, 0, 0, 0, _, HazCnt, _),
        v3_rumours_used(RumU), v3_incidents(Inc),
        assert(v3_summary(Strat, TotR, Steps, HazCnt, RumU, Inc)).

    load_v3_clues(strict) :- !.
    load_v3_clues(_) :-
        assert(clue(5, 1, hazard, confirmed)),
        assert(clue(4, 2, hazard, rumour)),
        assert(clue(7, 2, survivor, rumour)),
        assert(clue(5, 3, survivor, confirmed)),
        write("[V3 CLUES] Loaded: (5,1) hazard[confirmed], (4,2) hazard[rumour],"), nl,
        write("           (7,2) survivor[rumour], (5,3) survivor[confirmed]."), nl,
        apply_confirmed_clues.

    apply_confirmed_clues :-
        clue(X, Y, hazard, confirmed), not(hazard_cell(X, Y)),
        assert(hazard_cell(X, Y)),
        write("WHY: [V3 Clue] Confirmed hazard report at (", X, ",", Y, ") -> marked X."), nl,
        fail.
    apply_confirmed_clues.

    print_v3_comparison :-
        nl, write("================================================================"), nl,
        write("           V3 STRATEGY COMPARISON (CAUTIOUS vs FAST)            "), nl,
        write("================================================================"), nl,
        v3_summary(cautious, CR, CS, CH, CRU, CI), v3_summary(fast, FR, FS, FH, FRU, FI),
        write("Metric                 | CAUTIOUS     | FAST"), nl,
        write("-----------------------+--------------+--------------"), nl,
        write("Survivors Rescued      | ", CR, "            | ", FR), nl,
        write("Total Steps Taken      | ", CS, "           | ", FS), nl,
        write("Hazards Proven (R3+C)  | ", CH, "            | ", FH), nl,
        write("Rumours Acted On       | ", CRU, "            | ", FRU), nl,
        write("Hazard Incidents       | ", CI, "            | ", FI), nl,
        write("================================================================"), nl.

    clear_all_db :-
        clear_terrain, clear_survivor, clear_agent_pos, clear_safe_cell,
        clear_visited, clear_hazard_cell, clear_seen_survivor, clear_has_warning,
        clear_carrying, clear_boat_load, clear_rescued_count, clear_step_count,
        clear_scen_mode, clear_flood_tick, clear_flood_plan, clear_id_seen,
        clear_hit_limit, clear_step_pause, clear_clue, clear_v3_strategy,
        clear_v3_incidents, clear_v3_rumours.

    clear_terrain :- retract(terrain(_, _, _)), fail. clear_terrain.
    clear_survivor :- retract(survivor(_, _, _)), fail. clear_survivor.
    clear_agent_pos :- retract(agent_pos(_, _)), fail. clear_agent_pos.
    clear_safe_cell :- retract(safe_cell(_, _)), fail. clear_safe_cell.
    clear_visited :- retract(visited(_, _)), fail. clear_visited.
    clear_hazard_cell :- retract(hazard_cell(_, _)), fail. clear_hazard_cell.
    clear_seen_survivor :- retract(seen_survivor(_, _, _)), fail. clear_seen_survivor.
    clear_has_warning :- retract(has_warning(_, _)), fail. clear_has_warning.
    clear_carrying :- retract(carrying(_, _)), fail. clear_carrying.
    clear_boat_load :- retract(boat_load(_)), fail. clear_boat_load.
    clear_rescued_count :- retract(rescued_count(_, _)), fail. clear_rescued_count.
    clear_step_count :- retract(step_count(_)), fail. clear_step_count.
    clear_scen_mode :- retract(scen_mode(_, _)), fail. clear_scen_mode.
    clear_flood_tick :- retract(flood_tick(_)), fail. clear_flood_tick.
    clear_flood_plan :- retract(flood_plan(_, _, _, _)), fail. clear_flood_plan.
    clear_id_seen :- retract(id_seen(_, _, _)), fail. clear_id_seen.
    clear_id_seen_cell(X, Y) :- retract(id_seen(X, Y, _)), fail. clear_id_seen_cell(_, _).
    clear_hit_limit :- retract(id_hit_limit(_)), fail. clear_hit_limit.
    clear_step_pause :- retract(step_pause(_)), fail. clear_step_pause.
    clear_clue :- retract(clue(_, _, _, _)), fail. clear_clue.
    clear_v3_strategy :- retract(v3_strategy(_)), fail. clear_v3_strategy.
    clear_v3_incidents :- retract(v3_incidents(_)), fail. clear_v3_incidents.
    clear_v3_rumours :- retract(v3_rumours_used(_)), fail. clear_v3_rumours.
    clear_v3_summary :- retract(v3_summary(_, _, _, _, _, _)), fail. clear_v3_summary.

    /* --- SCENARIOS (8x8 GRIDS: land, shallow, deep, collapsed, shelter) --- */
    row_terrains(Y, T1, T2, T3, T4, T5, T6, T7, T8) :-
        assert(terrain(1, Y, T1)), assert(terrain(2, Y, T2)),
        assert(terrain(3, Y, T3)), assert(terrain(4, Y, T4)),
        assert(terrain(5, Y, T5)), assert(terrain(6, Y, T6)),
        assert(terrain(7, Y, T7)), assert(terrain(8, Y, T8)).

    load_scenario(1) :- !, load_haor_map.
    load_scenario(2) :- !, load_river_map.
    load_scenario(3) :- load_coastal_map.

    load_haor_map :-
        row_terrains(1, shelter, land,      land,      land,    deep,    land,    shallow,   shallow),
        row_terrains(2, land,    shallow,   land,      shallow, shallow, land,    collapsed, shallow),
        row_terrains(3, land,    collapsed, shallow,   land,    shallow, shallow, shallow,   land),
        row_terrains(4, shallow, shallow,   shallow,   shallow, land,    shallow, shallow,   deep),
        row_terrains(5, land,    land,      collapsed, shallow, shelter, shallow, land,      shallow),
        row_terrains(6, deep,    shallow,   shallow,   shallow, shallow, land,    shallow,   collapsed),
        row_terrains(7, shallow, collapsed, shallow,   land,    shallow, shallow, land,      shallow),
        row_terrains(8, shallow, shallow,   shallow,   land,    deep,    shallow, shallow,   land),
        assert(survivor(3, 2, elder)), assert(survivor(5, 3, child)), assert(survivor(5, 3, adult)),
        assert(survivor(3, 6, child)), assert(survivor(7, 7, adult)),
        assert(flood_plan(1, 1, 4, 3)), assert(flood_plan(1, 2, 7, 4)), assert(flood_plan(1, 3, 7, 4)),
        assert(flood_plan(1, 4, 7, 5)), assert(flood_plan(1, 5, 4, 7)), assert(flood_plan(1, 6, 4, 7)),
        assert(flood_plan(1, 7, 3, 8)), assert(flood_plan(1, 8, 3, 8)).

    load_river_map :-
        row_terrains(1, shelter,   land,      land,    shallow,   deep,    land,    shallow,   deep),
        row_terrains(2, land,      land,      shallow, land,      shallow, shallow, deep,      land),
        row_terrains(3, shallow,   collapsed, land,    shallow,   land,    shallow, land,      shallow),
        row_terrains(4, land,      shallow,   shallow, shallow,   shallow, land,    collapsed, shallow),
        row_terrains(5, shallow,   land,      deep,    land,      shallow, shelter, shallow,   land),
        row_terrains(6, collapsed, shallow,   land,    shallow,   land,    shallow, shallow,   deep),
        row_terrains(7, shallow,   land,      shallow, collapsed, shallow, land,    shallow,   land),
        row_terrains(8, shallow,   shallow,   land,    shallow,   shallow, deep,    shallow,   land),
        assert(survivor(3, 2, child)), assert(survivor(6, 3, adult)), assert(survivor(5, 6, elder)),
        assert(survivor(5, 6, child)), assert(survivor(6, 7, adult)),
        assert(flood_plan(2, 1, 2, 2)), assert(flood_plan(2, 2, 4, 2)), assert(flood_plan(2, 3, 7, 6)),
        assert(flood_plan(2, 4, 7, 6)), assert(flood_plan(2, 5, 3, 6)), assert(flood_plan(2, 6, 3, 6)).

    load_coastal_map :-
        row_terrains(1, shelter, land,      shallow, shallow, land,    collapsed, shallow,   deep),
        row_terrains(2, land,    shallow,   land,    shallow, shallow, shallow,   land,      shallow),
        row_terrains(3, shallow, land,      deep,    shallow, shallow, land,      collapsed, shallow),
        row_terrains(4, shallow, collapsed, shallow, shallow, land,    shallow,   shallow,   land),
        row_terrains(5, land,    shallow,   shallow, shelter, shallow, deep,      shallow,   shallow),
        row_terrains(6, deep,    shallow,   shallow, shallow, land,    shallow,   shallow,   collapsed),
        row_terrains(7, shallow, collapsed, shallow, shallow, shallow, shallow,   land,      shallow),
        row_terrains(8, shallow, land,      shallow, shallow, shallow, deep,      shallow,   land),
        assert(survivor(4, 2, elder)), assert(survivor(5, 4, child)), assert(survivor(5, 4, adult)),
        assert(survivor(3, 5, child)), assert(survivor(5, 7, elder)),
        assert(flood_plan(3, 1, 2, 1)), assert(flood_plan(3, 2, 2, 2)), assert(flood_plan(3, 3, 2, 2)),
        assert(flood_plan(3, 4, 6, 2)), assert(flood_plan(3, 5, 6, 2)), assert(flood_plan(3, 6, 7, 5)),
        assert(flood_plan(3, 7, 7, 5)).

    /* --- GRID GEOMETRY & PERCEPT HELPERS --- */
    in_bounds(X, Y) :- X >= 1, X <= 8, Y >= 1, Y <= 8.

    nbr(X, Y, NX, NY) :- NX = X, NY = Y - 1, in_bounds(NX, NY).
    nbr(X, Y, NX, NY) :- NX = X + 1, NY = Y, in_bounds(NX, NY).
    nbr(X, Y, NX, NY) :- NX = X, NY = Y + 1, in_bounds(NX, NY).
    nbr(X, Y, NX, NY) :- NX = X - 1, NY = Y, in_bounds(NX, NY).

    member_cell(C, [C|_]) :- !.
    member_cell(C, [_|T]) :- member_cell(C, T).
    any_survivor_at(X, Y) :- survivor(X, Y, _), !.

    has_current_sound(X, Y) :- nbr(X, Y, NX, NY), terrain(NX, NY, deep), !.
    has_debris(X, Y) :- nbr(X, Y, NX, NY), terrain(NX, NY, collapsed), !.
    has_help_call(X, Y) :- nbr(X, Y, NX, NY), survivor(NX, NY, _), !.

    sound_flag(X, Y, yes) :- has_current_sound(X, Y), !. sound_flag(_, _, no).
    debris_flag(X, Y, yes) :- has_debris(X, Y), !. debris_flag(_, _, no).
    help_flag(X, Y, yes) :- has_help_call(X, Y), !. help_flag(_, _, no).

    get_percepts(X, Y, Snd, Deb, Hlp) :-
        sound_flag(X, Y, Snd), debris_flag(X, Y, Deb), help_flag(X, Y, Hlp).

    ensure_visited(X, Y) :- visited(X, Y), !. ensure_visited(X, Y) :- assert(visited(X, Y)).
    ensure_safe(X, Y) :- safe_cell(X, Y), !. ensure_safe(X, Y) :- assert(safe_cell(X, Y)).
    ensure_warning(X, Y) :- has_warning(X, Y), !. ensure_warning(X, Y) :- assert(has_warning(X, Y)).
    ensure_hazard(X, Y) :- hazard_cell(X, Y), !. ensure_hazard(X, Y) :- assert(hazard_cell(X, Y)).

    clear_warn_if_exists(X, Y) :- retract(has_warning(X, Y)), !. clear_warn_if_exists(_, _).
    retract_safe_if_any(X, Y) :- retract(safe_cell(X, Y)), !. retract_safe_if_any(_, _).
    retract_visited_if_any(X, Y) :- retract(visited(X, Y)), !. retract_visited_if_any(_, _).

    inc_v3_incidents :- retract(v3_incidents(N)), !, N1 = N + 1, assert(v3_incidents(N1)). inc_v3_incidents :- assert(v3_incidents(1)).
    inc_v3_rumours :- retract(v3_rumours_used(N)), !, N1 = N + 1, assert(v3_rumours_used(N1)). inc_v3_rumours :- assert(v3_rumours_used(1)).

    /* --- MVP REASONING RULES 1, 2, 3 (+ V3 CLUE FILTER) --- */
    sense_and_infer(X, Y) :-
        ensure_visited(X, Y), ensure_safe(X, Y),
        get_percepts(X, Y, Snd, Deb, Hlp),
        write("Percepts at (", X, ",", Y, "): current_sound=", Snd,
              ", debris=", Deb, ", help_call=", Hlp), nl,
        apply_percept_rules(X, Y, Snd, Deb),
        scan_rule3(1, 1).

    apply_percept_rules(X, Y, no, no) :- !,
        clear_warn_if_exists(X, Y),
        Y1 = Y - 1, X1 = X + 1, Y2 = Y + 1, X2 = X - 1,
        mark_one_safe(X, Y1, X, Y), mark_one_safe(X1, Y, X, Y),
        mark_one_safe(X, Y2, X, Y), mark_one_safe(X2, Y, X, Y).
    apply_percept_rules(X, Y, _, _) :- ensure_warning(X, Y).

    mark_one_safe(NX, NY, _, _) :- not(in_bounds(NX, NY)), !.
    mark_one_safe(NX, NY, _, _) :- safe_cell(NX, NY), !.
    mark_one_safe(NX, NY, _, _) :-
        v3_strategy(cautious), clue(NX, NY, hazard, rumour), !,
        write("WHY: [V3 Cautious] Holding (", NX, ",", NY, ") unsafe due to hazard rumour."), nl.
    mark_one_safe(NX, NY, VX, VY) :-
        v3_strategy(fast), clue(NX, NY, hazard, rumour), !,
        assert(safe_cell(NX, NY)), inc_v3_rumours,
        write("WHY: [Rule 2 + V3 Fast] No warnings at (", VX, ",", VY,
              ") -> overriding hazard rumour at (", NX, ",", NY, ") SAFE."), nl.
    mark_one_safe(NX, NY, VX, VY) :-
        assert(safe_cell(NX, NY)),
        write("WHY: [Rule 2] No warnings at (", VX, ",", VY,
              ") -> neighbour (", NX, ",", NY, ") proven SAFE."), nl.

    scan_rule3(9, _) :- !.
    scan_rule3(X, 9) :- !, NX = X + 1, scan_rule3(NX, 1).
    scan_rule3(X, Y) :- check_rule3_cell(X, Y), !, NY = Y + 1, scan_rule3(X, NY).

    check_rule3_cell(VX, VY) :-
        visited(VX, VY), has_warning(VX, VY),
        count_unsafe_nbrs(VX, VY, Cnt, HX, HY),
        Cnt = 1, !, assert_new_hazard(VX, VY, HX, HY).
    check_rule3_cell(_, _).

    count_unsafe_nbrs(VX, VY, OutCnt, OutHX, OutHY) :-
        YN = VY - 1, XE = VX + 1, YS = VY + 1, XW = VX - 1,
        check_nbr_unsafe(VX, YN, 0,  C1, 0,   0,   HX1, HY1),
        check_nbr_unsafe(XE, VY, C1, C2, HX1, HY1, HX2, HY2),
        check_nbr_unsafe(VX, YS, C2, C3, HX2, HY2, HX3, HY3),
        check_nbr_unsafe(XW, VY, C3, OutCnt, HX3, HY3, OutHX, OutHY).

    check_nbr_unsafe(NX, NY, Cnt, Cnt, HX, HY, HX, HY) :- not(in_bounds(NX, NY)), !.
    check_nbr_unsafe(NX, NY, Cnt, Cnt, HX, HY, HX, HY) :- safe_cell(NX, NY), !.
    check_nbr_unsafe(NX, NY, Cnt, NewCnt, _, _, NX, NY) :- NewCnt = Cnt + 1.

    assert_new_hazard(_, _, HX, HY) :- hazard_cell(HX, HY), !.
    assert_new_hazard(VX, VY, HX, HY) :-
        assert(hazard_cell(HX, HY)),
        write("WHY: [Rule 3] Warning at (", VX, ",", VY,
              ") & other neighbours safe -> (", HX, ",", HY, ") is HAZARD!"), nl.

    /* --- MVP RULE 4: ITERATIVE-DEEPENING SEARCH OVER SAFE CELLS --- */
    find_safe_path(Mode, AX, AY, Path, GX, GY) :- iddfs_loop(Mode, AX, AY, 1, Path, GX, GY).

    iddfs_loop(Mode, AX, AY, MaxD, Path, GX, GY) :-
        clear_id_seen, clear_hit_limit, assert(id_seen(AX, AY, 0)),
        dfs_find(Mode, AX, AY, 0, MaxD, [p(AX, AY)], Path, GX, GY), !.
    iddfs_loop(Mode, AX, AY, MaxD, Path, GX, GY) :-
        id_hit_limit(1), MaxD < 64, NextD = MaxD + 1, !,
        iddfs_loop(Mode, AX, AY, NextD, Path, GX, GY).

    dfs_find(Mode, X, Y, G, _, _, [p(X, Y)], X, Y) :- G > 0, is_target_cell(Mode, X, Y), !.
    dfs_find(_, X, Y, MaxD, MaxD, PathVis, [], 0, 0) :-
        has_unseen_safe_nbr(X, Y, MaxD, PathVis), set_hit_limit, fail.
    dfs_find(Mode, X, Y, G, MaxD, PathVis, [p(X, Y)|RestPath], GX, GY) :-
        G < MaxD, nbr(X, Y, NX, NY), safe_cell(NX, NY),
        not(member_cell(p(NX, NY), PathVis)),
        G1 = G + 1, not(better_id_seen(NX, NY, G1)), record_id_seen(NX, NY, G1),
        dfs_find(Mode, NX, NY, G1, MaxD, [p(NX, NY)|PathVis], RestPath, GX, GY), !.

    is_target_cell(unvisited_safe, X, Y) :- safe_cell(X, Y), not(visited(X, Y)), !.
    is_target_cell(shelter, X, Y) :- safe_cell(X, Y), visited(X, Y), terrain(X, Y, shelter), !.
    is_target_cell(seen_child, X, Y) :- safe_cell(X, Y), seen_survivor(X, Y, child), !.
    is_target_cell(seen_elder, X, Y) :- safe_cell(X, Y), seen_survivor(X, Y, elder), !.
    is_target_cell(seen_adult, X, Y) :- safe_cell(X, Y), seen_survivor(X, Y, adult), !.

    better_id_seen(X, Y, G) :- id_seen(X, Y, PrevG), PrevG <= G, !.
    record_id_seen(X, Y, G) :- clear_id_seen_cell(X, Y), assert(id_seen(X, Y, G)).

    has_unseen_safe_nbr(X, Y, MaxD, PathVis) :-
        nbr(X, Y, NX, NY), safe_cell(NX, NY),
        not(member_cell(p(NX, NY), PathVis)),
        G1 = MaxD + 1, not(better_id_seen(NX, NY, G1)), !.

    set_hit_limit :- id_hit_limit(1), !.
    set_hit_limit :- assert(id_hit_limit(1)).

    /* --- MISSION LOOP & RULE 6 RESCUE --- */
    mission_loop :-
        agent_pos(AX, AY), handle_dropoff(AX, AY), handle_pickup(AX, AY),
        boat_load(Load), choose_next_move(AX, AY, Load, NX, NY, WhyMsg), !,
        execute_step(NX, NY, WhyMsg), !, mission_loop.
    mission_loop :-
        nl, write("WHY: [Rule 5] No reachable unvisited safe cell -> no safe move."), nl.

    handle_dropoff(AX, AY) :-
        terrain(AX, AY, shelter), boat_load(Load), Load > 0, !,
        drop_all_passengers(AX, AY),
        retract(boat_load(_)), !, assert(boat_load(0)),
        write("WHY: [Rule 6] Reached shelter (", AX, ",", AY, ") -> dropped off ", Load, " survivor(s)."), nl.
    handle_dropoff(_, _).

    drop_all_passengers(AX, AY) :-
        retract(carrying(_, Type)), !, inc_rescued(Type),
        write("  [DROP-OFF] ", Type, " safely delivered to shelter (", AX, ",", AY, ")."), nl,
        drop_all_passengers(AX, AY).
    drop_all_passengers(_, _).

    inc_rescued(Type) :- retract(rescued_count(Type, N)), !, N1 = N + 1, assert(rescued_count(Type, N1)).
    inc_rescued(Type) :- assert(rescued_count(Type, 1)).

    handle_pickup(AX, AY) :- any_survivor_at(AX, AY), !, pickup_loop(AX, AY), mark_remaining_seen(AX, AY).
    handle_pickup(_, _).

    pickup_loop(AX, AY) :-
        boat_load(Load), Load < 2, pick_best_type(AX, AY, Type), !,
        retract(survivor(AX, AY, Type)), !, retract_seen_if_any(AX, AY, Type),
        NewLoad = Load + 1, assert(carrying(NewLoad, Type)),
        retract(boat_load(_)), !, assert(boat_load(NewLoad)),
        write("WHY: [Rule 6] Picked up ", Type, " at (", AX, ",", AY, ") [children first, boat ", NewLoad, "/2]."), nl,
        pickup_loop(AX, AY).
    pickup_loop(_, _).

    pick_best_type(X, Y, child) :- survivor(X, Y, child), !.
    pick_best_type(X, Y, elder) :- survivor(X, Y, elder), !.
    pick_best_type(X, Y, adult) :- survivor(X, Y, adult).
    retract_seen_if_any(X, Y, Type) :- retract(seen_survivor(X, Y, Type)), !. retract_seen_if_any(_, _, _).
    mark_remaining_seen(X, Y) :- mark_seen_scan(X, Y, child), mark_seen_scan(X, Y, elder), mark_seen_scan(X, Y, adult).
    mark_seen_scan(X, Y, Type) :-
        survivor(X, Y, Type), !, ensure_seen(X, Y, Type),
        write("  [TRIAGE WAIT] Boat full (2/2): ", Type, " at (", X, ",", Y, ") marked 'H'."), nl.
    mark_seen_scan(_, _, _).
    ensure_seen(X, Y, Type) :- seen_survivor(X, Y, Type), !. ensure_seen(X, Y, Type) :- assert(seen_survivor(X, Y, Type)).

    choose_next_move(AX, AY, Load, NX, NY, WhyMsg) :-
        Load >= 2, find_safe_path(shelter, AX, AY, Path, _, _), Path = [_, p(NX, NY)|_], !,
        WhyMsg = "WHY: [Rule 6 + Rule 4] Boat full (2/2); returning via safe path to shelter.".
    choose_next_move(AX, AY, Load, NX, NY, WhyMsg) :-
        Load < 2, choose_triage_target(AX, AY, NX, NY, WhyMsg), !.
    choose_next_move(AX, AY, Load, NX, NY, WhyMsg) :-
        Load < 2, v3_strategy(fast), fast_rumour_move(AX, AY, NX, NY), !,
        WhyMsg = "WHY: [V3 Fast] Gambling on unconfirmed survivor rumour!".
    choose_next_move(AX, AY, _, NX, NY, WhyMsg) :-
        find_safe_path(unvisited_safe, AX, AY, Path, _, _), Path = [_, p(NX, NY)|_], !,
        WhyMsg = "WHY: [Rule 4] Moving along proven safe path to nearest unvisited safe cell.".
    choose_next_move(AX, AY, Load, NX, NY, WhyMsg) :-
        Load > 0, find_safe_path(shelter, AX, AY, Path, _, _), Path = [_, p(NX, NY)|_], !,
        WhyMsg = "WHY: [Rule 6 + Rule 4] Exploration done; returning survivor(s) to shelter.".

    choose_triage_target(AX, AY, NX, NY, WhyMsg) :-
        find_safe_path(seen_child, AX, AY, Path, _, _), Path = [_, p(NX, NY)|_], !,
        WhyMsg = "WHY: [Rule 6 + Rule 4] Triage: heading to seen CHILD via safe path.".
    choose_triage_target(AX, AY, NX, NY, WhyMsg) :-
        find_safe_path(seen_elder, AX, AY, Path, _, _), Path = [_, p(NX, NY)|_], !,
        WhyMsg = "WHY: [Rule 6 + Rule 4] Triage: heading to seen ELDER via safe path.".
    choose_triage_target(AX, AY, NX, NY, WhyMsg) :-
        find_safe_path(seen_adult, AX, AY, Path, _, _), Path = [_, p(NX, NY)|_],
        WhyMsg = "WHY: [Rule 6 + Rule 4] Triage: heading to seen ADULT via safe path.".

    fast_rumour_move(AX, AY, NX, NY) :-
        nbr(AX, AY, NX, NY), clue(NX, NY, survivor, rumour),
        not(hazard_cell(NX, NY)), not(visited(NX, NY)), !.

    execute_step(NX, NY, WhyMsg) :-
        agent_pos(PrevX, PrevY), !,
        retract(step_count(S)), !, S1 = S + 1, assert(step_count(S1)),
        nl, write("=== Step ", S1, ": Move to (", NX, ",", NY, ") ==="), nl,
        scen_mode(ScenId, FloodInterval), !, maybe_rise_water(ScenId, FloodInterval), !,
        terrain(NX, NY, T), !,
        resolve_step_terrain(PrevX, PrevY, NX, NY, T, WhyMsg), !,
        maybe_pause, !.

    resolve_step_terrain(PrevX, PrevY, NX, NY, T, _) :-
        is_hazard_terrain(T), !,
        inc_v3_incidents, inc_v3_rumours,
        ensure_hazard(NX, NY), retract_safe_if_any(NX, NY), retract_rumour_if_any(NX, NY),
        retract(step_count(S)), !, S2 = S + 2, assert(step_count(S2)),
        write("[V3 INCIDENT] False rumour! (", NX, ",", NY, ") is ", T,
              " -> retreated to (", PrevX, ",", PrevY, ") [+2 penalty steps]."), nl,
        print_step_view("WHY: [V3 Fast] Hazard hit on unconfirmed rumour; cell marked X.").
    resolve_step_terrain(_, _, NX, NY, _, WhyMsg) :-
        retract(agent_pos(_, _)), !, assert(agent_pos(NX, NY)),
        sense_and_infer(NX, NY), !, handle_dropoff(NX, NY), !, handle_pickup(NX, NY), !,
        print_step_view(WhyMsg).

    is_hazard_terrain(deep) :- !.
    is_hazard_terrain(collapsed).
    retract_rumour_if_any(X, Y) :- retract(clue(X, Y, survivor, rumour)), !.
    retract_rumour_if_any(_, _).

    show_carrying_list(0) :- !, write("none").
    show_carrying_list(1) :- carrying(1, T1), !, write(T1).
    show_carrying_list(2) :- carrying(1, T1), carrying(2, T2), !, write(T1, ", ", T2).
    show_carrying_list(_) :- write("unknown").

    /* --- V2 RISING WATER --- */
    maybe_rise_water(_, 0) :- !.
    maybe_rise_water(ScenId, FloodInterval) :-
        step_count(S), Rem = S mod FloodInterval, Rem = 0, !,
        retract(flood_tick(Tick)), !, NextTick = Tick + 1, assert(flood_tick(NextTick)),
        apply_flood_tick(ScenId, Tick).
    maybe_rise_water(_, _).

    apply_flood_tick(ScenId, Tick) :-
        flood_plan(ScenId, Tick, WX, WY), terrain(WX, WY, OldT), !,
        flood_cell_step(WX, WY, OldT).
    apply_flood_tick(_, _).

    flood_cell_step(WX, WY, land) :- !,
        retract(terrain(WX, WY, land)), !, assert(terrain(WX, WY, shallow)),
        write("[V2 WATER RISE] Cell (", WX, ",", WY, ") flooded: land -> shallow."), nl.
    flood_cell_step(WX, WY, shallow) :-
        not(agent_pos(WX, WY)), not(any_survivor_at(WX, WY)), !,
        retract(terrain(WX, WY, shallow)), !, assert(terrain(WX, WY, deep)),
        write("[V2 WATER RISE] Cell (", WX, ",", WY, ") surged: shallow -> deep (HAZARD!)."), nl,
        retract_safe_if_any(WX, WY), retract_visited_if_any(WX, WY).
    flood_cell_step(_, _, _).

    /* --- DISPLAY: 8x8 ASCII MAP & MISSION REPORT --- */
    print_step_view(WhyMsg) :-
        write(WhyMsg), nl, boat_load(Load),
        rescued_count(child, RC), rescued_count(elder, RE), rescued_count(adult, RA),
        TotR = RC + RE + RA,
        write("Boat: ", Load, "/2 ("), show_carrying_list(Load),
        write(") | Rescued: ", TotR, " [C:", RC, " E:", RE, " A:", RA, "]"), nl,
        print_agent_map.

    print_agent_map :-
        write("    1 2 3 4 5 6 7 8"), nl, write("  +-----------------+"), nl,
        print_map_rows(1), write("  +-----------------+"), nl,
        write("Legend: A=Agent .=Unknown S=Safe X=Hazard H=Survivor B=Shelter"), nl.

    print_map_rows(9) :- !.
    print_map_rows(Y) :-
        write(Y, " | "), print_map_cols(1, Y), write("|"), nl, !,
        NY = Y + 1, print_map_rows(NY).

    print_map_cols(9, _) :- !.
    print_map_cols(X, Y) :-
        cell_symbol(X, Y, Ch), !, write(Ch, " "), NX = X + 1, print_map_cols(NX, Y).

    cell_symbol(X, Y, 'A') :- agent_pos(X, Y), !. cell_symbol(X, Y, 'H') :- seen_survivor(X, Y, _), !.
    cell_symbol(X, Y, 'B') :- visited(X, Y), terrain(X, Y, shelter), !. cell_symbol(X, Y, 'X') :- hazard_cell(X, Y), !.
    cell_symbol(X, Y, 'S') :- safe_cell(X, Y), !. cell_symbol(_, _, '.').

    print_true_map :-
        write("    1 2 3 4 5 6 7 8"), nl, write("  +-----------------+"), nl,
        print_true_rows(1), write("  +-----------------+"), nl,
        write("True Map: B=Shelter .=Land ~=Shallow D=Deep C=Collapsed *=Survivor"), nl.

    print_true_rows(9) :- !.
    print_true_rows(Y) :- write(Y, " | "), print_true_cols(1, Y), write("|"), nl, !, NY = Y + 1, print_true_rows(NY).
    print_true_cols(9, _) :- !.
    print_true_cols(X, Y) :- true_symbol(X, Y, Ch), !, write(Ch, " "), NX = X + 1, print_true_cols(NX, Y).

    true_symbol(X, Y, '*') :- survivor(X, Y, _), !.
    true_symbol(X, Y, Ch) :- terrain(X, Y, T), !, terrain_char(T, Ch).
    true_symbol(_, _, '?').

    terrain_char(shelter, 'B') :- !. terrain_char(land, '.') :- !.
    terrain_char(shallow, '~') :- !. terrain_char(deep, 'D') :- !.
    terrain_char(collapsed, 'C') :- !. terrain_char(_, '?').

    print_report :-
        nl, write("================================================================"), nl,
        write("                       MISSION REPORT                           "), nl,
        write("================================================================"), nl,
        step_count(Steps),
        rescued_count(child, RC), rescued_count(elder, RE), rescued_count(adult, RA),
        TotR = RC + RE + RA,
        count_grid_stats(1, 1, 0, 0, 0, SafeCnt, HazCnt, FrontCnt),
        Avoided = HazCnt + FrontCnt,
        write("Survivors Rescued   : ", TotR, " (C:", RC, ", E:", RE, ", A:", RA, ")"), nl,
        write("Total Steps Taken   : ", Steps), nl,
        write("Safe Cells Mapped   : ", SafeCnt, " / 64 | Hazards Proven: ", HazCnt), nl,
        write("Risky Moves Avoided : ", Avoided), nl, nl,
        print_true_map, count_remaining_survivors(0, RemSurv),
        write("Unrescued Remaining : ", RemSurv), nl,
        write("================================================================"), nl.

    count_grid_stats(9, _, S, H, F, S, H, F) :- !.
    count_grid_stats(X, 9, S, H, F, OutS, OutH, OutF) :- !,
        NX = X + 1, count_grid_stats(NX, 1, S, H, F, OutS, OutH, OutF).
    count_grid_stats(X, Y, S, H, F, OutS, OutH, OutF) :-
        classify_stat_cell(X, Y, S, H, F, S1, H1, F1), !,
        NY = Y + 1, count_grid_stats(X, NY, S1, H1, F1, OutS, OutH, OutF).

    classify_stat_cell(X, Y, S, H, F, S1, H, F) :- safe_cell(X, Y), !, S1 = S + 1.
    classify_stat_cell(X, Y, S, H, F, S, H1, F) :- hazard_cell(X, Y), !, H1 = H + 1.
    classify_stat_cell(X, Y, S, H, F, S, H, F1) :- adj_visited_warning(X, Y), !, F1 = F + 1.
    classify_stat_cell(_, _, S, H, F, S, H, F).

    adj_visited_warning(X, Y) :- nbr(X, Y, VX, VY), visited(VX, VY), has_warning(VX, VY), !.

    count_remaining_survivors(InN, OutN) :-
        retract(survivor(_, _, _)), !, N1 = InN + 1, count_remaining_survivors(N1, OutN).
    count_remaining_survivors(N, N).

goal
    run.
