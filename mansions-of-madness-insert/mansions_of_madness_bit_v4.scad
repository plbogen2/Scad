/*
 * Mansions of Madness (2nd Edition) — Complete 20-Tray Labeled Flat-Lay Core-Box Organizer
 * Built for The Boardgame Insert Toolkit (BIT) v4.18.1 + Custom 2-Manifold Companion Modules:
 *   https://github.com/dppdppd/The-Boardgame-Insert-Toolkit
 *
 * LIBRARY & MULTICOLOR (BONDTECH INDX) NOTE:
 *   - Uses BIT v4.18.1 (`boardgame_insert_toolkit_lib.4.18.1.scad`) with native `PRINT_GROUP`
 *     multi-material exports (`"body"` + `"labels"`) and built-in `G_VALIDATE_KEYS_B` checks.
 *   - Three custom 2-manifold companion modules mirror the same `g_print_group` selector
 *     (`""` single-color debossed, `"body"` recessed body, `"labels"` flush-fit positive inlays):
 *       * `MakeDebossedDividers()`: 5 solid-backed A-Z tabs (zero loose A/D/R stencil islands).
 *       * `MakeLabeledFlatLayTray()` / `MakeDualLabeledOverflowTray()`: 7 shallow flat-lay trays
 *         (23 labeled Small Monster type bays + 54 labeled Investigator positions covering all
 *         24 2e, 16 1e plastic, and 16 1e resin minis including future Forbidden Alchemy; the 2
 *         future FA overflow lanes for Darrell Simmons & Vincent Lee each hold 1 plastic+resin pair).
 *       * `MakePersonTokensDisplayBox()` / `MakePersonTokensDisplayLid()`: 72 wells + hex lid.
 *
 * 3D FLAT-DECK PACKING SUMMARY (286 x 286 x 128 mm interior; 7 kept FS-MAN + 13 new PLA = 20 trays):
 *   Kept Folded Space (FS-MAN) tray sizes calibrated to +/-2 mm from `FS-MAN_Official.pdf`:
 *     - L1 kept foam: Tray 8a (141x108x65), Tray 8b (141x108x65), Tray 7 (108x80x72), Tray 13 (108x98x75)
 *     - L2 kept foam (rearranged for 112 mm flat deck):
 *         Tray 2 (98x108x25) + Tray 5 rotated 90 deg (78x108x22) on Tray 8a -> Z = 112 mm
 *         Tray 4 (109x77x36) on Tray 7 -> Z = 108 mm
 *     - L1 new PLA (Back-Right Cavern -> Z = 64.0 mm):
 *         sheets_wall_id (174x76x24, Z=0..24) -> inv_1e_resin (174x76x20, Z=24..44) -> inv_1e_plastic (174x76x20, Z=44..64)
 *         monster_bases_rack (174x96x64, Z=0..64)
 *     - L2 new PLA (all flush at Z = 112.0 mm):
 *         inv_2e_bot (105.6x96x18.5, Z=75..93.5) -> inv_2e_top (105.6x96x18.5, Z=93.5..112) on FS Tray 13
 *         small_monsters_bot (184x108x21, Z=65..86) -> small_monsters_top (184x108x26, Z=86..112) on FS 8a/8b
 *         monster_tiles_az (174x106x48, Z=64..112)
 *         clues_solo (56x66x24) + inv_overflow (116x66x24) at Z=64..88 -> hazards_4lane (174x66x24, Z=88..112)
 *     - L3 new PLA (Full Top Deck): person_tokens_display (255.6x227.6x7.8) at Z = 112..119.8 mm
 *       -> 8.2 mm clearance under the 128 mm box lid for rulebooks (zero lid lift).
 *
 * Target printer: Prusa CORE One L+ with Bondtech INDX (298 x 275 x 330 mm usable INDX build volume).
 *
 * Usage:
 *   Single-color STL:  openscad -o tray.stl -D 'g_isolated_print_box="small_monsters_top"' mansions_of_madness_bit_v4.scad
 *   INDX body STL:     openscad -o tray_body.stl -D 'g_isolated_print_box="small_monsters_top"' -D 'g_print_group="body"' mansions_of_madness_bit_v4.scad
 *   INDX labels STL:   openscad -o tray_labels.stl -D 'g_isolated_print_box="small_monsters_top"' -D 'g_print_group="labels"' mansions_of_madness_bit_v4.scad
 *   Person box / lid:  add -D g_b_print_lid=false (box) or -D g_b_print_box=false (lid), -D fn=24
 */

include <boardgame_insert_toolkit_lib.4.18.1.scad>;

// =============================================================================
// GLOBAL BIT v4 PRINT & RENDER CONTROLS
// =============================================================================
g_isolated_print_box = "";      // Target tray name, or "" for full interactive layout
g_print_group        = "";      // "" = single-color debossed, "body" = recessed body, "labels" = flush inlays
g_b_print_lid        = true;    // For person_tokens_display: include honeycomb lid
g_b_print_box        = true;    // For person_tokens_display: include 72-well box

g_wall_thickness       = 1.8;
g_tolerance            = 0.15;
g_tolerance_detent_pos = 0.1;

wall              = g_wall_thickness;
div               = 1.2;        // Internal divider thickness
floor_t           = wall + 0.2; // 2.0 mm floor (1.6 mm solid backing under 0.4 mm floor text)
etch_depth        = 0.5;        // Exterior wall deboss / inlay depth (1.3 mm solid wall backing)
floor_etch_depth  = 0.4;        // Interior bay floor label deboss / inlay depth (1.6 mm solid floor backing)
div_tab_thickness = 1.4;
label_font        = "Liberation Sans:style=Bold";

// =============================================================================
// ETCHED EXTERIOR BOX-LOCATION LABELS (`the_sheep` pattern)
// =============================================================================
loc_clues      = "L2A | CLUES";
loc_hazards    = "L2B BACK-R | HAZARDS";
loc_tiles      = "L2 BACK-R | TILES";
loc_bases      = "L1 BACK-R | BASES";
loc_sheets     = "L1 BACK-R | SHEETS";
loc_wall_id    = "WALL / DOOR / ID";
loc_sm_bot     = "L2A FRONT-R | SM MONST 1";
loc_sm_top     = "L2B FRONT-R | SM MONST 2";
loc_inv_1e_res = "L1B BACK-R | RESIN 1E";
loc_inv_1e_pl  = "L1C BACK-R | 1E PLASTIC";
loc_inv_2e_bot = "L2A BACK-L | 2E CORE";
loc_inv_2e_top = "L2B BACK-L | 2E EXP";
loc_inv_over   = "L2A BACK-R | HJ/POTS/FA";
loc_person     = "L3 TOP | PERSON TOKENS";

