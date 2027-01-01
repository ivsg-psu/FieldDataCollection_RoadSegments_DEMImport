# DEMImport: ideas for laser scans, tried out and kept for later
<!-- For people: four ideas of Sean Brennan (2027-01-01) about the laser scan of the test track: what was tried, how, what came out, and what is left to do. None of this is in the library yet. -->

Written 2027-01-01. Everything here is a quick trial, not a tested function. The open work is in `Documents/Claude/work_queue.md` under the numbers given.

## Review now
- **(Claude to user)** Q022: how the first release handles heights at bridges (section 2, and "Open questions").

| Idea | Result of the trial | Work item |
|---|---|---|
| 1. Find roads in a scan | Works by eye at the test track; streets in pieces in a second scan | W021 |
| 2. Height on top of a bridge, not under it | Works at the one bridge tried: error 0.29 m instead of 6.81 m | W022, bug B014 |
| 3. Color the scan from aerial photos | Not tried: needs a download. The photos exist for the same squares | W023 |
| 4. Driver's view | Works; the picture is coarse | W024 |

**Data used:** the laser scan of 2022 from PASDA, `download/psu_opp/2022Orthophotos/LIDAR/las/` (`255019425`, `255019450`, `257519425`, `257519450`), cut to 703 by 504 m around the test track: 7.7 million points, 22 per square meter. Each point has a position, a brightness (intensity) and a class, such as ground or building, but no color. The check is against 12 points on the track surveyed by GPS (the list in `DemoScripts/script_demo_DEMImport_queryElevation.m`).

## 1. Find roads in a scan (W021)
![Roughness, smooth cells, and cells that are smooth and dark, at the test track](../Images/idea_roads.png)

Red dots: the 12 surveyed points.

**Steps**
1. Divide the area into cells of 1 by 1 m.
2. For each cell, fit a flat, tilted plane through all points in the 3 by 3 m around it (at least 6 points). Use sums per cell, not a loop over points: 7.7 million points then take about 2 seconds.
3. Roughness is the typical distance of the points from that plane (the standard deviation). The tilt of the plane is the slope.
4. Take the mean intensity of each cell.
5. A cell may be road if roughness is below 2 cm, slope below 0.15 (15%), and intensity below 450.

**What came out**
- Roughness is 0.7 to 1.7 cm at 10 of the 12 surveyed points. The other two are point 10, on the bridge, and point 9, the next one.
- Smooth alone is not enough. Dark open ground (mostly asphalt) has a median of 1.1 cm, bright open ground (mostly grass) 1.6 cm. A limit of 1.5 cm keeps 73% of the dark ground, but also 44% of the bright.
- Smooth and dark shows the track and the access roads, and also parking lots.
- The bridge is lost, since the plane mixes the deck with the ground below. The layers of idea 2 should repair that (not tried).

![The same idea in a scan of Allegheny County](../Images/idea_roadsAllegheny.png)

- Second scan, Allegheny County (`13736E388029N`, 2.8 points per square meter): streets show, in broken pieces. The limits had to be changed by hand, to 3 cm and an intensity below 46.

**Not verified**
- Judged by eye only. No PennDOT road point of `Data/` lies in either scan.
- "Dark is asphalt, bright is grass" is an assumption, not a measurement.

**To do:** set the limits from the scan itself, since intensity has no common scale; use the layers of idea 2; close gaps and drop small patches; tell roads from parking lots by width. Then score it against known road positions in a scan it was not tuned on. That score decides whether it becomes a function.

## 2. Height on top of a bridge (W022, B014)
**Why it happens.** The elevation tiles hold one height per cell, and it is the ground: bridges are taken out when such a map is made. At point 10 the tile gives the cut under the bridge, 6.5 m below the road. Nothing in the tile tells that a bridge is there, so a query of the tile alone cannot be repaired. The laser scan does hold both heights.

**What the scan holds within 2 m of point 10**

| Class in the file | Points | Height |
|---|---|---|
| 1 and 2 (unclassified, ground) | 241 | 361.3 to 361.7 m |
| 6 (building) | 413 | 368.3 to 368.9 m |
| 5 (high vegetation) | 111 | 368.5 to 369.5 m |

The surveyed road is at 368.17 m. The deck is classed as "building", so the class alone does not tell a bridge from a roof.

