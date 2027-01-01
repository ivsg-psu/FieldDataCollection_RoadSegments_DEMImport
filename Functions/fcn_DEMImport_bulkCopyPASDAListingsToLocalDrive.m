function fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(scrapeDirectoryResult, dataStringToExtract, rootOfLargeDataPath, figNum, options)
% fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive  copies subfolders from
% PASDA website to local drive
%
% FORMAT:
%
%      fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(scrapeDirectoryResult, dataStringToExtract, (rootOfLargeDataPath), (figNum));
%
%      The older form without rootOfLargeDataPath still works:
%      fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(scrapeDirectoryResult, dataStringToExtract, (figNum));
%
%      Before a large copy (more than about 2 seconds), it shows the amount and
%      the estimated time, and asks Y/N in the Command Window.
%
%      The optional inputs can also be given by name, in any order:
%      RootOfLargeDataPath, FigNum
%      Example: fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(...
%          scrapeDirectoryResult, 'pamap', RootOfLargeDataPath='D:\LargeData\download')
%
% INPUTS:
%
%      scrapeDirectoryResult: the cell array output of the directory scrape
%      operation (see fcn_DEMImport_scrapePASDA)
%
%      dataStringToExtract: the subfolder or identifiers to copy (for
%      example, 'pamap')
%
%      (OPTIONAL INPUTS)
%
%      rootOfLargeDataPath - the folder that mirrors PASDA's "download"
%      folder. Default: fullfile(pwd,'LargeData','download'). To use a big
%      external drive, give its folder here.
%
%      figNum - a figure number to plot results. If set to -1,
%      skips any input checking or debugging, no figures will be generated,
%      and sets up code to maximize speed.
%
% OUTPUTS:
%
%      (none)
%
% DEPENDENCIES:
%
%      fcn_DEMImport_importZipFromURL
%      fcn_DEMImport_pickInput
%
% EXAMPLES:
%
%     See the script: script_test_fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%     for a full test suite.
%
% This function was written on 2026_04_02 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_04_02 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Wrote the code originally, using script_test_scrapeDirectory as starter
%
% 2026_04_11 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Moved fcn_INTERNAL_timeStringFromSeconds into DebugTools
%
% 2026_04_17 by Sean Brennan, sbrennan@psu.edu
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Updated call to fcn_DEMImport_importZipFromURL for new format
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Moved to IVSG template v1.10: no calls to DebugTools
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Added optional input rootOfLargeDataPath; the default is this repo's
%   %   % LargeData, not one computer's drive
%   % * Fixed bug where lists of fewer than 5 entries stopped with an error
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Before a large copy it asks Y/N; before, it stopped, and could only be
%   %   % used by editing this file (B004)
%   % * Help text only: lists the functions that are really called
%   % * The optional inputs can be given by name too; older calls still work
%   %   % (Q026)
%   % * Removed the commented-out input checks of DebugTools

% TO-DO:
%
% - (add items here)

arguments
    scrapeDirectoryResult
    dataStringToExtract
    rootOfLargeDataPath = []
    figNum = []
    options.RootOfLargeDataPath = []
    options.FigNum = []
end

% Older form: the third input is the figure number, not a folder
if isnumeric(rootOfLargeDataPath) && ~isempty(rootOfLargeDataPath) && isempty(figNum)
    figNum = rootOfLargeDataPath;
    rootOfLargeDataPath = [];
end

% The optional inputs: each by name, or by its place as in older calls
optionNames = ["RootOfLargeDataPath" "FigNum"];
rootOfLargeDataPath = fcn_DEMImport_pickInput("RootOfLargeDataPath", options.RootOfLargeDataPath, rootOfLargeDataPath, fullfile(pwd,'LargeData','download'), optionNames);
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

estimatedBytesPerSecond = 3.1563e+07; % Tested on 4/2/2026 on SB's personal computer
overhead = 0.0002; % Seconds
largeFileLimit = 1E10;


