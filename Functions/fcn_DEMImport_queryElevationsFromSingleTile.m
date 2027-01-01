function [elevationsInMeters, insideTileFlag, limitsLatLon, trueTileCornerLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, queryMode, figNum, options)
%% fcn_DEMImport_queryElevationsFromSingleTile
%
% This function uses a single LOCAL DEM tile to interpolate elevations at
% the input query lat/lon points. This function assumes the zip file
% already exists locally.
% 
% NOTE: elevations are of the bare ground. The tiles do not contain bridges, so
% for a point on a bridge the result is the ground or water below it, several
% meters too low for a vehicle on the bridge, and there is no warning.
%
% NOTE: If the function extrapolates the queryPoints to find the
% elevations, the insideTileFlag would still show that the points are
% outside. However, the elevationInMeters would have the extrapolated
% altitude. 
%
% FORMAT:
%
%     [elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (figNum));
%
%      The optional inputs can also be given by name, in any order:
%      QueryMode, FigNum
%      Example: fcn_DEMImport_queryElevationsFromSingleTile(...
%          localZipFilePath, queryLatLon, QueryMode='extrapolate')
%
% INPUTS:
% 
%   localZipFile: full local path to one DEM zip file
% 
%   queryLatLon: N x 2 numeric array [lat lon]
% 
%   (OPTIONAL INPUTS)
% 
%   queryMode: scalar numeric mode flag
%       'interpolate' = interpolation mode (default)
%           Interpolate only points inside the raster bounds.
%           Outside points remain NaN. insideTileFlag reports true raster
%           inclusion, not LLA inclusion. Note: near edges of tiles, raster
%           inclusion will NOT cover LLA inclusion so 'extrapolate' option
%           is needed in these cases.
%
%       'extrapolate' = extrapolation mode
%           Interpolate inside points and extrapolate outside points.
%           insideTileFlag reports inclusion as defined by LLA limits, not
%           raster limits.
% 
%      figNum: a figure number to plot results. If set to -1,
%      skips any input checking or debugging, no figures will be generated,
%      and sets up code to maximize speed.
%
% OUTPUTS:
% 
%   elevationsInMeters: Elevation at queryLatLon in meters (N x 1) matrix
% 
%   insideTileFlag: Boolean matrix (N x 1) logical matrix
% 
%   limitsLatLon: 1 x 4 matrix [lat_min lat_max lon_min lon_max]
%   This is an axis-aligned geographic bounding box of the tile.
%   It is NOT guaranteed that the four synthetic bbox corners
%   [lat_min/max, lon_min/max] lie exactly on the raster boundary.
%   These are the limits stated in the tile's XML file or, if those do not
%   match the grid, the limits of the grid (with a warning).
%
%   trueTileCornerLatLon: 1 x 4 matrix [lat_min lat_max lon_min lon_max]
%   True geographic corner locations of the raster tile, computed from the
%   raster intrinsic corners through the projected CRS.
% 
% 
% DEPENDENCIES:
%
%      fcn_DEMImport_extractLimitsFromZipFile
%      fcn_DEMImport_plotLatLonLimits
%      fcn_plotRoad_plotLL
%      fcn_DEMImport_pickInput
%
% EXAMPLES:
%
%     See the script:
%     script_test_fcn_DEMImport_queryElevationsFromSingleTile for a full
%     test suite.
%
% This function was written on 2026_04_08 by Aneesh Batchu
% Questions or comments? abb6486@psu.edu or sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
% 
% 2026_04_08 by Aneesh Batchu, abb6486@psu.edu
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Wrote this code originally
% 
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Fixed bug where reference_latitude, etc were not defined inside
%   %   % plotting function
% 
% 2026_04_13 by Aneesh Batchu, abb6486@psu.edu
% - In fcn_DEMImport_querySingleTile
%   % * Added a helper function fcn_INTERNAL_determineProjectedCRS to
%   %   % determine projected CRS (coordinate reference system) for a PASDA DEM
%   %   % tile.
% 
% 2026_04_16 by Sean Brennan, sbrennan@psu.edu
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
% 
% 2026_04_17 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Separated inclusion validity checking for interpolate versus
%   % extrapolate settings, so that warnings are not constantly thrown for
%   % extrapolate cases.
% 
% 2026_04_22 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Shut off printing if data outside of DEM bounds, except in debug
%   %   % mode
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Moved to IVSG template v1.10: inputs are checked with MATLAB's own functions;
%   %   % plotting names its axes or figure
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Fixed bug where cells without data gave a huge negative elevation,
%   %   % in tiles that do not name their fill value
%   % * Fixed bug where good points were rejected in a tile whose XML file
%   %   % states wrong limits: the limits of the grid are then used
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_queryElevationsFromSingleTile
%   % * The tile is unzipped into a folder of its own, removed at the end, not
%   %   % into TempExtract in the current folder (B007)
%   % * In the plot, the queried points can be seen, and heights are elevations
%   %   % above sea level, not meters above the base station (B010)
%   % * An empty or damaged zip file is named in the error (B012)
%   % * The help now says that a point on a bridge gives the ground below it (Q022)
%   % * Closed a TO-DO entry of 2026_04_16 (points inside the stated limits
%   %   % without an answer): solved by 'extrapolate' and by the limits of the grid
%   % * Help text only: lists the functions that are really called
%   % * The optional inputs can be given by name too; older calls still work
%   %   % (Q026)
%   % * Removed the commented-out input checks of DebugTools