// =============================================================================
// ENVELOPE BOUNDS (2e Core Box + Prusa CORE One L+ with Bondtech INDX)
// =============================================================================
box_inner_xy  = 286.0;
box_inner_z   = 128.0;
printer_bed_x = 298.0;          // Confirmed Prusa CORE One L+ INDX usable X (prusa3d.com)
printer_bed_y = 275.0;          // Confirmed Prusa CORE One L+ INDX usable Y (prusa3d.com)
printer_bed_z = 330.0;          // Confirmed Prusa CORE One L+ INDX usable Z (prusa3d.com)

function fits_bed(x, y, z) =
    ((x <= printer_bed_x && y <= printer_bed_y) ||
     (y <= printer_bed_x && x <= printer_bed_y)) &&
    z <= printer_bed_z;

// =============================================================================
// USER-TUNABLE DIMENSIONS (20-TRAY LABELED FLAT-LAY LAYOUT)
// =============================================================================
// 1. Clues Solo Scoop Tray (L2A BACK-R under hazards_4lane -> 56.0 x 66.0 x 24.0 mm)
clues_x = 52.4;
clues_y = 62.4;
clues_z = 22.0;

// 2. Asymmetric 4-Lane Hazard Tray (L2B BACK-R -> 174.0 x 66.0 x 24.0 mm; flush at Z = 112 mm)
hazard_y         = 62.4;
hazard_z         = 22.0;
hazard_rift_x    = 50.0;
hazard_fire_x    = 46.0;
hazard_rubble_x  = 42.0;
hazard_barric_x  = 28.8;

// 3. 2-Lane A-Z Monster Tile Caddy (L2 BACK-R -> 174.0 x 106.0 x 48.0 mm; flush at Z = 112 mm)
tile_len         = 170.4;
tile_sm_w        = 46.0;
tile_lg_w        = 55.2;
monster_tile_z   = 46.0;

// 4. Hybrid Monster Bases Rack (L1 BACK-R -> 174.0 x 96.0 x 64.0 mm)
base_large_x      = 72.0;
base_large_y      = 92.4;
base_small_x      = 97.2;
base_small_lane_y = 45.6;
base_rack_z       = 62.0;

// 5. Deep Investigator Sheet Well + Wall/Door & ID Bins (L1 BACK-R -> 174.0 x 76.0 x 24.0 mm)
//    22.0 mm inner depth vs. FS Tray 12's 15 mm (fits ~48+ sheets including 4 future Forbidden Alchemy sheets).
wall_door_bin_x = 28.0;
sheet_w         = 122.0;
id_token_bin_x  = 18.0;
sheet_d         = 72.4;
sheet_stack_h   = 22.0;

// 6. Labeled Flat-Lay Small Monsters 2-Stack (184.0 x 108.0 x 47.0 mm total on FS 8a/8b)
sm_total_x     = 184.0;
sm_total_y     = 108.0;
sm_bot_total_z = 21.0;          // 19.0 mm inner depth (12 flat humanoid/undead type bays)
sm_top_total_z = 26.0;          // 24.0 mm inner depth (11 bays: 6 front + 5 wide back for Mi-Go/Hounds/Cultists)
sm_row_y       = (sm_total_y - 2 * wall - div) / 2; // 51.6 mm

// 7. Labeled Flat-Lay Investigators (5 trays -> 54 named positions for 56 minis: 2e + 1e plastic + 1e resin + FA)
inv_1e_total_x = 174.0;
inv_1e_total_y = 76.0;
inv_1e_total_z = 20.0;          // 18.0 mm inner depth each (2 stacked = 40.0 mm above 24.0 mm sheets -> Z = 64.0 mm)
inv_1e_row_y   = (inv_1e_total_y - 2 * wall - div) / 2; // 35.6 mm

inv_2e_total_x = 105.6;
inv_2e_total_y = 96.0;
inv_2e_total_z = 18.5;          // 16.5 mm inner depth each (2 stacked = 37.0 mm on 75.0 mm FS Tray 13 -> Z = 112.0 mm)
inv_2e_row_y   = (inv_2e_total_y - 2 * wall - div) / 2; // 45.6 mm

inv_ov_total_x = 116.0;
inv_ov_total_y = 66.0;
inv_ov_total_z = 24.0;          // 22.0 mm inner depth (5 dual-labeled head-to-toe lanes = 10 named spots for HJ/PotS/FA)
inv_ov_row_y   = inv_ov_total_y - 2 * wall; // 62.4 mm

// 8. Full-Deck Face-Up Person Token Display Tray (L3 TOP -> 255.6 x 227.6 x 7.8 mm)
person_cols       = 9;
person_rows       = 8;
person_token_dia  = 26.0;
person_well_gap   = 2.0;
person_well_z     = 4.0;
person_lid_height = 1.8;
person_lip_wall   = 1.4;
person_stackable  = false;

// Divider strip parameters (5 staggered debossed tabs: A-C, D-G, H-M, N-R, S-Z)
div_labels  = [ "A-C", "D-G", "H-M", "N-R", "S-Z" ];
div_w       = tile_sm_w - 0.8;  // 45.2 mm
div_h       = 37.5;
div_tab_w   = 14.0;
div_tab_h   = 8.0;
div_gap_y   = 2.0;
div_strip_y = len(div_labels) * (div_h + div_tab_h) + (len(div_labels) - 1) * div_gap_y;

