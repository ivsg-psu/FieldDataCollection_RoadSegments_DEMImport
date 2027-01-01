%% script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
% Exercises the function:
% fcn_DEMImport_queryElevationsFromMatchedTiles

% REVISION HISTORY:
%
% 2026_04_09 by Aneesh Batchu, abb6486@psu.edu
% - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Wrote this code originally
% 
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Cleaned up test scripts
%
%  2026_04_15 by Sean Brennan, sbrennan@psu.edu
%  - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
%    % * Added a test case to specify localRootFolder
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Case 20001 uses this repo's LargeData folder, not the G: drive
%   % * Added cases 20002 and 20003, with made-up tiles
%   % * The fast-mode cases tested another function; new ones test this one
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
%   Case 20002: with 'first', tiles that are not needed are not read
%   % * Added cases 20004 and 20005 (B008, B003)
%   % * Cases that need real PASDA files are skipped, and say so, if the files
%   %   % are not on this computer (Sean, 2027-01-01)
%   % * A case for both forms of the optional inputs (Q026)

% TO-DO:
%
% - (add items here)

%% Set up the workspace
close all

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 1

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: Query LTI test-track elevations using matched DEM tiles

figNum = 10001;
titleString = sprintf('DEMO case: Query elevations from matched DEM tiles');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); clf;

% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {'FtLimits', 'LatLonLimits', 'zipPaths'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(thisExpectedVariable);', thisExpectedVariable);
        eval(commandString);
    else
        warning('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end
end

% Define LTI test-track points
LLAdata = 10^2*[ ...
    0.408623058681026  -0.778365273044571   3.324661031806739
    0.408625826820178  -0.778339477029224   3.331887887573579
    0.408642921349303  -0.778309797211076   3.342002831128628
    0.408652478825565  -0.778305407027021   3.352010458840883
    0.408658264449956  -0.778313133224125   3.362028990680672
    0.408657166946469  -0.778325351582776   3.371905482598103
    0.408655973552879  -0.778330780725765   3.371955903949584
    0.408651149227589  -0.778353022705807   3.361830705141319
    0.408648709961346  -0.778363176280454   3.351862416971704
    0.408642186189148  -0.778372341008792   3.341821632205509
    0.408635182471537  -0.778374202210605   3.331882742721607
    0.408625977026710  -0.778369593792802   3.322871838456281 ];

queryLatLon = LLAdata(:,1:2);

% Geoid-corrected truth values for comparison
geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight;
trueAltitude_InMeters = LLAdata(:,3);

% Build local query bounding box
margin_deg = 0.0004;

lat_min = min(queryLatLon(:,1)) - margin_deg;
lat_max = max(queryLatLon(:,1)) + margin_deg;
lon_min = min(queryLatLon(:,2)) - margin_deg;
lon_max = max(queryLatLon(:,2)) + margin_deg;

queryBoundingBox = [lat_min lat_max lon_min lon_max];

% Function 1: keep only DEM and North entries
requiredStrings = {'\DEM\','\North\'};

[matchingLatLonLimits, matchingZipPaths, ~] = ...
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, -1); 

% Function 2: keep only entries overlapping the local query box
[overlappingLatLonLimits, overlappingZipPaths, overlappingEntriesFlags] = ...
    fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, matchingLatLonLimits, matchingZipPaths, -1); 

% Function 3: assign DEM tiles to query points
[matchingTileIndexMatrix, pointTileLogicalMatrix, unmatchedPointFlags, ...
    multipleMatchFlags, numMatchesPerPoint] = ...
    fcn_DEMImport_assignTilesToQueryPoints(queryLatLon, overlappingLatLonLimits, -1); 

% Function 4: query elevations from matched tiles
mergeMethod = 'first';

% This folder is where the PASDA zip files will be stored locally
localRootFolder = fullfile(pwd,'LargeData');
if ~isfolder(localRootFolder), mkdir(localRootFolder); end

[mergedElevations, rawElevationMatrix, queryStatus] = ...
    fcn_DEMImport_queryElevationsFromMatchedTiles( ...
        queryLatLon, matchingTileIndexMatrix, overlappingZipPaths, ...
        mergeMethod, localRootFolder, figNum);

% Compare to geoid-corrected truth
difference_InMeters = mergedElevations - trueAltitude_InMeters;

%%%%
%  Display results?
if 1==0
    fprintf(1,'\nMerged elevations (m):\n');
    disp(mergedElevations);

    fprintf(1,'\nRaw elevation matrix (m):\n');
    disp(rawElevationMatrix);

    fprintf(1,'\nQuery status:\n');
    disp(queryStatus);

    fprintf(1,'\nDifference between merged DEM elevations and truth (m):\n');
    disp(difference_InMeters);
end

%%%%
%  Assertions

% 1. Output sizes
assert(isequal(size(mergedElevations), [size(queryLatLon,1), 1]));

assert(isequal(size(rawElevationMatrix,1), size(queryLatLon,1)));

% 2. Status fields exist
assert(isfield(queryStatus,'unmatchedPointFlags'));
assert(isfield(queryStatus,'multipleMatchFlags'));
assert(isfield(queryStatus,'numValidElevationsPerPoint'));
assert(isfield(queryStatus,'mergeMethod'));
assert(isfield(queryStatus,'localZipFilesUsed'));

% 3. No unmatched points expected for this local LTI test-track demo
assert(all(~queryStatus.unmatchedPointFlags));

% 4. At least one valid elevation per point
assert(all(queryStatus.numValidElevationsPerPoint >= 1));

% 5. Merged elevations should be finite
assert(all(isfinite(mergedElevations)), ...
    'Merged elevations must be finite for all test points.');

end % Ends the part that needs real files

%% Check assertions for basic path operations and function testing
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  _______ ______  _____ _______ _____
% |__   __|  ____|/ ____|__   __/ ____|
%    | |  | |__  | (___    | | | (___
%    | |  |  __|  \___ \   | |  \___ \
%    | |  | |____ ____) |  | |  ____) |
%    |_|  |______|_____/   |_| |_____/
%
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=TESTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST mode cases\n');

%% TEST case: Changing localRootFolder
figNum = 20001;
titleString = sprintf('TEST case: Changing localRootFolder');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); clf;

% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {'FtLimits', 'LatLonLimits', 'zipPaths'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(thisExpectedVariable);', thisExpectedVariable);
        eval(commandString);
    else
        warning('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end
end

% Define LTI test-track points
LLAdata = 10^2*[ ...
    0.408623058681026  -0.778365273044571   3.324661031806739
    0.408625826820178  -0.778339477029224   3.331887887573579
    0.408642921349303  -0.778309797211076   3.342002831128628
    0.408652478825565  -0.778305407027021   3.352010458840883
    0.408658264449956  -0.778313133224125   3.362028990680672
    0.408657166946469  -0.778325351582776   3.371905482598103
    0.408655973552879  -0.778330780725765   3.371955903949584
    0.408651149227589  -0.778353022705807   3.361830705141319
    0.408648709961346  -0.778363176280454   3.351862416971704
    0.408642186189148  -0.778372341008792   3.341821632205509
    0.408635182471537  -0.778374202210605   3.331882742721607
    0.408625977026710  -0.778369593792802   3.322871838456281 ];

queryLatLon = LLAdata(:,1:2);

% Geoid-corrected truth values for comparison
geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight;
trueAltitude_InMeters = LLAdata(:,3);

% Build local query bounding box
margin_deg = 0.0004;

lat_min = min(queryLatLon(:,1)) - margin_deg;
lat_max = max(queryLatLon(:,1)) + margin_deg;
lon_min = min(queryLatLon(:,2)) - margin_deg;
lon_max = max(queryLatLon(:,2)) + margin_deg;

queryBoundingBox = [lat_min lat_max lon_min lon_max];

% Function 1: keep only DEM and North entries
requiredStrings = {'\DEM\','\North\'};

[matchingLatLonLimits, matchingZipPaths, ~] = ...
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, -1); 

% Function 2: keep only entries overlapping the local query box
[overlappingLatLonLimits, overlappingZipPaths, overlappingEntriesFlags] = ...
    fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, matchingLatLonLimits, matchingZipPaths, -1); 

% Function 3: assign DEM tiles to query points
[matchingTileIndexMatrix, pointTileLogicalMatrix, unmatchedPointFlags, ...
    multipleMatchFlags, numMatchesPerPoint] = ...
    fcn_DEMImport_assignTilesToQueryPoints(queryLatLon, overlappingLatLonLimits, -1); 

% Function 4: query elevations from matched tiles
mergeMethod = 'first';

% This folder is where the PASDA zip files will be stored locally
localRootFolder = fullfile(pwd,'LargeData');

[mergedElevations, rawElevationMatrix, queryStatus] = ...
    fcn_DEMImport_queryElevationsFromMatchedTiles( ...
        queryLatLon, matchingTileIndexMatrix, overlappingZipPaths, ...
        mergeMethod, localRootFolder, figNum);

% Compare to geoid-corrected truth
difference_InMeters = mergedElevations - trueAltitude_InMeters;

%%%%
%  Display results?
if 1==0
    fprintf(1,'\nMerged elevations (m):\n');
    disp(mergedElevations);

    fprintf(1,'\nRaw elevation matrix (m):\n');
    disp(rawElevationMatrix);

    fprintf(1,'\nQuery status:\n');
    disp(queryStatus);


    fprintf(1,'\nDifference between merged DEM elevations and truth (m):\n');
    disp(difference_InMeters);
end

%%%%
%  Assertions

% 1. Output sizes
assert(isequal(size(mergedElevations), [size(queryLatLon,1), 1]));

assert(isequal(size(rawElevationMatrix,1), size(queryLatLon,1)));

% 2. Status fields exist
assert(isfield(queryStatus,'unmatchedPointFlags'));
assert(isfield(queryStatus,'multipleMatchFlags'));
assert(isfield(queryStatus,'numValidElevationsPerPoint'));
assert(isfield(queryStatus,'mergeMethod'));
assert(isfield(queryStatus,'localZipFilesUsed'));

% 3. No unmatched points expected for this local LTI test-track demo
assert(all(~queryStatus.unmatchedPointFlags));

% 4. At least one valid elevation per point
assert(all(queryStatus.numValidElevationsPerPoint >= 1));

% 5. Merged elevations should be finite
assert(all(isfinite(mergedElevations)), ...
    'Merged elevations must be finite for all test points.');

end % Ends the part that needs real files

%% TEST case: merge methods, with three made-up tiles over one place
figNum = 20002;
titleString = sprintf('TEST case: merge methods, with three made-up tiles over one place');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% Tiles of 1000, 2000 and 6000 feet over the same place
localRootFolder = tempname;
zipPaths = {'\download\99990001PAN_dem.zip'; '\download\99990002PAN_dem.zip'; '\download\99990003PAN_dem.zip'};
elevationsInFeet = [1000 2000 6000];
for ith_tile = 1:3
    limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{ith_tile}), elevationsInFeet(ith_tile)*ones(10,10));
