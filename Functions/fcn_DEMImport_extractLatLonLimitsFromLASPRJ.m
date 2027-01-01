function [limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, figNum, options)
% fcn_DEMImport_extractLatLonLimitsFromLASPRJ  extracts the latitude and
% longitude limits from the LAS / PRJ file listings of a DEM.
%
% FORMAT:
%
%      LatLonLimits = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath,(figNum));
%
%      The optional inputs can also be given by name, in any order:
%      FigNum
%      Example: fcn_DEMImport_extractLatLonLimitsFromLASPRJ(...
%          lasFilepath, prjFilepath, FigNum=5)
%
% INPUTS:
%
%      lasFilepath - the filename, including path if necessary, of the PRJ
%      file for a DEM
%
%      prjFilepath - the filename, including path if necessary, of the PRJ
%      file for a DEM
%
%      (OPTIONAL INPUTS)
%
%      figNum - a figure number to plot results. If set to -1,
%      skips any input checking or debugging, no figures will be generated,
%      and sets up code to maximize speed.
%
% OUTPUTS:
%
%      limitsLatLon - the latitude and longitude limits of the DEM as given
%      by [lat_low lat_high lon_low lon_high]
%
%      limitsFt - the ft limits of the DEM as given
%      by [south_ft north_ft west_ft east_ft]
%
% DEPENDENCIES:
%
%      fcn_plotRoad_plotLL
%      fcn_DEMImport_pickInput
%
% EXAMPLES:
%
%     See the script: script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%     for a full test suite.
%
% This function was written on 2026_03_21 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_03_21 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Wrote the code originally, using breakDataIntoLaps as starter
%
% 2026_04_03 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Added limitsFt output
%
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Fixed bug where outputs not filled
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Moved to IVSG template v1.10: plotting names its axes or figure
% - In fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Corrected the header: the order of the feet limits
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Help text only: lists the functions that are really called
%   % * The optional inputs can be given by name too; older calls still work
%   %   % (Q026)
%   % * Removed the commented-out input checks of DebugTools

% TO-DO:
%
% - (add items here)

arguments
    lasFilepath
    prjFilepath
    figNum = []
    options.FigNum = []
end

% The optional inputs: each by name, or by its place as in older calls
optionNames = ["FigNum"];
figNum = fcn_DEMImport_pickInput("FigNum", options.FigNum, figNum, [], optionNames);

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the figure number
% is -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(figNum,-1)
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 0; %#ok<NASGU> % Flag to perform input checking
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
% No checks: what is wrong with a file is reported where it is read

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
	
limitsLatLon = nan(1,4);
limitsFt = nan(1,4);

% read WKT text
wkt = strtrim(fileread(prjFilepath));

% try to create a projcrs or geocrs from the WKT (Mapping Toolbox)
try
    % First try creating a projected CRS (projcrs accepts WKT)
    crs = projcrs(wkt);
catch
    try
        % If that fails, try geographic CRS
        crs = geocrs(wkt);
    catch
        error("Could not interpret WKT from %s as a projcrs or geocrs.", prjFilepath);
    end
end

try
	lasReader = lasFileReader(lasFilepath);
catch
	warning('backtrace','on');
	warning('Unable to load LASPRJ file: %s\n\t Skipping.\n',prjFilepath);
	return;
end

[ptCloud, ~] = readPointCloud(lasReader, "Attributes", "Classification");
XYdata = ptCloud.Location;
x = XYdata(:,1);
y = XYdata(:,2);


% Example: convert sample X,Y from LAS files to lat/lon
% x,y are vectors read from LAS (e.g., via lasFileReader + readPointCloud)
if isa(crs,"geographicCRS")
    lon = x;
    lat = y;
else
    % projcrs -> use projinv to get lat,lon
    [lat, lon] = projinv(crs, x, y);
end

% get bounds
minLon = min(lon); 
maxLon = max(lon);
minLat = min(lat); 
maxLat = max(lat);

% Determine geographic limits 
latlim = [minLat maxLat];
lonlim = [minLon maxLon];
limitsLatLon = [latlim lonlim];

% Determine ft limits 
minx = min(x); 
maxx = max(x);
miny = min(y); 
maxy = max(y);

xlim = [minx maxx];
ylim = [miny maxy];
limitsFt = [ylim xlim];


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
    LLplotData = [...
        limitsLatLon(1) limitsLatLon(3);
        limitsLatLon(2) limitsLatLon(3);
        limitsLatLon(2) limitsLatLon(4);
        limitsLatLon(1) limitsLatLon(4);
        limitsLatLon(1) limitsLatLon(3);
        ];
    clear plotFormat
    plotFormat.Color = [0 0.7 0];
    plotFormat.Marker = '.';
    plotFormat.MarkerSize = 10;
    plotFormat.LineStyle = '-';
    plotFormat.LineWidth = 3;
    h_limits = fcn_plotRoad_plotLL(LLplotData, (plotFormat), (figNum));
	mapAxes = ancestor(h_limits(1),'geoaxes');
	geolimits(mapAxes, latlim, lonlim);
	currentZoom = get(mapAxes,'ZoomLevel');
	set(mapAxes,'ZoomLevel',currentZoom-2);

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