// =============================================================================
// SLOT LABEL TABLES (Monster & Investigator Roster — 2e + 1e Core + CotW + FA)
// =============================================================================
rows_sm_bot = [
    [ sm_row_y, [ ["HYBRID", "(4)"], ["THRALL", "(4)"], ["ZOMBIE", "(4)"], ["GHOST", "(2)"], ["WRAITH", "(2)"], ["SKELETON", "(2)"] ] ],
    [ sm_row_y, [ ["PRIEST", "DAGON"], ["CULT", "LEADER"], ["HIRED", "GUN (2)"], ["WARLOCK", "(2)"], ["MANIAC", "(2)"], ["HUNTING", "D.O. (2)"] ] ],
];

rows_sm_top = [
    [ sm_row_y, [ ["WITCH", "(2)"], ["DARK", "DRUID"], ["WIZARD", "(1)"], ["CHILD", "GOAT"], ["SERPENT", "(3)"], ["CRAWLING", "[FA] (2)"] ] ],
    [ sm_row_y, [ ["CULTIST", "(6+6)"], ["DEEP", "ONE (4)"], ["MI-GO", "(2)"], ["HOUND", "TIND."], ["GOAT", "SPAWN"] ] ],
];

rows_inv_1e = [
    [ inv_1e_row_y, [ ["JENNY", "BARNES"], ["JOE", "DIAMOND"], ["GLORIA", "GOLDBG"], ["SISTER", "MARY"], ["MICHAEL", "MCGLEN"], ["ASHCAN", "PETE"], ["HARVEY", "WALTERS"] ] ],
    [ inv_1e_row_y, [ ["KATE", "WINTHRP"], ["MONTEREY", "JACK"], ["BOB", "JENKINS"], ["AMANDA", "SHARPE"], ["MANDY", "THOMPSN"], ["CAROLYN", "FERN FA"], ["DEXTER", "DRAKE FA"] ] ],
];

rows_inv_2e_bot = [
    [ inv_2e_row_y, [ ["AGATHA", "CRANE"], ["CARSON", "SINCLR"], ["FATHER", "MATEO"], ["MINH", "THI PHAN"] ] ],
    [ inv_2e_row_y, [ ["PRESTON", "FAIRMNT"], ["RITA", "YOUNG"], ["WENDY", "ADAMS"], ["WILLIAM", "YORICK"] ] ],
];

rows_inv_2e_top = [
    [ inv_2e_row_y, [ ["AKACHI", "ONYELE"], ["WILSON", "RICHRDS"], ["FINN", "EDWARDS"], ["DIANA", "STANLEY"] ] ],
    [ inv_2e_row_y, [ ["TOMMY", "MULDOON"], ["MARIE", "LAMBEAU"], ["LILY", "CHEN"], ["CHARLIE", "KANE"] ] ],
];

// 5 dual-labeled head-to-toe lanes (front_label, back_label) -> 10 named spots for HJ, PotS, and remaining 2 FA investigators
lanes_inv_overflow = [
    [ ["AGNES", "BAKER"],     ["JIM", "CULVER"] ],
    [ ["SILAS", "MARSH"],     ["TRISH", "SCARBR"] ],
    [ ["DANIELA", "REYES"],   ["LEO", "ANDERSN"] ],
    [ ["NORMAN", "WITHERS"],  ["URSULA", "DOWNS"] ],
    [ ["DARRELL", "SIMMONS"], ["VINCENT", "LEE FA"] ],
];

// =============================================================================
// COMPUTED EXTERIOR DIMENSIONS & FULL 20-TRAY 3D PACKING ASSERTIONS
// =============================================================================
clues_total_x   = clues_x + 2 * wall;
clues_total_y   = clues_y + 2 * wall;
clues_total_z   = clues_z + floor_t;

hazards_total_x = hazard_rift_x + hazard_fire_x + hazard_rubble_x + hazard_barric_x + 3 * div + 2 * wall;
hazards_total_y = hazard_y + 2 * wall;
hazards_total_z = hazard_z + floor_t;

tiles_total_x   = tile_len + 2 * wall;
tiles_total_y   = tile_sm_w + div + tile_lg_w + 2 * wall;
tiles_total_z   = monster_tile_z + floor_t;

bases_total_x   = base_large_x + div + base_small_x + 2 * wall;
bases_total_y   = base_large_y + 2 * wall;
bases_total_z   = base_rack_z + floor_t;

sheets_total_x  = wall_door_bin_x + sheet_w + id_token_bin_x + 2 * div + 2 * wall;
sheets_total_y  = sheet_d + 2 * wall;
sheets_total_z  = sheet_stack_h + floor_t;

person_total_x  = person_cols * person_token_dia + (person_cols - 1) * person_well_gap + 2 * wall + 2.0;
person_total_y  = person_rows * person_token_dia + (person_rows - 1) * person_well_gap + 2 * wall + 2.0;
person_total_z  = person_well_z + floor_t + person_lid_height;
person_stack_z  = person_stackable ? 2 * person_total_z : person_total_z;

