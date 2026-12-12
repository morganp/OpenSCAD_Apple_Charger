# Apple charger case with cable clips

A case that wraps an Apple charger and carries three cable clips. The fit is
good, but the shiny charger plastic is slippery. This folder holds the original
design plus a revised design in two print variants.

| Variant | Files | Materials | Status |
|---|---|---|---|
| **1 material** | `AppleChargerCable_1mat.3mf` | PLA only | Recommended. Works well in testing. |
| **2 material** | `AppleChargerCable_2mat.3mf` | PLA frame, TPU corners | Works, but wasteful (see below). |
| Original | `AppleChargerCable.scad`, `.3mf` | PLA only | First design, no bumps or chamfers. |

## What changed from the original

Both new variants share the same geometry, generated from
`AppleChargerCable_TPU.scad`:

- **Grip bumps.** Each side wall has a stadium-shaped recess on the outside
  (16.8 x 9.2 mm). The wall behind it is thinned to 0.8 mm so it flexes. A
  matching stadium pad (0.8 mm high, 45 degree sides so it prints without
  support) stands on the inside face and clicks into the charger side dimple.
  The pad sits 1 mm lower than the recess centre, towards the base of the
  cable clips (`bump_dz`).
- **USB-C socket oval.** The oval hole in the back wall has a 45 degree chamfer
  on both faces (0.9 mm outside, 0.6 mm inside). The open slot above it keeps
  the chamfer it already had.

## 1 material variant

`AppleChargerCable_1mat.3mf` is a single PLA object. Print it upright as
shipped. No supports are needed for the pads or chamfers.

With the bumps added, the all PLA version holds the charger well, so the TPU
corners are not needed.

## 2 material variant

`AppleChargerCable_2mat.3mf` is one object with two parts:

- Part 1, extruder 1: PLA straight walls and the three cable clips.
- Part 2, extruder 2: TPU corner arcs, for grip on the shiny plastic.

PLA and TPU do not bond, so each of the 8 corner joints locks mechanically in
three directions:

- a dovetail tongue locks along the wall,
- a half thickness lap (the PLA keeps the outer 1 mm skin over the TPU) locks
  outward,
- two cone shaped TPU pins pass through the PLA skin and flare on the outside,
  which locks both radial directions. They show as small dots on the outside.

**Cost.** One dual material print used more than double the filament of the
single material print, because the prime tower and purge consume a lot. For a
small part like this the TPU variant is hard to justify now that the bumps give
the grip. TPU also needs a feed path your printer supports, so check the slot
before printing.

## Files

| File | Purpose |
|---|---|
| `AppleChargerCable_TPU.scad` | Source for both new variants. Set `part` to `single`, `pla`, `tpu` or `assembly`. |
| `AppleChargerCable.scad` | Original single material design. Unchanged. |
| `obj_1_Body1.stl` | Case body imported by both SCAD files. |
| `AppleChargerCable_single.stl` | 1 material export. |
| `AppleChargerCable_pla.stl`, `AppleChargerCable_tpu.stl` | 2 material exports. Same origin, load together. |
| `AppleChargerCable_1mat.3mf`, `AppleChargerCable_2mat.3mf` | Bambu Studio projects with filament assignment. |
| `AppleChargerCable.3mf`, `AppleChargerCable-v2.3mf` | Older 3MF files from the original design. |
| `preview_single.png`, `preview_assembly.png` | Renders of each variant (TPU in red). |

## Regenerating

Export an STL from the SCAD source:

```bash
openscad -D 'part="single"' -o AppleChargerCable_single.stl AppleChargerCable_TPU.scad
openscad -D 'part="pla"'    -o AppleChargerCable_pla.stl    AppleChargerCable_TPU.scad
openscad -D 'part="tpu"'    -o AppleChargerCable_tpu.stl    AppleChargerCable_TPU.scad
```

The F5 preview shows the whole ring in the TPU colour for the assembly view.
That is a preview artefact. Use a full render (F6) to see the real split.

## Tuning

All at the top of `AppleChargerCable_TPU.scad`:

| Parameter | Default | Effect |
|---|---|---|
| `panel_t` | 0.8 | Thickness of the thin panel behind the outer recess. |
| `bump_h` | 0.8 | Height of the inner pad. Match to the charger dimple depth. |
| `bump_taper` | 0.8 | Pad side slope. Equal to `bump_h` gives 45 degrees. |
| `bump_dz` | -1 | Move the pads up or down. Negative is towards the clip base. |
| `usbc_out`, `usbc_in` | 0.9, 0.6 | USB-C oval chamfer. Set to 0 for a square edge. |
| `dt_len`, `dt_neck`, `dt_head` | 4.5, 4, 7 | Dovetail tongue size (2 material only). |
| `pin_d_in`, `pin_d_out` | 1.8, 3.2 | Locking pin diameters (2 material only). |
| `dt_gap` | 0 | Clearance in the joints. Use 0.1 if the slicer will not merge touching faces. |

## Open items

- The outer recess has not moved with the pads, so the two are no longer exact
  mirrors in height.