% TO-DO:
%
% - (add items here)

arguments
    localZipFilePath
    queryLatLon
    queryMode = []
    figNum = []
    options.QueryMode = []
    options.FigNum = []
end

% The optional inputs: each by name, or by its place as in older calls
optionNames = ["QueryMode" "FigNum"];
queryMode = fcn_DEMImport_pickInput("QueryMode", options.QueryMode, queryMode, 'interpolate', optionNames);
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
        if ~isnumeric(queryLatLon) || ~ismatrix(queryLatLon) || isempty(queryLatLon) || size(queryLatLon,2)~=2 || any(isnan(queryLatLon),'all')
            error('DEMImport:badQueryLatLon','queryLatLon must be a list of points: numbers (not NaN) in 2 columns, latitude and longitude, with at least one row.');
        end
        
        % Check localZipFilePath
        if ~exist(localZipFilePath,'file')
            error('Local DEM zip file does not exist:\n%s', localZipFilePath);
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

% Extract limits and unzip results without deleting extracted contents. The
% folder with the contents is removed when this function ends.
[limitsLatLon, ~, tmpFolder] = fcn_DEMImport_extractLimitsFromZipFile(localZipFilePath, -2);
cleanupObject = onCleanup(@() rmdir(tmpFolder, 's'));

if 1==0
    clear plotFormat
    plotFormat.Color = [1 1 0];
    plotFormat.Marker = '.';
    plotFormat.MarkerSize = 10;
    plotFormat.LineStyle = 'none';
    plotFormat.LineWidth = 3;

    figNum = 7789;

    fcn_plotRoad_plotLL((queryLatLon), (plotFormat), (figNum));
    
    clear plotFormat
	plotFormat.Color = [0.5 0.5 1];
	plotFormat.Marker = '.';
	plotFormat.MarkerSize = 10;
	plotFormat.LineStyle = '-';
	plotFormat.LineWidth = 2;

	fcn_DEMImport_plotLatLonLimits(limitsLatLon, (plotFormat), (figNum));
end

% Build tif filename from local zip name
[~, zipNameNoExt, ~] = fileparts(localZipFilePath);
tifFileName = [zipNameNoExt '.tif'];
DEM_TIFF_filename = fullfile(tmpFolder, tifFileName);

if ~exist(DEM_TIFF_filename,'file')
    error('DEMImport:noGridInZip', ...
        'This zip file is empty or damaged: it holds no elevation grid named %s.\n%s', tifFileName, localZipFilePath);
end

% Read DEM (GeoTIFF)
[Z, Rmap] = readgeoraster(DEM_TIFF_filename);
Z = double(Z);

