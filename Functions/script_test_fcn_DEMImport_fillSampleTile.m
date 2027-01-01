% script_test_fcn_DEMImport_fillSampleTile
% tests fcn_DEMImport_fillSampleTile.m

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_fillSampleTile
%   % * Wrote the code originally
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_fillSampleTile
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

%% DEMO case: make a flat tile, 1000 feet high
figNum = 10001;
titleString = sprintf('DEMO case: make a flat tile, 1000 feet high');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;                                      % where to write it
zipFile = fullfile(testFolder,'99990001PAN_dem.zip');       % PAN means North
elevationsInFeet = 1000*ones(50,50);                        % the grid

limitsLatLon = fcn_DEMImport_fillSampleTile(zipFile, elevationsInFeet);

% Check type, size and values. The default place is PASDA tile 26001940PAN,
% whose XML file states these limits:
assert(isnumeric(limitsLatLon));
assert(isequal(size(limitsLatLon),[1 4]));
assert(all(abs(limitsLatLon - [40.852773 40.880247 -77.853062 -77.816872])<1e-4));

% Check what is in the zip file
assert(isfile(zipFile));
unzip(zipFile, testFolder);
tifFile = fullfile(testFolder,'99990001PAN_dem.tif');
Z = readgeoraster(tifFile);
assert(isequal(double(Z), elevationsInFeet));
rasterInformation = georasterinfo(tifFile);
assert(isempty(rasterInformation.MissingDataIndicator));
rmdir(testFolder,'s');

%% Check assertions for basic path operations and function testing
% Figures start with 2
fprintf(1,'Figure: 2XXXXXX: TEST mode cases\n');

%% TEST case: the fill value is named in the file, and the grid is unchanged
figNum = 20001;
titleString = sprintf('TEST case: the fill value is named in the file, and the grid is unchanged');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
zipFile = fullfile(testFolder,'99990001PAN_dem.zip');
elevationsInFeet = reshape(1:2500,50,50);
elevationsInFeet(10,20) = -9999;
fcn_DEMImport_fillSampleTile(zipFile, elevationsInFeet, MissingDataIndicator=-9999);
unzip(zipFile, testFolder);
tifFile = fullfile(testFolder,'99990001PAN_dem.tif');
Z = imread(tifFile); % not readgeoraster: that turns the named fill value into NaN
rasterInformation = georasterinfo(tifFile);
assert(isequal(double(Z), elevationsInFeet));
assert(isequal(double(rasterInformation.MissingDataIndicator), -9999));
rmdir(testFolder,'s');

%% TEST case: wrong limits can be written into the XML file
figNum = 20002;
titleString = sprintf('TEST case: wrong limits can be written into the XML file');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
zipFile = fullfile(testFolder,'99990001PAN_dem.zip');
wrongLimits = [41 41.03 -77.85 -77.81];
fcn_DEMImport_fillSampleTile(zipFile, 1000*ones(50,50), StatedLimits=wrongLimits);
unzip(zipFile, testFolder);
[statedLimits, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(fullfile(testFolder,'99990001PAN_dem.tif.xml'));
assert(all(abs(statedLimits - wrongLimits)<1e-8));
assert(isequal(limitsFt,[250000 260000 1940000 1950000])); % south north west east
rmdir(testFolder,'s');

%% TEST case: a wrong tile name is rejected
figNum = 20003;
titleString = sprintf('TEST case: a wrong tile name is rejected');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

caughtError = [];
try
    fcn_DEMImport_fillSampleTile(fullfile(tempname,'myTile.zip'), ones(5,5));
catch caughtError
end
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:badTileName'));

%% Fast Mode Tests
% Figures start with 8
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, FigNum=-1\n',figNum);

testFolder = tempname;
zipFile = fullfile(testFolder,'99990001PAS_dem.zip');
limitsLatLon = fcn_DEMImport_fillSampleTile(zipFile, ones(5,5), FigNum=-1);
assert(isequal(size(limitsLatLon),[1 4]));
assert(isfile(zipFile));
rmdir(testFolder,'s');

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %
end

%% Functions follow
% (none)
