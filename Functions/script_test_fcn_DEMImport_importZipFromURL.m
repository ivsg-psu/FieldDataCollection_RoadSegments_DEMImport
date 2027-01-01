% script_test_fcn_DEMImport_importZipFromURL
% tests fcn_DEMImport_importZipFromURL.m

% REVISION HISTORY:
%
% 2026_03_31 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_importZipFromURL
%   % * Wrote the code originally, using breakDataIntoLaps as starter
%
% 2026_04_17 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_importZipFromURL
%   % * Added expectedBytes input
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_importZipFromURL
%   % * Renamed the file to match the function's name exactly
%   % * The demo downloads only if downloads are allowed
%   % * Added checks that need no download; removed commented-out checks of
%   %   % the Laps library
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_importZipFromURL
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_importZipFromURL
%   % * A case for both forms of the optional inputs (Q026)

% TO-DO:
%
% - (add items here)

%% Set up the workspace
close all

%% Code demos start here
% Figures start with 1
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: load 38002090PAN_dem.zip (18 MB)
figNum = 10001;
titleString = sprintf('DEMO case: load 38002090PAN_dem.zip (18 MB)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

URLtoImport = 'https://www.pasda.psu.edu/download/pamap/pamap_lidar/cycle1/DEM/North/2007/30000000/38002090PAN_dem.zip';
estimatedSeconds = [];      % no estimate of the time
expectedBytes = 18335485;   % if a file of this size is here, it is not loaded again
PASDA_URL_Prefix = [];      % default: PASDA's download folder
rootOfLargeDataPath = [];   % default: LargeData\download in the current folder

% To run this case, first type:
%    setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','1');
if strcmp(getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS'),'1')
    saveTime = fcn_DEMImport_importZipFromURL(URLtoImport, ...
        (estimatedSeconds), (expectedBytes), (PASDA_URL_Prefix), (rootOfLargeDataPath), (figNum));
    assert(isnumeric(saveTime));
    assert(isfile(fullfile(pwd,'LargeData','download','pamap','pamap_lidar','cycle1','DEM','North','2007','30000000','38002090PAN_dem.zip')));
else
    fprintf(1,'SKIPPED: downloads are off.\n');
end

%% Check assertions for basic path operations and function testing
% Figures start with 2
fprintf(1,'Figure: 2XXXXXX: TEST mode cases\n');

%% TEST case: a folder address only makes the folder
figNum = 20001;
titleString = sprintf('TEST case: a folder address only makes the folder');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
saveTime = fcn_DEMImport_importZipFromURL('https://www.pasda.psu.edu/download/pamap/pamap_lidar/', [], [], [], testFolder, []);
assert(isfolder(fullfile(testFolder,'pamap','pamap_lidar')));
assert(saveTime>=0);
rmdir(testFolder,'s');

%% TEST case: a file that is here with the expected size is skipped
figNum = 20002;
titleString = sprintf('TEST case: a file that is here with the expected size is skipped');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
mkdir(fullfile(testFolder,'pamap'));
fileID = fopen(fullfile(testFolder,'pamap','a.zip'),'w');
fwrite(fileID, zeros(1,100,'uint8'));
fclose(fileID);
saveTime = fcn_DEMImport_importZipFromURL('https://www.pasda.psu.edu/download/pamap/a.zip', [], 100, [], testFolder, []);
assert(isequal(saveTime,-1));
rmdir(testFolder,'s');

%% TEST case: a missing file is not loaded while downloads are off
figNum = 20003;
titleString = sprintf('TEST case: a missing file is not loaded while downloads are off');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','0');
testFolder = tempname;
caughtError = [];
try
    fcn_DEMImport_importZipFromURL('https://www.pasda.psu.edu/download/pamap/a.zip', [], 100, [], testFolder, []);
catch caughtError
end
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:downloadNotAllowed'));
assert(~isfile(fullfile(testFolder,'pamap','a.zip')));
rmdir(testFolder,'s');

%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% A file that is already there with the expected size is not downloaded: -1
testFolder = tempname;
mkdir(fullfile(testFolder,'testOnly'));
writelines("1234567890",fullfile(testFolder,'testOnly','a.zip'));
fileInfo = dir(fullfile(testFolder,'testOnly','a.zip'));
thisURL = 'https://www.pasda.psu.edu/download/testOnly/a.zip';
oldForm = fcn_DEMImport_importZipFromURL(thisURL, [], (fileInfo.bytes), [], (testFolder), (-1));
newForm = fcn_DEMImport_importZipFromURL(thisURL, ExpectedBytes=fileInfo.bytes, RootOfLargeDataPath=testFolder, FigNum=-1);
assert(isequaln(newForm,oldForm));
assert(newForm==-1);
% A misspelled name is noticed
caughtError = [];
try
    fcn_DEMImport_importZipFromURL(thisURL, ExpectdBytes=5);
catch caughtError
end
assert(strcmp(caughtError.identifier,'DEMImport:unknownInputName'));
rmdir(testFolder,'s');

%% Fast Mode Tests
% Figures start with 8
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);

testFolder = tempname;
saveTime = fcn_DEMImport_importZipFromURL('https://www.pasda.psu.edu/download/pamap/', [], [], [], testFolder, -1);
assert(isfolder(fullfile(testFolder,'pamap')));
assert(saveTime>=0);
rmdir(testFolder,'s');

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %
end

%% Functions follow
% (none)