end
metersPerFoot = 1/3.2808398950131;

% The first point is in all three tiles, the second only in the last one, the
% third in none
insidePoint = [mean(limits(1:2)) mean(limits(3:4))];
queryLatLon = [insidePoint; insidePoint; insidePoint];
matchingTileIndexMatrix = [1 2 3; 3 nan nan; nan nan nan];

mergeMethods = {'first', 'mean', 'median'};
expectedInFeet = [1000 3000 2000];
for ith_method = 1:3
    [mergedElevations, rawElevationMatrix, queryStatus] = fcn_DEMImport_queryElevationsFromMatchedTiles( ...
        queryLatLon, matchingTileIndexMatrix, zipPaths, mergeMethods{ith_method}, localRootFolder, []);

    % Check variable types
    assert(isnumeric(mergedElevations));
    assert(isnumeric(rawElevationMatrix));
    assert(isstruct(queryStatus));

    % Check variable sizes
    assert(isequal(size(mergedElevations),[3 1]));
    assert(isequal(size(rawElevationMatrix),[3 3]));
    assert(isequal(size(queryStatus.localZipFilesUsed),[3 1]));

    % Check variable values
    assert(max(abs(mergedElevations(1:2) - [expectedInFeet(ith_method); 6000]*metersPerFoot)) < 1e-3);
    assert(isnan(mergedElevations(3)));
    if strcmp(mergeMethods{ith_method},'first')
        % The second tile is not needed by any point, so it is not read
        assert(isequal(isnan(rawElevationMatrix(1,:)),[false true false]));
        assert(isequal(queryStatus.numValidElevationsPerPoint,[2; 1; 0]));
        assert(isequal(cellfun(@isempty,queryStatus.localZipFilesUsed),[false; true; false]));
    else
        assert(max(abs(rawElevationMatrix(1,:) - elevationsInFeet*metersPerFoot)) < 1e-3);
        assert(isequal(queryStatus.numValidElevationsPerPoint,[3; 1; 0]));
        assert(~any(cellfun(@isempty,queryStatus.localZipFilesUsed)));
    end
    assert(isequal(queryStatus.multipleMatchFlags,[true; false; false]));
    assert(isequal(queryStatus.unmatchedPointFlags,[false; false; true]));
    assert(strcmp(queryStatus.mergeMethod,mergeMethods{ith_method}));
end
rmdir(localRootFolder,'s');

