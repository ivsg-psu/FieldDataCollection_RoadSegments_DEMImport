# Demo: get an elevation at the very edge of a tile

*Script `DemoScripts/script_demo_DEMImport_tileEdge.m`; it shows `fcn_DEMImport_queryElevationsFromSingleTile`. Menu option 3 of `script_demo_DEMImport`.*

## How to run it

After `script_demo_DEMImport` has run once (it sets the path), type:
```
script_demo_DEMImport_tileEdge
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_DEMImport_tileEdge
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: does every point on a road get an elevation, also where it crosses to the next tile? | The red square marks the corner the next panels look at |
| 2 of 6 | The setup: the cells at that corner, each with its elevation | A cell is 0.98 m wide |
| 3 of 6 | The area the tile states (blue) | Here it reaches 0.8 m past the grid (black) |
| 4 of 6 | A point between the two, with "interpolate" | NaN: no elevation |
| 5 of 6 | The same point, with "extrapolate" | 362.47 m, close to the cells beside it |
| 6 of 6 | The summary | `fcn_DEMImport_queryElevations` uses "extrapolate" |

## The idea

The cells of a tile follow the directions of the Pennsylvania State Plane, a flat map. The area a tile states is a box in latitude and longitude. The two are turned a little against each other, so along some edges the stated area is slightly larger than the grid. A point in that strip belongs to the tile, but has no cell around it.

- "interpolate" works out the height between cells only, so it gives NaN there.
- "extrapolate" carries on the slope of the nearest cells.

```
elevation = fcn_DEMImport_queryElevationsFromSingleTile(tileFile, [pointLat pointLon], 'extrapolate');
```

In this small piece of a tile the strip is up to 0.8 m wide. A full tile is four times as wide, so its strips are wider too.

## The last panel

![The last panel of the demo: the corner of the grid with the elevation of each cell, the edge of the stated area in blue to its left, and a red star between them, marked 362.47 m](../Images/DemoExplanation_tileEdge_lastPanel.png)

## Try this

- Set `pointEast` to 0.7: the point is now inside the grid, and both ways give the same elevation.
- Set `pointEast` to 0.3: the point is inside the grid, but west of the middle of the first cell, and "interpolate" still gives NaN. It needs a cell on both sides.

## Where it is tested

`Functions/script_test_fcn_DEMImport_queryElevationsFromSingleTile.m`, cases 20002 and 20003.
