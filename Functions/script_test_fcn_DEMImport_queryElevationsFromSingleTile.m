%% script_test_fcn_DEMImport_queryElevationsFromSingleTile
% Exercises the function: fcn_DEMImport_queryElevationsFromSingleTile

% REVISION HISTORY:
% 
% 2026_04_08 by Aneesh Batchu, abb6486@psu.edu
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Wrote this code originally
% 
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Cleaned up test scripts
% 
% 2026_04_16 by Aneesh Batchu, abb6486@psu.edu
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Added a test case to demonstrate EXTRAPOLATE query mode (20003)
% 
% 2026_04_17 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Fixed minor error in assertion so script would complete correctly
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Files are downloaded only if downloads are allowed, into this
%   %   % repo's LargeData folder
%   % * Added cases 20005 and 20006, with made-up tiles: no download needed
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_queryElevationsFromSingleTile
%   Real files are in the same folders as on the PASDA website
%   % * Case 20004, the real tile with wrong limits: its checks are on (W004)
%   % * Added cases 20007 and 20008 (B010, B012)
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

%% DEMO case: Query test track LL points for elevation using a single DEM tile using interpolate as queryMode

figNum = 10001;
titleString = sprintf('DEMO case: Query test track LL points for elevation using a single DEM tile using interpolate as queryMode');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); clf;

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip', fullfile(pwd,'LargeData'));

% LLA Data at the LTI test track (PennState)
LLAdata = 10^2*[ ...
    0.408623058681026  -0.778365273044571   3.324661031806739
    0.408625826820178  -0.778339477029224   3.331887887573579
    0.408642921349303  -0.778309797211076   3.342002831128628
    0.408652478825565  -0.778305407027021   3.352010458840883
    0.408658264449956  -0.778313133224125   3.362028990680672
    0.408657166946469  -0.778325351582776   3.371905482598103
    0.408655973552879  -0.778330780725765   3.371955903949584
    0.408651149227589  -0.778353022705807   3.361830705141319
    0.408648709961346  -0.778363176280454   3.351862416971704
    0.408642186189148  -0.778372341008792   3.341821632205509
    0.408635182471537  -0.778374202210605   3.331882742721607
    0.408625977026710  -0.778369593792802   3.322871838456281 ];

geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight; % Convert from ellipsoid height to sea level height
trueAltitude_InMeters = LLAdata(:,3) ;

% Full local zip file path (INPUT 1)
localZipFilePath = zipFile; 

% Query Latitudes and Longitudes (INPUT 2)
queryLatLon = LLAdata(:,1:2); 

% Query mode (INPUT 3)
queryMode = 'Interpolate'; 

% Call the function
[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), (figNum));

% Assertions

% Reference 
[limitsLatLon_ref, ~] = fcn_DEMImport_extractLimitsFromZipFile(localZipFilePath, -1);

% Size checks
assert(isequal(size(elevationsInMeters), [size(queryLatLon,1), 1]));
assert(isequal(size(insideTileFlag), [size(queryLatLon,1), 1]));
assert(isequal(size(limitsLatLon), size(limitsLatLon_ref)));

% Limits check
assert(max(abs(limitsLatLon(:)-limitsLatLon_ref(:))) < 1e-12, 'limitsLatLon does not match extracted reference limits.');

% Query points check
assert(all(insideTileFlag),'Expected all test-track query points to be inside the chosen DEM tile.');

difference_InMeters = elevationsInMeters - trueAltitude_InMeters;
assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure

end % Ends the part that needs real files

%% DEMO case: Query test track LL points for elevation using a single DEM tile using extrapolate as queryMode

figNum = 10002;
titleString = sprintf('DEMO case: Query test track LL points for elevation using a single DEM tile using extrapolate as queryMode');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); clf;

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip', fullfile(pwd,'LargeData'));

% LLA Data at the LTI test track (PennState)
LLAdata = 10^2*[ ...
    0.408623058681026  -0.778365273044571   3.324661031806739
    0.408625826820178  -0.778339477029224   3.331887887573579
    0.408642921349303  -0.778309797211076   3.342002831128628
    0.408652478825565  -0.778305407027021   3.352010458840883
    0.408658264449956  -0.778313133224125   3.362028990680672
    0.408657166946469  -0.778325351582776   3.371905482598103
    0.408655973552879  -0.778330780725765   3.371955903949584
    0.408651149227589  -0.778353022705807   3.361830705141319
    0.408648709961346  -0.778363176280454   3.351862416971704
    0.408642186189148  -0.778372341008792   3.341821632205509
    0.408635182471537  -0.778374202210605   3.331882742721607
    0.408625977026710  -0.778369593792802   3.322871838456281 ];

geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight; % Convert from ellipsoid height to sea level height
trueAltitude_InMeters = LLAdata(:,3) ;

% Full local zip file path (INPUT 1)
localZipFilePath = zipFile; 

% Query Latitudes and Longitudes (INPUT 2)
queryLatLon = LLAdata(:,1:2); 

% Query mode (INPUT 3)
queryMode = 'Extrapolate'; 

% Call the function
[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), (figNum));

% Assertions

% Reference 
[limitsLatLon_ref, ~] = fcn_DEMImport_extractLimitsFromZipFile(localZipFilePath, -1);

% Size checks
assert(isequal(size(elevationsInMeters), [size(queryLatLon,1), 1]));
assert(isequal(size(insideTileFlag), [size(queryLatLon,1), 1]));
assert(isequal(size(limitsLatLon), size(limitsLatLon_ref)));

% Limits check
assert(max(abs(limitsLatLon(:)-limitsLatLon_ref(:))) < 1e-12, 'limitsLatLon does not match extracted reference limits.');

% Query points check
assert(all(insideTileFlag),'Expected all test-track query points to be inside the chosen DEM tile.');

difference_InMeters = elevationsInMeters - trueAltitude_InMeters;
assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure

end % Ends the part that needs real files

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

%% TEST case: Multiple images exist in the file and their sizes are different
figNum = 20001;
titleString = sprintf('TEST case: Multiple images exist in the file and their sizes are different');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2008/10000000/17002190PAN_dem.zip'})
figure(figNum); clf;

localZipFilePath = fcn_DEMImport_ensureLocalZipFromPASDAPath('download\pamap\pamap_lidar\cycle1\DEM\North\2008\10000000\17002190PAN_dem.zip', fullfile(pwd,'LargeData'));

% Reference 
[limitsLatLon_ref, ~] = fcn_DEMImport_extractLimitsFromZipFile(localZipFilePath, -1);
meanLatLon = [mean(limitsLatLon_ref(1,1:2)) mean(limitsLatLon_ref(1,3:4))];

Nqueries = 100;
variationLL = 0.001;
rng(1); % For repeatability
queryLatLon = repmat(meanLatLon,Nqueries,1) + variationLL*randn(Nqueries,2);

% ONLY FOR TESTING FAIL CASE --> queryLatLon = [queryLatLon; meanLatLon+[1 1]; meanLatLon-[1 1]];

% Query mode 
queryMode = 'Interpolate';

[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), (figNum));

% Size checks
assert(isequal(size(elevationsInMeters), [size(queryLatLon,1), 1]));
assert(isequal(size(insideTileFlag), [size(queryLatLon,1), 1]));
assert(isequal(size(limitsLatLon), size(limitsLatLon_ref)));

% Limits check
assert(max(abs(limitsLatLon(:)-limitsLatLon_ref(:))) < 1e-12, 'limitsLatLon does not match extracted reference limits.');

% Query points check
assert(all(insideTileFlag),'Expected all test-track query points to be inside the chosen DEM tile.');

% difference_InMeters = elevationsInMeters - 129.6037;
% assert(all(abs(difference_InMeters) < 1.0,'all'));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure

end % Ends the part that needs real files

%% TEST case: Query tile with points near edges using INTERPOLATE (bug case)

figNum = 20002;
titleString = sprintf('TEST Case: Query tile with points near edges using INTERPOLATE (bug case)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); clf;

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip', fullfile(pwd,'LargeData'));

thisTileLimitsLatLon = [40.852772999999999  40.880246999999997 -77.853061999999994 -77.816872000000004];

% LLA Data at the LTI test track (PennState)
LLAdata = [ ...
    thisTileLimitsLatLon(1,1) thisTileLimitsLatLon(1,3);
    thisTileLimitsLatLon(1,1) thisTileLimitsLatLon(1,4);
    thisTileLimitsLatLon(1,2) thisTileLimitsLatLon(1,3);
    thisTileLimitsLatLon(1,2) thisTileLimitsLatLon(1,4);
    ];

% Full local zip file path (INPUT 1)
localZipFilePath = zipFile; 

% Query Latitudes and Longitudes (INPUT 2)
queryLatLon = LLAdata(:,1:2); 

% Query mode (INPUT 3)
queryMode = 'Interpolate';

% Call the function
[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), (figNum));

