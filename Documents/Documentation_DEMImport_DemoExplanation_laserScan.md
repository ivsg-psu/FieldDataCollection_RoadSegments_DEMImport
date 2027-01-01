# Demo: color a laser scan so that the road and the buildings stand out

*Script `DemoScripts/script_demo_DEMImport_laserScan.m`; it shows a way of coloring, with MATLAB's own functions, and uses no function of this repo except the one that plays the panels. Menu option 4 of `script_demo_DEMImport`.*

**The scan in this demo is made up**, unless the four real files of the Penn State test track are on the computer (see "Try this"). Distances and heights are in meters; laser intensity has no unit.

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
| 2 of 6 | The setup: 60,000 points, all gray | Without color, nothing can be told apart |
| 3 of 6 | Colored by height | Two buildings; the road cannot be seen, since it is as high as the grass |
| 4 of 6 | Colored by intensity | The road and its painted lines; the buildings cannot be seen |
| 5 of 6 | At each point, whichever of the two is further from its average | Both can be seen |
| 6 of 6 | The summary | The mix has no unit: it is for finding things, not for measuring |

## The idea

A laser scanner sends out light and times how long it takes to come back: that gives the height of a point. It also records how much light came back, the intensity. Asphalt sends back little, paint a lot.

To mix the two, each is first changed to a part of its own range, from 0 to 1. Then, at each point, the one that is further from its own average is kept:

```
useIntensity = abs(intensityPart - mean(intensityPart)) > abs(heightPart - mean(heightPart));
combinedPart = heightPart;
combinedPart(useIntensity) = intensityPart(useIntensity);
```

The picture at the top of the README is a real scan of the test track, colored by intensity.

## The last panel

![The last panel of the demo: a scan seen from above, with two bright buildings on blue ground, and a dark curved road with yellow edge lines between them](../Images/DemoExplanation_laserScan_lastPanel.png)

## Try this

- Set `maxPoints` to 6000: the painted lines break up first, since they are the narrowest.
- Use the real scan: put the files 255019425.las, 255019450.las, 257519425.las and 257519450.las in `LargeData/LAS_testTrack` and run the demo again. They are on the PASDA website, in the folder `psu_opp/2022Orthophotos/LIDAR/las`. This needs the Lidar Toolbox and the Computer Vision Toolbox.

## Where it is tested

The demo computes its own results. Claude checked, hidden, that it plays to its last panel, and that the part that reads files gives the right points from four small made-up LAS files. It was not tried with the four real files.