**Steps**
1. In each 1 by 1 m cell, sort the points by height. A gap of more than 1.5 m starts a new layer. Keep layers of 3 points or more that are flat within 30 cm (standard deviation); this drops most trees.
2. Connect layers of neighboring cells if their heights differ by less than 30 cm per meter.
3. Start from one point known to be on the road (here: point 11). Everything connected to it can be reached by gentle steps. A bridge deck can, a roof cannot.
4. "On top" is the highest reached layer of a cell, "below" is its lowest layer.

![Lowest layer, highest reached layer, highest layer, and their difference, at the bridge](../Images/idea_bridge.png)

**What came out** (scan minus survey, meters)

| | Lowest layer | Highest reached layer |
|---|---|---|
| Point 10, on the bridge | -6.81 | +0.29 |
| The other 11 points | -0.12 to +0.22 | the same |

**Not verified**
- One bridge only. Here "take the highest layer" would also have worked; the connection matters where roofs or trees cover the road.
- It needs a laser scan. Whether scans exist for the whole state was not looked at.
- It needs a start point on the road, and a query must say whether it wants "on top" or "below".

**To do:** agree on the input, for example `options.Surface` = "top" or "ground"; write the function and its tests; try a bridge over a road, where both heights are roads.

## 3. Color from aerial photos (W023)
Not tried. From PASDA's list (`Data/scrapeDirectoryResultPASDA.mat`):

| Photos | Folder under `download/psu_opp/` | The two squares that hold the 12 points, `255019425` and `255019450` |
|---|---|---|
| 2022 | `2022Orthophotos/Aerials/` | 762 and 785 MB |
| 2017, TIFF | `2017Orthophotos/Aerials/TIFF/UPARK/` | 585 and 609 MB |
| 2017, HMR | `2017Orthophotos/Aerials/HMR/UPARK/` | 159 and 165 MB |

The photos of 2022 have the same square names as the scan. If the files also state their position, as such photos normally do, aligning them means looking up the pixel under each point, with no fitting. That is expected, not checked.

**Steps to try:** download one square, `255019425` (bridge, points 1 and 8 to 12); read it with `readgeoraster`; check that it uses the same coordinates as the scan (feet, EPSG 2271); look up red, green and blue at each point; check the alignment on sharp edges such as road paint and roof corners.

**Known weak spots:** a photo shows only what is on top, so the ground below a bridge or tree gets the wrong color; tall things can lean in such photos, so their sides may be shifted.

## 4. Driver's view (W024)
![Drive along the test track, over the bridge](../Images/idea_driversView.gif)

From point 8 to point 11, 271 m, over the bridge. Gray: laser intensity. Green: everything that stands more than 1.5 m above the ground or that the road does not reach.

**Steps**
1. Surface: the highest reached layer of idea 2, and the highest point of the cell elsewhere.
2. Path: the cheapest way over smooth, dark cells from one surveyed point to the next (`shortestpath`), then smoothed.
3. Camera: 1.6 m above the surface (height smoothed along the path), looking at a point 20 m ahead, view angle 60 degrees.
4. One picture every 3 m: 83 pictures in 12 seconds.

**Weak spots:** cells of 1 m look like tiles at this distance; trees look like tents; near point 8 the path strays onto the paved area beside the track.

**To do:** cells of 0.25 to 0.5 m near the road (the scan has 22 points per square meter, so about 1 to 5 per cell); trees as points instead of a surface; the colors of idea 3; a centerline measured by GPS instead of a found path.

## Plan
Bridges first (section 2), since that is a bug and its layers also help sections 1 and 4. The others are for later, in Sean's order.

## Tests for the user
None yet.

## Open questions
- **Q022:** an elevation tile holds no bridges, so a query on a bridge gives the ground below it. For the first release: (A) state it as a limit in the README and the help of the query functions, and add the height on top from laser scans later; (B) fix it first, with a new function that uses a laser scan where one exists.

## Change log
- 2027-01-01, Sean Brennan: asked whether smooth ground can show roads; then, on the pictures: "The images do seem to show that the road is captured, other than the bridge areas, at least at the track." Asked for this document, and about bridges, aerial photos and a driver's view.
- 2027-01-01, Claude: trials of sections 1, 2 and 4; section 3 from PASDA's list only.

## Sources
The trial scripts are not in this repo but on Sean Brennan's computer, in `Desktop\Claude\Project_DEMImport\scratch\`: `claudeRun_smooth.m` and `claudeRun_smooth2.m` (1), `claudeRun_bridge1.m`, `claudeRun_bridge2.m` and `claudeRun_bridgeMain.m` (2), `claudeRun_imagery.m` (3), `claudeRun_drive.m` (4), `claudeRun_ideaPictures.m` (the pictures here). The steps above are enough to write them again.