// Full 20-box 3D placement table: [name, x0, y0, z0, dx, dy, dz]
placed_boxes = [
    // Kept FS-MAN Layer 1 (+/-2 mm calibrated from FS-MAN_Official.pdf)
    ["FS_Tray_8a",           0.0,   0.0,   0.0, 141.0, 108.0, 65.0],
    ["FS_Tray_8b",         141.0,   0.0,   0.0, 141.0, 108.0, 65.0],
    ["FS_Tray_7",            0.0, 108.0,   0.0, 108.0,  80.0, 72.0],
    ["FS_Tray_13",           0.0, 188.0,   0.0, 108.0,  98.0, 75.0],
    // Kept FS-MAN Layer 2 (rearranged for 112 mm flat deck)
    ["FS_Tray_2",            0.0,   0.0,  65.0,  98.0, 108.0, 25.0],
    ["FS_Tray_5_rot90",      0.0,   0.0,  90.0,  78.0, 108.0, 22.0],
    ["FS_Tray_4",            0.0, 108.0,  72.0, 109.0,  77.0, 36.0],
    // New 3D-Printed Layer 1 (Back-Right Cavern -> Z = 64.0 mm)
    ["sheets_wall_id",     110.0, 110.0,   0.0, sheets_total_x,  sheets_total_y,  sheets_total_z],
    ["inv_1e_resin",       110.0, 110.0,  24.0, inv_1e_total_x,  inv_1e_total_y,  inv_1e_total_z],
    ["inv_1e_plastic",     110.0, 110.0,  44.0, inv_1e_total_x,  inv_1e_total_y,  inv_1e_total_z],
    ["monster_bases_rack", 110.0, 188.0,   0.0, bases_total_x,   bases_total_y,   bases_total_z],
    // New 3D-Printed Layer 2 (all flush at Z = 112.0 mm)
    ["inv_2e_bot",           0.0, 188.0,  75.0, inv_2e_total_x,  inv_2e_total_y,  inv_2e_total_z],
    ["inv_2e_top",           0.0, 188.0,  93.5, inv_2e_total_x,  inv_2e_total_y,  inv_2e_total_z],
    ["small_monsters_bot", 100.0,   0.0,  65.0, sm_total_x,      sm_total_y,      sm_bot_total_z],
    ["small_monsters_top", 100.0,   0.0,  86.0, sm_total_x,      sm_total_y,      sm_top_total_z],
    ["monster_tiles_az",   110.0, 110.0,  64.0, tiles_total_x,   tiles_total_y,   tiles_total_z],
    ["clues_solo",         110.0, 218.0,  64.0, clues_total_x,   clues_total_y,   clues_total_z],
    ["inv_overflow",       168.0, 218.0,  64.0, inv_ov_total_x,  inv_ov_total_y,  inv_ov_total_z],
    ["hazards_4lane",      110.0, 218.0,  88.0, hazards_total_x, hazards_total_y, hazards_total_z],
    // New 3D-Printed Layer 3 (Full Top Deck, Z = 112.0..119.8 mm)
    ["person_tokens",       14.0,  28.0, 112.0, person_total_x,  person_total_y,  person_stack_z],
];

function boxes_overlap(a, b) =
    (min(a[1] + a[4], b[1] + b[4]) - max(a[1], b[1]) > 0.01) &&
    (min(a[2] + a[5], b[2] + b[5]) - max(a[2], b[2]) > 0.01) &&
    (min(a[3] + a[6], b[3] + b[6]) - max(a[3], b[3]) > 0.01);

function all_in_bounds(list, i = 0) =
    i >= len(list) ? true :
    (list[i][1] >= 0 && list[i][2] >= 0 && list[i][3] >= 0 &&
     list[i][1] + list[i][4] <= box_inner_xy + 0.01 &&
     list[i][2] + list[i][5] <= box_inner_xy + 0.01 &&
     list[i][3] + list[i][6] <= box_inner_z  + 0.01) &&
    all_in_bounds(list, i + 1);

function no_pair_overlaps(list, i = 0, j = 1) =
    i >= len(list) - 1 ? true :
    j >= len(list)     ? no_pair_overlaps(list, i + 1, i + 2) :
    (!boxes_overlap(list[i], list[j])) && no_pair_overlaps(list, i, j + 1);

assert(all_in_bounds(placed_boxes),    "One or more trays exceed 286 x 286 x 128 mm core box interior!");
assert(no_pair_overlaps(placed_boxes), "3D collision detected between two placed trays!");
assert(div_h + div_tab_h <= monster_tile_z, "Divider tab protrudes above monster_tiles_az rim!");
assert(abs(2 * base_small_lane_y + div - base_large_y) < 0.01, "Base rack small/large lane Y mismatch!");

echo(str("3D PACKING VERIFIED: 20 trays (7 kept FS-MAN + 13 new PLA), zero collisions, Max Z = ",
         placed_boxes[len(placed_boxes) - 1][3] + person_stack_z,
         " mm (clearance under ", box_inner_z, " mm lid = ",
         box_inner_z - (placed_boxes[len(placed_boxes) - 1][3] + person_stack_z), " mm)."));

// Prusa CORE One L+ INDX single-piece build-plate assertions (298 x 275 x 330 mm)
assert(fits_bed(clues_total_x,   clues_total_y,   clues_total_z),   "clues_solo exceeds INDX bed");
assert(fits_bed(hazards_total_x, hazards_total_y, hazards_total_z), "hazards_4lane exceeds INDX bed");
assert(fits_bed(tiles_total_x,   tiles_total_y,   tiles_total_z),   "monster_tiles_az exceeds INDX bed");
assert(fits_bed(div_w,           div_strip_y,     div_tab_thickness),"monster_tile_dividers exceeds INDX bed");
assert(fits_bed(bases_total_x,   bases_total_y,   bases_total_z),   "monster_bases_rack exceeds INDX bed");
assert(fits_bed(sheets_total_x,  sheets_total_y,  sheets_total_z),  "sheets_wall_id exceeds INDX bed");
assert(fits_bed(sm_total_x,      sm_total_y,      sm_bot_total_z),  "small_monsters_bot exceeds INDX bed");
assert(fits_bed(sm_total_x,      sm_total_y,      sm_top_total_z),  "small_monsters_top exceeds INDX bed");
assert(fits_bed(inv_1e_total_x,  inv_1e_total_y,  inv_1e_total_z),  "inv_1e tray exceeds INDX bed");
assert(fits_bed(inv_2e_total_x,  inv_2e_total_y,  inv_2e_total_z),  "inv_2e tray exceeds INDX bed");
assert(fits_bed(inv_ov_total_x,  inv_ov_total_y,  inv_ov_total_z),  "inv_overflow exceeds INDX bed");
assert(fits_bed(person_total_x,  person_total_y,  person_total_z),  "person_tokens_display exceeds INDX bed");

// =============================================================================
// CUSTOM 2-MANIFOLD LABELED FLAT-LAY TRAY MODULE (INDX PRINT_GROUP READY)
// =============================================================================
function row_y_offset(rows_cfg, r) =
    r <= 0 ? wall : row_y_offset(rows_cfg, r - 1) + rows_cfg[r - 1][0] + div;

module TwoLineTextExtrude(lines_arr, sz, h) {
    gap = sz * 1.35;
    linear_extrude(height = h) {
        if (len(lines_arr) == 1) {
            text(lines_arr[0], size = sz, font = label_font, halign = "center", valign = "center", $fn = 20);
        } else {
            translate([0,  gap / 2]) text(lines_arr[0], size = sz, font = label_font, halign = "center", valign = "center", $fn = 20);
            translate([0, -gap / 2]) text(lines_arr[1], size = sz, font = label_font, halign = "center", valign = "center", $fn = 20);
        }
    }
}