% Cells without data hold a fill value, not an elevation: make them NaN. If the
% file names its fill value, readgeoraster does this itself for grids of
% decimal numbers (seen in R2025b), but not for grids of whole numbers. Values
% below -1E30 are also fill values, for files that do not name one.
rasterInformation = georasterinfo(DEM_TIFF_filename);
missingDataIndicator = double(rasterInformation.MissingDataIndicator);
if ~isempty(missingDataIndicator)
    Z(ismember(Z,missingDataIndicator)) = NaN;
end
Z(Z < -1E30) = NaN;

% Uncomment this to getinfo of the following

% gtinfo = geotiffinfo(DEM_TIFF_filename);
% 
% disp('GeoTIFF info')
% disp(gtinfo)
% 
% disp('GeoTIFF Codes')
% disp(gtinfo.GeoTIFFCodes)
% 
% disp('GeoTIFF Tags')
% disp(gtinfo.GeoTIFFTags)
% 
% disp('Spatial Reference')
% disp(gtinfo.SpatialRef)

% % DEM metadata shows: (Google: EPSG 2271) - from getinfo
% % NAD83 / Pennsylvania North
% % State Plane zone 3701
% % US survey feet
% projCRS = projcrs(2271);  % NAD83 / Pennsylvania North (ftUS)

% Read GeoTIFF metadata and determine the correct projected CRS
try
    gtinfo = geotiffinfo(DEM_TIFF_filename);
    projCRS = fcn_INTERNAL_determineProjectedCRSfromGeoTiffInfo(gtinfo);
catch
    projCRS = fcn_INTERNAL_determineProjectedCRSfromFileName(DEM_TIFF_filename);
end

% Determine true raster tile corners in lat/lon
xIntrinsicCorners = [Rmap.XIntrinsicLimits(1);
    Rmap.XIntrinsicLimits(2);
    Rmap.XIntrinsicLimits(1);
    Rmap.XIntrinsicLimits(2)];
yIntrinsicCorners = [Rmap.YIntrinsicLimits(1);
    Rmap.YIntrinsicLimits(1);
    Rmap.YIntrinsicLimits(2);
    Rmap.YIntrinsicLimits(2)];

[xWorldCorners, yWorldCorners] = intrinsicToWorld(Rmap, xIntrinsicCorners, yIntrinsicCorners);
[latCorners, lonCorners] = projinv(projCRS, xWorldCorners, yWorldCorners);
trueTileCornerLatLon = [min(latCorners), max(latCorners), min(lonCorners), max(lonCorners)];

% The limits stated in the tile's XML file can be wrong or missing (known
% case: 32001260PAS_dem). The grid itself is right, so if the two disagree by
% more than about 200 meters, use the limits of the grid.
toleranceInDegrees = 0.002;
limitDifferences = abs(limitsLatLon - trueTileCornerLatLon);
if ~all(limitDifferences <= toleranceInDegrees) % also true if any is NaN
    warning('DEMImport:wrongTileLimits', ...
        ['The latitude/longitude limits stated in the XML file of this tile do not match its grid; ' ...
        'the limits of the grid are used:\n\t%s'], localZipFilePath);
    limitsLatLon = trueTileCornerLatLon;
end

N = size(queryLatLon,1);
elevationsInFeet = nan(N,1);
elevationsInMeters = nan(N,1);
insideTileFlag = false(N,1);

% Convert lat/lon to projected DEM coordinates
[xQueriesProj, yQueriesProj] = projfwd(projCRS, queryLatLon(:,1), queryLatLon(:,2));

% Convert projected world coordinates to intrinsic raster coordinates
[xCoordsIntrinsic, yCoordsIntrinsic] = worldToIntrinsic(Rmap, xQueriesProj, yQueriesProj);



% % Interpolate directly on DEM matrix
% elevationsInFeet(bothInside) = interp2(Z, xCoordsIntrinsic(bothInside), yCoordsIntrinsic(bothInside), 'linear');
% elevationsInMeters(bothInside) = elevationsInFeet(bothInside) / 3.2808398950131;

