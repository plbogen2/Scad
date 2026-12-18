# Mansions of Madness (2e Core + All 5 2e Exp + 1e Core + CotW + Future FA) — Core Box Organizer

Parametric OpenSCAD organizer built on **The Boardgame Insert Toolkit (BIT) v4.18.1** (`boardgame_insert_toolkit_lib.4.18.1.scad` bundled) with native **`PRINT_GROUP`** (`"body"` + `"labels"`) multi-material STL pairs for the **Prusa CORE One L+ with Bondtech INDX** (`298 × 275 × 330 mm` usable INDX build volume).

## Box Budget & Layout
- **Box:** Standard 2e Core Box (`286 × 286 × 128 mm` usable interior); map/room tiles live in a separate Box 2 ([MoM-Tiles-Organizer](https://github.com/plbogen2/MoM-Tiles-Organizer)).
- **20 Total Trays:** Keeps **7 Folded Space (`FS-MAN`) foam trays** (`8a, 8b, 7, 13, 2, 5, 4`) rearranged into a flat `112 mm` Layer 2 deck + **13 new 3D-printed PLA trays** (`29` INDX STLs = `14` `_body.stl` + `_labels.stl` pairs + `person_tokens_display_lid.stl`).
- **Height:** `119.8 mm` max stack (`8.2 mm` lid clearance for rulebooks, zero lid lift).

## PrusaSlicer Multi-Part INDX Workflow
Each of the 14 labeled parts exports as a matched coordinate pair (`<name>_body.stl` + `<name>_labels.stl`):
1. In PrusaSlicer, click **Add** and select both `<name>_body.stl` and `<name>_labels.stl` together.
2. When prompted *"Load these files as a single object with multiple parts?"*, click **Yes**.
3. Assign **Tool 0** (body filament) to `_body` and **Tool 1** (contrast label filament) to `_labels`.
   - Floor labels are `0.4 mm` deep (`2` layers at `0.20 mm` layer height).
   - Exterior `the_sheep` front/back wall labels are `0.5 mm` deep and `4.2–6.0 mm` tall (~`21–30` vertical layers on INDX; fast with docked nozzles, or omit `<name>_labels.stl` and print only `<name>_body.stl` if you want debossed single-color text).
4. **Print settings (`0.4 mm` nozzle):** `0.20 mm STRUCTURAL`, `3` perimeters, `15% Gyroid`, **no supports** on any part.
5. **Plate 6 dividers (multicolor vs. single-color):** For multicolor INDX, keep the paired 5-divider strip intact (`monster_tile_dividers_body.stl` + `monster_tile_dividers_labels.stl`, `45.2 × 235.5 mm`, rotated 90° to `235.5 × 45.2 mm` above `inv_overflow` on Plate 6 — do **not** run **Split → To objects** on the multicolor pair, which would detach the 15 tab glyphs to `z = 0`). Use **Split → To objects** only if printing single-color `monster_tile_dividers_body.stl` in a 3×2 grid.

## 6-Plate Build Layout (`298 × 275 mm` CORE One L+ INDX Bed, `10 mm` Gaps)

| Plate | Parts (import `_body.stl` + `_labels.stl` pairs) | Packed Footprint (X × Y) | Bed Margin (X / Y) | Max Z |
| :--- | :--- | :--- | :--- | :--- |
| **Plate 1** | `person_tokens_display_box` | `255.6 × 227.6 mm` | `42.4 / 47.4 mm` | `7.8 mm` |
| **Plate 2** | `person_tokens_display_lid` *(single-color)* | `252.5 × 224.5 mm` | `45.5 / 50.5 mm` | `1.8 mm` |
| **Plate 3** | `small_monsters_bot`, `small_monsters_top`, `inv_2e_bot` *(rot 90°)*, `inv_2e_top` *(rot 90°)* | `290.0 × 226.0 mm` | `8.0 / 49.0 mm` | `26.0 mm` |
| **Plate 4** | `inv_1e_resin`, `inv_1e_plastic`, `sheets_wall_id`, `hazards_4lane` *(rot 90°)*, `clues_solo` *(rot 90°)* | `250.0 × 248.0 mm` | `48.0 / 27.0 mm` | `24.0 mm` |
| **Plate 5** | `monster_tiles_az`, `monster_bases_rack` | `174.0 × 212.0 mm` | `124.0 / 63.0 mm` | `64.0 mm` |
| **Plate 6** | `inv_overflow`, `monster_tile_dividers` *(intact strip rot 90° for multicolor: `235.5 × 45.2 mm`)* | `235.5 × 121.2 mm` | `62.5 / 153.8 mm` | `24.0 mm` |

## Complete 13-Tray Labeled Flat-Lay & Location Map

### 7 Labeled Flat-Lay Trays (`0.4 mm` Floor Inlays)
1. **`small_monsters_bot`** (`184.0 × 108.0 × 21.0 mm`, `6 × 2 = 12` bays, `29.07 × 51.6 × 19.0 mm` inner) — `L2A FRONT-R | SM MONST 1`
   - Front: `HYBRID (4)` | `THRALL (4)` | `ZOMBIE (4)` | `GHOST (2)` | `WRAITH (2)` | `SKELETON (2)`
   - Back: `PRIEST DAGON` | `CULT LEADER` | `HIRED GUN (2)` | `WARLOCK (2)` | `MANIAC (2)` | `HUNTING D.O. (2)`
2. **`small_monsters_top`** (`184.0 × 108.0 × 26.0 mm`, `6` front + `5` wide back = `11` bays, `24.0 mm` inner) — `L2B FRONT-R | SM MONST 2`
   - Front (`29.07 × 51.6 mm`): `WITCH (2)` | `DARK DRUID` | `WIZARD (1)` | `CHILD GOAT` | `SERPENT (3)` | `CRAWLING [FA] (2)`
   - Back (`35.12 × 51.6 mm`): `CULTIST (6+6)` | `DEEP ONE (4)` | `MI-GO (2)` | `HOUND TIND.` | `GOAT SPAWN`
3. **`inv_1e_resin`** (`174.0 × 76.0 × 20.0 mm`, `7 × 2 = 14` bays, `23.31 × 35.6 × 18.0 mm` inner) — `L1B BACK-R | RESIN 1E`
4. **`inv_1e_plastic`** (`174.0 × 76.0 × 20.0 mm`, `7 × 2 = 14` bays, `23.31 × 35.6 × 18.0 mm` inner) — `L1C BACK-R | 1E PLASTIC`
   - Front: `JENNY BARNES` | `JOE DIAMOND` | `GLORIA GOLDBG` | `SISTER MARY` | `MICHAEL MCGLEN` | `ASHCAN PETE` | `HARVEY WALTERS`
   - Back: `KATE WINTHRP` | `MONTEREY JACK` | `BOB JENKINS` | `AMANDA SHARPE` | `MANDY THOMPSN` | `CAROLYN FERN FA` | `DEXTER DRAKE FA`
5. **`inv_2e_bot`** (`105.6 × 96.0 × 18.5 mm`, `4 × 2 = 8` bays, `24.60 × 45.6 × 16.5 mm` inner) — `L2A BACK-L | 2E CORE`
   - Front: `AGATHA CRANE` | `CARSON SINCLR` | `FATHER MATEO` | `MINH THI PHAN`
   - Back: `PRESTON FAIRMNT` | `RITA YOUNG` | `WENDY ADAMS` | `WILLIAM YORICK`
6. **`inv_2e_top`** (`105.6 × 96.0 × 18.5 mm`, `4 × 2 = 8` bays, `24.60 × 45.6 × 16.5 mm` inner) — `L2B BACK-L | 2E EXP`
   - Front: `AKACHI ONYELE` | `WILSON RICHRDS` | `FINN EDWARDS` | `DIANA STANLEY`
   - Back: `TOMMY MULDOON` | `MARIE LAMBEAU` | `LILY CHEN` | `CHARLIE KANE`
7. **`inv_overflow`** (`116.0 × 66.0 × 24.0 mm`, `5` open dual-labeled head-to-toe lanes = `10` spots, `21.52 × 62.4 × 22.0 mm` inner) — `L2A BACK-R | HJ/POTS/FA`
   - Lanes (Front / Back): `AGNES BAKER / JIM CULVER` | `SILAS MARSH / TRISH SCARBR` | `DANIELA REYES / LEO ANDERSN` | `NORMAN WITHERS / URSULA DOWNS` | `DARRELL SIMMONS / VINCENT LEE FA`
   - *54-spot / 56-mini note:* `52` investigators have 1-mini-per-spot bays, while the remaining 2 future *Forbidden Alchemy* investigators (`DARRELL SIMMONS` and `VINCENT LEE FA`) each share 1 deep (`22 mm`) lane end for their plastic+resin pair.

### 6 Structural & Token Trays + 5 Dividers

| Part | Dimensions (X × Y × Z) | Box Slot | Etched Location Label |
| :--- | :--- | :--- | :--- |
| `sheets_wall_id` | `174.0 × 76.0 × 24.0 mm` | L1 Back-Right (bottom) | `L1 BACK-R \| SHEETS` / `WALL / DOOR / ID` |
| `monster_bases_rack` | `174.0 × 96.0 × 64.0 mm` | L1 Back-Right (rear) | `L1 BACK-R \| BASES` |
| `monster_tiles_az` | `174.0 × 106.0 × 48.0 mm` | L2 Back-Right (mid) | `L2 BACK-R \| TILES` |
| `monster_tile_dividers` | `5 × (45.2 × 45.5 × 1.4 mm)` | Inside `monster_tiles_az` | `A-C`, `D-G`, `H-M`, `N-R`, `S-Z` |
| `clues_solo` | `56.0 × 66.0 × 24.0 mm` | L2A Back-Right (rear-L) | `L2A \| CLUES` |
| `hazards_4lane` | `174.0 × 66.0 × 24.0 mm` | L2B Back-Right (rear) | `L2B BACK-R \| HAZARDS` |
| `person_tokens_display_box` | `255.6 × 227.6 × 7.8 mm` | L3 Top Deck | `L3 TOP \| PERSON TOKENS` |
| `person_tokens_display_lid` | `252.5 × 224.5 × 1.8 mm` | Inset in Person Box | *(honeycomb lid)* |

## Exporting Locally
```powershell
# Export all 29 INDX STLs
./export.ps1

# Export all 29 INDX STLs + 2-color showcase PNGs
./export.ps1 -RenderPng

# Export a single tray pair
./export.ps1 -Trays small_monsters_top
```
