% script_test_fcn_DEMImport_downloadFile
% tests fcn_DEMImport_downloadFile.m
%
% No case here downloads anything: downloads are off, or the address does not
% exist.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_downloadFile
%   % * Wrote the code originally
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_downloadFile
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed

% TO-DO:
%
% - (add items here)

%% Set up the workspace
close all

%% Code demos start here
% Figures start with 1
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: downloads are off, so the function stops and says what to do
figNum = 10001;
titleString = sprintf('DEMO case: downloads are off, so the function stops and says what to do');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: remember the setting, then turn downloads off
oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','0');

% The address of the file, and where to save it
thisURL = 'https://www.pasda.psu.edu/download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip';
testFolder = tempname;
localFile = fullfile(testFolder,'26001940PAN_dem.zip');

caughtError = [];
try
    fcn_DEMImport_downloadFile(thisURL, localFile);
catch caughtError
    fprintf(1,'Expected message:\n%s\n', caughtError.message);
end
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);

assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:downloadNotAllowed'));
assert(contains(caughtError.message, thisURL));
assert(~isfolder(testFolder));

%% Check assertions for basic path operations and function testing
% Figures start with 2
fprintf(1,'Figure: 2XXXXXX: TEST mode cases\n');

%% TEST case: an empty setting also means "off", also in fast mode
figNum = 20001;
titleString = sprintf('TEST case: an empty setting also means "off", also in fast mode');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','');
caughtError = [];
try
    fcn_DEMImport_downloadFile('https://www.pasda.psu.edu/download/x.zip', fullfile(tempname,'x.zip'), FigNum=-1);
catch caughtError
end
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:downloadNotAllowed'));

%% TEST case: a failed download leaves no partial file
figNum = 20002;
titleString = sprintf('TEST case: a failed download leaves no partial file');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','1');
testFolder = tempname;
localFile = fullfile(testFolder,'x.zip');
caughtError = [];
try
    % ".invalid" is reserved: an address ending in it never exists
    fcn_DEMImport_downloadFile('https://demimport.invalid/x.zip', localFile);
catch caughtError
end
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:downloadFailed'));
assert(~isfile(localFile));
assert(~isfile([localFile '.part']));
if isfolder(testFolder), rmdir(testFolder); end

%% TEST case: wrong inputs are rejected
figNum = 20003;
titleString = sprintf('TEST case: wrong inputs are rejected');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

caughtError = [];
try
    fcn_DEMImport_downloadFile(5, 'x.zip');
catch caughtError
end
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:badURL'));

%% Fast Mode Tests
% Figures start with 8. Fast mode is checked in case 20001; the time of a
% download says nothing about this function, so it is not compared.
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %
end

%% Functions follow
% (none)