% Query elevations
switch lower(queryMode)
    case 'interpolate'
        % Check bounds in intrinsic coordinates rather than world limits
        insideXCoords = xCoordsIntrinsic >= Rmap.XIntrinsicLimits(1) & ...
            xCoordsIntrinsic <= Rmap.XIntrinsicLimits(2);
        insideYCoords = yCoordsIntrinsic >= Rmap.YIntrinsicLimits(1) & ...
            yCoordsIntrinsic <= Rmap.YIntrinsicLimits(2);
        bothInside = insideXCoords & insideYCoords;
        insideTileFlag(bothInside) = true;

        % Only Interpolate mode (default): interpolate only inside points
        elevationsInFeet(bothInside) = interp2(Z, xCoordsIntrinsic(bothInside), yCoordsIntrinsic(bothInside), 'linear');
        elevationsInMeters(bothInside) = elevationsInFeet(bothInside) / 3.2808398950131;

    case 'extrapolate'
        % Check bounds in intrinsic coordinates rather than world limits
        insideLatCoords = queryLatLon(:,1) >= limitsLatLon(1,1) & ...
            queryLatLon(:,1) <= limitsLatLon(1,2);
        insideLonCoords = queryLatLon(:,2) >= limitsLatLon(1,3) & ...
            queryLatLon(:,2) <= limitsLatLon(1,4);
        bothInside = insideLatCoords & insideLonCoords;
        insideTileFlag(bothInside) = true;

        % Extrapolation mode: interpolate inside, extrapolate outside
        % Create an interpolant object
        interpolantObject = griddedInterpolant({1:size(Z,1), 1:size(Z,2)}, Z, 'linear', 'linear');
        elevationsInFeet = interpolantObject(yCoordsIntrinsic, xCoordsIntrinsic);
        elevationsInMeters = elevationsInFeet / 3.2808398950131;

    otherwise
        error('Unsupported queryMode. Use interpolate or extrapolate');
end


% Make sure all are inside
if flag_do_debug && ~all(bothInside,'all')
    notInside = find(~bothInside);
    for ith_notInside = 1:length(notInside)
        ith_queryPoint = notInside(ith_notInside);
        fprintf(1,'Query point outside DEM bounds: \n');
        fprintf(1,'\tLLA bounds: %.8f, %.8f %.8f %.8f with query Lat, Lon values: %.8f, %.8f\n', ...
            trueTileCornerLatLon(1,1), trueTileCornerLatLon(1,2), trueTileCornerLatLon(1,3),trueTileCornerLatLon(1,4),...
            queryLatLon(ith_queryPoint,1), queryLatLon(ith_queryPoint,2));
        fprintf(1,'\tInt bounds: %.8f, %.8f %.8f %.8f with query Xin, Yin values: %.8f, %.8f\n', ...
            Rmap.XIntrinsicLimits(1), Rmap.XIntrinsicLimits(2), Rmap.YIntrinsicLimits(1), Rmap.YIntrinsicLimits(2),...
            xCoordsIntrinsic(ith_queryPoint,1), yCoordsIntrinsic(ith_queryPoint,1));
        % fprintf(1,'\tTrue tile corners [lat lon]:\n');
        % disp(trueTileCornerLatLon);
    end
end