%% Create listings
allURLs = scrapeDirectoryResult(:,1);
isemptyFlags = cellfun(@isempty, allURLs);
goodListings = scrapeDirectoryResult(~isemptyFlags,:);

listingsToDownload = fcn_INTERNAL_extractSpecificString(goodListings, dataStringToExtract);
Nlistings = size(listingsToDownload,1); % not length: that gives 5, the number of columns, for short lists
bytesVector = cell2mat(listingsToDownload(:,4));
totalGBytes = sprintf('%.2f',sum(bytesVector)/1E9);
totalTime = sum(bytesVector)/estimatedBytesPerSecond;
fprintf(1,'Total GB of %s data: %s\n',dataStringToExtract, totalGBytes);
totalTimeString = sprintf('%s (hours:minutes:seconds)', string(seconds(totalTime),'hh:mm:ss'));
fprintf(1,'Estimated copy time, assuming all need to be copied: %s \n',totalTimeString);
fprintf(1,'Total number of listings to transfer: %.0d files and/or folders\n',Nlistings);

% A large copy starts only after a yes. With no one at the keyboard (matlab
% -batch) nobody can say yes, so nothing is copied, unless the answer was given
% in advance: setenv('MATLABFLAG_DEMIMPORT_BULKCOPY_ANSWER','Y')
flag_keepGoing = 1;
if totalTime>2
    answerGiven = getenv('MATLABFLAG_DEMIMPORT_BULKCOPY_ANSWER');
    if isempty(answerGiven) && ~batchStartupOptionUsed
        answerGiven = input(sprintf('Copy %s GB into %s? Y/N [N]: ', totalGBytes, strrep(rootOfLargeDataPath,'\','\\')),'s');
    end
    flag_keepGoing = strcmpi(strtrim(answerGiven),'Y');
    if 0==flag_keepGoing
        fprintf(1,'Nothing was copied.\n');
    end
end

if 1==flag_keepGoing

    %% Copy remote to local drive

    for ith_listing = 1:Nlistings
    	URLtoImport = listingsToDownload{ith_listing,1};
    	bytesToCopy = listingsToDownload{ith_listing,4};
    	if bytesToCopy>largeFileLimit
    		fprintf(1,'Operation %.0d of %.0d, Size: %.3f MB is too large, skipping %s\n', ith_listing, Nlistings, bytesToCopy/1E6, URLtoImport);
        else
            if 0==bytesToCopy
        		fprintf(1,'Operation %.0d of %.0d, folder or zero-size file creation...',ith_listing, Nlistings);
            else
        		fprintf(1,'Operation %.0d of %.0d, Size: %.3f MB is being copied...',ith_listing, Nlistings, bytesToCopy/1E6);
            end

            % Call the function
    		estimatedSeconds = bytesToCopy/estimatedBytesPerSecond;
            expectedBytes = bytesToCopy;
    		PASDA_URL_Prefix = [];
    		saveTime = fcn_DEMImport_importZipFromURL(URLtoImport, (estimatedSeconds), (expectedBytes), (PASDA_URL_Prefix), (rootOfLargeDataPath), (-1));

    		% If the file is large, update copy estimate
    		if bytesToCopy>1E6 && saveTime>0
    			estimatedBytesPerSecond = (bytesToCopy+overhead)/saveTime;
    		elseif bytesToCopy==0
    			overhead = saveTime;
    		end

    	end
    end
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
if flag_do_plots
    
      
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

%% fcn_INTERNAL_extractSpecificString
function extractedListings = fcn_INTERNAL_extractSpecificString(lidarListings, dataStringToExtract)
indicesToExtract = contains(lidarListings(:,1),dataStringToExtract,'IgnoreCase',true);
extractedListings = lidarListings(indicesToExtract,:);
end % Ends fcn_INTERNAL_extractSpecificString

