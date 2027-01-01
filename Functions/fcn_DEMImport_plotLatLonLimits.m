function h_geoplot = fcn_DEMImport_plotLatLonLimits(limitsLatLon, plotFormat, figNum, options)
%fcn_DEMImport_plotLatLonLimits   geoplots Latitude and Longitude data with user-defined formatting strings
%
% FORMAT:
%
%       h_geoplot = fcn_DEMImport_plotLatLonLimits(limitsLatLon, (plotFormat), (figNum))
%
%      The optional inputs can also be given by name, in any order:
%      LineSpec, FigNum
%      Example: fcn_DEMImport_plotLatLonLimits(...
%          limitsLatLon, LineSpec='r-', FigNum=5)
%
% INPUTS:
%
%      limitsLatLon: an [Nx4] vector data to of LatLon limits in the
%      format: [latmin latmax lonmin lonmax]
%
%      (OPTIONAL INPUTS)
%
%      plotFormat: one of the following:
%      
%          * a format string, e.g. 'b-', that dictates the plot style
%          * a [1x3] color vector specifying the RGB ratios from 0 to 1
%          * a structure whose subfields for the plot properties to change, for example:
%            plotFormat.LineWideth = 3;
%            plotFormat.MarkerSize = 10;
%            plotFormat.Color = [1 0.5 0.5];
%            A full list of properties can be found by examining the plot
%            handle, for example: h_plot = plot(1:10); get(h_plot)
%
%      figNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      h_geoplot: the handle of the plotted line, so that it can be changed
%      afterwards, for example: set(h_geoplot,'LineWidth',5). In fast mode
%      (figNum of -1) nothing is plotted, and it is empty.
%
% DEPENDENCIES:
%
%      fcn_plotRoad_plotLL
%      fcn_DEMImport_pickInput
%
% EXAMPLES:
%
%       See the script:
%
%       script_test_fcn_DEMImport_plotLatLonLimits.m 
%
%       for a full test suite.
%
% This function was written on 2026_04_10 by S. Brennan
% Questions or comments? snb10@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
% 
% 2026_04_10 by S. Brennan
% - In fcn_DEMImport_plotLatLonLimits
%   % * First write of function
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_plotLatLonLimits
%   % * Moved to IVSG template v1.10: plotting names its axes or figure
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_plotLatLonLimits
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_plotLatLonLimits
%   % * Fixed bug where the output was always 0, not the handle of the plot
%   %   % (B001)
%   % * Fixed bug where a figure opened in fast mode (B002)
%   % * The optional inputs can be given by name too; older calls still work
%   %   % (Q026)
%   % * Removed the commented-out input checks of DebugTools

% TO-DO:
%
% - (add items here)

arguments
    limitsLatLon
    plotFormat = []
    figNum = []
    options.LineSpec = []
    options.FigNum = []
end

% The optional inputs: each by name, or by its place as in older calls
optionNames = ["LineSpec" "FigNum"];
plotFormat = fcn_DEMImport_pickInput("LineSpec", options.LineSpec, plotFormat, 'k', optionNames);
figNum = fcn_DEMImport_pickInput("FigNum", options.FigNum, figNum, [], optionNames);

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the figure number
% is -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(figNum,-1)
    flag_do_debug = 0; % % % % Flag to plot the results for debugging
    flag_check_inputs = 0; %#ok<NASGU> % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % % % % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS");
    MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG = getenv("MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS);
    end
end

if flag_do_debug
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
% No checks: wrong limits or a wrong style are reported by the plot itself

% Default is to make a plot, since that is what this function is for. In fast
% mode there is no plot.
flag_do_plots = (0==flag_max_speed);
if flag_do_plots && isempty(figNum)
    % create new figure with next default index
    figNum = figure;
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

% Initialize the output
h_geoplot = [];

% Reshape matrix so that it makes boxes out of each limit corner
LLplotDataReshaped = [...
	limitsLatLon(:,1) limitsLatLon(:,3), ...
	limitsLatLon(:,2) limitsLatLon(:,3), ...
	limitsLatLon(:,2) limitsLatLon(:,4), ...
	limitsLatLon(:,1) limitsLatLon(:,4), ...
	limitsLatLon(:,1) limitsLatLon(:,3), ...
	nan*limitsLatLon(:,1) nan*limitsLatLon(:,3)]';

temp = reshape(LLplotDataReshaped,[],1);
LLplotData = reshape(temp,2,[])';

% LLplotData = [...
% 	limitsLatLon(1) limitsLatLon(3);
% 	limitsLatLon(2) limitsLatLon(3);
% 	limitsLatLon(2) limitsLatLon(4);
% 	limitsLatLon(1) limitsLatLon(4);
% 	limitsLatLon(1) limitsLatLon(3);
% 	];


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

if flag_do_plots == 1

	h_geoplot = fcn_plotRoad_plotLL(LLplotData, (plotFormat), (figNum));
	mapAxes = ancestor(h_geoplot(1),'geoaxes');

	minLatLon = min(LLplotData,[],1,'omitmissing');
	maxLatLong = max(LLplotData,[],1,'omitmissing');

	geolimits(mapAxes,[minLatLon(1) maxLatLong(1)], [minLatLon(2) maxLatLong(2)]);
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

