function [mergedElevations, rawElevationMatrix, queryStatus] = ...
    fcn_DEMImport_queryElevationsFromMatchedTiles(...
    queryLatLon, matchingTileIndexMatrix, overlappingZipPaths, mergeMethod, localRootFolder, figNum, options)
%% fcn_DEMImport_queryElevationsFromMatchedTiles 
% 
% Queries elevations for a set of latitude/longitude points using the DEM
% tile assignments produced earlier in the pipeline.
%
% This function acts as a wrapper around the single-tile DEM query
% function. It loops through the candidate DEM tiles, determines which
% query points are assigned to each tile, ensures that the required DEM zip
% file is available locally, queries elevations from that tile, and then
% merges multiple DEM results for points that belong to more than one tile.
%
% NOTE: elevations are of the bare ground. The tiles do not contain bridges, so
% for a point on a bridge the result is the ground or water below it, several
% meters too low for a vehicle on the bridge, and there is no warning.
%
% FORMAT: 
%       [mergedElevations, rawElevationMatrix, queryStatus] = ...
%           fcn_DEMImport_queryElevationsFromMatchedTiles(...
%               queryLatLon, matchingTileIndexMatrix, overlappingZipPaths,..
%               (mergeMethod), (localRootFolder), (figNum))
%
%      The optional inputs can also be given by name, in any order:
%      MergeMethod, LocalRootFolder, FigNum
%      Example: fcn_DEMImport_queryElevationsFromMatchedTiles(...
%          queryLatLon, matchingTileIndexMatrix, overlappingZipPaths, MergeMethod='mean')
%
% INPUTS:
%   queryLatLon:  N x 2 matrix of query latitude/longitude points
% 
%   matchingTileIndexMatrix: N x K numeric matrix of tile indices (NaN
%   padded)
%
%       - each row corresponds to one query point
%       - each non-NaN entry in a row is the index of a DEM tile that
%         contains that query point
%
%   overlappingZipPaths: M x 1 cell array or string array of candidate DEM
%   zip path entries
%
%   (OPTIONAL INPUTS)
% 
%   mergeMethod: Method used to merge multiple DEM elevations for the same
%   point
%
%       Options:
%           'first'   - use the first available DEM elevation
%           'mean'    - average all available DEM elevations
%           'median'  - take the median of all available DEM elevations
%
%       Default:
%           'first'
%
%   localRootFolder: Folder used to store local DEM zip files downloaded
%   from PASDA
%
%       Default:
%           fullfile(pwd,'LargeData')
%
%      figNum: a figure number to plot results. If set to -1,
%      skips any input checking or debugging, no figures will be generated,
%      and sets up code to maximize speed.
%
% OUTPUTS:
% 
%   mergedElevations: N x 1 vector of final merged elevations in meters
%
%   rawElevationMatrix: N x K numeric matrix storing the raw elevation
%   returned from each matched DEM tile before merging
%
%       - rows correspond to query points
%       - columns correspond to tile-match slots from
%         matchingTileIndexMatrix
%       - with 'first', tiles that are not needed are not read, so an entry
%         can be NaN although a tile covers the point; the counts in
%         queryStatus are then of the tiles that were read
%
%   queryStatus:
%       .unmatchedPointFlags
%       .multipleMatchFlags
%       .numValidElevationsPerPoint
%       .mergeMethod
%       .localZipFilesUsed
%
%
% DEPENDENCIES:
%
%      fcn_DEMImport_ensureLocalZipFromPASDAPath
%      fcn_DEMImport_findLocalFile
%      fcn_DEMImport_queryElevationsFromSingleTile
%      fcn_DEMImport_pickInput
%
% EXAMPLES:
%
%     See the script:
%     script_test_fcn_DEMImport_queryElevationsFromMatchedTiles for a full
%     test suite.
%
% This function was written on 2026_04_09 by Aneesh Batchu
% Questions or comments? abb6486@psu.edu or sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_04_09 by Aneesh Batchu, abb6486@psu.edu
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Wrote this code originally
%
% 2026_04_16 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Fixed bug where input arguments are not imported if user specifies
%   %   % fast mode and where input argument count number was wrong
%
% 2026_04_16 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Fixed queryMode in call to
%   %   % fcn_DEMImport_queryElevationsFromSingleTile 
%
% 2026_04_22 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Supressed printing if figNum is empty
%   % * Supressed disp of results if figNum is given
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Moved to IVSG template v1.10: inputs are checked with MATLAB's own functions
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_queryElevationsFromMatchedTiles
%   % * With 'first', tiles that are not needed are no longer read (B008)
%   % * With a figure number, the points are drawn on a map, colored by
%   %   % elevation; before, the figure was opened and closed (B003)
%   % * Asks Y/N before it downloads tiles that are not on this computer; before,
%   %   % it stopped with an error (Q019)
%   % * Closed two older TO-DO entries: optional inputs in fast mode (fixed
%   %   % 2026_04_16), graphical output (this change)
%   % * The help now says that a point on a bridge gives the ground below it (Q022)
%   % * Closed a TO-DO entry of 2026_04_13: the test script now checks type,
%   %   % size and values
%   % * Help text only: lists the functions that are really called
%   % * The optional inputs can be given by name too; older calls still work
%   %   % (Q026)
%   % * Removed the commented-out input checks of DebugTools

