%% Introduction to and Purpose of the Code
% This is the explanation of the code that can be found by running
%       script_demo_DEMImport.m
% This is a script to demonstrate the functions within the DEMImport code
% library. This code repo is typically located at:
%   https://github.com/ivsg-psu/FieldDataCollection_RoadSegments_DEMImport
%
% If you have questions or comments, please contact Sean Brennan at
% sbrennan@psu.edu
%
% IVSG template: main demo v1.9 (2026-12-23)
% IVSG template release: v1.10 (2026-12-24)
%
% The purpose of the code is to import Digital Elevation Maps, and to give
% the elevation of the ground at a list of latitudes and longitudes. For
% Pennsylvania, the maps are stored at:
% https://pasda.maps.arcgis.com/apps/webappviewer/index.html?id=f8b951ee77094a81a0a3d6eaa824ebdd
%
% This script sets up the repo, then opens a menu of demos (in the
% DemoScripts folder). It downloads libraries at the first run, but no
% elevation files.

% REVISION HISTORY:
%
% This repo has no GitHub release yet, so all notes are here in full. At
% release time, CUT them (not copy) into README.md, "Release notes", and
% leave one line for each release here.
% 
% 2026_03_13 by Sean Brennan, sbrennan@psu.edu
% - In script_demo_DEMImport
%   % * Created this demo script
% - In script_test_fcn_DEMImport_ImportDEMsFromPAMAP
%   % * Wrote the code originally, using breakDataIntoLaps as starter
% - In fcn_DEMImport_ImportDEMsFromPAMAP
%   % * Wrote the code originally, using breakDataIntoLaps as starter
%
% 2026_03_25 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_ImportDEMsFromPAMAP
%   % * Changed root definition to start at "download" to match, exactly,
%   %   % pasda website
%
% 2026_03_31 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_importZipFromURL.m
%   % * Wrote the code originally, using breakDataIntoLaps as starter
%
% 2026_04_02 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_importZipFromURL.m
%   % * Added estimated completion time as input, actual time as output
%   % * Added error reporting
%
% 2026_04_02 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Wrote the code originally, using script_test_scrapeDirectory as starter
% 
% 2026_04_07 by Aneesh Batchu, abb6486@psu.edu
% - In script_test_DEM_load_plot_interpolate2
%   % * Wrote this code originally
% 
% 2026_04_07 by Sean Brennan, sbrennan@psu.edu
% - In script_test_DEM_load_plot_interpolate2
%   % * Added geoid correction to LLA hand-measured data to show that this
%   %   % causes the DEM query result to match, exactly, the test track
%   %   % results
% 
% 2026_04_08 by Aneesh Batchu, abb6486@psu.edu
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Wrote this code originally
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Wrote this code originally
% - In fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Wrote this code originally
% - In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Wrote this code originally
% - In fcn_DEMImport_selectEntriesByBoundingBox
%   % * Wrote this code originally
% - In script_test_fcn_DEMImport_selectEntriesByBoundingBox
%   % * Wrote this code originally
% 
% 2026_04_09 by Aneesh Batchu, abb6486@psu.edu
% - In fcn_DEMImport_assignTilesToQueryPoints
%   % * Wrote this code originally
% - In script_test_fcn_DEMImport_assignTilesToQueryPoints
%   % * Wrote this code originally
% - In fcn_DEMImport_ensureLocalZipFromPASDAPath
%   % * Wrote this code originally
% - In script_test_fcn_DEMImport_ensureLocalZipFromPASDAPath
%   % * Wrote this code originally
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Wrote this code originally
% - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Wrote this code originally
%
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In script_demo_DEMImport
%   % * Added demos showing how to do a series of queries using function
%   %   % calls
%   % * Added GPS library install
%   % * Added plotting of test track
%   % * Minor fixed throughout to prep for release
% - In fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Fixed bug where outputs not filled
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Functionalized plotting using call to fcn_DEMImport_plotLatLonLimits
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Improved output checking to handle limitsFt
% - In script_test_fcn_DEMImport_plotLatLonLimits
%   % * Wrote this code originally
% - In fcn_DEMImport_plotLatLonLimits
%   % * First write of function
% - In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Improved case testing
% - In fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Added plotting output using fcn_DEMImport_plotLatLonLimits
% - In script_test_fcn_DEMImport_selectEntriesByBoundingBox
%   % * Improved case testing
% - In fcn_DEMImport_selectEntriesByBoundingBox
%   % * Added plotting output using fcn_DEMImport_plotLatLonLimits
% - In fcn_DEMImport_assignTilesToQueryPoints
%   % * Modified input checking to allow mixed inputs for
%   %   % overlappingLatLonLimits 
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Fixed bug where reference_latitude, etc were not defined inside
%   %   % plotting function
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Cleaned up test scripts
% - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Cleaned up test scripts
% - In fcn_DEMImport_importZipFromURL.m
%   % Renamed from fcn_DEMImport_ImportZipFromURL.m
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Moved fcn_INTERNAL_timeStringFromSeconds into DebugTools
%
% (new release)
%
% 2026_04_13 by Sean Brennan, sbrennan@psu.edu
% - In script_demo_DEMImport
%   % * Added PennDOT network query example
%   % * Added PennDOT network info into Data folder
% - In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Added North or South testing case
% - In script_test_fcn_DEMImport_queryElevations
%   % * Wrote the code originally
% - In fcn_DEMImport_queryElevations
%   % * Wrote the code originally
% - In fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Added ability to handle ' or ' string options
% 
% 2026_04_13 by Aneesh Batchu, abb6486@psu.edu
% - In script_test_fcn_DEMImport_queryElevations
%   % * Added a some DEMO and TEST cases
% - In fcn_DEMImport_queryElevations
%   % * Modified the instructions of the inputs
% - In fcn_DEMImport_querySingleTile
%   % * Added a helper function fcn_INTERNAL_determineProjectedCRS to
%   %   % determine projected CRS (coordinate reference system) for a PASDA DEM
%   %   % tile.
%
% 2026_04_15 by Sean Brennan, sbrennan@psu.edu
%  - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
%    % * Added a test case to specify localRootFolder
%  - In script_test_fcn_DEMImport_queryElevations
%    % * Added a test case to specify localRootFolder
% - In fcn_DEMImport_queryElevations
%   % * Fixed bug where input arguments were not being passed in correctly
%
% 2026_04_16 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Fixed bug where input arguments are not imported if user specifies
%   %   % fast mode and where input argument count number was wrong
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Improved function naming to separate out CRS calculations more
%   %   % clearly
%   % * Added fcn_INTERNAL_determineProjectedCRSfromFileName to catch cases
%   %   % where CRS is corrupted (see test case 1)
%   % * Fixed output plotting to avoid connecting dots on queries
%   % * Removed unnecessary for-loop processing each point 
%   %   % individually instead of as a vector (VERY slow)
% 
% 2026_04_16 by Aneesh Batchu, abb6486@psu.edu
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Added an option input to take queryMode as an input to extrpolate
%   %   % the queryPoints on the LatLonLimits of the DEM tile. 
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Added a test case to demonstrate EXTRAPOLATE query mode (20003).
%   %   %Fixes the following bugs:
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * The code is reporting that some queries, which are inside the
%   %   % bounding box, are not actually valid. This is a bug. See PennDOT
%   %   % demo case 10004 in script_test_fcn_DEMImport_queryElevations
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Created "TEST Case: Query tile with points near edges (bug case)"
%   %   % This is case 20002.
%   %   % This illustrates the error above using the tile for the test
%   %   % track. Need to fix this.
% 
% 2026_04_17 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Separated inclusion validity checking for interpolate versus
%   % extrapolate settings, so that warnings are not constantly thrown for
%   % extrapolate cases.
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Fixed minor error in assertion so script would complete correctly
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Added special case handling where zip file may be corrupt
% - In script_test_fcn_DEMImport_extractLimitsFromZipFile
%   % * Added test case for DEM imports where fields are missing. See Test
%   %   % case 20003
% - In script_test_fcn_DEMImport_importZipFromURL
%   % * Added expectedBytes input
% - In fcn_DEMImport_importZipFromURL
%   % * Added expectedBytes input
%   % * Added skip of files if they exist and have expected bytes
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Updated call to fcn_DEMImport_importZipFromURL for new format
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Fixed queryMode in call to
%   %   % fcn_DEMImport_queryElevationsFromSingleTile 
%
% 2026_04_20 by Sean Brennan, sbrennan@psu.edu
%  - In script_test_fcn_DEMImport_queryElevations
%    % * Fixed bug with variable loading not working
%
% 2026_04_22 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Supressed printing if figNum is empty
%   % * Supressed disp of results if figNum is given
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Shut off printing if data outside of DEM bounds, except in debug
%   %   % mode
%
% (new release)
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_downloadFile, and its test script
%   % * New: the only function that downloads files. It stops, and says
%   %   % what to do, unless downloads are allowed by a setting
% - In fcn_DEMImport_fillSampleTile, and its test script
%   % * New: makes small made-up tiles, so tests need no download
% - In fcn_DEMImport_queryElevations
%   % * Fixed bug where mergeMethod and localRootFolder were ignored in
%   %   % fast mode, and where calls with 4 or 5 inputs stopped
%   % * Added a warning if some points did not get an elevation
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Fixed bug where good points were rejected in a tile whose XML file
%   %   % states wrong limits (32001260PAS_dem)
%   % * Fixed bug where cells without data gave a huge negative elevation,
%   %   % in tiles that do not name their fill value
% - In fcn_DEMImport_importZipFromURL
%   % * Renamed the file to match the capital letters used in all calls
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Added optional input rootOfLargeDataPath
%   % * Fixed bug where lists of fewer than 5 entries stopped
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Fixed bug where the temporary folder was often not removed
% - In script_demo_DEMImport
%   % * Fixed the errors that stopped the demo; parts that need a file that
%   %   % is not here are skipped, and say so
%   % * Added an elevation query to case 10007
%   % * Removed the installs of PathClassLibrary and GetUserInputPath: no
%   %   % function here uses them
% - In all functions and tests
%   % * Elevation files are looked for in this repo's LargeData folder,
%   %   % not on one computer's drive
% - In fcn_DEMImport_demoPanels, fcn_DEMImport_demoMenu and
%   % fcn_DEMImport_demoIcon, and their test scripts
%   % * New: copies from the IVSG template v1.10, for demos and their menu
% - In DemoScripts
%   % * New: demos queryElevation, findTiles and tileEdge, played as panels,
%   %   % each with an explanation file in Documents
%   % * New: testTrackLidar, the laser-scan pictures that were here; it needs
%   %   % files that are not in this repo, so it is not in the menu
% - In script_demo_DEMImport
%   % * Moved to the IVSG template v1.10 (bootstrap v1.8): settings, libraries
%   %   % listed in dependencies.json only, and a menu of demos
%   % * The long jobs that build the data files moved to
%   %   % Documents/Documentation_DEMImport_buildingTheData.md
% - In all functions
%   % * Input checks use MATLAB's own functions; plotting names its axes