%% TEST case: an unknown merge method is rejected
figNum = 20003;
titleString = sprintf('TEST case: an unknown merge method is rejected');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

localRootFolder = tempname;
zipPaths = {'\download\99990001PAN_dem.zip'};
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(10,10));
caughtError = [];
try
    fcn_DEMImport_queryElevationsFromMatchedTiles([mean(limits(1:2)) mean(limits(3:4))], 1, zipPaths, 'largest', localRootFolder, []);
catch caughtError
end
rmdir(localRootFolder,'s');
assert(isa(caughtError,'MException'));
assert(contains(caughtError.message,'Unknown mergeMethod'));

%% TEST case: with 'first', the next tile is read if the first has no data
figNum = 20004;
titleString = sprintf('TEST case: with ''first'', the next tile is read if the first has no data');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The first tile has no data in its east half; the second has data everywhere
localRootFolder = tempname;
zipPaths = {'\download\99990001PAN_dem.zip'; '\download\99990002PAN_dem.zip'};
halfEmpty = 1000*ones(50,50);
halfEmpty(:,26:50) = -9999;
fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), halfEmpty, MissingDataIndicator=-9999);
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{2}), 2000*ones(50,50));
westPoint = [mean(limits(1:2)) limits(3)+0.25*diff(limits(3:4))];
eastPoint = [mean(limits(1:2)) limits(3)+0.75*diff(limits(3:4))];
mergedElevations = fcn_DEMImport_queryElevationsFromMatchedTiles([westPoint; eastPoint], [1 2; 1 2], zipPaths, 'first', localRootFolder, []);
rmdir(localRootFolder,'s');
assert(max(abs(mergedElevations - [1000; 2000]/3.2808398950131)) < 1e-3);

%% TEST case: the plot shows the points on a map, colored by elevation
figNum = 20005;
titleString = sprintf('TEST case: the plot shows the points on a map, colored by elevation');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

localRootFolder = tempname;
zipPaths = {'\download\99990001PAN_dem.zip'};
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(10,10));
insidePoint = [mean(limits(1:2)) mean(limits(3:4))];
queryLatLon = [insidePoint; insidePoint+0.001; nan nan; insidePoint+1]; % NaN separates segments; the last is in no tile
mergedElevations = fcn_DEMImport_queryElevationsFromMatchedTiles(queryLatLon, [1; 1; nan; nan], zipPaths, [], localRootFolder, (figNum));

% A single point, in a second figure: the map shows its surroundings, not half a
% continent
fcn_DEMImport_queryElevationsFromMatchedTiles(insidePoint, 1, zipPaths, [], localRootFolder, (figNum+10));
rmdir(localRootFolder,'s');
mapAxes = findobj(findall(groot,'Type','figure','Number',figNum+10),'Type','geoaxes');
[latitudeLimits, longitudeLimits] = geolimits(mapAxes);
assert(diff(latitudeLimits) < 0.05 && diff(longitudeLimits) < 0.05);
assert(latitudeLimits(1) < insidePoint(1) && insidePoint(1) < latitudeLimits(2));

scatterHandles = findobj(findall(groot,'Type','figure','Number',figNum),'Type','scatter');
assert(length(scatterHandles)==2); % points with, and points without an elevation
numPoints = sort(arrayfun(@(thisHandle) length(thisHandle.LatitudeData), scatterHandles));
assert(isequal(numPoints(:)',[1 2]));
withElevation = findobj(scatterHandles,'DisplayName','Queried points');
assert(max(abs(withElevation.CData(:) - mergedElevations(1:2))) < 1e-9);


%% TEST case: a missing tile: the query asks before it downloads
figNum = 20006;
titleString = sprintf('TEST case: a missing tile: the query asks before it downloads');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

localRootFolder = tempname;
zipPaths = {'\download\99990001PAN_dem.zip'; '\download\noSuchTilePAN_dem.zip'}; % the second is nowhere
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(10,10));
insidePoint = [mean(limits(1:2)) mean(limits(3:4))];
oldAnswer = getenv('MATLABFLAG_DEMIMPORT_DOWNLOAD_ANSWER');
oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','0');

% No: the other point still gets its elevation
setenv('MATLABFLAG_DEMIMPORT_DOWNLOAD_ANSWER','N');
mergedElevations = fcn_DEMImport_queryElevationsFromMatchedTiles([insidePoint; insidePoint], [1; 2], zipPaths, [], localRootFolder, []);

% Yes: it tries to download, which fails for a tile that does not exist. The
% setting is off again afterwards
setenv('MATLABFLAG_DEMIMPORT_DOWNLOAD_ANSWER','Y');
caughtError = [];
try
    fcn_DEMImport_queryElevationsFromMatchedTiles([insidePoint; insidePoint], [1; 2], zipPaths, [], localRootFolder, []);
catch caughtError
end
settingAfterwards = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_DOWNLOAD_ANSWER',oldAnswer);
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);
rmdir(localRootFolder,'s');