module FlatLayLabelGeometry(tx, tz, front_lbl, rows_cfg, front_lbl_size, slot_lbl_size, oversize = 0) {
    for (r = [0 : len(rows_cfg) - 1]) {
        row_d  = rows_cfg[r][0];
        labels = rows_cfg[r][1];
        n      = len(labels);
        bay_w  = (tx - 2 * wall - (n - 1) * div) / n;
        by     = row_y_offset(rows_cfg, r);

        for (c = [0 : n - 1]) {
            bx = wall + c * (bay_w + div);
            translate([bx + bay_w / 2, by + row_d / 2, floor_t - floor_etch_depth])
                rotate([0, 0, 90])
                    TwoLineTextExtrude(labels[c], slot_lbl_size, floor_etch_depth + oversize);
        }
    }
    translate([tx / 2, etch_depth, tz / 2])
        rotate([90, 0, 0])
            linear_extrude(height = etch_depth + oversize)
                text(front_lbl, size = front_lbl_size, font = label_font, halign = "center", valign = "center", $fn = 24);
}

module MakeLabeledFlatLayTray(tx, ty, tz, front_lbl, rows_cfg, front_lbl_size = 4.8, slot_lbl_size = 3.2, print_group = g_print_group) {
    if (print_group == "labels") {
        FlatLayLabelGeometry(tx, tz, front_lbl, rows_cfg, front_lbl_size, slot_lbl_size, oversize = 0);
    } else {
        difference() {
            cube([tx, ty, tz]);
            for (r = [0 : len(rows_cfg) - 1]) {
                row_d  = rows_cfg[r][0];
                labels = rows_cfg[r][1];
                n      = len(labels);
                bay_w  = (tx - 2 * wall - (n - 1) * div) / n;
                by     = row_y_offset(rows_cfg, r);
                for (c = [0 : n - 1]) {
                    bx = wall + c * (bay_w + div);
                    translate([bx, by, floor_t])
                        cube([bay_w, row_d, tz - floor_t + 0.2]);
                }
            }
            FlatLayLabelGeometry(tx, tz, front_lbl, rows_cfg, front_lbl_size, slot_lbl_size, oversize = 0.15);
        }
    }
}

module OverflowLabelGeometry(tx, ty, tz, front_lbl, lanes_cfg, front_lbl_size, slot_lbl_size, oversize = 0) {
    n     = len(lanes_cfg);
    bay_w = (tx - 2 * wall - (n - 1) * div) / n;
    row_d = ty - 2 * wall;

    for (c = [0 : n - 1]) {
        bx = wall + c * (bay_w + div);
        translate([bx + bay_w / 2, wall + row_d * 0.26, floor_t - floor_etch_depth])
            rotate([0, 0, 90])
                TwoLineTextExtrude(lanes_cfg[c][0], slot_lbl_size, floor_etch_depth + oversize);
        translate([bx + bay_w / 2, wall + row_d * 0.74, floor_t - floor_etch_depth])
            rotate([0, 0, 90])
                TwoLineTextExtrude(lanes_cfg[c][1], slot_lbl_size, floor_etch_depth + oversize);
    }
    translate([tx / 2, etch_depth, tz / 2])
        rotate([90, 0, 0])
            linear_extrude(height = etch_depth + oversize)
                text(front_lbl, size = front_lbl_size, font = label_font, halign = "center", valign = "center", $fn = 24);
}

module MakeDualLabeledOverflowTray(tx, ty, tz, front_lbl, lanes_cfg, front_lbl_size = 4.5, slot_lbl_size = 2.7, print_group = g_print_group) {
    n     = len(lanes_cfg);
    bay_w = (tx - 2 * wall - (n - 1) * div) / n;
    row_d = ty - 2 * wall;

    if (print_group == "labels") {
        OverflowLabelGeometry(tx, ty, tz, front_lbl, lanes_cfg, front_lbl_size, slot_lbl_size, oversize = 0);
    } else {
        difference() {
            cube([tx, ty, tz]);
            for (c = [0 : n - 1]) {
                bx = wall + c * (bay_w + div);
                translate([bx, wall, floor_t])
                    cube([bay_w, row_d, tz - floor_t + 0.2]);
            }
            OverflowLabelGeometry(tx, ty, tz, front_lbl, lanes_cfg, front_lbl_size, slot_lbl_size, oversize = 0.15);
        }
    }
}

// =============================================================================
// CUSTOM DEBOSSED DIVIDERS (Solid-backed A-Z tabs, INDX PRINT_GROUP ready)
// =============================================================================
module RoundedRect2D(w, h, r) {
    hull() {
        translate([r, r])         circle(r = r, $fn = 20);
        translate([w - r, r])     circle(r = r, $fn = 20);
        translate([w - r, h - r]) circle(r = r, $fn = 20);
        translate([r, h - r])     circle(r = r, $fn = 20);
    }
}

module DividerLabelSolids(oversize = 0) {
    step_y = div_h + div_tab_h + div_gap_y;
    for (i = [0 : len(div_labels) - 1]) {
        tab_slot = i % 3;
        tab_x = tab_slot * (div_w - div_tab_w) / 2;
        translate([tab_x + div_tab_w / 2, i * step_y + div_h + div_tab_h / 2 - 0.5, div_tab_thickness - etch_depth])
            linear_extrude(height = etch_depth + oversize)
                text(div_labels[i], size = 4.0, font = label_font, halign = "center", valign = "center", $fn = 24);
    }
}

module MakeDebossedDividers(print_group = g_print_group) {
    step_y = div_h + div_tab_h + div_gap_y;
    if (print_group == "labels") {
        DividerLabelSolids(oversize = 0);
    } else {
        difference() {
            for (i = [0 : len(div_labels) - 1]) {
                tab_slot = i % 3;
                tab_x = tab_slot * (div_w - div_tab_w) / 2;
                translate([0, i * step_y, 0]) {
                    linear_extrude(height = div_tab_thickness) {
                        union() {
                            RoundedRect2D(div_w, div_h, 3.0);
                            translate([tab_x, div_h - 3.0])
                                RoundedRect2D(div_tab_w, div_tab_h + 3.0, 2.5);
                        }
                    }
                }
            }
            DividerLabelSolids(oversize = 0.1);
        }
    }
}

