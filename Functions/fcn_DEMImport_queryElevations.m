function [mergedElevations, rawElevationMatrix, queryStatus, flagTileWasUsed] = ...
    fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths, requiredStrings, mergeMethod, localRootFolder, figNum, options)
%% fcn_DEMImport_queryElevations 
% 
% Queries elevations for a set of latitude/longitude points 
%
% NOTE: elevations are of the bare ground. The tiles do not contain bridges, so
% for a point on a bridge the result is the ground or water below it, several
% meters too low for a vehicle on the bridge, and there is no warning.
%
% FORMAT: 
%       [queriedElevationsInMeters] = ...
%           fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,..
%               (requiredStrings), (mergeMethod), (localRootFolder), (figNum))
%
%      The optional inputs can also be given by name, in any order:
%      RequiredStrings, MergeMethod, LocalRootFolder, FigNum
%      Example: fcn_DEMImport_queryElevations(...
%          queryLatLon, LatLonLimits, zipPaths, MergeMethod='mean', FigNum=5)
%
% INPUTS:
%      queryLatLon:  N x 2 matrix of query latitude/longitude points
%    
%      LatLonLimits: N x 4 matrix [lat_min lat_max lon_min lon_max] of
%      LatLon limits from DEM files
% 
%      zipPaths: N x 1 cell array of zip path strings from DEM files
%    
%      (OPTIONAL INPUTS)
%    
%      requiredStrings: cell array or string array of strings that must be in
%      the results, default is {'\DEM\', '\North\ or \South\'}
%    
%      mergeMethod: Method used to merge multiple DEM elevations for the same
%      point
%    
%          Options:
%              'first'   - use the first available DEM elevation
%              'mean'    - average all available DEM elevations
%              'median'  - take the median of all available DEM elevations
%    
%          Default:
%              'first'
%    
%      localRootFolder: Folder used to store local DEM zip files downloaded
%      from PASDA. Default: fullfile(pwd,'LargeData'). A tile that is not
%      there is looked for in the shared folder of the team, if one is set
%      (see fcn_DEMImport_findLocalFile). If it is not there either, the
%      function asks before it downloads it. With the answer N, its points
%      get NaN.
%
%      figNum: a figure number to plot results. If set to -1,
%      skips any input checking or debugging, no figures will be generated,
%      and sets up code to maximize speed.
%
% OUTPUTS:
% 
%   queriedElevationsInMeters: N x 1 vector of final merged elevations in meters
%
%   rawElevationMatrix: N x K numeric matrix storing the raw elevation
%   returned from each matched DEM tile before merging
%
%       - rows correspond to query points
%       - columns correspond to tile-match slots from
%         matchingTileIndexMatrix
% 
%   queryStatus:
%       .unmatchedPointFlags
%       .multipleMatchFlags
%       .numValidElevationsPerPoint
%       .mergeMethod
%       .localZipFilesUsed
%
%   flagTileWasUsed - a logical array of size N x 1 which is true if the
%   tile was used, 0 otherwise.
%
% DEPENDENCIES:
%
%      fcn_DEMImport_assignTilesToQueryPoints
%      fcn_DEMImport_queryElevationsFromMatchedTiles
%      fcn_DEMImport_selectEntriesByBoundingBox
%      fcn_DEMImport_selectEntriesByZipPathStrings
%      fcn_plotRoad_plotLL
%      fcn_DEMImport_pickInput
%
% EXAMPLES:
%
%     See the script:
%     script_test_fcn_DEMImport_queryElevations for a full
%     test suite.
%
% This function was written on 2026_04_13 by Sean Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_04_13 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevations
%   % * Wrote this code originally
%
% 2026_04_13 by Aneesh Batchu, abb6486@psu.edu
% - In fcn_DEMImport_queryElevations
%   % * Modified the instructions of the inputs
%
% 2026_04_15 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevations
%   % * Fixed bug where input arguments were not being passed in correctly
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_queryElevations
%   % * Moved to IVSG template v1.10: inputs are checked with MATLAB's own functions
% - In fcn_DEMImport_queryElevations
%   % * Fixed bug where mergeMethod and localRootFolder were ignored in
%   %   % fast mode
%   % * Fixed bug where calls with 4 or 5 inputs stopped with an error
%   % * Added a warning if some points did not get an elevation
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_queryElevations
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_queryElevations
%   % * Fixed bug where nothing was drawn when a figure number was given: the
%   %   % points are now on a map, colored by elevation (B003)
%   % * The help now says that a point on a bridge gives the ground below it (Q022)
%   % * Help text only: lists the functions that are really called
%   % * The optional inputs can be given by name too; older calls still work
%   %   % (Q026)
%   % * Removed the commented-out input checks of DebugTools

% TO-DO:
%
% - (add items here)

arguments
    queryLatLon
    LatLonLimits
    zipPaths
    requiredStrings = []
    mergeMethod = []
    localRootFolder = []
    figNum = []
    options.RequiredStrings = []
    options.MergeMethod = []
    options.LocalRootFolder = []
    options.FigNum = []
end

% The optional inputs: each by name, or by its place as in older calls
optionNames = ["RequiredStrings" "MergeMethod" "LocalRootFolder" "FigNum"];
requiredStrings = fcn_DEMImport_pickInput("RequiredStrings", options.RequiredStrings, requiredStrings, {'\DEM\', '\North\ or \South\'}, optionNames);
mergeMethod = fcn_DEMImport_pickInput("MergeMethod", options.MergeMethod, mergeMethod, 'first', optionNames);
localRootFolder = fcn_DEMImport_pickInput("LocalRootFolder", options.LocalRootFolder, localRootFolder, fullfile(pwd,'LargeData'), optionNames);
figNum = fcn_DEMImport_pickInput("FigNum", options.FigNum, figNum, [], optionNames);

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the figure number
% is -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(figNum,-1)
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS");
    MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG = getenv("MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS);
    end
end

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
    debug_figNum = 999978; %#ok<NASGU>
else
    debug_figNum = []; %#ok<NASGU>
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0==flag_max_speed
    if flag_check_inputs
        % Check queryLatLon input
        if ~isnumeric(queryLatLon) || ~ismatrix(queryLatLon) || isempty(queryLatLon) || size(queryLatLon,2)~=2
            error('DEMImport:badQueryLatLon','queryLatLon must be a list of points: numbers in 2 columns, latitude and longitude, with at least one row.');
        end

		% Check LatLonLimits input
        if ~isnumeric(LatLonLimits) || ~ismatrix(LatLonLimits) || isempty(LatLonLimits) || size(LatLonLimits,2)~=4
            error('DEMImport:badLimits','LatLonLimits must be a list of limits: numbers in 4 columns, [lat_min lat_max lon_min lon_max], with at least one row.');
        end

		% Check zipPaths input
        assert(size(zipPaths,1)==size(LatLonLimits,1));
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed) && ~isempty(figNum)
    flag_do_plots = 1;
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%%%%%%%%%%
% Step 1: keep only limits that have valid strings
[matchingLatLonLimits, matchingZipPaths, ~] = ...
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, -1); 

% Remove NaN values
goodResults = ~isnan(matchingLatLonLimits(:,1));
matchingLatLonLimits = matchingLatLonLimits(goodResults,:);
matchingZipPaths = matchingZipPaths(goodResults,:);

%%%%%%%%%%%%
% Step 2: keep only entries overlapping the local query box

% Build local query bounding box
margin_deg = 0.05;

lat_min = min(queryLatLon(:,1)) - margin_deg;
lat_max = max(queryLatLon(:,1)) + margin_deg;
lon_min = min(queryLatLon(:,2)) - margin_deg;
lon_max = max(queryLatLon(:,2)) + margin_deg;

queryBoundingBox = [lat_min lat_max lon_min lon_max];


[overlappingLatLonLimits, overlappingZipPaths, overlappingEntriesFlags] = ...
    fcn_DEMImport_selectEntriesByBoundingBox(...
    queryBoundingBox, matchingLatLonLimits, matchingZipPaths, -1); %#ok<ASGLU>

if 1==0
    clear plotFormat
    plotFormat.Color = [1 1 0];
    plotFormat.Marker = '.';
    plotFormat.MarkerSize = 10;
    plotFormat.LineStyle = 'none';
    plotFormat.LineWidth = 3;

    figNum = 99999;

    fcn_plotRoad_plotLL((queryLatLon), (plotFormat), (figNum));
end

%%%%%%%%%%%
% Step 3: assign DEM tiles to query points
[matchingTileIndexMatrix, pointTileLogicalMatrix, unmatchedPointFlags, ...
    multipleMatchFlags, numMatchesPerPoint] = ...
    fcn_DEMImport_assignTilesToQueryPoints(queryLatLon, overlappingLatLonLimits, -1); %#ok<ASGLU>


% For debugging
if 1==0
    temp = unmatchedPointFlags;
    clear plotFormat
    plotFormat.Color = [1 1 1];
    plotFormat.Marker = '.';
    plotFormat.MarkerSize = 10;
    plotFormat.LineStyle = 'none';
    plotFormat.LineWidth = 3;

    figNum = 99999;

    fcn_plotRoad_plotLL((queryLatLon(temp,1:2)), (plotFormat), (figNum));
end

flagTileWasUsed = any(pointTileLogicalMatrix,1)';

if 1==0
    % Process ALL tiles, even if 0 matches were found

    %%%%%%%%%%%
    % Step 4: query elevations from matched tiles
    [mergedElevations, rawElevationMatrix, queryStatus] = ...
        fcn_DEMImport_queryElevationsFromMatchedTiles( ...
        queryLatLon, matchingTileIndexMatrix, overlappingZipPaths, ...
        mergeMethod, localRootFolder, -1);
else
    % Process ONLY tiles where matches were found


    newIndex = cumsum(flagTileWasUsed).*flagTileWasUsed;
    newMatchingTileIndexMatrix = matchingTileIndexMatrix;
    newMatchingTileIndexMatrix(~isnan(newMatchingTileIndexMatrix)) = newIndex(matchingTileIndexMatrix(~isnan(matchingTileIndexMatrix)));
    newOverlappingZipPaths = overlappingZipPaths(flagTileWasUsed);

    % If a figure number is given, the next function draws the points on a map
    plotFigNum = -1;
    if flag_do_plots
        plotFigNum = figNum;
    end

    %%%%%%%%%%%
    % Step 4: query elevations from matched tiles
    [mergedElevations, rawElevationMatrix, queryStatus] = ...
        fcn_DEMImport_queryElevationsFromMatchedTiles( ...
        queryLatLon, newMatchingTileIndexMatrix, newOverlappingZipPaths, ...
        mergeMethod, localRootFolder, plotFigNum);
end

% Say so if some points did not get an elevation. Points given as NaN, used
% to separate segments, do not count.
flagsNoElevation = isnan(mergedElevations) & ~any(isnan(queryLatLon),2);
if any(flagsNoElevation)
    warning('DEMImport:pointsWithoutElevation', ...
        '%d of %d query points have no elevation (NaN): no tile covers them, the tile has no data there, or it was not downloaded.', ...
        sum(flagsNoElevation), sum(~any(isnan(queryLatLon),2)));
end

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% The plot is drawn in step 4, by fcn_DEMImport_queryElevationsFromMatchedTiles

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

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