% Assertions

% Reference 
[limitsLatLon_ref, ~] = fcn_DEMImport_extractLimitsFromZipFile(localZipFilePath, -1);

% Size checks
assert(isequal(size(elevationsInMeters), [size(queryLatLon,1), 1]));
assert(isequal(size(insideTileFlag), [size(queryLatLon,1), 1]));
assert(isequal(size(limitsLatLon), size(limitsLatLon_ref)));

% Limits check
assert(max(abs(limitsLatLon(:)-limitsLatLon_ref(:))) < 1e-12, 'limitsLatLon does not match extracted reference limits.');

% Query points check
assert(all(isnan(elevationsInMeters)),'Expected altitudes of the queryPoints to be NaN');
assert(~all(insideTileFlag),'Expected some test-track query points to be OUTSIDE the chosen DEM tile.');


% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure

end % Ends the part that needs real files

%% TEST case: Query tile with points near edges using EXTRAPOLATE

figNum = 20003;
titleString = sprintf('TEST Case: Query tile with points near edges using EXTRAPOLATE');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); clf;

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip', fullfile(pwd,'LargeData'));

thisTileLimitsLatLon = [40.852772999999999  40.880246999999997 -77.853061999999994 -77.816872000000004];

% LLA Data at the LTI test track (PennState)
LLAdata = [ ...
    thisTileLimitsLatLon(1,1) thisTileLimitsLatLon(1,3);
    thisTileLimitsLatLon(1,1) thisTileLimitsLatLon(1,4);
    thisTileLimitsLatLon(1,2) thisTileLimitsLatLon(1,3);
    thisTileLimitsLatLon(1,2) thisTileLimitsLatLon(1,4);
    ];

% % Reference 
% [limitsLatLon_ref, ~] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, -2);
% 
% % LLA Data 
% LLAdata = [ ...
%     limitsLatLon_ref(1,1) limitsLatLon_ref(1,3);
%     limitsLatLon_ref(1,1) limitsLatLon_ref(1,4);
%     limitsLatLon_ref(1,2) limitsLatLon_ref(1,3);
%     limitsLatLon_ref(1,2) limitsLatLon_ref(1,4);
%     ];

% Full local zip file path (INPUT 1)
localZipFilePath = zipFile; 

% Query Latitudes and Longitudes (INPUT 2)
queryLatLon = LLAdata(:,1:2); 

% Query mode (INPUT 3)
queryMode = 'Extrapolate';

% Call the function
[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), (figNum));

% Assertions

% Reference 
[limitsLatLon_ref, ~] = fcn_DEMImport_extractLimitsFromZipFile(localZipFilePath, -1);

% Size checks
assert(isequal(size(elevationsInMeters), [size(queryLatLon,1), 1]));
assert(isequal(size(insideTileFlag), [size(queryLatLon,1), 1]));
assert(isequal(size(limitsLatLon), size(limitsLatLon_ref)));

% Limits check
assert(max(abs(limitsLatLon(:)-limitsLatLon_ref(:))) < 1e-12, 'limitsLatLon does not match extracted reference limits.');

% Query points check
assert(all(~isnan(elevationsInMeters)),'Expected all query points to be extrapolated');

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure

end % Ends the part that needs real files

%% TEST case: 32001260PAS_dem with bad data
figNum = 20004;
titleString = sprintf('TEST case: 32001260PAS_dem with bad data');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/South/2006/30000000/32001260PAS_dem.zip'})
figure(figNum); clf;

localZipFilePath = fcn_DEMImport_ensureLocalZipFromPASDAPath('download\pamap\pamap_lidar\cycle1\DEM\South\2006\30000000\32001260PAS_dem.zip', fullfile(pwd,'LargeData'));

% Reference 
[limitsLatLon_ref, ~] = fcn_DEMImport_extractLimitsFromZipFile(localZipFilePath, -1);
limitsLatLon_ref(1,1:2)= [40.156390500000001  40.184612999999999];
meanLatLon = [mean(limitsLatLon_ref(1,1:2)) mean(limitsLatLon_ref(1,3:4))];
meanLatLon(1,1) = 40.172;

Nqueries = 100;
variationLL = 0.01;
rng(1); % For repeatability
queryLatLon = repmat(meanLatLon,Nqueries,1) + variationLL*randn(Nqueries,2);

% ONLY FOR TESTING FAIL CASE --> queryLatLon = [queryLatLon; meanLatLon+[1 1]; meanLatLon-[1 1]];

