function [limitsLatLon, limitsFt, extractFolder] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, varargin)
% fcn_DEMImport_extractLimitsFromZipFile  extracts the given zip file to a
% temporary folder, searches for XML files, uses the XML file to find
% LatLonLimits, and removes the temporary folder when done
%
% FORMAT:
%
%      [limitsLatLon, limitsFt, extractFolder] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, (figNum));
%
% INPUTS:
%
%      zipFile - the full path of the zip file of one tile
%
%      (OPTIONAL INPUTS)
%
%      figNum - a figure number to plot results. If set to -1,
%      skips any input checking or debugging, no figures will be generated,
%      and sets up code to maximize speed.
%      NOTE: if figNum is set to -2, the extract directory is NOT deleted,
%      so that its files can be used. Its path is the third output; delete
%      it when done, for example with rmdir(extractFolder,'s').
%
% OUTPUTS:
%
%      limitsLatLon - the latitude and longitude limits of the DEM as given
%      by [lat_low lat_high lon_low lon_high]
%
%      limitsFt - the limits in feet, [south north west east]
%
%      extractFolder - the folder with the unzipped files, a new one in the
%      computer's temporary folder for each call. Empty, unless figNum is -2
%
% DEPENDENCIES:
%
%      fcn_DebugTools_checkInputsToFunctions
%
% EXAMPLES:
%
%     See the script: script_test_fcn_DEMImport_extractLimitsFromZipFile
%     for a full test suite.
%
% This function was written on 2026_03_26 by S. Brennan
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_03_26 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Wrote the code originally
%
% 2026_04_03 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Functionalized file checking to include many different types
%   % * Added limitsFt output
%
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Functionalized plotting using call to fcn_DEMImport_plotLatLonLimits
%
% 2026_04_17 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Added special case handling where zip file may be corrupt
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Fixed bug where the temporary folder was not removed in normal mode
%   %   % without a figure, and in fast mode
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_extractLimitsFromZipFile
%   % * Fixed bug where files were unzipped into TempExtract in the current
%   %   % folder: two calls at once broke each other, and a folder of that name
%   %   % was deleted. Each call now has a folder of its own in the temporary
%   %   % folder, removed also after a damaged zip file (B007)
%   % * Added a third output, the folder that figNum of -2 keeps
%   % * If a data drive does not answer, for example since it is starting up,
%   %   % waits and tries once more (Q020)

% TO-DO:
%
% 2026_03_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)



%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the figNum variable input
% argument (varargin) is given a number of -1, which is not a valid figure
% number.
MAX_NARGIN = 2; % The largest Number of argument inputs to the function
flag_max_speed = 0; % The default. This runs code with all error checking
if (nargin==MAX_NARGIN && isequal(varargin{end},-1))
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

% flag_do_debug = 1;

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
        % Are there the right number of inputs?
		narginchk(1,MAX_NARGIN);

		% Input validation
		if ~ischar(zipFile) && ~isstring(zipFile)
			error('zipFile must be a character vector or string scalar.');
		end
		zipFile = char(zipFile);
		if ~isfile(zipFile)
			error('Zip file does not exist: %s', zipFile);
		end

    end
end


% % The following area checks for variable argument inputs (varargin)
% 
% % Does the user want to specify the end_definition?
% % Set defaults first:
% end_zone_definition = start_zone_definition; % Default case
% flag_end_is_a_point_type = flag_start_is_a_point_type; % Inheret the start case
% % Check for user input
% if 3 <= nargin
%     temp = varargin{1};
%     if ~isempty(temp)
%         % Set the end values
%         [flag_end_is_a_point_type, end_zone_definition] = fcn_Laps_checkZoneType(temp, 'end_definition', -1);
%     end
% end
% 
% % Does the user want to specify excursion_definition?
% flag_use_excursion_definition = 0; % Default case
% flag_excursion_is_a_point_type = 1; % Default case
% if 4 <= nargin
%     temp = varargin{2};
%     if ~isempty(temp)
%         % Set the excursion values
%         [flag_excursion_is_a_point_type, excursion_definition] = fcn_Laps_checkZoneType(temp, 'excursion_definition',-1);
%         flag_use_excursion_definition = 1;
%     end
% end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
figNum = [];
if (0==flag_max_speed) && (MAX_NARGIN == nargin) 
    temp = varargin{end};
    if ~isempty(temp) % Did the user NOT give an empty figure number?
        figNum = temp; 
		if figNum>0
			flag_do_plots = 1;
		end
    end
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

