function [selectedLatLonLimits, selectedZipPaths, flagsTileSelected] = ...
    fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths, figNum, options)
%% fcn_DEMImport_selectEntriesByBoundingBox
%
% From a list of tiles, keeps those that touch a given area. The area and the
% tiles are boxes in latitude and longitude. A tile that only shares an edge
% with the area is kept too.
%
% FORMAT:
%
%      [selectedLatLonLimits, selectedZipPaths, flagsTileSelected] = ...
%          fcn_DEMImport_selectEntriesByBoundingBox(...
%          queryBoundingBox, LatLonLimits, zipPaths, ...
%          (MarginInDegrees=0), (FigNum=[]))
%
%      The older form, with the figure number as the fourth input, still works:
%          fcn_DEMImport_selectEntriesByBoundingBox(...
%          queryBoundingBox, LatLonLimits, zipPaths, (figNum))
%
% INPUTS:
%
%      queryBoundingBox: the area, 1 x 4: [lat_min lat_max lon_min lon_max],
%      in degrees. For one point, give its latitude and longitude twice.
%
%      LatLonLimits: the area of each tile in the list, N x 4, one row per
%      tile: [lat_min lat_max lon_min lon_max], in degrees. For example the
%      whole list in Data/latlonLimits_pamap_lidar.mat, or the part of it that
%      fcn_DEMImport_selectEntriesByZipPathStrings returns.
%
%      zipPaths: the path of each tile's zip file, N x 1, in the same order
%
%      (OPTIONAL INPUTS)
%
%      MarginInDegrees: makes the area larger on all four sides before the
%      tiles are compared with it. Default: 0, which finds every tile that
%      holds a part of the area. To get the neighboring tiles too, use 0.04:
%      a PASDA tile is about 0.03 degrees of latitude by 0.04 of longitude.
%
%      FigNum: a figure number to plot results. If set to -1,
%      skips any input checking or debugging, no figures will be generated,
%      and sets up code to maximize speed.
%
% OUTPUTS:
%
%      selectedLatLonLimits: the rows of LatLonLimits that were kept, M x 4
%
%      selectedZipPaths: the paths of the tiles that were kept, M x 1
%
%      flagsTileSelected: N x 1 logical, true for each tile that was kept
%
% DEPENDENCIES:
%
%      fcn_DEMImport_plotLatLonLimits
%      fcn_DEMImport_pickInput
%
% EXAMPLES:
%
%     See the script:
%     script_test_fcn_DEMImport_selectEntriesByBoundingBox for a full
%     test suite.
%
% This function was written on 2026_04_08 by Aneesh Batchu
% Questions or comments? abb6486@psu.edu or sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_04_08 by Aneesh Batchu, abb6486@psu.edu
% - In fcn_DEMImport_selectEntriesByBoundingBox
%   % * Wrote this code originally
%
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_selectEntriesByBoundingBox
%   % * Added plotting output using fcn_DEMImport_plotLatLonLimits
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_selectEntriesByBoundingBox
%   % * Moved to IVSG template v1.10: inputs are checked with MATLAB's own functions
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_selectEntriesByBoundingBox
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_selectEntriesByBoundingBox
%   % * Clearer names for the inputs and outputs, and a help text that explains
%   %   % them (TO-DO entry of 2026_04_13; Q023)
%   % * New optional input MarginInDegrees. New inputs are given by name; the
%   %   % figure number can be given by name too, or as the last input, as before

% TO-DO:
%
% - (add items here)

arguments
    queryBoundingBox
    LatLonLimits
    zipPaths
    figNum = []          % older form: the figure number as the fourth input
    options.MarginInDegrees = 0
    options.FigNum = []
end

% The figure number, by name or by its place as in older calls
figNum = fcn_DEMImport_pickInput("FigNum", options.FigNum, figNum, [], ["MarginInDegrees" "FigNum"]);
marginInDegrees = options.MarginInDegrees;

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
         % Check queryBoundingBox input
        if ~isnumeric(queryBoundingBox) || ~ismatrix(queryBoundingBox) || isempty(queryBoundingBox) || size(queryBoundingBox,2)~=4 || size(queryBoundingBox,1)~=1 || any(isnan(queryBoundingBox),'all')
            error('DEMImport:badBoundingBox','queryBoundingBox must be one row of 4 numbers, [lat_min lat_max lon_min lon_max].');
        end

        % Check LatLonLimits input
        if ~isnumeric(LatLonLimits) || ~ismatrix(LatLonLimits) || isempty(LatLonLimits) || size(LatLonLimits,2)~=4
            error('DEMImport:badLimits','LatLonLimits must be a list of limits: numbers in 4 columns, [lat_min lat_max lon_min lon_max], with at least one row.');
        end

        % Input checks
        if size(LatLonLimits,1) ~= numel(zipPaths)
            error('LatLonLimits and zipPaths must have same number of rows.');
        end

        % Check the margin
        if ~isnumeric(marginInDegrees) || ~isscalar(marginInDegrees) || ~isfinite(marginInDegrees) || marginInDegrees<0
            error('DEMImport:badMargin','MarginInDegrees must be one number, 0 or larger.');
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

% Separate the Min and Max Latitudes and Longitudes from the query bounding
% box, made larger by the margin
queryLatMin = queryBoundingBox(1) - marginInDegrees;
queryLatMax = queryBoundingBox(2) + marginInDegrees;
queryLonMin = queryBoundingBox(3) - marginInDegrees;
queryLonMax = queryBoundingBox(4) + marginInDegrees;

% Select all the Min and Max Latitudes and Longitudes from the
% tiles in the list
tileLatMin = LatLonLimits(:,1);
tileLatMax = LatLonLimits(:,2);
tileLonMin = LatLonLimits(:,3);
tileLonMax = LatLonLimits(:,4);

% Find the entries that are within the bounding box specified by the user 
flagsTileSelected = ...
    (tileLatMax >= queryLatMin) & ...
    (tileLatMin <= queryLatMax) & ...
    (tileLonMax >= queryLonMin) & ...
    (tileLonMin <= queryLonMax);

% Select the entries based on the flagsTileSelected
selectedLatLonLimits = LatLonLimits(flagsTileSelected,:);
selectedZipPaths = zipPaths(flagsTileSelected,:);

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

	

	clear plotFormat
	plotFormat.Color = [0.5 0.5 1];
	plotFormat.Marker = '.';
	plotFormat.MarkerSize = 10;
	plotFormat.LineStyle = '-';
	plotFormat.LineWidth = 2;

	fcn_DEMImport_plotLatLonLimits(selectedLatLonLimits, (plotFormat), (figNum));

	plotFormat.Color = [1 0 0];
	fcn_DEMImport_plotLatLonLimits([queryLatMin queryLatMax queryLonMin queryLonMax], (plotFormat), (figNum));

	if 1==0
		fprintf(1,'\n\n Here are the DEMs within the query bounding box:\n');
		disp(selectedZipPaths);

	end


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
