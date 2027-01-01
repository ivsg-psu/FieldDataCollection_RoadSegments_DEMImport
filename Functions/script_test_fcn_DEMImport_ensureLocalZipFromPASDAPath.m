%% script_test_fcn_DEMImport_ensureLocalZipFromPASDAPath
% Exercises the function:
% fcn_DEMImport_ensureLocalZipFromPASDAPath

% REVISION HISTORY:
%
% 2026_04_09 by Aneesh Batchu, abb6486@psu.edu
% - In script_test_fcn_DEMImport_ensureLocalZipFromPASDAPath
%   % * Wrote this code originally
%
% 2026_04_15 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_ensureLocalZipFromPASDAPath
%   % * Fixed script formatting to standard form
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_ensureLocalZipFromPASDAPath
%   % * Case 20001 uses this repo's LargeData folder, not the G: drive
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_ensureLocalZipFromPASDAPath
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%   % * The invalid-path case checks for its own error; before, it passed on
%   %   % any error
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_ensureLocalZipFromPASDAPath
%   Real files are in the same folders as on the PASDA website
%   % * Added case 20002: an empty file counts as missing (B012)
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

%% DEMO case: Download or confirm local existence of a known PASDA DEM zip

figNum = 10001;
titleString = sprintf('DEMO case: Ensure local PASDA DEM zip exists');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); clf;

% Example PASDA-relative path beginning at download\...
zipPathEntry = 'download\pamap\pamap_lidar\cycle1\DEM\North\2006\20000000\26001940PAN_dem.zip';
% thisURL = 'https://www.pasda.psu.edu/download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip';

% Define a file name and directory to save results
localRootFolder = fullfile(pwd,'LargeData');
if ~isfolder(localRootFolder), mkdir(localRootFolder); end

% Call the function
localZipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath(zipPathEntry, localRootFolder, (figNum));

% Assertions

% Build expected local path manually
expectedLocalZipFile = fullfile(localRootFolder,'download','pamap','pamap_lidar','cycle1','DEM','North','2006','20000000','26001940PAN_dem.zip');

% Check output type
assert(ischar(localZipFile) || isstring(localZipFile));

% Convert to char for consistent comparison
localZipFile = char(localZipFile);
expectedLocalZipFile = char(expectedLocalZipFile);

% Check exact local path match
assert(strcmp(localZipFile, expectedLocalZipFile));

% Check that the file now exists locally
assert(exist(localZipFile,'file')==2, ...
    'Expected local zip file does not exist after calling the function.');

end % Ends the part that needs real files

%% DEMO case: Invalid path should throw an error

badPathEntry = 'pamap\pamap_lidar\cycle1\DEM\North\2006\20000000\26001940PAN_dem.zip';
localRootFolder = fullfile(pwd,'LargeData');

didThrowError = false;

try
    fcn_DEMImport_ensureLocalZipFromPASDAPath(badPathEntry, localRootFolder, (-1));
catch ME
    didThrowError = contains(ME.message,'Unable to find the ''download\'' portion') && contains(ME.message,badPathEntry); % this error, not any other, and it names the path
    fprintf(1,'Expected error caught:\n%s\n', ME.message);
end

assert(didThrowError, ...
    'Expected an error when zipPathEntry does not contain ''download\''.');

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

% Example PASDA-relative path beginning at download\...
zipPathEntry = 'download\pamap\pamap_lidar\cycle1\DEM\North\2006\20000000\26001940PAN_dem.zip';
% thisURL = 'https://www.pasda.psu.edu/download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip';

% Define a file name and directory to save results
localRootFolder = fullfile(pwd,'LargeData');

% Call the function
localZipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath(zipPathEntry, localRootFolder, (figNum));

% Assertions

% Build expected local path manually
expectedLocalZipFile = fullfile(pwd,'LargeData','download\pamap\pamap_lidar\cycle1\DEM\North\2006\20000000\26001940PAN_dem.zip');

% Check output type
assert(ischar(localZipFile) || isstring(localZipFile));

% Convert to char for consistent comparison
localZipFile = char(localZipFile);
expectedLocalZipFile = char(expectedLocalZipFile);

% Check exact local path match
assert(strcmp(localZipFile, expectedLocalZipFile));

% Check that the file now exists locally
assert(exist(localZipFile,'file')==2, ...
    'Expected local zip file does not exist after calling the function.');

end % Ends the part that needs real files

%% TEST case: an empty file counts as missing
figNum = 20002;
titleString = sprintf('TEST case: an empty file counts as missing');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

localRootFolder = tempname;
mkdir(fullfile(localRootFolder,'download'));
emptyFile = fullfile(localRootFolder,'download','99990001PAN_dem.zip');
fclose(fopen(emptyFile,'w'));
oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','0');
lastwarn('');
caughtError = [];
try
    fcn_DEMImport_ensureLocalZipFromPASDAPath('download\99990001PAN_dem.zip', localRootFolder, (-1));
catch caughtError
end
[~, warningID] = lastwarn;
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);
rmdir(localRootFolder,'s');
assert(strcmp(warningID,'DEMImport:emptyZipFile'));
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:downloadNotAllowed'));


%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
fcn_DEMImport_fillSampleTile(fullfile(testFolder,'download','99990001PAN_dem.zip'), 1000*ones(5,5));
oldForm = fcn_DEMImport_ensureLocalZipFromPASDAPath('download\99990001PAN_dem.zip', testFolder, (-1));
newForm = fcn_DEMImport_ensureLocalZipFromPASDAPath('download\99990001PAN_dem.zip', testFolder, FigNum=-1);
assert(isfile(newForm));
rmdir(testFolder,'s');
assert(isequaln(newForm,oldForm));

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

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); close(figNum);

