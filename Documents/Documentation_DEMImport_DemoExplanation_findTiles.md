# Demo: find the file that holds the ground under a point

*Script `DemoScripts/script_demo_DEMImport_findTiles.m`; it shows `fcn_DEMImport_selectEntriesByZipPathStrings`, `fcn_DEMImport_selectEntriesByBoundingBox` and `fcn_DEMImport_assignTilesToQueryPoints`. Menu option 2 of `script_demo_DEMImport`.*

## How to run it

After `script_demo_DEMImport` has run once (it sets the path), type:
```
script_demo_DEMImport_findTiles
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_DEMImport_findTiles
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: one point (red star), and thousands of files | |
| 2 of 6 | The setup: a dot for each file that states its area | 41,891 of the 79,329 files do |
| 3 of 6 | By name: only files with "\DEM\" in the path (green) | 13,931 elevation tiles are left; together they cover Pennsylvania |
| 4 of 6 | By area: the tiles that touch a box around the point (blue) | 15 tiles are left |
| 5 of 6 | By point: the one tile that contains it (orange) | 26001940PAN_dem |
| 6 of 6 | The summary | Only this one file, about 20 MB, has to be read |

## The idea

Reading every tile to look for a point would take days. The area that each file covers was read once, and is kept in a list. Three quick checks on that list then leave the one file needed.

```
load('latlonLimits_pamap_lidar.mat','LatLonLimits','zipPaths');
[tileLimits, tilePaths] = fcn_DEMImport_selectEntriesByZipPathStrings({'\DEM\', '\North\ or \South\'}, LatLonLimits, zipPaths);
[nearLimits, nearPaths] = fcn_DEMImport_selectEntriesByBoundingBox([40.81 40.91 -77.89 -77.79], tileLimits, tilePaths);
matchingTileIndex = fcn_DEMImport_assignTilesToQueryPoints([40.8623 -77.8365], nearLimits);
```

`fcn_DEMImport_queryElevations` does these steps by itself; call them only to see which files a point needs.

## The last panel

![The last panel of the demo: 15 tiles outlined in green, a blue box around the point, and the one tile that contains the point filled in orange](../Images/DemoExplanation_findTiles_lastPanel.png)

## Try this

- Change `queryLatLon` to your home town in Pennsylvania, and read the name of its tile in panel 5.
- Change `boxMargin` to 0.2: more tiles touch the box, but panel 5 finds the same one.

## Where it is tested

The test scripts of the three functions, in `Functions/`.