% TO-DO:
%
% 2026_04_13 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_selectEntriesByBoundingBox
%   % * Need to rename the input and output variables for better clarity.
%   %   % For example, user does not know what "matching" means in
%   %   % matchingLatLonLimits. Why is this different than LatLonLimits?
%   %   % Comments in header also do not explain inputs/outputs very well
%   % * Need to rename outputs as well - current names are confusing
%   % * Need to allow user to input margin of search, with a good
%   %   % suggestion. Margin should be at least he size of the DEM box width in
%   %   % the PASDA data
%
% 2026_04_15 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * If user selects 'first' as method, it still seems to loop through
%   %   % ALL the DEM files, which can be VERY slow. Needs to only use first
%   %   % valid DEM and then stop looping
%
% 2026_04_22 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Need some type of graphical output, not print statements


%% Make sure we are running out of root directory
st = dbstack;
thisFile = which(st(1).file);
[filepath,~,~] = fileparts(thisFile);
repoSettings.StartFolder = pwd; % where MATLAB was, before the cd: the bootstrap says so if it differs
cd(filepath);


%% Settings for this repo (EDIT HERE)
% Everything a repo changes is in this section. The bootstrap block at the
% end of this file reads these settings; it must not be edited.

% Short name of this repo, as used in function names (fcn_DEMImport_...)
% and in its environment flags (MATLABFLAG_DEMIMPORT_...). The bootstrap
% sets the two flags every function reads,
% MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS and
% MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG, from this name. (They are spelled
% out here because fcn_DebugTools_testRepoForRelease looks for them as
% text; replace DEMIMPORT in both with the new repo's name, upper case.)
repoSettings.RepoShortName = 'DEMImport';

% The MATLAB release this code is tested on. Users on another release are
% warned at install.
repoSettings.ExpectedRelease = '2025b';

% Folders of this repo to add to the MATLAB path
repoSettings.ProjectFolders = {'Functions','Data','DemoScripts'};

% Class repos only: set to true to create the Submissions and StudentWork
% folders. Folders go on the path only if listed in ProjectFolders above
% (for example 'Assignments' or 'Submissions')
repoSettings.FlagClassRepo = false;

% Dependencies: the GitHub repos this repo needs are listed in the file
% dependencies.json at the repo root, not here (see README.md,
% "Dependencies", for its format).


%% Settings for installed libraries (EDIT HERE)
% The map plots of this repo use the values below.

% PlotRoad: the "center" of the ENU coordinate system for all plotting
% functions (here, the Test Track base station)
setenv('MATLABFLAG_PLOTROAD_REFERENCE_LATITUDE','40.86368573');
setenv('MATLABFLAG_PLOTROAD_REFERENCE_LONGITUDE','-77.83592832');
setenv('MATLABFLAG_PLOTROAD_REFERENCE_ALTITUDE','344.189');

% PlotRoad: shifts in latitude and longitude that align MATLAB's geoplot
% images with true positions (the images are very slightly off at the
% Test Track)
setenv('MATLABFLAG_PLOTROAD_ALIGNMATLABLLAPLOTTINGIMAGES_LAT','-0.0000008');
setenv('MATLABFLAG_PLOTROAD_ALIGNMATLABLLAPLOTTINGIMAGES_LON','0.0000054');


%% Setting for downloads of elevation files (EDIT HERE)
% Elevation files come from the PASDA website, about 22 MB per tile.
% With '0', nothing is downloaded: a query that needs a tile that is not on
% this computer stops, and says so. Set to '1' to allow downloads into the
% LargeData folder. The demos need no downloads.
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','0');


%% START OF STANDARD INSTALLER CODE %%%%%%%%%
% Only the two flag names below carry the repo's short name; replace
% "DEMImport" in both when starting a new repo.

%%% Clear paths and folders, if needed
if 1==1
	clear flag_DEMImport_Folders_Initialized
end

if 1==0
	fcn_INTERNAL_clearUtilitiesFromPathAndFolders;
end

if 1==0
	% Resets all paths to factory default
	restoredefaultpath;
end


% Do we need to set up the work space?
if ~exist('flag_DEMImport_Folders_Initialized','var') || 0==flag_DEMImport_Folders_Initialized
	fcn_INTERNAL_setupWorkspace(repoSettings);
	flag_DEMImport_Folders_Initialized = 1;
else
	fprintf(1,'Skipping installs as it appears this was completed previously in this session.\n');
end

%%%% END OF STANDARD INSTALLER CODE %%%%%%%%%


%% Check if repo is ready for release
% Slow: runs every test script in the repo. Use before a release only. It
% needs DebugTools, which a repo with an empty dependency list does not
% install: it is installed here first, only for this check.
if 1==0
	if ~exist('fcn_DebugTools_testRepoForRelease','file')
		fcn_INTERNAL_installLibraries({}, {});
	end
	figNum = 999999;
	repoShortName = ['_' repoSettings.RepoShortName '_'];
	fcn_DebugTools_testRepoForRelease(repoShortName, (figNum));
end

%% Start of Demo Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____ _             _            __   _____                          _____          _
%  / ____| |           | |          / _| |  __ \                        / ____|        | |
% | (___ | |_ __ _ _ __| |_    ___ | |_  | |  | | ___ _ __ ___   ___   | |     ___   __| | ___
%  \___ \| __/ _` | '__| __|  / _ \|  _| | |  | |/ _ \ '_ ` _ \ / _ \  | |    / _ \ / _` |/ _ \
%  ____) | || (_| | |  | |_  | (_) | |   | |__| |  __/ | | | | | (_) | | |___| (_) | (_| |  __/
% |_____/ \__\__,_|_|   \__|  \___/|_|   |_____/ \___|_| |_| |_|\___/   \_____\___/ \__,_|\___|
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Start%20of%20Demo%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

disp('Welcome to the demo code for the DEMImport library!')

%% The demo menu
% A menu, in its own figure, of the demos in the DemoScripts folder
% (fcn_DEMImport_demoMenu, in Functions): click a demo, or type its
% number. Each says about how long it takes. Each demo is one script that
% plays its work as panels in one figure, named with the demo's number
% (rules: Documents/Documentation_Templates_DemoScripts.md in the Templates repo). The menu runs
% it in the base workspace, so its results are there afterward, then
% prints the one line that runs it outside the menu, so it can be copied.
% Enter runs the next demo not yet shown; "Play all" runs every demo not
% yet shown; "Start over" clears the "shown" marks; "Close" (or q) closes
% the menu. The menu remembers which demos were shown in
% Data/answersSoFar_DEMImport_demo.mat (git-ignored). It needs a person,
% so it is skipped when MATLAB was started with -batch, unless a test
% gives it answers in advance (see below).

% EDIT HERE: false skips the menu (for example, to only install)
flagShowDemoMenu = true;

% EDIT HERE: the demos, one row each: the script's name (in DemoScripts),
% its title, and about how long it takes. This is the only list of demos.
demoList = {
	'script_demo_DEMImport_queryElevation', 'Get the elevation at points on the test track', 'about 25 s';
	'script_demo_DEMImport_findTiles',      'Find the file that holds the ground under a point', 'about 25 s';
	'script_demo_DEMImport_tileEdge',       'Get an elevation at the very edge of a tile', 'about 25 s';
	};

if flagShowDemoMenu
	% Under matlab -batch no one can click, so the menu is skipped, unless
	% a test has given the answers in MATLABFLAG_DEMIMPORT_DEMO_MENU_RESPONSES
	% (for example '3|q': run demo 3, then close; '' between two bars is
	% Enter). Answers given that way never read or write the memory file,
	% so a test leaves a person's marks as they were.
	menuResponses = getenv('MATLABFLAG_DEMIMPORT_DEMO_MENU_RESPONSES');
	if batchStartupOptionUsed && isempty(menuResponses)
		fprintf(1,'The demo menu is skipped: MATLAB was started with -batch, so no one can answer it.\n');
	else
		if isempty(menuResponses)
			menuMemoryFile = fullfile(filepath, 'Data', 'answersSoFar_DEMImport_demo.mat');
		else
			menuMemoryFile = '';
		end
		fcn_DEMImport_demoMenu(demoList, MenuTitle=sprintf('%s demos', repoSettings.RepoShortName), ...
			MemoryFile=menuMemoryFile, Responses=menuResponses);
	end
end


%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%§

%% IVSG BOOTSTRAP v1.8 (2026-12-23) BEGIN %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Copy this block verbatim from Errata_MATLAB_Templates. Do not edit it:
% everything a repo changes is in "Settings for this repo (EDIT HERE)" at
% the top of this file. A newer version of this block is copied over the
% whole block, from BEGIN to END.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% function fcn_INTERNAL_clearUtilitiesFromPathAndFolders
function fcn_INTERNAL_clearUtilitiesFromPathAndFolders
% Clear out the variables
clear global flag* FLAG*
clear flag*
clear path

% Clear out any path directories under Utilities. pathsep is ';' on
% Windows and ':' on Mac and Linux
path_dirs = regexp(path,pathsep,'split');
utilities_dir = fullfile(pwd,filesep,'Utilities');
for ith_dir = 1:length(path_dirs)
    utility_flag = strfind(path_dirs{ith_dir},utilities_dir);
    if ~isempty(utility_flag)
        rmpath(path_dirs{ith_dir});
    end
end

% Delete the Utilities folder, to be extra clean!
if  exist(utilities_dir,'dir')
    [status,message,message_ID] = rmdir(utilities_dir,'s');
    if 0==status
        error('Unable remove directory: %s \nReason message: %s \nand message_ID: %s\n',utilities_dir, message,message_ID);
    end
end

end % Ends fcn_INTERNAL_clearUtilitiesFromPathAndFolders

%% function fcn_INTERNAL_checkForPriorDebugInstall
function [flag_previousInstallFound, func_handle_autoInstallRepos] = fcn_INTERNAL_checkForPriorDebugInstall

% Initialize default outputs
flag_previousInstallFound = false;
func_handle_autoInstallRepos  = [];

% Look in the Utilities folder for installed DebugTools releases: folders
% only, named DebugTools_<date>, such as DebugTools_2026_12_05
utilitiesFolderSearch = fullfile(pwd,'Utilities');
if exist(utilitiesFolderSearch,'dir')
	listing = dir(fullfile(utilitiesFolderSearch,'DebugTools_*'));
	listing = listing([listing.isdir]);

	% Were any DebugTools installs found?
	if ~isempty(listing)
		% Pick the newest by the date in the folder name, not by
		% alphabetical order: an old DebugTools_v2023_01_18 sorts after
		% DebugTools_2026_12_05. A letter after the date (2026_12_04b)
		% counts as newer than the date alone.
		folderNames = {listing.name};
		sortKeys = cell(size(folderNames));
		for ith_name = 1:length(folderNames)
			dateParts = regexp(folderNames{ith_name}, '(\d{4})[_.](\d{2})[_.](\d{2})([a-z]?)', 'tokens', 'once');
			if isempty(dateParts)
				sortKeys{ith_name} = '';
			else
				sortKeys{ith_name} = cat(2, dateParts{:});
			end
		end
		[~, sortOrder] = sort(sortKeys);

		% Use the newest release that holds the installer. An old one (such
		% as a DebugTools_v2023_... folder left by the 2023 zip installer)
		% may not have it; if none has it, Installer/ is used instead.
		for ith_folder = flip(sortOrder)
			mostRecentDebugInstall = fullfile(utilitiesFolderSearch, folderNames{ith_folder}, 'Functions');
			if exist(fullfile(mostRecentDebugInstall,'fcn_DebugTools_autoInstallRepos.m'),'file')
				flag_previousInstallFound = true; % Mark flag that it was found

				currentFolder = pwd; % Save the current folder

				cd(mostRecentDebugInstall); % Move into the utilities folder

				% Create the function handle
				func_handle_autoInstallRepos = @fcn_DebugTools_autoInstallRepos;

				% Return to the root directory
				cd(currentFolder);
				break;
			end
		end
	end
end
end % Ends fcn_INTERNAL_checkForPriorDebugInstall


%% function fcn_INTERNAL_checkForAutoinstall
function [flag_previousInstallFound, func_handle_autoInstallRepos] = fcn_INTERNAL_checkForAutoinstall

flag_previousInstallFound = false;

% Navigate to the Utilities directory
autoinstallFolderSearch = fullfile(pwd,'Installer');
if exist(autoinstallFolderSearch,'dir')
	flag_previousInstallFound = true;% Set flag to indicate it was found
	currentFolder = pwd; % Save the current folder
	cd(autoinstallFolderSearch); % Move into the Installer folder
	func_handle_autoInstallRepos = @fcn_DebugTools_autoInstallRepos; % Create function handle
	cd(currentFolder); % Return to the root directory
end
end % fcn_INTERNAL_checkForAutoinstall

%% fcn_INTERNAL_setupWorkspace
function fcn_INTERNAL_setupWorkspace(repoSettings)

%% Check the repo's folder first
% Before the install, so that a folder the installer cannot work in gets a
% clear message, not an error from inside the installer. First, which folder
% this is, and whether a cloud service is syncing it (warnings only: they
% never stop or wait)
if isfield(repoSettings,'StartFolder')
	startFolder = repoSettings.StartFolder;
else
	startFolder = pwd; % a demo script older than main demo v1.8 does not record it
end
fcn_INTERNAL_checkRepoLocation(pwd, startFolder);
fcn_INTERNAL_checkWorkingPath(pwd);

%% Install dependencies
% The repos this repo needs are listed in dependencies.json at its root.
% Only direct dependencies are listed there: each library lists its own,
% and the installer installs those too. When the list is not empty, the
% installer installs DebugTools first, then the list. When the list is
% empty ([]), nothing is installed at all, and the repo runs on its own
% folders and MATLAB (bootstrap v1.6). So a repo whose own code calls
% DebugTools functions lists DebugTools like any other library, or better,
% replaces those calls with MATLAB's own functions (bootstrap v1.8).
[dependencyURLs, dependencySubfolders, dependencyNames] = fcn_INTERNAL_readDependencyList(fullfile(pwd,'dependencies.json'));
if isempty(dependencyNames)
	fprintf(1,'This %s repo needs no libraries (dependencies.json is empty): nothing to install.\n', repoSettings.RepoShortName);
else
	% DebugTools is named first, and only once if it is listed too. It is
	% known by its URL, as in the installer
	flagIsDebugTools = contains(dependencyURLs, 'DebugTools', 'IgnoreCase', true);
	fprintf(1,'This %s repo needs (dependencies.json): %s\n', repoSettings.RepoShortName, ...
		strjoin([{'DebugTools'}, dependencyNames(~flagIsDebugTools)], ', '));
	fcn_INTERNAL_installLibraries(dependencyURLs, dependencySubfolders);
end

%% Class repos only: create the Submissions and StudentWork folders
% Done before the path is set, so that Submissions exists when it is added
if repoSettings.FlagClassRepo
	if ~exist(fullfile(pwd,'Submissions'),'dir')
		mkdir('Submissions');
	end
	if ~exist(fullfile(pwd,'StudentWork'),'dir')
		mkdir('StudentWork');
	end
end

% Add this repo's folders to the path. ProjectFolders is the only list of
% folders put on the path, including class folders such as Assignments
this_project_folders = repoSettings.ProjectFolders;
fprintf(1,'\tAdding this project folders to the path: \n');
for ith_folder = 1:length(this_project_folders)
	thisFolder = this_project_folders{ith_folder};
	fprintf(1,'\t\tAdding subfolder: %s\n',thisFolder);
end
if exist('fcn_DebugTools_addSubdirectoriesToPath','file')
	fcn_DebugTools_addSubdirectoriesToPath(pwd,this_project_folders)
else
	% No DebugTools (an empty dependency list): MATLAB's own addpath, each
	% folder with its subfolders
	for ith_folder = 1:length(this_project_folders)
		thisFolder = fullfile(pwd, this_project_folders{ith_folder});
		if exist(thisFolder,'dir')
			addpath(genpath(thisFolder));
		end
	end
end

% Take off the path any folders that could hide this repo's functions
% (other repos' library copies, older releases, same-named functions).
% This session only: restarting MATLAB gives back the usual path. The
% check keeps this working with a DebugTools older than the function.
% Report="oneLine" has DebugTools say in one line what it took off. An
% offline computer may still have a DebugTools older than 2026_12_12,
% which stops with an error on Report before doing anything: then the call
% is made without it. Any other error simply happens again in that call.
% With no DebugTools (an empty dependency list) this step is skipped.
if exist('fcn_DebugTools_cleanPath','file')
	try
		fcn_DebugTools_cleanPath(RepoRoot=pwd, Report="oneLine");
	catch
		fcn_DebugTools_cleanPath(RepoRoot=pwd);
	end
end


%% Set environment flags for input checking in this library
% These are values to set if we want to check inputs or do debugging
upperName = upper(repoSettings.RepoShortName);
setenv(sprintf('MATLABFLAG_%s_FLAG_CHECK_INPUTS',upperName),'1');
setenv(sprintf('MATLABFLAG_%s_FLAG_DO_DEBUG',upperName),'0');


%% Set up warnings
thisVersion = version('-release');
thisVersionYear = str2double(thisVersion(1:4));
expectedRelease = repoSettings.ExpectedRelease;
expectedYear = str2double(expectedRelease(1:4));

% Confirm that this is the expected release
if ~strcmpi(thisVersion,expectedRelease)

	% Save current backtrace state, turn it off, issue the warning, then restore
	saved = warning("query","backtrace");
	warning("off","backtrace");
	if thisVersionYear<expectedYear
		warning('Expected MATLAB release %s, but found older release %s instead.',expectedRelease,thisVersion);
		fcn_INTERNAL_printRed('Many errors may be introduced by using an older MATLAB version.\n Users of out-of-date versions are far more likely to face additional challenges in running this code.\n');
	else
		warning('Expected MATLAB release %s, but found release %s instead.',expectedRelease,thisVersion);
		fcn_INTERNAL_printRed('Other versions have not been tested yet but should work.\nPlease report any code discrepancies so that the code can remain up-to-date!\n');
	end
	warning(saved);
	fcn_INTERNAL_waitForKey;
end

end % Ends fcn_INTERNAL_setupWorkspace

%% fcn_INTERNAL_installLibraries
function fcn_INTERNAL_installLibraries(dependencyURLs, dependencySubfolders)
% Installs DebugTools, then the listed libraries, with the newest installer
% to hand: the one in the newest Utilities/DebugTools_* release that has
% it, else the copy in Installer/. With empty lists it installs DebugTools
% alone (the release check uses this, as it needs DebugTools).
[flag_previousDebugFound, func_handle_autoInstallReposDebug] = fcn_INTERNAL_checkForPriorDebugInstall;
[flag_previousAutoinstallFound, func_handle_autoInstallReposAutoinstall] = fcn_INTERNAL_checkForAutoinstall;

if ~flag_previousDebugFound && ~flag_previousAutoinstallFound
	error('Installers are missing. Irrecoverable error!');
else
	% Decide which autoInstaller to use, defaulting to the most recent
	% one
	if flag_previousDebugFound
		func_handle_autoInstallRepos = func_handle_autoInstallReposDebug;
	else
		func_handle_autoInstallRepos = func_handle_autoInstallReposAutoinstall;
	end
end

% Clear prior global variable flags
clear global FLAG_*

% Call the function to do the install. Offline (or near GitHub's hourly
% limit), the installer itself uses the newest installed release of each
% library, and stops with one error listing any that are missing.
func_handle_autoInstallRepos(dependencyURLs, dependencySubfolders, (0), (-1));
end % Ends fcn_INTERNAL_installLibraries

%% fcn_INTERNAL_printRed
function fcn_INTERNAL_printRed(messageText)
% Prints a warning's explanation in red with DebugTools' cprintf when it
% is installed; else in plain text (an empty dependency list installs no
% DebugTools)
if exist('fcn_DebugTools_cprintf','file')
	fcn_DebugTools_cprintf('*red', messageText);
else
	fprintf(1, messageText);
end
end % Ends fcn_INTERNAL_printRed

%% fcn_INTERNAL_checkRepoLocation
function fcn_INTERNAL_checkRepoLocation(repoFolder, startFolder)
% Says which folder the demo runs from, so that a second or older copy run
% by mistake is noticed, and warns when that folder is inside a
% cloud-synced one. It only prints: it never stops the demo or waits for a
% key, so it cannot get in the way when time is short (bootstrap v1.7).
fprintf(1,'Running from this folder: %s\n', repoFolder);
if ~strcmpi(startFolder, repoFolder)
	fprintf(1,'\tMATLAB''s current folder was different: %s\n', startFolder);
	fprintf(1,'\tIt has been changed to the folder above. If that is not the copy you meant to run, open the demo script in the copy you want and run it there.\n');
end

syncService = fcn_INTERNAL_findSyncService(repoFolder);
if ~isempty(syncService)
	saved = warning("query","backtrace");
	warning("off","backtrace");
	warning(['This repo is inside a folder that %s keeps in sync: %s\n' ...
		'%s changes files while you work, so git can show nearly every file ' ...
		'as changed, and pulls can fail. The demo goes on, but please clone ' ...
		'the repo again into a folder outside %s, for example C:\\GitHub, and ' ...
		'work in that copy.'], syncService, repoFolder, syncService, syncService);
	warning(saved);
end
end % Ends fcn_INTERNAL_checkRepoLocation

%% fcn_INTERNAL_findSyncService
function syncService = fcn_INTERNAL_findSyncService(thisFolder)
% The name of the cloud service that syncs this folder, or '' for none. A
% folder counts as synced when a folder in its path is named as the
% service names its own, or when it is inside a folder that Windows lists
% in the OneDrive environment variables. Uses only MATLAB's own functions.
syncService = '';

% Each service, and the names it gives its folders (whole folder names, so
% a repo called "DropboxTools" or "ToolBox" is not taken for one)
serviceNames = {
	'OneDrive',     '^OneDrive([ -].*)?$';                 % "OneDrive - Penn State"; "OneDrive-PennState" on a Mac
	'Dropbox',      '^Dropbox([ -]*\(.*\))?$';             % "Dropbox (Personal)"
	'Google Drive', '^(Google ?Drive([ -].*)?|My Drive)$'; % "GoogleDrive-name@..." on a Mac
	'iCloud Drive', '^(iCloud ?Drive|Mobile Documents|com~apple~CloudDocs)$';
	'Box',          '^Box( Sync|-.*)?$'};                  % "Box-Box" on a Mac
folderNames = regexp(thisFolder, '[\\/]+', 'split');
for ith_service = 1:size(serviceNames,1)
	if any(~cellfun(@isempty, regexpi(folderNames, serviceNames{ith_service,2}, 'once')))
		syncService = serviceNames{ith_service,1};
		return;
	end
end

% OneDrive can sync a folder of any name; Windows lists its folders here
for variableName = {'OneDrive','OneDriveCommercial','OneDriveConsumer'}
	syncedFolder = regexprep(getenv(variableName{1}), '[\\/]+$', '');
	if ~isempty(syncedFolder) && (strcmpi(thisFolder, syncedFolder) || ...
			startsWith(thisFolder, [syncedFolder filesep], 'IgnoreCase', true))
		syncService = 'OneDrive';
		return;
	end
end
end % Ends fcn_INTERNAL_findSyncService

%% fcn_INTERNAL_checkWorkingPath
function fcn_INTERNAL_checkWorkingPath(thisPath)
% Checks the folder the repo is in, before anything is installed, so the
% warning comes first even if something later fails. Uses only MATLAB's
% own functions, because DebugTools may not be installed yet.
% - A minus sign in the path (a plain "git clone" of a repo named
%   ivsg-psu-... gives one in the repo's own folder name) or a space may
%   cause errors in some functions: a warning, then a wait for a key.
%   (Installers older than DebugTools_2026_12_14 stop with "Invalid use of
%   operator." in a folder whose name has a minus sign.)
saved = warning("query","backtrace");
warning("off","backtrace");
if contains(thisPath,'-')
	warning(['A minus sign was found in the path: %s\n' ...
		'Minus signs in folder names can cause errors in some functions, and ' ...
		'installers older than DebugTools_2026_12_14 stop on them. Please ' ...
		'consider renaming the folder (for example, replace each - with _).'], thisPath);
	fcn_INTERNAL_waitForKey;
end
if contains(thisPath,' ')
	warning(['A space was found in the path: %s\n' ...
		'Spaces in folder names can cause errors in some functions. Please ' ...
		'consider moving the repo into a folder that has no spaces in its path.'], thisPath);
	fcn_INTERNAL_waitForKey;
end
warning(saved);
end % Ends fcn_INTERNAL_checkWorkingPath

%% fcn_INTERNAL_waitForKey
function fcn_INTERNAL_waitForKey
% Waits for a key after a warning, so it can be read. Started with -batch,
% MATLAB has no one to press a key (and pause with no arguments stops with
% an error there), so it goes on at once.
if batchStartupOptionUsed
	return;
end
fprintf(1,'Press any key to continue.\n');
pause;
end % Ends fcn_INTERNAL_waitForKey

%% fcn_INTERNAL_readDependencyList
function [dependencyURLs, dependencySubfolders, dependencyNames] = fcn_INTERNAL_readDependencyList(listFile)
% Reads dependencies.json, the list of the repos this repo needs. Uses
% only MATLAB's own jsondecode, because DebugTools may not be installed
% yet. The file holds a list, [] when there are none, such as:
%   [ {"Name": "PathClass",
%      "URL": "https://github.com/ivsg-psu/PathPlanning_PathTools_PathClassLibrary",
%      "Subfolders": ["Functions", "Data"]} ]
% A missing file counts as an empty list.
dependencyURLs = {};
dependencySubfolders = {};
dependencyNames = {};
if ~exist(listFile,'file')
	return;
end

dependencyList = jsondecode(fileread(listFile));

% jsondecode gives a struct array when every entry has the same fields,
% and a cell array of structs when they differ: make both a cell array
if isstruct(dependencyList)
	dependencyList = num2cell(dependencyList);
elseif ~iscell(dependencyList) && ~isempty(dependencyList)
	error('%s must hold a list of entries, [] when there are none.', listFile);
end

for ith_repo = 1:length(dependencyList)
	thisEntry = dependencyList{ith_repo};
	if ~isstruct(thisEntry) || ~all(isfield(thisEntry,{'Name','URL','Subfolders'}))
		error('Entry %d of %s needs the fields Name, URL and Subfolders.', ith_repo, listFile);
	end
	dependencyNames{ith_repo} = thisEntry.Name; %#ok<AGROW>
	dependencyURLs{ith_repo} = thisEntry.URL; %#ok<AGROW>
	% One subfolder decodes as text, several as a cell array: make both a
	% row cell array
	dependencySubfolders{ith_repo} = reshape(cellstr(thisEntry.Subfolders),1,[]); %#ok<AGROW>
end
end % Ends fcn_INTERNAL_readDependencyList

%% IVSG BOOTSTRAP v1.8 (2026-12-23) END %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