assert(abs(mergedElevations(1) - 1000/3.2808398950131) < 1e-3);
assert(isnan(mergedElevations(2)));
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:downloadFailed'));
assert(strcmp(settingAfterwards,'0'));


%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

localRootFolder = tempname;
zipPaths = {'\download\A\DEM\North\99990001PAN_dem.zip'; '\download\B\DEM\North\99990002PAN_dem.zip'};
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(50,50));
fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{2}), 2000*ones(50,50));
queryLatLon = [mean(limits(1:2)) mean(limits(3:4))];
oldForm = cell(1,3);
newForm = cell(1,3);
[oldForm{:}] = fcn_DEMImport_queryElevationsFromMatchedTiles(queryLatLon, [1 2], zipPaths, ('mean'), (localRootFolder), (-1));
[newForm{:}] = fcn_DEMImport_queryElevationsFromMatchedTiles(queryLatLon, [1 2], zipPaths, LocalRootFolder=localRootFolder, MergeMethod='mean', FigNum=-1);
assert(isequaln(newForm,oldForm));
assert(abs(newForm{1} - 1500/3.2808398950131) < 1e-3);
% A misspelled name is noticed
caughtError = [];
try
    fcn_DEMImport_queryElevationsFromMatchedTiles(queryLatLon, [1 2], zipPaths, MergMethod='mean');
catch caughtError
end
assert(strcmp(caughtError.identifier,'DEMImport:unknownInputName'));
rmdir(localRootFolder,'s');

%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic example - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

localRootFolder = tempname;
zipPaths = {'\download\99990001PAN_dem.zip'};
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(10,10));
queryLatLon = [mean(limits(1:2)) mean(limits(3:4))];

mergedElevations = fcn_DEMImport_queryElevationsFromMatchedTiles(queryLatLon, 1, zipPaths, [], localRootFolder, []);
rmdir(localRootFolder,'s');
assert(abs(mergedElevations - 1000/3.2808398950131) < 1e-3);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

localRootFolder = tempname;
zipPaths = {'\download\99990001PAN_dem.zip'};
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(10,10));
queryLatLon = [mean(limits(1:2)) mean(limits(3:4))];

mergedElevations = fcn_DEMImport_queryElevationsFromMatchedTiles(queryLatLon, 1, zipPaths, [], localRootFolder, -1);
rmdir(localRootFolder,'s');
assert(abs(mergedElevations - 1000/3.2808398950131) < 1e-3);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum); close(figNum);

localRootFolder = tempname;
zipPaths = {'\download\99990001PAN_dem.zip'};
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(10,10));
queryLatLon = [mean(limits(1:2)) mean(limits(3:4))];

Niterations = 5;

% Do calculation in normal mode
tic;
for ith_test = 1:Niterations
    fcn_DEMImport_queryElevationsFromMatchedTiles(queryLatLon, 1, zipPaths, [], localRootFolder, []);
end
slow_method = toc;

% Do calculation in FAST mode
tic;
for ith_test = 1:Niterations
    fcn_DEMImport_queryElevationsFromMatchedTiles(queryLatLon, 1, zipPaths, [], localRootFolder, -1);
end
fast_method = toc;
rmdir(localRootFolder,'s');

fprintf(1,'Normal mode: %.1f ms, fast mode: %.1f ms\n', slow_method*1000/Niterations, fast_method*1000/Niterations);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% All bug case figures start with the number 9

% close all;

%% BUG 

%% Fail conditions
if 1==0
    %
       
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

%% fcn_INTERNAL_filesAreHere
function flagAllHere = fcn_INTERNAL_filesAreHere(neededFiles)
% True if all these PASDA files are on this computer; says so if one is not
flagAllHere = true;
for ith_file = 1:length(neededFiles)
    if isempty(fcn_DEMImport_findLocalFile(neededFiles{ith_file}, [], FigNum=-1))
        fprintf(1,'SKIPPED: this case needs %s, which is not on this computer (see Documents/Documentation_DEMImport_testFiles.md)\n', neededFiles{ith_file});
        flagAllHere = false;
        return;
    end
end
end % Ends fcn_INTERNAL_filesAreHere