// =============================================================================
// CUSTOM 2-MANIFOLD PERSON TOKEN DISPLAY TRAY & FULL-COVERAGE HEX LID
// =============================================================================
module PersonBottomLabel(oversize = 0) {
    translate([person_total_x / 2, person_total_y / 2, -oversize])
        linear_extrude(height = etch_depth + oversize)
            mirror([1, 0, 0])
                text(loc_person, size = 7.0, font = label_font, halign = "center", valign = "center", $fn = fn);
}

module MakePersonTokensDisplayBox(print_group = g_print_group) {
    grid_x = person_cols * person_token_dia + (person_cols - 1) * person_well_gap;
    grid_y = person_rows * person_token_dia + (person_rows - 1) * person_well_gap;
    x0     = (person_total_x - grid_x) / 2 + person_token_dia / 2;
    y0     = (person_total_y - grid_y) / 2 + person_token_dia / 2;
    pitch  = person_token_dia + person_well_gap;

    if (print_group == "labels") {
        PersonBottomLabel(oversize = 0);
    } else {
        difference() {
            cube([person_total_x, person_total_y, person_total_z]);

            for (cx = [0 : person_cols - 1]) {
                for (cy = [0 : person_rows - 1]) {
                    translate([x0 + cx * pitch, y0 + cy * pitch, floor_t])
                        cylinder(d = person_token_dia, h = person_well_z + person_lid_height + 0.2, $fn = fn);
                }
            }

            translate([person_lip_wall, person_lip_wall, floor_t + person_well_z])
                cube([person_total_x - 2 * person_lip_wall,
                      person_total_y - 2 * person_lip_wall,
                      person_lid_height + 0.2]);

            translate([person_total_x / 2 - 12.0, -0.1, floor_t + person_well_z])
                cube([24.0, person_lip_wall + 0.2, person_lid_height + 0.2]);

            PersonBottomLabel(oversize = 0.05);
        }
    }
}

module MakePersonTokensDisplayLid(print_group = g_print_group) {
    if (print_group != "labels") {
        lid_x     = person_total_x - 2 * person_lip_wall - 2 * g_tolerance;
        lid_y     = person_total_y - 2 * person_lip_wall - 2 * g_tolerance;
        lid_frame = 4.0;
        hex_r     = 7.5;    // 15.0 mm max vertex-to-vertex opening (< 25 mm Person tokens)
        hex_web   = 1.6;
        dy        = hex_r * sqrt(3) + hex_web;
        dx        = dy * sqrt(3) / 2;

        usable_x  = lid_x - 2 * (lid_frame + hex_r);
        usable_y  = lid_y - 2 * (lid_frame + hex_r);
        n_cols    = floor(usable_x / dx) + 1;
        n_rows    = floor(usable_y / dy) + 1;
        x_start   = lid_x / 2 - ((n_cols - 1) * dx) / 2;
        y_start   = lid_y / 2 - ((n_rows - 1) * dy) / 2;

        render() linear_extrude(height = person_lid_height) {
            difference() {
                square([lid_x, lid_y]);
                for (col = [0 : n_cols - 1]) {
                    for (row = [0 : n_rows - 1]) {
                        cx = x_start + col * dx;
                        cy = y_start + row * dy + ((col % 2 == 1) ? dy / 2 : 0);
                        if (cx - hex_r >= lid_frame && cx + hex_r <= lid_x - lid_frame &&
                            cy - hex_r >= lid_frame && cy + hex_r <= lid_y - lid_frame) {
                            translate([cx, cy]) circle(r = hex_r, $fn = 6);
                        }
                    }
                }
            }
        }
    }
}

// =============================================================================
// BIT v4.18.1 DATA DEFINITIONS (5 NON-FLAT-LAY OPEN TRAYS WITH PRINT_GROUP)
// =============================================================================
bit_v4_box_names = [
    "clues_solo",
    "hazards_4lane",
    "monster_tiles_az",
    "monster_bases_rack",
    "sheets_wall_id",
];

function is_bit_v4_box(name) = len(search([name], bit_v4_box_names)) > 0 && search([name], bit_v4_box_names)[0] != [];

