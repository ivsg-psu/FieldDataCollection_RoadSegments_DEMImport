# Demo: color a laser scan so that the road and the buildings stand out

*Script `DemoScripts/script_demo_DEMImport_laserScan.m`; it shows a way of coloring, with MATLAB's own functions, and uses no function of this repo except the one that plays the panels. Menu option 4 of `script_demo_DEMImport`.*

The place is the Penn State test track, scanned from the air in 2022. Distances and heights are in meters; laser intensity has no unit.

## How to run it

After `script_demo_DEMImport` has run once (it sets the path), type:
```
script_demo_DEMImport_laserScan
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_DEMImport_laserScan
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: which color shows a road, and which a building? | The axes are in meters, seen from above |
| 2 of 6 | The setup: 354,307 points, one in each square meter, all gray | Without color, nothing can be told apart |
| 3 of 6 | Colored by height | Trees and buildings; the loop of the track can only be guessed, where it is built up above the field |
| 4 of 6 | Colored by intensity | The loop, the roads and the parking lots |
| 5 of 6 | At each point, whichever of the two is further from its average | The roads are still there; the row of trees along the track and the hill behind it are added |
| 6 of 6 | The summary | The mix has no unit: it is for finding things, not for measuring |

## The idea

A laser scanner sends out light and times how long it takes to come back: that gives the height of a point. It also records how much light came back, the intensity. Asphalt sends back little, grass and roofs a lot.

To mix the two, each is first changed to a part of its own range, from 0 to 1. Then, at each point, the one that is further from its own average is kept:

```
useIntensity = abs(intensityPart - mean(intensityPart,'all','omitmissing')) > abs(heightPart - mean(heightPart,'all','omitmissing'));
combinedPart = heightPart;
combinedPart(useIntensity) = intensityPart(useIntensity);
```

The mix is not perfect: the trees inside the loop are dark in both pictures, since their intensity is further from its average than their height is.

The picture at the top of the README comes from the same scan, colored by intensity, with all its points.

## The last panel

![The last panel of the demo: the test track from above, its loop and roads in blue between yellow grass, with a bright row of trees and a green hill at the lower right](../Images/DemoExplanation_laserScan_lastPanel.png)

## Try this

- Replace `combinedPart = heightPart;` by `combinedPart = 1 - heightPart;`: high things are now dark, like the road, and harder to tell from it.
- Zoom in on the west end of the loop in panel 3: the gap in the built-up track is the bridge of demo 1.

## Where it is tested

The demo computes its own results. Claude checked, hidden, that it plays to its last panel. How its data file was made from the real scan: `Documentation_DEMImport_buildingTheData.md`, section 6.