% Create a unique temporary folder. It is removed when this function ends, in
% whatever way it ends, unless figNum is -2.
tmpFolder = [tempname '_DEMImport'];
mkdir(tmpFolder);
if isequal(figNum,-2)
	extractFolder = tmpFolder;
else
	extractFolder = '';
	cleanupObject = onCleanup(@() rmdir(tmpFolder, 's'));
end

% For debugging
% zipFile = 'C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\LargeData\DEMsForPA\pamap\pamap_lidar\cycle1\DEM\North\2006\30000000\30001180PAN_dem.zip';

% Unzip into temporary folder
s = dir(zipFile);
filesize_bytes = s.bytes;

if filesize_bytes==0
	return;
else
	try
		fcn_DEMImport_retryOnce(@() unzip(zipFile, tmpFolder));
    catch ME
        warning('backtrace','on');
		warning('Unable to unzip this file (skipping): %s\n Reason: %s\n',zipFile, ME.message);
		return;

	end
end

% Find XML files recursively (works in modern MATLAB)
[flagXMLWasFound,xmlFilePath] = fcn_INTERNAL_checkForFilesOfType(tmpFolder, 'xml', zipFile);
[flagPRJWasFound,prjFilePath] = fcn_INTERNAL_checkForFilesOfType(tmpFolder, 'prj', zipFile);
[flagMDBWasFound, ~] = fcn_INTERNAL_checkForFilesOfType(tmpFolder, 'mdb', zipFile); % Microsoft database files

if flagXMLWasFound

	% LatLonLimits = fcn_DEMImport_extractLatLonLimitsFromXML(xmlNames,(figNum*10));
	[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(xmlFilePath,-1);

elseif flagPRJWasFound

	prefix = extractBefore(prjFilePath,'.prj');
	lasFilePath = cat(2,prefix,'.las');

	[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilePath, prjFilePath,-1);

elseif flagMDBWasFound
	% 'mdb' is a microsoft database file - this is just a listing of files.
	% No LLA data is contained here
	limitsLatLon = [nan nan nan nan];
	limitsFt = [nan nan nan nan];
	return;
else
	warning('backtrace','on');
	warning('No XML or PRJ file file found in the DEM file: \n %s \n. Exiting',zipFile);
	limitsLatLon = nan(1,4);
	limitsFt = nan(1,4);
	return;
end

% if any(isnan(limitsLatLon),'all') || any(isnan(limitsFt),'all')
%     disp('stop here');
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

	clear plotFormat
	plotFormat.Color = [0 0.7 0];
	plotFormat.Marker = '.';
	plotFormat.MarkerSize = 10;
	plotFormat.LineStyle = '-';
	plotFormat.LineWidth = 3;
	fcn_DEMImport_plotLatLonLimits(limitsLatLon, (plotFormat), (figNum));     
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

function [flagTypeWasFound,xmlNames] = fcn_INTERNAL_checkForFilesOfType(tmpFolder, fileTypeString, zipFile)
% Find if files files of a particular type exist in a given folder
filesOfThisType = dir(fullfile(tmpFolder, '**', sprintf('*.%s',fileTypeString)));

flagTypeWasFound = false;
xmlNames = [];
if ~isempty(filesOfThisType)
	flagTypeWasFound = true;

	% Build full or relative names: choose full paths
	numFiles = 0;
	names = cell(1,1);
	for k = 1:numel(filesOfThisType)
		if ~contains(filesOfThisType(k).name,'aux')
			numFiles = numFiles+1;
			names{numFiles,1} = fullfile(filesOfThisType(k).folder, filesOfThisType(k).name);
		end
	end

	if length(names)>1 || 0==numFiles
		warning('More than 1 %s descriptor files were found in a zip file: \n %s \n.',upper(fileTypeString),zipFile);
	end
	% Convert to character array (each name as a row, padded with spaces)
	xmlNames = char(names);
end
end % Ends fcn_INTERNAL_checkForFilesOfType