data =
[
    [ G_WALL_THICKNESS,       wall ],
    [ G_TOLERANCE,            g_tolerance ],
    [ G_TOLERANCE_DETENT_POS, g_tolerance_detent_pos ],
    [ G_DEFAULT_FONT,         label_font ],
    [ G_PRINT_TYPES,          [ BOX ] ],
    [ G_PRINT_BOXES,          is_bit_v4_box(g_isolated_print_box) ? g_isolated_print_box : "" ],
    [ G_VALIDATE_KEYS_B,      t ],

    // 1. Standalone Clue Scoop Tray (L2A BACK-R -> 56.0 x 66.0 x 24.0 mm)
    [ OBJECT_BOX,
        [ NAME,         "clues_solo" ],
        [ PRINT_GROUP,  "body" ],
        [ BOX_SIZE_XYZ, [ clues_total_x, clues_total_y, clues_total_z ] ],
        [ BOX_NO_LID_B, t ],
        [ LABEL,
            [ PRINT_GROUP,   "labels" ],
            [ LBL_TEXT,      loc_clues ],
            [ LBL_PLACEMENT, FRONT ],
            [ LBL_SIZE,      4.2 ],
            [ LBL_DEPTH,     etch_depth ],
            [ LBL_FONT,      label_font ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ clues_x, clues_y, clues_z ] ],
            [ FTR_SHAPE,                FILLET ],
            [ FTR_FILLET_RADIUS,        8 ],
            [ FTR_SHAPE_AXIS,           Y ],
            [ POSITION_XY,              [ CENTER, CENTER ] ],
        ],
    ],

    // 2. Asymmetric 4-Lane Hazard Tray (L2B BACK-R -> 174.0 x 66.0 x 24.0 mm)
    [ OBJECT_BOX,
        [ NAME,         "hazards_4lane" ],
        [ PRINT_GROUP,  "body" ],
        [ BOX_SIZE_XYZ, [ hazards_total_x, hazards_total_y, hazards_total_z ] ],
        [ BOX_NO_LID_B, t ],
        [ LABEL,
            [ PRINT_GROUP,   "labels" ],
            [ LBL_TEXT,      loc_hazards ],
            [ LBL_PLACEMENT, FRONT ],
            [ LBL_SIZE,      5.5 ],
            [ LBL_DEPTH,     etch_depth ],
            [ LBL_FONT,      label_font ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ hazard_rift_x, hazard_y, hazard_z ] ],
            [ FTR_SHAPE,                FILLET ],
            [ FTR_FILLET_RADIUS,        8 ],
            [ FTR_SHAPE_AXIS,           X ],
            [ POSITION_XY,              [ 0, 0 ] ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ hazard_fire_x, hazard_y, hazard_z ] ],
            [ FTR_SHAPE,                FILLET ],
            [ FTR_FILLET_RADIUS,        8 ],
            [ FTR_SHAPE_AXIS,           X ],
            [ POSITION_XY,              [ hazard_rift_x + div, 0 ] ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ hazard_rubble_x, hazard_y, hazard_z ] ],
            [ FTR_SHAPE,                FILLET ],
            [ FTR_FILLET_RADIUS,        8 ],
            [ FTR_SHAPE_AXIS,           X ],
            [ POSITION_XY,              [ hazard_rift_x + hazard_fire_x + 2 * div, 0 ] ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ hazard_barric_x - 0.01, hazard_y, hazard_z ] ],
            [ FTR_SHAPE,                FILLET ],
            [ FTR_FILLET_RADIUS,        8 ],
            [ FTR_SHAPE_AXIS,           X ],
            [ POSITION_XY,              [ hazard_rift_x + hazard_fire_x + hazard_rubble_x + 3 * div, 0 ] ],
        ],
    ],

    // 3. 2-Lane A-Z Monster Tile Caddy (L2 BACK-R -> 174.0 x 106.0 x 48.0 mm)
    [ OBJECT_BOX,
        [ NAME,         "monster_tiles_az" ],
        [ PRINT_GROUP,  "body" ],
        [ BOX_SIZE_XYZ, [ tiles_total_x, tiles_total_y, tiles_total_z ] ],
        [ BOX_NO_LID_B, t ],
        [ LABEL,
            [ PRINT_GROUP,   "labels" ],
            [ LBL_TEXT,      loc_tiles ],
            [ LBL_PLACEMENT, FRONT ],
            [ LBL_SIZE,      6.0 ],
            [ LBL_DEPTH,     etch_depth ],
            [ LBL_FONT,      label_font ],
        ],
        [ LABEL,
            [ PRINT_GROUP,   "labels" ],
            [ LBL_TEXT,      loc_tiles ],
            [ LBL_PLACEMENT, BACK ],
            [ LBL_SIZE,      6.0 ],
            [ LBL_DEPTH,     etch_depth ],
            [ LBL_FONT,      label_font ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ tile_len - 0.01, tile_sm_w, monster_tile_z ] ],
            [ FTR_CUTOUT_SIDES_4B,      [ f, f, t, t ] ],
            [ FTR_CUTOUT_HEIGHT_PCT,    55 ],
            [ FTR_CUTOUT_WIDTH_PCT,     55 ],
            [ POSITION_XY,              [ 0, 0 ] ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ tile_len - 0.01, tile_lg_w, monster_tile_z ] ],
            [ FTR_CUTOUT_SIDES_4B,      [ f, f, t, t ] ],
            [ FTR_CUTOUT_HEIGHT_PCT,    55 ],
            [ FTR_CUTOUT_WIDTH_PCT,     55 ],
            [ POSITION_XY,              [ 0, tile_sm_w + div ] ],
        ],
    ],

    // 4. Hybrid Monster Bases Rack (L1 BACK-R -> 174.0 x 96.0 x 64.0 mm)
    [ OBJECT_BOX,
        [ NAME,         "monster_bases_rack" ],
        [ PRINT_GROUP,  "body" ],
        [ BOX_SIZE_XYZ, [ bases_total_x, bases_total_y, bases_total_z ] ],
        [ BOX_NO_LID_B, t ],
        [ LABEL,
            [ PRINT_GROUP,   "labels" ],
            [ LBL_TEXT,      loc_bases ],
            [ LBL_PLACEMENT, FRONT ],
            [ LBL_SIZE,      6.0 ],
            [ LBL_DEPTH,     etch_depth ],
            [ LBL_FONT,      label_font ],
        ],
        [ LABEL,
            [ PRINT_GROUP,   "labels" ],
            [ LBL_TEXT,      loc_bases ],
            [ LBL_PLACEMENT, BACK ],
            [ LBL_SIZE,      6.0 ],
            [ LBL_DEPTH,     etch_depth ],
            [ LBL_FONT,      label_font ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ base_large_x, base_large_y, base_rack_z ] ],
            [ FTR_CUTOUT_SIDES_4B,      [ f, f, t, f ] ],
            [ FTR_CUTOUT_HEIGHT_PCT,    55 ],
            [ FTR_CUTOUT_WIDTH_PCT,     45 ],
            [ POSITION_XY,              [ 0, 0 ] ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 2 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ base_small_x, base_small_lane_y, base_rack_z ] ],
            [ FTR_PADDING_XY,           [ div, div ] ],
            [ FTR_CUTOUT_SIDES_4B,      [ f, f, f, t ] ],
            [ FTR_CUTOUT_HEIGHT_PCT,    55 ],
            [ FTR_CUTOUT_WIDTH_PCT,     50 ],
            [ POSITION_XY,              [ base_large_x + div, 0 ] ],
        ],
    ],

    // 5. Deep Investigator Sheet Well + Wall/Door & ID Bins (L1 BACK-R -> 174.0 x 76.0 x 24.0 mm)
    [ OBJECT_BOX,
        [ NAME,         "sheets_wall_id" ],
        [ PRINT_GROUP,  "body" ],
        [ BOX_SIZE_XYZ, [ sheets_total_x, sheets_total_y, sheets_total_z ] ],
        [ BOX_NO_LID_B, t ],
        [ LABEL,
            [ PRINT_GROUP,   "labels" ],
            [ LBL_TEXT,      loc_sheets ],
            [ LBL_PLACEMENT, FRONT ],
            [ LBL_SIZE,      5.0 ],
            [ LBL_DEPTH,     etch_depth ],
            [ LBL_FONT,      label_font ],
        ],
        [ LABEL,
            [ PRINT_GROUP,   "labels" ],
            [ LBL_TEXT,      loc_wall_id ],
            [ LBL_PLACEMENT, BACK ],
            [ LBL_SIZE,      5.0 ],
            [ LBL_DEPTH,     etch_depth ],
            [ LBL_FONT,      label_font ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ wall_door_bin_x, sheet_d, sheet_stack_h ] ],
            [ FTR_CUTOUT_SIDES_4B,      [ f, f, t, f ] ],
            [ FTR_CUTOUT_HEIGHT_PCT,    45 ],
            [ POSITION_XY,              [ 0, 0 ] ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ sheet_w, sheet_d, sheet_stack_h ] ],
            [ FTR_CUTOUT_SIDES_4B,      [ f, t, f, f ] ],
            [ FTR_CUTOUT_HEIGHT_PCT,    60 ],
            [ FTR_CUTOUT_WIDTH_PCT,     35 ],
            [ POSITION_XY,              [ wall_door_bin_x + div, 0 ] ],
        ],
        [ BOX_FEATURE,
            [ FTR_NUM_COMPARTMENTS_XY,  [ 1, 1 ] ],
            [ FTR_COMPARTMENT_SIZE_XYZ, [ id_token_bin_x - 0.01, sheet_d, sheet_stack_h ] ],
            [ FTR_CUTOUT_SIDES_4B,      [ f, f, f, t ] ],
            [ FTR_CUTOUT_HEIGHT_PCT,    45 ],
            [ POSITION_XY,              [ wall_door_bin_x + sheet_w + 2 * div, 0 ] ],
        ],
    ],
];

