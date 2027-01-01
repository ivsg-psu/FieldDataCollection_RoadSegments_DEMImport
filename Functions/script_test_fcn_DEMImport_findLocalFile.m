% script_test_fcn_DEMImport_findLocalFile
% tests fcn_DEMImport_findLocalFile.m
%
% IVSG template: test script v1.3 (2026-12-28)

% REVISION HISTORY:
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_findLocalFile
%   % * Wrote the code originally

% TO-DO:
%
% - (add items here)

%% Set up the workspace
close all

%% Code demos start here
% Figures start with 1
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: find the tile of the Penn State test track
figNum = 10001;
titleString = sprintf('DEMO case: find the tile of the Penn State test track');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: a small made-up tile in a temporary folder
testFolder = tempname;
pasdaPath = 'download\pamap\pamap_lidar\cycle1\DEM\North\2006\20000000\26001940PAN_dem.zip';
fcn_DEMImport_fillSampleTile(fullfile(testFolder,pasdaPath), 1000*ones(5,5));

% The call, exactly as you would type it:
%   pasdaPath  - the path of the file on the PASDA website, from "download" on
%   testFolder - the folder to look in (omit it for this repo's LargeData folder)
localFile = fcn_DEMImport_findLocalFile(pasdaPath, testFolder);

% For automatic testing only: check the results
rmdir(testFolder,'s');
assert(strcmp(localFile, fullfile(testFolder,pasdaPath)));

%% Check assertions for basic path operations and function testing
% Figures start with 2
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: the repo folder comes first, then the shared folder
figNum = 20001;
titleString = sprintf('TEST case: the repo folder comes first, then the shared folder');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

folderA = tempname;
folderB = tempname;
mkdir(fullfile(folderA,'download'));
mkdir(fullfile(folderB,'download'));
writelines("a", fullfile(folderA,'download','inBoth.zip'));
writelines("b", fullfile(folderB,'download','inBoth.zip'));
writelines("b", fullfile(folderB,'download','onlyShared.zip'));
oldFolder = getenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER');
setenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER',folderB);
fromBoth = fcn_DEMImport_findLocalFile('download/inBoth.zip', folderA);
fromShared = fcn_DEMImport_findLocalFile('download/onlyShared.zip', folderA);
fromNone = fcn_DEMImport_findLocalFile('download/noSuchFile.zip', folderA);
setenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER','');
notNamed = fcn_DEMImport_findLocalFile('download/onlyShared.zip', folderA);
setenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER',oldFolder);
rmdir(folderA,'s');
rmdir(folderB,'s');
assert(strcmp(fromBoth, fullfile(folderA,'download','inBoth.zip')));
assert(strcmp(fromShared, fullfile(folderB,'download','onlyShared.zip')));
assert(isempty(fromNone) && isempty(notNamed));

%% TEST case: an empty file counts as missing, and the shared one is used
figNum = 20002;
titleString = sprintf('TEST case: an empty file counts as missing, and the shared one is used');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

folderA = tempname;
folderB = tempname;
mkdir(fullfile(folderA,'download'));
mkdir(fullfile(folderB,'download'));
fclose(fopen(fullfile(folderA,'download','x.zip'),'w'));
writelines("b", fullfile(folderB,'download','x.zip'));
oldFolder = getenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER');
setenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER',folderB);
lastwarn('');
localFile = fcn_DEMImport_findLocalFile('download\x.zip', folderA);
[~, warningID] = lastwarn;
setenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER',oldFolder);
rmdir(folderA,'s');
rmdir(folderB,'s');
assert(strcmp(warningID,'DEMImport:emptyZipFile'));
assert(strcmp(localFile, fullfile(folderB,'download','x.zip')));

%% TEST case: wrong inputs are rejected
figNum = 20003;
titleString = sprintf('TEST case: wrong inputs are rejected');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

for badInput = {5, 'pamap/x.zip'}
    caughtError = [];
    try
        fcn_DEMImport_findLocalFile(badInput{1});
    catch caughtError
    end
    assert(isa(caughtError,'MException'));
    assert(strcmp(caughtError.identifier,'DEMImport:badPasdaPath'));
end

%% Fast Mode Tests
% Figures start with 8
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, FigNum=-1\n',figNum);
assert(isempty(fcn_DEMImport_findLocalFile('download/noSuchFile.zip', tempname, FigNum=-1)));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %
end

%% Functions follow
% (none)