% TO-DO:
%
% - (add items here)

arguments
    queryLatLon
    matchingTileIndexMatrix
    overlappingZipPaths
    mergeMethod = []
    localRootFolder = []
    figNum = []
    options.MergeMethod = []
    options.LocalRootFolder = []
    options.FigNum = []
end

% The optional inputs: each by name, or by its place as in older calls
optionNames = ["MergeMethod" "LocalRootFolder" "FigNum"];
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

% Number of query points
N_queryPoints = size(queryLatLon,1);

% Number of tile slots per query point in the compact N x K matrix
K_tileSlots = size(matchingTileIndexMatrix,2);

% Number of candidate DEM zip paths
M_tiles = numel(overlappingZipPaths);

% Preallocate matrix of raw elevations before merging
rawElevationMatrix = nan(N_queryPoints, K_tileSlots);

% Keep track of which local zip file was used for each tile index
localZipFilesUsed = cell(M_tiles,1);

% Go through the tile slots, one column of matchingTileIndexMatrix at a time.
% With the merge method 'first', a tile in a later column is read only if a
% point has no elevation yet from the columns before it. The other methods need
% every tile. Each tile is opened once, for all its points together.
flagOnlyFirst = strcmpi(mergeMethod,'first');
flagTileWasRead = false(M_tiles,1);
cleanupObjects = {};
for ith_slot = 1:K_tileSlots
    if flagOnlyFirst
        flagNeedsTile = all(isnan(rawElevationMatrix(:,1:ith_slot)),2);
    else
        flagNeedsTile = true(N_queryPoints,1);
    end
    tilesToRead = unique(matchingTileIndexMatrix(flagNeedsTile,ith_slot));
    tilesToRead = tilesToRead(~isnan(tilesToRead));
    tilesToRead = tilesToRead(~flagTileWasRead(tilesToRead));

    % Tiles that are not on this computer: ask once, for all of them, whether to
    % download them. Without them, their points get no elevation (NaN).
    flagIsMissing = cellfun(@(thisPath) isempty(fcn_DEMImport_findLocalFile(thisPath, localRootFolder, FigNum=-1)), overlappingZipPaths(tilesToRead));
    if any(flagIsMissing)
        answer = fcn_INTERNAL_askToDownload(overlappingZipPaths(tilesToRead(flagIsMissing)), localRootFolder);
        if strcmp(answer,'yes')
            % Allowed for this query only: the old setting comes back at the end
            oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
            cleanupObjects{end+1} = onCleanup(@() setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting)); %#ok<AGROW>
            setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','1');
        elseif strcmp(answer,'no')
            flagTileWasRead(tilesToRead(flagIsMissing)) = true; % do not ask again
            tilesToRead = tilesToRead(~flagIsMissing);
        end
    end

    for ith_tile = 1:numel(tilesToRead)
        tileIdx = tilesToRead(ith_tile);
        flagTileWasRead(tileIdx) = true;
        thisZipPathEntry = overlappingZipPaths{tileIdx};

        % Find all occurrences of this tile index inside the N x K match matrix.
        % pointRows tells us which query points belong to this tile.
        % pointCols tells us which slot in rawElevationMatrix should receive
        % the returned elevation.
        [pointRows, pointCols] = find(matchingTileIndexMatrix == tileIdx);

        if flag_do_debug
            fprintf(1,'Processing file: %s, %.0f points found here\n', thisZipPathEntry, length(pointRows));
        end

        % Resolve/download the local zip file for this tile if needed
        localZipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath(thisZipPathEntry, localRootFolder);
        localZipFilesUsed{tileIdx} = localZipFile;

        % Pull out only the query points assigned to this tile
        theseQueryPoints = queryLatLon(pointRows,1:2);

        % Query elevations from this one tile
        queryMode = 'Extrapolate';
        [tileElevations, insideTileFlag] = ...
            fcn_DEMImport_queryElevationsFromSingleTile(localZipFile, theseQueryPoints, (queryMode), (-1));

        % Write returned elevations back into the raw elevation matrix
        for nElevations = 1:numel(pointRows)
            if insideTileFlag(nElevations)
                rawElevationMatrix(pointRows(nElevations), pointCols(nElevations)) = tileElevations(nElevations);
            end
        end
    end
end

%% Merge multiple tile elevations for each query point

mergedElevations = nan(N_queryPoints,1);