% Debugging
if 1==0
    figure(978698)
    clf;
    hold on;
    grid on;
    axis equal;


    % Valid raster boundary
    xBox = [Rmap.XIntrinsicLimits(1) Rmap.XIntrinsicLimits(2) Rmap.XIntrinsicLimits(2) Rmap.XIntrinsicLimits(1) Rmap.XIntrinsicLimits(1)];
    yBox = [Rmap.YIntrinsicLimits(1) Rmap.YIntrinsicLimits(1) Rmap.YIntrinsicLimits(2) Rmap.YIntrinsicLimits(2) Rmap.YIntrinsicLimits(1)];

    % Raster boundary
    plot(xBox, yBox, 'k-', 'LineWidth', 2, 'DisplayName','True DEM bounds');

    % Inside points in green
    plot(xCoordsIntrinsic(bothInside), yCoordsIntrinsic(bothInside), 'go', ...
        'MarkerSize', 10, 'DisplayName','Inside');

    % Outside points in red
    plot(xCoordsIntrinsic(~bothInside), yCoordsIntrinsic(~bothInside), 'r.', ...
        'MarkerSize', 10, 'DisplayName','Outside');

    xlabel('Intrinsic X');
    ylabel('Intrinsic Y');
    title('Inside/outside query points in intrinsic raster coordinates');
    legend('Location', 'best');

    xlim([Rmap.XIntrinsicLimits(1)-150, Rmap.XIntrinsicLimits(2)+150]);
    ylim([Rmap.YIntrinsicLimits(1)-150, Rmap.YIntrinsicLimits(2)+150]);


    fig_Num = 2435;
    figure(fig_Num)
    clf;

    clear plotFormat
    plotFormat.Color = [0.5 0.5 1];
    plotFormat.Marker = '.';
    plotFormat.MarkerSize = 10;
    plotFormat.LineStyle = '-';
	plotFormat.LineWidth = 2;
    plotFormat.DisplayName = 'Bounding Box';

	fcn_DEMImport_plotLatLonLimits(limitsLatLon, (plotFormat), (fig_Num));
    

	plotFormat.Color = [1 0 0];
    plotFormat.LineStyle = '--';
    plotFormat.DisplayName = 'True Tile Boundary';
	fcn_DEMImport_plotLatLonLimits(trueTileCornerLatLon, (plotFormat), (fig_Num));
    
    clear plotFormat
	plotFormat.Color = [0 1 0];
	plotFormat.Marker = '.';
	plotFormat.MarkerSize = 10;
	plotFormat.LineStyle = 'none';
    plotFormat.DisplayName = 'Query Points';

    fcn_plotRoad_plotLL(queryLatLon, (plotFormat), (fig_Num))
    legend('Location', 'best');
end


% OLD METHOD - SLOW
% for ith_queryPoint = 1:N
% 
%     % Convert lat/lon to projected DEM coordinates
%     % [xQueryProj, yQueryProj] = projfwd(projCRS, queryLatLon(ith_queryPoint,1), queryLatLon(ith_queryPoint,2));
% 
%     % % Check projected bounds directly against raster reference
%     % insideX = xQueryProj >= Rmap.XWorldLimits(1) && xQueryProj <= Rmap.XWorldLimits(2);
%     % insideY = yQueryProj >= Rmap.YWorldLimits(1) && yQueryProj <= Rmap.YWorldLimits(2);
% 
%     % Convert projected world coordinates to intrinsic raster coordinates
%     % [xIntrinsic, yIntrinsic] = worldToIntrinsic(Rmap, xQueryProj, yQueryProj);
% 
%     % Check bounds in intrinsic coordinates rather than world limits
%     % insideX = xIntrinsic >= Rmap.XIntrinsicLimits(1) && xIntrinsic <= Rmap.XIntrinsicLimits(2);
%     % insideY = yIntrinsic >= Rmap.YIntrinsicLimits(1) && yIntrinsic <= Rmap.YIntrinsicLimits(2);
% 
% 
%     if insideX && insideY
%         % insideTileFlag(ith_queryPoint) = true;
% 
%         % % Convert projected world coords to intrinsic raster coords
%         % [xIntrinsic, yIntrinsic] = worldToIntrinsic(Rmap, xQueryProj, yQueryProj);
% 
%         % Interpolate directly on DEM matrix
%         elevationsInFeet(ith_queryPoint) = interp2(Z, xIntrinsic, yIntrinsic, 'linear');
%         elevationsInMeters(ith_queryPoint) = elevationsInFeet(ith_queryPoint) / 3.2808398950131;
%     else
%         if 1==0
%             fprintf(1,'Query point outside DEM bounds: %.8f, %.8f\n', queryLatLon(ith_queryPoint,1), queryLatLon(ith_queryPoint,2));
%         end
%     end
% end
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

    % Define GPS Object
    reference_latitude = 40.86368573;
    reference_longitude = -77.83592832;
    reference_altitude = 344.189;

    gps_object = GPS(reference_latitude, reference_longitude, reference_altitude);

    [Epatch, Npatch, patchElevations, trackDEM_ENU] = fcn_INTERNAL_plotQueryPatchAndPoints(Z, Rmap, projCRS, queryLatLon, elevationsInMeters, gps_object);

    % Plot 3D DEM patch with tracks
    figureHandle = figure(figNum);
    clf(figureHandle);
    axesHandle = axes('Parent',figureHandle);

    % The ground is drawn a little see-through, and looked at from higher up than
    % usual, so that no hill hides a point
    surf(axesHandle, Epatch, Npatch, patchElevations, patchElevations, 'EdgeColor', 'none', 'FaceAlpha', 0.7);
    hold(axesHandle,'on');
    plot3(axesHandle, trackDEM_ENU(:,1), trackDEM_ENU(:,2), elevationsInMeters, ...
        'o', 'MarkerSize', 8, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'w');

    % axis equal;
    xlabel(axesHandle,'East of the test track base station [m]');
    ylabel(axesHandle,'North of the test track base station [m]');
    zlabel(axesHandle,'Elevation above sea level [m]');
    grid(axesHandle,'on');
    view(axesHandle,-37.5,60);
    camlight(axesHandle,'headlight');
    lighting(axesHandle,'phong');
    colorBar = colorbar(axesHandle);
    colorBar.Label.String = 'Elevation above sea level [m]';
    legend(axesHandle,'Ground, from the tile','Queried points','Location','northeast');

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

