# Demo: get the elevation at points on the test track

*Script `DemoScripts/script_demo_DEMImport_queryElevation.m`; it shows `fcn_DEMImport_queryElevations`. Menu option 1 of `script_demo_DEMImport`.*

## How to run it

After `script_demo_DEMImport` has run once (it sets the path), type:
```
script_demo_DEMImport_queryElevation
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_DEMImport_queryElevation
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: a list of latitudes and longitudes in, the height of the ground out | |
| 2 of 6 | The setup: 12 points on the Penn State test track, on a map colored by height | The oval of the track can be seen in the ground |
| 3 of 6 | The elevation at each point | From 361.7 m to 371.3 m above sea level |
| 4 of 6 | The same points, as measured (green) and from the tile (red) | GPS heights are not heights above sea level: here the two differ by about 34 m, and the measured ones were converted |
| 5 of 6 | The difference at each point | 11 of 12 points agree within 0.23 m; at point 10, on a bridge, the ground is 6.5 m lower |
| 6 of 6 | The summary | One call gave all 12 elevations |

## The idea

The elevation maps of PASDA are tiles: squares with one height per cell, about 1 m wide. The function finds the tile that holds each point, reads it, and works out the height between the nearest cells.

```
elevationsInMeters = fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths);
```

- `queryLatLon`: one row per point, [latitude longitude], in degrees.
- `LatLonLimits` and `zipPaths`: the area each tile covers, and its file. For all of Pennsylvania they are in `Data/latlonLimits_pamap_lidar.mat`. The demo uses one small piece of a tile instead, so it needs no download.

**Why is point 10 so far off?** The map holds the bare ground, measured from 2006 to 2008. At point 10 the road is on a bridge (Sean Brennan, 2027-01-01), which a map of the bare ground leaves out. In panel 2, the low passage below it can be seen crossing the track. So both heights are right: one is the road, the other the ground below.

## The last panel

![The last panel of the demo: bars with the difference between the elevation from the tile and the measured height at 12 points; all are close to 0 except point 10, at minus 6.49 m](../Images/DemoExplanation_queryElevation_lastPanel.png)

## Try this

- Add a point of your own near the track to `measuredLLA`, for example the middle of the oval.
- Move point 10 by -0.0003 degrees in latitude, about 33 m along the track: its elevation goes from 361.7 m to 366.6 m, close to its neighbours again.

## Where it is tested

`Functions/script_test_fcn_DEMImport_queryElevations.m`; the comparison with measured heights is in `Functions/script_test_fcn_DEMImport_queryElevationsFromSingleTile.m`.