% Example PASDA-relative path beginning at download\...
zipPathEntry = 'download\pamap\pamap_lidar\cycle1\DEM\North\2006\20000000\26001940PAN_dem.zip';
% thisURL = 'https://www.pasda.psu.edu/download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip';

% Define a file name and directory to save results
localRootFolder = fullfile(pwd,'LargeData');
if ~isfolder(localRootFolder), mkdir(localRootFolder); end

% Call the function
localZipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath(zipPathEntry, localRootFolder, ([]));

% Assertions

% Build expected local path manually
expectedLocalZipFile = fullfile(localRootFolder,'download','pamap','pamap_lidar','cycle1','DEM','North','2006','20000000','26001940PAN_dem.zip');

% Check output type
assert(ischar(localZipFile) || isstring(localZipFile));

% Convert to char for consistent comparison
localZipFile = char(localZipFile);
expectedLocalZipFile = char(expectedLocalZipFile);

% Check exact local path match
assert(strcmp(localZipFile, expectedLocalZipFile));

% Check that the file now exists locally
assert(exist(localZipFile,'file')==2, ...
    'Expected local zip file does not exist after calling the function.');

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

end % Ends the part that needs real files

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); close(figNum);

% Example PASDA-relative path beginning at download\...
zipPathEntry = 'download\pamap\pamap_lidar\cycle1\DEM\North\2006\20000000\26001940PAN_dem.zip';
% thisURL = 'https://www.pasda.psu.edu/download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip';

% Define a file name and directory to save results
localRootFolder = fullfile(pwd,'LargeData');
if ~isfolder(localRootFolder), mkdir(localRootFolder); end

% Call the function
localZipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath(zipPathEntry, localRootFolder, (-1));

% Assertions

% Build expected local path manually
expectedLocalZipFile = fullfile(localRootFolder,'download','pamap','pamap_lidar','cycle1','DEM','North','2006','20000000','26001940PAN_dem.zip');

% Check output type
assert(ischar(localZipFile) || isstring(localZipFile));

% Convert to char for consistent comparison
localZipFile = char(localZipFile);
expectedLocalZipFile = char(expectedLocalZipFile);

% Check exact local path match
assert(strcmp(localZipFile, expectedLocalZipFile));

% Check that the file now exists locally
assert(exist(localZipFile,'file')==2, ...
    'Expected local zip file does not exist after calling the function.');

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

end % Ends the part that needs real files

%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum);
close(figNum);

% Example PASDA-relative path beginning at download\...
zipPathEntry = 'download\pamap\pamap_lidar\cycle1\DEM\North\2006\20000000\26001940PAN_dem.zip';
% thisURL = 'https://www.pasda.psu.edu/download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip';

% Define a file name and directory to save results
localRootFolder = fullfile(pwd,'LargeData');
if ~isfolder(localRootFolder), mkdir(localRootFolder); end

Niterations = 10;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations

    % Call the function
    localZipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath(zipPathEntry, localRootFolder, ([]));

end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations

    % Call the function
    localZipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath(zipPathEntry, localRootFolder, (-1));
end
fast_method = toc;

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

% Plot results as bar chart
figure(373737);
clf;
hold on;

X = categorical({'Normal mode','Fast mode'});
X = reordercats(X,{'Normal mode','Fast mode'}); % Forces bars to appear in this exact order, not alphabetized
Y = [slow_method fast_method ]*1000/Niterations;
bar(X,Y)
ylabel('Execution time [ms]')


% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

end % Ends the part that needs real files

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
    if ~isfile(fullfile(pwd,'LargeData',neededFiles{ith_file}))
        fprintf(1,'SKIPPED: this case needs %s, which is not on this computer (see Documents/Documentation_DEMImport_testFiles.md)\n', neededFiles{ith_file});
        flagAllHere = false;
        return;
    end
end
end % Ends fcn_INTERNAL_filesAreHere