%% fcn_INTERNAL_plotQueryPatchAndPoints
function [Epatch, Npatch, patchElevations, trackDEM_ENU] = fcn_INTERNAL_plotQueryPatchAndPoints(Z, Rmap, projCRS, queryLatLon, elevationsInMeters, gps_object)
% The ground around the queried points, for plotting: where each cell is, east
% and north of the base station, and its elevation [m]

reference_latitude = 40.86368573;
reference_longitude = -77.83592832;
reference_altitude = 344.189;

% Build projected world coordinates using projected raster reference
% when plotting- This keeps the corect orientation of the DEM patch
[nRows, nCols] = size(Z);
[cols, rows] = meshgrid(1:nCols, 1:nRows);

% Intrinsic: raster's own internal coordinates
% World: Projected map coordinates from Rmap (In this case: Pennsylvania
% State Plane, US survey feet)
% Intrinsic to projected world coordinates
[xWorld, yWorld] = intrinsicToWorld(Rmap, cols, rows);

% Projected world coordinates to geographic coordinates (LL)
[latGrid, lonGrid] = projinv(projCRS, xWorld, yWorld);

% Bounding box around query points with small margin
margin_deg = 0.0004;
lat_min_local = min(queryLatLon(:,1)) - margin_deg;
lat_max_local = max(queryLatLon(:,1)) + margin_deg;
lon_min_local = min(queryLatLon(:,2)) - margin_deg;
lon_max_local = max(queryLatLon(:,2)) + margin_deg;

% Find DEM cells inside local patch (DEM tile)
patchMask = latGrid >= lat_min_local & latGrid <= lat_max_local & ...
    lonGrid >= lon_min_local & lonGrid <= lon_max_local;

if ~any(patchMask(:))
    warning('No DEM cells found in local patch for plotting.');
    Epatch = nan(2); Npatch = nan(2); patchElevations = nan(2); trackDEM_ENU = nan(1,3);
    return;
end

% Bounding box indices of the selected patch
[row_idx, col_idx] = find(patchMask);
row_min = min(row_idx);
row_max = max(row_idx);
col_min = min(col_idx);
col_max = max(col_idx);

