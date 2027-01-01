function [matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, figNum, options)
%% fcn_DEMImport_selectEntriesByZipPathStrings
%
% Selects rows whose zip path contains ALL required string fragments and
% outputs the matchingLatLonLimits and matchingZipPaths. This function does
% name/path-based selection only.
%
% FORMAT:
% 
% [matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (figNum))
% 
%      The optional inputs can also be given by name, in any order:
%      FigNum
%      Example: fcn_DEMImport_selectEntriesByZipPathStrings(...
%          requiredStrings, LatLonLimits, zipPaths, FigNum=5)
%
% INPUTS:
% 
%   requiredStrings: cell array or string array of strings that must be in
%   the results, e.g. {'DEM','North'}
% 
%   LatLonLimits: N x 4 matrix [lat_min lat_max lon_min lon_max]
% 
%   zipPaths: N x 1 cell array of zip path strings
%
% OUTPUTS:
% 
%   matchingLatLonLimits: M x 4 matrix
% 
%   matchingZipPaths: M x 1 cell array
% 
%   matchingRowFlags: N x 1 logical matrix
%
%   (OPTIONAL INPUTS)
%
%      figNum: a figure number to plot results. If set to -1,
%      skips any input checking or debugging, no figures will be generated,
%      and sets up code to maximize speed.
%
% DEPENDENCIES:
%
%      fcn_DEMImport_plotLatLonLimits
%      fcn_DEMImport_pickInput
%
% EXAMPLES:
%
%     See the script:
%     script_test_fcn_DEMImport_selectEntriesByZipPathStrings for a full
%     test suite.
%
% This function was written on 2026_04_08 by Aneesh Batchu
% Questions or comments? abb6486@psu.edu or sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_04_08 by Aneesh Batchu, abb6486@psu.edu
% - In fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Wrote this code originally
%
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Added plotting output using fcn_DEMImport_plotLatLonLimits
%
% 2026_04_13 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Added ability to handle ' or ' string options
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Moved to IVSG template v1.10: inputs are checked with MATLAB's own functions
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Help text only: lists the functions that are really called
%   % * The optional inputs can be given by name too; older calls still work
%   %   % (Q026)
%   % * Removed the commented-out input checks of DebugTools

% TO-DO:
%
% - (add items here)

arguments
    requiredStrings
    LatLonLimits
    zipPaths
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
        % Check LatLonLimits input
        if ~isnumeric(LatLonLimits) || ~ismatrix(LatLonLimits) || isempty(LatLonLimits) || size(LatLonLimits,2)~=4
            error('DEMImport:badLimits','LatLonLimits must be a list of limits: numbers in 4 columns, [lat_min lat_max lon_min lon_max], with at least one row.');
        end

        % Input checks
        if ~(iscell(requiredStrings) || isstring(requiredStrings))
            error('requiredStrings must be a cell array or string array.');
        end

        if size(LatLonLimits,1) ~= numel(zipPaths)
            error('LatLonLimits and zipPaths must have the same number of rows.');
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

% Convert inputs to string arrays
requiredStrings = string(requiredStrings);
zipPaths = string(zipPaths(:));  % force column

% Match rows that contain ALL required strings
matchingEntriesFlags = true(size(zipPaths));

for ith_string = 1:numel(requiredStrings)
	thisString = requiredStrings(ith_string);
	stringParts = fcn_INTERNAL_splitByOr(thisString);
	
	for ith_part = 1:size(stringParts,1)
		thisStringPart = stringParts(ith_part,1);
		if ith_part==1
			thisFlag = contains(zipPaths, thisStringPart, 'IgnoreCase', true);
		else
			thisFlag = thisFlag | contains(zipPaths, thisStringPart, 'IgnoreCase', true);
		end
	end

    matchingEntriesFlags = matchingEntriesFlags & thisFlag;
        
end

% Apply row selection
matchingLatLonLimits = LatLonLimits(matchingEntriesFlags,:);
matchingZipPaths = zipPaths(matchingEntriesFlags);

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
	plotFormat.Color = [0 0.7 0];
	plotFormat.Marker = '.';
	plotFormat.MarkerSize = 10;
	plotFormat.LineStyle = '-';
	plotFormat.LineWidth = 3;

	fcn_DEMImport_plotLatLonLimits(matchingLatLonLimits, (plotFormat), (figNum));

	if 1==0
		fprintf(1,'\n\n Here are the DEMs that contain the above query location:\n');
		disp(matchingZipPaths);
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

%% fcn_INTERNAL_splitByOr
function stringParts = fcn_INTERNAL_splitByOr(thisString)

% thisString = 'One OR two oR Three or four';
% Returns
% stringParts =
% 
%   1×4 cell array
% 
%     {'One'}    {'two'}    {'Three'}    {'four'}

keyWord = ' or ';
stringParts = regexp(thisString, ['(?i)', regexptranslate('escape', keyWord)], 'split');
if size(stringParts,1)==1 && size(stringParts,2)>1
	stringParts = stringParts';
end

end % Ends fcn_INTERNAL_splitByOr