% Query mode 
queryMode = 'Extrapolate';

[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), (figNum));

% Size checks
assert(isequal(size(elevationsInMeters), [size(queryLatLon,1), 1]));
assert(isequal(size(insideTileFlag), [size(queryLatLon,1), 1]));
assert(isequal(size(limitsLatLon), size(limitsLatLon_ref)));

% Limits check: the latitudes stated in the tile's file are wrong. The ones used
% must be those of the grid, which were worked out by hand in April 2026
assert(max(abs(limitsLatLon(1:2)-limitsLatLon_ref(1:2))) < 1e-4, 'limitsLatLon does not match the limits worked out by hand.');
assert(max(abs(limitsLatLon(3:4)-limitsLatLon_ref(3:4))) < 0.002);

% Query points check: points within these limits, and only those, are inside,
% and have an elevation that is possible in western Pennsylvania
flagShouldBeInside = queryLatLon(:,1)>=limitsLatLon(1) & queryLatLon(:,1)<=limitsLatLon(2) & queryLatLon(:,2)>=limitsLatLon(3) & queryLatLon(:,2)<=limitsLatLon(4);
assert(isequal(insideTileFlag,flagShouldBeInside));
assert(sum(insideTileFlag) > 50);
assert(all(elevationsInMeters(insideTileFlag) > 200 & elevationsInMeters(insideTileFlag) < 500));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure

end % Ends the part that needs real files

%% TEST case: made-up tile whose XML file states wrong limits
figNum = 20005;
titleString = sprintf('TEST case: made-up tile whose XML file states wrong limits');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
localZipFilePath = fullfile(testFolder,'99990001PAN_dem.zip');
wrongLimits = [41.00 41.03 -77.853 -77.817]; % latitudes are of another place
trueLimits = fcn_DEMImport_fillSampleTile(localZipFilePath, 1000*ones(50,50), StatedLimits=wrongLimits);
insidePoint = [mean(trueLimits(1:2)) mean(trueLimits(3:4))];
outsidePoint = [41.015 insidePoint(2)]; % inside the wrong limits only
queryLatLon = [insidePoint; outsidePoint];

lastwarn('');
[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, 'extrapolate', (-1));
[~, warningID] = lastwarn;
rmdir(testFolder,'s');

assert(strcmp(warningID,'DEMImport:wrongTileLimits'));
assert(max(abs(limitsLatLon - trueLimits)) < 1e-6);
assert(isequal(insideTileFlag,[true; false]));
assert(abs(elevationsInMeters(1) - 1000/3.2808398950131) < 1e-3);

%% TEST case: made-up tile with cells without data
figNum = 20006;
titleString = sprintf('TEST case: made-up tile with cells without data');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The west half has data, the east half holds the fill value. Try a fill value
% named in the file, and the usual one of PASDA without a name in the file.
for ith_case = 1:2
    testFolder = tempname;
    localZipFilePath = fullfile(testFolder,'99990001PAN_dem.zip');
    elevationsInFeet = 1000*ones(50,50);
    if ith_case==1
        elevationsInFeet(:,26:50) = -9999;
        trueLimits = fcn_DEMImport_fillSampleTile(localZipFilePath, elevationsInFeet, MissingDataIndicator=-9999);
    else
        elevationsInFeet(:,26:50) = -realmax('single');
        trueLimits = fcn_DEMImport_fillSampleTile(localZipFilePath, elevationsInFeet);
    end
    midLatitude = mean(trueLimits(1:2));
    lonWidth = diff(trueLimits(3:4));
    queryLatLon = [midLatitude trueLimits(3)+0.25*lonWidth; midLatitude trueLimits(3)+0.75*lonWidth];

    for queryMode = ["interpolate","extrapolate"]
        [elevationsInMeters, insideTileFlag] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, char(queryMode), (-1));
        assert(all(insideTileFlag));
        assert(abs(elevationsInMeters(1) - 1000/3.2808398950131) < 1e-3);
        assert(isnan(elevationsInMeters(2)));
    end
    rmdir(testFolder,'s');
end


%% TEST case: the plot shows each queried point, at its elevation
figNum = 20007;
titleString = sprintf('TEST case: the plot shows each queried point, at its elevation');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
localZipFilePath = fullfile(testFolder,'99990001PAN_dem.zip');
trueLimits = fcn_DEMImport_fillSampleTile(localZipFilePath, repmat(linspace(1000,1100,200),200,1));
queryLatLon = [mean(trueLimits(1:2)) mean(trueLimits(3:4)); mean(trueLimits(1:2)) mean(trueLimits(3:4))+0.001];
elevationsInMeters = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, 'interpolate', (figNum));
rmdir(testFolder,'s');