% Extract local DEM patch from the original DEM tile
latPatch = latGrid(row_min:row_max, col_min:col_max);
lonPatch = lonGrid(row_min:row_max, col_min:col_max);
Zpatch_ft = Z(row_min:row_max, col_min:col_max);

% Convert DEM altitude from feet to meters
Zpatch_m = Zpatch_ft / 3.2808398950131;

% Remove invalid cells
goodPatch = ~isnan(latPatch) & ~isnan(lonPatch) & ~isnan(Zpatch_ft);


% Convert local DEM patch to ENU
DEMpatch_LLA = [latPatch(goodPatch), lonPatch(goodPatch), Zpatch_m(goodPatch)];
DEMpatch_ENU = gps_object.WGSLLA2ENU( ...
    DEMpatch_LLA(:,1), DEMpatch_LLA(:,2), DEMpatch_LLA(:,3), ...
    reference_latitude, reference_longitude, reference_altitude);

% Separate patch grids for plotting
Epatch = nan(size(latPatch));
Npatch = nan(size(latPatch));
patchElevations = nan(size(latPatch));

Epatch(goodPatch) = DEMpatch_ENU(:,1);
Npatch(goodPatch) = DEMpatch_ENU(:,2);
patchElevations(goodPatch) = Zpatch_m(goodPatch);

%% Convert DEM-sampled track to ENU
trackDEM_ENU = gps_object.WGSLLA2ENU( ...
    queryLatLon(:,1), queryLatLon(:,2), elevationsInMeters, ...
    reference_latitude, reference_longitude, reference_altitude);
end % Ends fcn_INTERNAL_plotQueryPatchAndPoints

%% fcn_INTERNAL_determineProjectedCRSfromGeoTiffInfo

function projCRS = fcn_INTERNAL_determineProjectedCRSfromGeoTiffInfo(gtinfo)
% Determines the correct feet-based projected CRS for a PASDA DEM tile.
%
% This helper assumes the DEM tiles should be queried in Pennsylvania State
% Plane US survey feet coordinates, and only determines whether the tile
% is in the North or South zone.

if ~isfield(gtinfo,'GeoTIFFTags') || ~isfield(gtinfo.GeoTIFFTags,'GeoAsciiParamsTag')
    error('GeoAsciiParamsTag not found in GeoTIFF metadata.');
end

geoAsciiText = lower(string(gtinfo.GeoTIFFTags.GeoAsciiParamsTag));

% Check for Pennsylvania North / FIPS 3701
if contains(geoAsciiText, "pennsylvania_north") && ...
   contains(geoAsciiText, "3701")

    projCRS = projcrs(2271);   % NAD83 / Pennsylvania North (ftUS)

% Check for Pennsylvania South / FIPS 3702
elseif contains(geoAsciiText, "pennsylvania_south") && ...
       contains(geoAsciiText, "3702")

    projCRS = projcrs(2272);   % NAD83 / Pennsylvania South (ftUS)

else
    error(['Unable to determine Pennsylvania State Plane zone from ' ...
           'GeoAsciiParamsTag.']);
end
end % Ends fcn_INTERNAL_determineProjectedCRSfromGeoTiffInfo

%% fcn_INTERNAL_determineProjectedCRSfromGeoTiffInfo

function projCRS = fcn_INTERNAL_determineProjectedCRSfromFileName(fileName)
% Guesses the correct feet-based projected CRS for a PASDA DEM tile.
%
% This helper assumes the DEM tiles should be queried in Pennsylvania State
% Plane US survey feet coordinates, and only determines whether the tile
% is in the North or South zone.

% Check for Pennsylvania North / FIPS 3701
if contains(fileName, "PAN_dem")

    projCRS = projcrs(2271);   % NAD83 / Pennsylvania North (ftUS)

% Check for Pennsylvania South / FIPS 3702
elseif contains(fileName, "PAS_dem")

    projCRS = projcrs(2272);   % NAD83 / Pennsylvania South (ftUS)

else
    error('Unable to determine Pennsylvania State Plane zone from file name: %s.',fileName);
end
end % Ends fcn_INTERNAL_determineProjectedCRSfromFileName