// =============================================================================
// TOP-LEVEL DISPATCH
// =============================================================================
if (g_isolated_print_box == "monster_tile_dividers") {
    MakeDebossedDividers();
} else if (g_isolated_print_box == "small_monsters_bot") {
    MakeLabeledFlatLayTray(sm_total_x, sm_total_y, sm_bot_total_z, loc_sm_bot, rows_sm_bot, 5.2, 3.6);
} else if (g_isolated_print_box == "small_monsters_top") {
    MakeLabeledFlatLayTray(sm_total_x, sm_total_y, sm_top_total_z, loc_sm_top, rows_sm_top, 5.5, 3.6);
} else if (g_isolated_print_box == "inv_1e_resin") {
    MakeLabeledFlatLayTray(inv_1e_total_x, inv_1e_total_y, inv_1e_total_z, loc_inv_1e_res, rows_inv_1e, 4.5, 3.0);
} else if (g_isolated_print_box == "inv_1e_plastic") {
    MakeLabeledFlatLayTray(inv_1e_total_x, inv_1e_total_y, inv_1e_total_z, loc_inv_1e_pl, rows_inv_1e, 4.5, 3.0);
} else if (g_isolated_print_box == "inv_2e_bot") {
    MakeLabeledFlatLayTray(inv_2e_total_x, inv_2e_total_y, inv_2e_total_z, loc_inv_2e_bot, rows_inv_2e_bot, 4.2, 3.2);
} else if (g_isolated_print_box == "inv_2e_top") {
    MakeLabeledFlatLayTray(inv_2e_total_x, inv_2e_total_y, inv_2e_total_z, loc_inv_2e_top, rows_inv_2e_top, 4.2, 3.2);
} else if (g_isolated_print_box == "inv_overflow") {
    MakeDualLabeledOverflowTray(inv_ov_total_x, inv_ov_total_y, inv_ov_total_z, loc_inv_over, lanes_inv_overflow, 4.5, 2.7);
} else if (g_isolated_print_box == "person_tokens_display") {
    if (g_b_print_box) MakePersonTokensDisplayBox();
    if (g_b_print_lid) translate([g_b_print_box ? person_total_x + 10 : 0, 0, 0]) MakePersonTokensDisplayLid();
} else if (is_bit_v4_box(g_isolated_print_box)) {
    Make(data, print_groups = g_print_group);
} else {
    // Interactive full layout (g_isolated_print_box == "") — shows all 13 trays + dividers + lid
    Make(data, print_groups = g_print_group);
    translate([-60, 0, 0]) MakeDebossedDividers();
    translate([0, -130, 0]) MakeLabeledFlatLayTray(sm_total_x, sm_total_y, sm_bot_total_z, loc_sm_bot, rows_sm_bot, 5.2, 3.6);
    translate([200, -130, 0]) MakeLabeledFlatLayTray(sm_total_x, sm_total_y, sm_top_total_z, loc_sm_top, rows_sm_top, 5.5, 3.6);
    translate([0, -230, 0]) MakeLabeledFlatLayTray(inv_1e_total_x, inv_1e_total_y, inv_1e_total_z, loc_inv_1e_res, rows_inv_1e, 4.5, 3.0);
    translate([190, -230, 0]) MakeLabeledFlatLayTray(inv_1e_total_x, inv_1e_total_y, inv_1e_total_z, loc_inv_1e_pl, rows_inv_1e, 4.5, 3.0);
    translate([380, -230, 0]) MakeDualLabeledOverflowTray(inv_ov_total_x, inv_ov_total_y, inv_ov_total_z, loc_inv_over, lanes_inv_overflow, 4.5, 2.7);
    translate([0, -345, 0]) MakeLabeledFlatLayTray(inv_2e_total_x, inv_2e_total_y, inv_2e_total_z, loc_inv_2e_bot, rows_inv_2e_bot, 4.2, 3.2);
    translate([120, -345, 0]) MakeLabeledFlatLayTray(inv_2e_total_x, inv_2e_total_y, inv_2e_total_z, loc_inv_2e_top, rows_inv_2e_top, 4.2, 3.2);
    if (g_b_print_box) translate([0, -600, 0]) MakePersonTokensDisplayBox();
    if (g_b_print_lid) translate([person_total_x + 15, -600, 0]) MakePersonTokensDisplayLid();
}