figHandle = findall(groot,'Type','figure','Number',figNum);
pointsHandle = findobj(figHandle,'Type','line');
surfaceHandle = findobj(figHandle,'Type','surface');
assert(isscalar(pointsHandle) && isscalar(surfaceHandle));
assert(max(abs(pointsHandle.ZData(:) - elevationsInMeters)) < 1e-9); % elevations, not heights above the base station
assert(surfaceHandle.FaceAlpha < 1); % a point behind a hill can still be seen

%% TEST case: an empty zip file is named in the error
figNum = 20008;
titleString = sprintf('TEST case: an empty zip file is named in the error');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
mkdir(testFolder);
localZipFilePath = fullfile(testFolder,'99990001PAN_dem.zip');
fclose(fopen(localZipFilePath,'w'));
caughtError = [];
try
    fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, [40.86 -77.83], 'interpolate', (-1));
catch caughtError
end
rmdir(testFolder,'s');
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:noGridInZip'));
assert(contains(caughtError.message,localZipFilePath));


%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

localRootFolder = tempname;
zipPaths = {'\download\A\DEM\North\99990001PAN_dem.zip'; '\download\B\DEM\North\99990002PAN_dem.zip'};
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(50,50));
fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{2}), 2000*ones(50,50));
queryLatLon = [mean(limits(1:2)) mean(limits(3:4))];
zipFile = fullfile(localRootFolder,zipPaths{1});
pointsInAndOut = [queryLatLon; limits(1)-0.0005 queryLatLon(2)];
oldForm = cell(1,4);
newForm = cell(1,4);
[oldForm{:}] = fcn_DEMImport_queryElevationsFromSingleTile(zipFile, pointsInAndOut, ('extrapolate'), (-1));
[newForm{:}] = fcn_DEMImport_queryElevationsFromSingleTile(zipFile, pointsInAndOut, QueryMode='extrapolate', FigNum=-1);
assert(isequaln(newForm,oldForm));
% A misspelled name is noticed
caughtError = [];
try
    fcn_DEMImport_queryElevationsFromSingleTile(zipFile, pointsInAndOut, QuryMode='extrapolate');
catch caughtError
end
assert(strcmp(caughtError.identifier,'DEMImport:unknownInputName'));
rmdir(localRootFolder,'s');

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

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip', fullfile(pwd,'LargeData'));

% LLA Data at the LTI test track (PennState)
LLAdata = 10^2*[ ...
    0.408623058681026  -0.778365273044571   3.324661031806739
    0.408625826820178  -0.778339477029224   3.331887887573579
    0.408642921349303  -0.778309797211076   3.342002831128628
    0.408652478825565  -0.778305407027021   3.352010458840883
    0.408658264449956  -0.778313133224125   3.362028990680672
    0.408657166946469  -0.778325351582776   3.371905482598103
    0.408655973552879  -0.778330780725765   3.371955903949584
    0.408651149227589  -0.778353022705807   3.361830705141319
    0.408648709961346  -0.778363176280454   3.351862416971704
    0.408642186189148  -0.778372341008792   3.341821632205509
    0.408635182471537  -0.778374202210605   3.331882742721607
    0.408625977026710  -0.778369593792802   3.322871838456281 ];

geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight; % Convert from ellipsoid height to sea level height
trueAltitude_InMeters = LLAdata(:,3) ;

% Full local zip file path (INPUT 1)
localZipFilePath = zipFile; 

% Query Latitudes and Longitudes (INPUT 2)
queryLatLon = LLAdata(:,1:2); 

% Query mode (INPUT 3)
queryMode = 'interpolate';

% Call the function
[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), ([]));

% Assertions

% Reference 
[limitsLatLon_ref, ~] = fcn_DEMImport_extractLimitsFromZipFile(localZipFilePath, -1);

% Size checks
assert(isequal(size(elevationsInMeters), [size(queryLatLon,1), 1]));
assert(isequal(size(insideTileFlag), [size(queryLatLon,1), 1]));
assert(isequal(size(limitsLatLon), size(limitsLatLon_ref)));

% Limits check
assert(max(abs(limitsLatLon(:)-limitsLatLon_ref(:))) < 1e-12, 'limitsLatLon does not match extracted reference limits.');