for ith_queryPoint = 1:N_queryPoints

    % Pull out all valid raw DEM elevations for this point
    theseValues = rawElevationMatrix(ith_queryPoint, ~isnan(rawElevationMatrix(ith_queryPoint,:)));

    % If no DEM produced a valid value, leave as NaN
    if isempty(theseValues)
        mergedElevations(ith_queryPoint) = NaN;

    % Otherwise merge according to the selected method
    else
        switch lower(mergeMethod)
            case 'first'
                mergedElevations(ith_queryPoint) = theseValues(1);

            case 'mean'
                mergedElevations(ith_queryPoint) = mean(theseValues, 'omitnan');

            case 'median'
                mergedElevations(ith_queryPoint) = median(theseValues, 'omitnan');

            otherwise
                error('Unknown mergeMethod: %s. Use ''first'', ''mean'', or ''median''.', mergeMethod);
        end
    end
end

%% Build status output structure

queryStatus = struct;
queryStatus.unmatchedPointFlags = all(isnan(rawElevationMatrix),2);
queryStatus.multipleMatchFlags = sum(~isnan(rawElevationMatrix),2) > 1;
queryStatus.numValidElevationsPerPoint = sum(~isnan(rawElevationMatrix),2);
queryStatus.mergeMethod = mergeMethod;
queryStatus.localZipFilesUsed = localZipFilesUsed;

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
if flag_do_plots

    % The points on a map, colored by elevation. Points given as NaN separate
    % segments, and are not drawn.
    figureHandle = figure(figNum);
    clf(figureHandle);
    mapAxes = geoaxes(figureHandle);
    geobasemap(mapAxes,'satellite');
    hold(mapAxes,'on');

    flagHasElevation = ~isnan(mergedElevations);
    flagNoElevation = ~flagHasElevation & ~any(isnan(queryLatLon),2);
    if any(flagHasElevation)
        geoscatter(mapAxes, queryLatLon(flagHasElevation,1), queryLatLon(flagHasElevation,2), 40, ...
            mergedElevations(flagHasElevation), 'filled', 'DisplayName','Queried points');
        colorBar = colorbar(mapAxes);
        colorBar.Label.String = 'Elevation above sea level [m]';
    end
    if any(flagNoElevation)
        geoscatter(mapAxes, queryLatLon(flagNoElevation,1), queryLatLon(flagNoElevation,2), 60, ...
            'x', 'MarkerEdgeColor','r', 'LineWidth',2, 'DisplayName','Points without an elevation');
    end

    % Fit the map to the points, with at least about 200 m around them, so that
    % a single point is not shown on a map of half a continent
    drawnLatLon = queryLatLon(flagHasElevation | flagNoElevation,:);
    if ~isempty(drawnLatLon)
        margins = max(0.002, 0.1*(max(drawnLatLon,[],1) - min(drawnLatLon,[],1)));
        geolimits(mapAxes, [min(drawnLatLon(:,1)) max(drawnLatLon(:,1))] + margins(1)*[-1 1], ...
            [min(drawnLatLon(:,2)) max(drawnLatLon(:,2))] + margins(2)*[-1 1]);
    end
    legend(mapAxes);

end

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

%% fcn_INTERNAL_askToDownload
function answer = fcn_INTERNAL_askToDownload(missingZipPaths, localRootFolder)
% Asks whether to download the missing tiles. Gives 'yes', 'no', or 'cannot ask'
% if no one is at the keyboard (matlab -batch), or if downloads are allowed anyway.
% An answer can be given in advance:
% setenv('MATLABFLAG_DEMIMPORT_DOWNLOAD_ANSWER','Y')
answer = 'cannot ask';
if strcmp(getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS'),'1')
    return;
end
typedAnswer = getenv('MATLABFLAG_DEMIMPORT_DOWNLOAD_ANSWER');
if isempty(typedAnswer) && batchStartupOptionUsed
    return;
end
Nmissing = numel(missingZipPaths);
fprintf(1,'This query needs %.0f elevation file(s) that are not on this computer, about %.0f MB:\n', Nmissing, 20*Nmissing);
for ith_file = 1:min(Nmissing,10)
    [~, thisName, thisExtension] = fileparts(char(missingZipPaths{ith_file}));
    fprintf(1,'   %s%s\n', thisName, thisExtension);
end
if Nmissing>10
    fprintf(1,'   and %.0f more\n', Nmissing-10);
end
fprintf(1,'They can be downloaded from the PASDA website into %s\n', localRootFolder);
if isempty(typedAnswer)
    typedAnswer = input('Download now? Y/N [N]: ','s');
end
if strcmpi(strtrim(typedAnswer),'Y')
    answer = 'yes';
else
    answer = 'no';
    fprintf(1,'Not downloaded: points in these files get no elevation (NaN).\n');
end
end % Ends fcn_INTERNAL_askToDownload
