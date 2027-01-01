# FieldDataCollection_RoadSegments_DEMImport

<!--
The following template is based on:
Best-README-Template
Search for this, and you will find!
>
<!-- PROJECT LOGO -->

## FieldDataCollection_RoadSegments_DEMImport

![Penn State test track, seen from the air, colored by laser intensity](./Images/testTrackDEM_Intensity.png)

The purpose of this code is to support the import of Digital Elevation Maps (DEMs). Typically, these are obtained from the PASDA website at: 

[PASDA website](https://pasda.maps.arcgis.com/apps/webappviewer/index.html?id=f8b951ee77094a81a0a3d6eaa824ebdd)

[View Demo](https://github.com/ivsg-psu/FieldDataCollection_RoadSegments_DEMImport/blob/main/script_demo_DEMImport.m) · [Report Bug](https://github.com/ivsg-psu/FieldDataCollection_RoadSegments_DEMImport/issues) · [Request Feature](https://github.com/ivsg-psu/FieldDataCollection_RoadSegments_DEMImport/issues)

***

<!-- TABLE OF CONTENTS -->
<details open="open">
  <summary><h2 style="display: inline-block">Table of Contents</h2></summary>
  <ol>
    <li><a href="#about-the-project">About the Project</a></li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#installation">Installation</a></li>
        <li><a href="#downloads">Downloads</a></li>
      </ul>
    </li>
    <li>Repo Structure
      <ul>
        <li><a href="#directories">Directories</a></li>
        <li><a href="#dependencies">Dependencies</a></li>
      </ul>
    </li>
    <li><a href="#functions">Functions</a>
      <ul>
        <li><a href="#core-functions">Core Functions</a></li>
        <li><a href="#basic-support-functions">Basic Support Functions</a></li>
        <li><a href="#functions-that-build-the-data-files">Functions That Build the Data Files</a></li>
        <li><a href="#deprecated-functions">Deprecated Functions</a></li>
      </ul>
    </li>
    <li><a href="#usage">Usage</a>
      <ul>
        <li><a href="#general-usage">General Usage</a></li>
        <li><a href="#demos">Demos</a></li>
        <li><a href="#examples">Examples</a></li>
        <li><a href="#definition-of-elevations-units-and-limits">Definition of Elevations, Units and Limits</a></li>
      </ul>
    </li>
    <li><a href="#future-work">Future work</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#release-notes">Release notes</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

***

<!-- ABOUT THE PROJECT -->
## About The Project

Typical Latitude Longitude Altitude data (LLA) from a vehicle omits altitude information. And even when that information is available, the altitude information for near-road features is generally missing. This repo supports the collection of DEM GeoTIFF files from online database sources with a focus on Pennsylvania data.

Given a list of latitudes and longitudes, the code finds the elevation tiles that contain them, reads those tiles, and returns the elevation of each point.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

<!-- GETTING STARTED -->
## Getting Started

To get a local copy up and running follow these simple steps.

### Installation

1. Make sure to run MATLAB 2023a or higher, with the Mapping Toolbox. The Lidar Toolbox and the Computer Vision Toolbox are needed only to read and draw laser scan (LAS) files. The code was last tested in R2025b.

2. Clone the repo

   ```sh
   git clone https://github.com/ivsg-psu/FieldDataCollection_RoadSegments_DEMImport
   ```

3. Run the main code in the root of the folder (script_demo_DEMImport.m). At the first run, this will download the required utilities for this code, unzip the zip files into a Utilities folder (.\Utilities), and update the MATLAB path to include the Utility locations. An internet connection is needed for this first run. To force a fresh install, delete the Utilities folder and run the script again.
4. Confirm it works! If the code works, a menu of four demos opens in its own window. Click a demo (or type its number) to watch it: it plays as panels, with buttons along the bottom to step back and forward, pause, change speed, and close. The demos need no elevation files from the internet.

### Downloads

Elevation files are large (all of PASDA is about 20 TB), so nothing is downloaded without a yes. You do not need the full data set: if a query needs tiles that are not on the computer, it names them and asks before it downloads them, about 20 MB each. To allow all downloads in the current MATLAB session without being asked, type:

```Matlab
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','1');
```

script_demo_DEMImport turns this off when it starts, so type the line after running it.

Tiles are saved in the LargeData folder of this repo, in the same folder structure as on the PASDA website. Functions that need tiles have an optional input to use another folder, for example on an external drive. A folder shared by a team can be named once in a setting, and the 20 real files that the tests use can be checked with one command: [Documentation_DEMImport_testFiles.md](Documents/Documentation_DEMImport_testFiles.md).

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

<!-- STRUCTURE OF THE REPO -->
### Directories

The following are the top level directories within the repository:
<ul>
 <li>/Data folder: The list of tiles with the area each one covers, the list of files on the PASDA website, points along PennDOT roads, example XML files, and a small piece of a tile for the demos.</li>
 <li>/DemoScripts folder: Demo scripts, run from the menu of script_demo_DEMImport. Each has an explanation file, Documents/Documentation_DEMImport_DemoExplanation_&lt;topic&gt;.md.</li>
 <li>/Documents folder: Explanations of the demos, how the data files are built, the release notes, and design documents.</li>
 <li>/Functions folder: All functions, each with its test script. The DEPRECATED subfolder holds older versions.</li>
 <li>/Images folder: Pictures for this README.</li>
 <li>/Installer folder: The code that installs the dependencies.</li>
 <li>/LargeData folder: Downloaded elevation files. It is made when needed and is not part of the repository.</li>
 <li>/Utilities folder: Dependencies that are utilized but not implemented in this repository are placed in the Utilities directory by the installer. It is not part of the repository.</li>
 <li>/XMLsWithProblems folder: Copies of tile description files that the code could not read, kept to improve it.</li>
</ul>

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

### Dependencies

Dependencies are listed in dependencies.json, and automatically installed by running the main demo script of the code. This must be run at least once before calling functions individually.

* [Errata_Tutorials_DebugTools](https://github.com/ivsg-psu/Errata_Tutorials_DebugTools) - The DebugTools repo is used for the initial automated folder setup, for the release check, and in one test script.

* [FieldDataCollection_VisualizingFieldData_PlotRoad](https://github.com/ivsg-psu/FieldDataCollection_VisualizingFieldData_PlotRoad) - The PlotRoad repo is used to plot points and tile limits on a map.

* [FieldDataCollection_GPSRelatedCodes_GPSClass](https://github.com/ivsg-psu/FieldDataCollection_GPSRelatedCodes_GPSClass) - The GPSClass repo converts latitude, longitude and altitude into East, North and Up coordinates, to plot a tile in 3D.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

<!-- FUNCTION DEFINITIONS -->
## Functions

### Core Functions

#### [fcn_DEMImport_queryElevations](Functions/fcn_DEMImport_queryElevations.m)

The main function of this repo: gives the elevation, in meters, at a list of latitudes and longitudes. Inputs: the points, and the list of tiles with the area each one covers. It calls the next four functions, in this order.

A point without elevation is returned as NaN, with a warning. Give a figure number to see the points on a map, colored by elevation. On a bridge, the result is the ground below it, not the road (see "Definition of Elevations, Units and Limits" below).

#### [fcn_DEMImport_selectEntriesByZipPathStrings](Functions/fcn_DEMImport_selectEntriesByZipPathStrings.m)

Step 1. From the list of files, keeps those whose path contains given words, for example "\DEM\" and "\North\". A word can offer a choice: "\North\ or \South\". Gives back the areas and paths of the files it kept.

#### [fcn_DEMImport_selectEntriesByBoundingBox](Functions/fcn_DEMImport_selectEntriesByBoundingBox.m)

Step 2. From the list of tiles, keeps those that touch a given area, a box in latitude and longitude. With MarginInDegrees, the area is made larger first, for example to get the neighboring tiles too.

#### [fcn_DEMImport_assignTilesToQueryPoints](Functions/fcn_DEMImport_assignTilesToQueryPoints.m)

Step 3. For each point, finds the tile, or tiles, that contain it. Inputs: the points, and the areas of the tiles. Gives back a table with one row per point that holds the numbers of its tiles (NaN where there are no more), and lists that say which points are in no tile, which are in several, and how many tiles each point has.

#### [fcn_DEMImport_queryElevationsFromMatchedTiles](Functions/fcn_DEMImport_queryElevationsFromMatchedTiles.m)

Step 4. Reads each tile that step 3 found, once, and gives the elevation of each point. If a point is in several tiles, MergeMethod says what to use: the 'first' elevation, the 'mean' or the 'median'. If tiles are not on the computer, it names them and asks before it downloads them.

#### [fcn_DEMImport_queryElevationsFromSingleTile](Functions/fcn_DEMImport_queryElevationsFromSingleTile.m)

Gives the elevations at points within one tile, from the zip file of that tile. With QueryMode 'interpolate', points outside the grid of the tile get NaN; with 'extrapolate', points just past its edge get a value too. With a figure number, it draws the ground around the points in 3D.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

### Basic Support Functions

Files and downloads:

* [fcn_DEMImport_ensureLocalZipFromPASDAPath](Functions/fcn_DEMImport_ensureLocalZipFromPASDAPath.m) - gives the local path of a tile, and downloads the tile if it is missing and downloads are allowed.
* [fcn_DEMImport_findLocalFile](Functions/fcn_DEMImport_findLocalFile.m) - finds a PASDA file on the computer, in the LargeData folder or in the shared folder of a team.
* [fcn_DEMImport_downloadFile](Functions/fcn_DEMImport_downloadFile.m) - downloads one file, only if downloads are allowed. All downloads go through it.
* [fcn_DEMImport_importZipFromURL](Functions/fcn_DEMImport_importZipFromURL.m) - copies one file from PASDA into the same folder structure on the computer.
* [fcn_DEMImport_retryOnce](Functions/fcn_DEMImport_retryOnce.m) - tries an access to a file a second time after 5 seconds, since a large external drive that is asleep gives an error at first.

The area that a tile covers:

* [fcn_DEMImport_extractLimitsFromZipFile](Functions/fcn_DEMImport_extractLimitsFromZipFile.m) - gives the area that a tile covers, from its zip file. It calls one of the next two functions, depending on the files in the zip file.
* [fcn_DEMImport_extractLatLonLimitsFromXML](Functions/fcn_DEMImport_extractLatLonLimitsFromXML.m) - reads the area from the XML file that describes a tile. It knows four layouts of such files.
* [fcn_DEMImport_extractLatLonLimitsFromLASPRJ](Functions/fcn_DEMImport_extractLatLonLimitsFromLASPRJ.m) - works out the area of a laser scan, from its points (.las) and the file that names its map projection (.prj).
* [fcn_DEMImport_plotLatLonLimits](Functions/fcn_DEMImport_plotLatLonLimits.m) - draws the area of tiles on a map.

Inputs, tests and demos:

* [fcn_DEMImport_pickInput](Functions/fcn_DEMImport_pickInput.m) - lets optional inputs be given by name or by place, and notices a misspelled name.
* [fcn_DEMImport_fillSampleTile](Functions/fcn_DEMImport_fillSampleTile.m) - makes a small tile from given elevations, for tests and demos.
* [fcn_DEMImport_checkTestFiles](Functions/fcn_DEMImport_checkTestFiles.m) - checks the size and the contents of the real files that the tests use.
* [fcn_DEMImport_demoMenu](Functions/fcn_DEMImport_demoMenu.m) - shows the menu of demos. Copied from the IVSG template, as are the next two.
* [fcn_DEMImport_demoPanels](Functions/fcn_DEMImport_demoPanels.m) - plays a demo as a series of panels in one figure.
* [fcn_DEMImport_demoIcon](Functions/fcn_DEMImport_demoIcon.m) - draws the icons on the buttons of the demos.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

### Functions That Build the Data Files

The results of these functions are already in the Data folder. They take from 30 minutes to several days. How to run them: [Documentation_DEMImport_buildingTheData.md](Documents/Documentation_DEMImport_buildingTheData.md).

* [fcn_DEMImport_scrapePASDA](Functions/fcn_DEMImport_scrapePASDA.m) - lists all files on the PASDA website (about 30 minutes or more), or in one folder of it.
* [fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive](Functions/fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive.m) - downloads all files whose address contains a given word. For the PAMAP data, this is about 9 TB and takes about 4 days. It asks before it starts. It can be stopped and started again: files that are already complete are skipped.
* [fcn_DEMImport_buildLatLonLimitFiles](Functions/fcn_DEMImport_buildLatLonLimitFiles.m) - reads every downloaded tile, and saves the area that each one covers (8 to 12 hours).

The PAMAP data set was collected over 2006 to 2008 and is separated into North and South sections. The download follows the exact folder structure - and hence data separation - as used by the PASDA service.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

### Deprecated Functions

The folder Functions/DEPRECATED holds older versions, for reference only. Each one gives a warning when it runs, and names the function to use instead. They are not tested.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

<!-- USAGE EXAMPLES -->
## Usage

### General Usage

Each of the functions has an associated test script, using the convention

```sh
script_test_fcn_fcnname
```

where fcnname is the function name as listed above.

As well, each of the functions includes a well-documented header that explains inputs and outputs. These are supported by MATLAB's help style so that one can type:

```sh
help fcn_fcnname
```

for any function to view function details.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

### Demos

Run script_demo_DEMImport and choose a demo from its menu. Each takes about 25 seconds and needs no download. The explanation of a demo gives its purpose, what each panel shows, and things to try.

| Demo | Purpose | Read more |
|---|---|---|
| 1. queryElevation | Get the elevation at points on the test track, and compare it with measured heights | [explanation](Documents/Documentation_DEMImport_DemoExplanation_queryElevation.md) |
| 2. findTiles | Find the file that holds the ground under a point, among all files of PASDA | [explanation](Documents/Documentation_DEMImport_DemoExplanation_findTiles.md) |
| 3. tileEdge | Get an elevation at the very edge of a tile | [explanation](Documents/Documentation_DEMImport_DemoExplanation_tileEdge.md) |
| 4. laserScan | Color a laser scan of the test track so that the road stands out | [explanation](Documents/Documentation_DEMImport_DemoExplanation_laserScan.md) |

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

### Examples

1. Run the main script to set up the workspace and open the menu of demos:

   ```sh
   script_demo_DEMImport
   ```

   What each demo shows: see [Demos](#demos).

2. Then, from the root folder of the repo, ask for the elevation of a point on the Penn State test track. If the tile of the test track is not on the computer yet, it asks whether to download it, about 20 MB (see [Downloads](#downloads)).

   ```Matlab
   load(fullfile('Data','latlonLimits_pamap_lidar.mat'),'LatLonLimits','zipPaths');
   queryLatLon = [40.8623058681026 -77.8365273044571];
   elevationInMeters = fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths)
   ```

   The result is about 366.2 meters.

   Optional inputs can be given by name, for example MergeMethod='mean' or FigNum=1 (a map of the points, in figure 1). Older calls, with the optional inputs in a fixed order and the figure number last, work too.

3. Run any of the test scripts in the Functions folder, from the root folder of the repo.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

### Definition of Elevations, Units and Limits

* **Points** are given as [latitude longitude], in degrees.
* **Elevations** are in meters above sea level. This is not the altitude that a GPS receiver usually gives, which is the height above an ellipsoid: at the Penn State test track, the two differ by more than 30 meters. To compare them, convert one of them, for example with MATLAB's egm96geoid function.
* **Bridges** are not in the elevation tiles, which are maps of the bare ground. For a point on a bridge, the result is the ground or water below it, without a warning. On the bridge of the Penn State test track, that is 6.5 meters lower than the road.
* **Tiles** are squares of 10,000 by 10,000 feet. The files hold elevations in feet, on the grid of the Pennsylvania State Plane (North or South). The code converts the units.
* **Limits in degrees** of a tile are given as [latitude_low latitude_high longitude_low longitude_high].
* **Limits in feet** of a tile are given as [south north west east].
* **At the edge of a tile**, the area stated for the tile is slightly larger than its grid. With "interpolate", points outside the grid are NaN; with "extrapolate", which fcn_DEMImport_queryElevations uses, they get the value found by extending the grid.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

<!-- FUTURE WORK -->
## Future work

Left out of the current version on purpose. None of it is needed to get elevations of the ground. The steps, pictures and results of the first four are in [Documentation_DEMImport_laserScanIdeas.md](Documents/Documentation_DEMImport_laserScanIdeas.md).

* **The height on top of a bridge.** The elevation tiles hold no bridges, but laser scans do. A trial at the bridge of the test track came within 0.3 meters of the surveyed road. It waits because only one bridge was tried, and it needs a laser scan of the place.
* **Roads found in a laser scan,** as ground that is smooth and dark. It worked by eye at the test track. It waits for a test against known road positions.
* **A laser scan colored from aerial photos.** PASDA has photos of 2022 for the same squares as the scan. It starts with a download of 762 MB, the square with the bridge of the test track: download/psu_opp/2022Orthophotos/Aerials/255019425.zip. Sean Brennan approved this download on 2027-01-01.
* **A driver's view** along a road, through the heights of a laser scan. A trial works; it needs finer cells near the road.
* **The shared folder on a second computer.** The check of the team's shared folder (see [Downloads](#downloads)) has been run on one computer only. It waits because copying the files takes an hour or more.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

<!-- LICENSE -->
## License

Distributed under the MIT License. See `LICENSE` for more information.

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

## Release notes

The latest release is DEMImport_2027_01_01. What changed in it, and in the two releases of April 2026: [Documentation_DEMImport_ReleaseNotes.md](Documents/Documentation_DEMImport_ReleaseNotes.md).

This repo follows the IVSG template, release v1.11. How a release is made: see "Making a release" in the README of [Errata_MATLAB_Templates](https://github.com/ivsg-psu/Errata_MATLAB_Templates).

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

<!-- CONTACT -->
## Contact

Sean Brennan - [sbrennan@psu.edu](mailto:sbrennan@psu.edu)

Project Link: [https://github.com/ivsg-psu/FieldDataCollection_RoadSegments_DEMImport](https://github.com/ivsg-psu/FieldDataCollection_RoadSegments_DEMImport)

<a href="#fielddatacollection_roadsegments_demimport">Back to top</a>

***

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->