% Query points check
assert(all(insideTileFlag),'Expected all test-track query points to be inside the chosen DEM tile.');

difference_InMeters = elevationsInMeters - trueAltitude_InMeters;
assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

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

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip', fullfile(pwd,'LargeData'));

% LLA Data at the LTI test track (PennState)
LLAdata = 10^2*[ ...
    0.408623058681026  -0.778365273044571   3.324661031806739
    0.408625826820178  -0.778339477029224   3.331887887573579
    0.408642921349303  -0.778309797211076   3.342002831128628
    0.408652478825565  -0.778305407027021   3.352010458840883
    0.408658264449956  -0.778313133224125   3.362028990680672
    0.408657166946469  -0.778325351582776   3.371905482598103
    0.408655973552879  -0.778330780725765   3.371955903949584
    0.408651149227589  -0.778353022705807   3.361830705141319
    0.408648709961346  -0.778363176280454   3.351862416971704
    0.408642186189148  -0.778372341008792   3.341821632205509
    0.408635182471537  -0.778374202210605   3.331882742721607
    0.408625977026710  -0.778369593792802   3.322871838456281 ];

geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight; % Convert from ellipsoid height to sea level height
trueAltitude_InMeters = LLAdata(:,3) ;

% Full local zip file path (INPUT 1)
localZipFilePath = zipFile; 

% Query Latitudes and Longitudes (INPUT 2)
queryLatLon = LLAdata(:,1:2); 

% Query mode (INPUT 3)
queryMode = 'interpolate';

% Call the function
[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), (-1));

% Assertions

% Reference 
[limitsLatLon_ref, ~] = fcn_DEMImport_extractLimitsFromZipFile(localZipFilePath, -1);

% Size checks
assert(isequal(size(elevationsInMeters), [size(queryLatLon,1), 1]));
assert(isequal(size(insideTileFlag), [size(queryLatLon,1), 1]));
assert(isequal(size(limitsLatLon), size(limitsLatLon_ref)));

% Limits check
assert(max(abs(limitsLatLon(:)-limitsLatLon_ref(:))) < 1e-12, 'limitsLatLon does not match extracted reference limits.');

% Query points check
assert(all(insideTileFlag),'Expected all test-track query points to be inside the chosen DEM tile.');

difference_InMeters = elevationsInMeters - trueAltitude_InMeters;
assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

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

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip', fullfile(pwd,'LargeData'));

% LLA Data at the LTI test track (PennState)
LLAdata = 10^2*[ ...
    0.408623058681026  -0.778365273044571   3.324661031806739
    0.408625826820178  -0.778339477029224   3.331887887573579
    0.408642921349303  -0.778309797211076   3.342002831128628
    0.408652478825565  -0.778305407027021   3.352010458840883
    0.408658264449956  -0.778313133224125   3.362028990680672
    0.408657166946469  -0.778325351582776   3.371905482598103
    0.408655973552879  -0.778330780725765   3.371955903949584
    0.408651149227589  -0.778353022705807   3.361830705141319
    0.408648709961346  -0.778363176280454   3.351862416971704
    0.408642186189148  -0.778372341008792   3.341821632205509
    0.408635182471537  -0.778374202210605   3.331882742721607
    0.408625977026710  -0.778369593792802   3.322871838456281 ];

LLdata = LLAdata(:,1:2);
geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight; % Convert from ellipsoid height to sea level height
trueAltitude_InMeters = LLAdata(:,3) ;

% Full local zip file path (INPUT 1)
localZipFilePath = zipFile; 

% Query Latitudes and Longitudes (INPUT 2)
queryLatLon = LLAdata(:,1:2); 

% Query mode (INPUT 3)
queryMode = 'interpolate';

Niterations = 1;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations

	% Call the function
	[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), ([]));

end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations

	% Call the function
	[elevationsInMeters, insideTileFlag, limitsLatLon] = fcn_DEMImport_queryElevationsFromSingleTile(localZipFilePath, queryLatLon, (queryMode), (-1));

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
    if isempty(fcn_DEMImport_findLocalFile(neededFiles{ith_file}, [], FigNum=-1))
        fprintf(1,'SKIPPED: this case needs %s, which is not on this computer (see Documents/Documentation_DEMImport_testFiles.md)\n', neededFiles{ith_file});
        flagAllHere = false;
        return;
    end
end
end % Ends fcn_INTERNAL_filesAreHere
