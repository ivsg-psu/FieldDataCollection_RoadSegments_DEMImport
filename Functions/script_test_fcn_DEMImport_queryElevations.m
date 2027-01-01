% script_test_fcn_DEMImport_queryElevations
% tests fcn_DEMImport_queryElevations.m

% REVISION HISTORY:
%
% 2026_04_13 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_queryElevations
%   % * Wrote the code originally
% 
% 2026_04_13 by Aneesh Batchu, abb6486@psu.edu
% - In script_test_fcn_DEMImport_queryElevations
%   % * Added a some DEMO and TEST cases
%
% 2026_04_15 by Sean Brennan, sbrennan@psu.edu
%  - In script_test_fcn_DEMImport_queryElevations
%    % * Added a test case to specify localRootFolder
%
% 2026_04_20 by Sean Brennan, sbrennan@psu.edu
%  - In script_test_fcn_DEMImport_queryElevations
%    % * Fixed bug with variable loading not working
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_queryElevations
%   % * Added cases 20004 and 20005, with made-up tiles: no download needed
%   % * Tiles are looked for in this repo's LargeData folder
%   % * Case 10005 is skipped if its file is not here
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_queryElevations
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_queryElevations
%   % * With a figure number, the points must be drawn; the checks expected no
%   %   % plot, which was the bug (B003)
%   % * Cases that need real PASDA files are skipped, and say so, if the files
%   %   % are not on this computer (Sean, 2027-01-01)
%   % * A case for both forms of the optional inputs (Q026)
%   % * Cases that check that old code warns, and that README.md describes
%   %   % every function

% TO-DO:
%
% 2026_04_13 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)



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

%% DEMO case: show query using test track data
figNum = 10001;
titleString = sprintf('DEMO case: show query using test track data');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); close(figNum);

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {...
    'FtLimits',...
    'LatLonLimits',...
    'zipPaths'...
    };


for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end

%%%%%%%%%%%%%
% Define query. In this case, using LTI test-track points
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

queryLatLon = LLAdata(:,1:2);
requiredStrings = [];
mergeMethod = [];
localRootFolder = [];


[queriedElevationsInMeters] = ...
	fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
(requiredStrings), (mergeMethod), (localRootFolder), (figNum));


sgtitle(titleString, 'Interpreter','none');


% Check variable types
assert(isnumeric(queriedElevationsInMeters));

% % Check variable sizes
% assert(isequal(size(queriedElevationsInMeters),size(trueAltitude_InMeters)));
% 
% % Check variable values
% 
% % Geoid-corrected truth values for comparison
% geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
% LLAdata(:,3) = LLAdata(:,3) - geoidHeight;
% trueAltitude_InMeters = LLAdata(:,3);
% 
% % Difference in meters
% difference_InMeters = queriedElevationsInMeters - trueAltitude_InMeters;
% 
% assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

% Make sure the points are drawn on a map, in this case's own figure
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','scatter')));

end % Ends the part that needs real files

%% DEMO case: show query using test track data, using local zip folders
figNum = 10002;
titleString = sprintf('DEMO case: show query using test track data, using local zip folders');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); close(figNum);

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {'FtLimits', 'LatLonLimits', 'zipPaths'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end

%%%%%%%%%%%%%
% Define query. In this case, using LTI test-track points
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

queryLatLon = LLAdata(:,1:2);
requiredStrings = [];
mergeMethod = [];

% This folder is where the PASDA zip files will be stored locally
localRootFolder = fullfile(pwd,'LargeData');



[queriedElevationsInMeters] = ...
	fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
(requiredStrings), (mergeMethod), (localRootFolder), (figNum));


sgtitle(titleString, 'Interpreter','none');


% Geoid-corrected truth values for comparison
geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight;
trueAltitude_InMeters = LLAdata(:,3);

% Difference in meters
difference_InMeters = queriedElevationsInMeters - trueAltitude_InMeters;


% Check variable types
assert(isnumeric(queriedElevationsInMeters));

% Check variable sizes
assert(isequal(size(queriedElevationsInMeters),size(trueAltitude_InMeters)));

% Check variable values
assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

% Make sure the points are drawn on a map, in this case's own figure
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','scatter')));

end % Ends the part that needs real files

%% DEMO case: show query using test track data, using local zip folders and multiple returns
figNum = 10003;
titleString = sprintf('DEMO case: show query using test track data, using local zip folders and multiple returns');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); close(figNum);

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {'FtLimits', 'LatLonLimits', 'zipPaths'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end

%%%%%%%%%%%%%
% Define query. In this case, using LTI test-track points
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

queryLatLon = LLAdata(:,1:2);
requiredStrings = {'\DEM\', '\North\ or \South\'};
% requiredStrings = {'DEM'};
mergeMethod = 'mean';

% This folder is where the PASDA zip files will be stored locally
localRootFolder = fullfile(pwd,'LargeData');

[queriedElevationsInMeters] = ...
	fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
(requiredStrings), (mergeMethod), (localRootFolder), (figNum));


sgtitle(titleString, 'Interpreter','none');


% Geoid-corrected truth values for comparison
geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight;
trueAltitude_InMeters = LLAdata(:,3);

% Difference in meters
difference_InMeters = queriedElevationsInMeters - trueAltitude_InMeters;


% Check variable types
assert(isnumeric(queriedElevationsInMeters));

% Check variable sizes
assert(isequal(size(queriedElevationsInMeters),size(trueAltitude_InMeters)));

% Check variable values
assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

% Make sure the points are drawn on a map, in this case's own figure
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','scatter')));

end % Ends the part that needs real files

%% DEMO case: show query using PennDOT segment data
figNum = 10004;
titleString = sprintf('DEMO case: show query using PennDOT segment data');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {'FtLimits', 'LatLonLimits', 'zipPaths'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end


%%%%%%%%%%%%%
% Define query. In this case, using PennDOT points

flag_loadDataFilesWhenPossible = 1;

% Load the PennDOT LL data
PreviousDataFileName = 'PennDOT_LLcoordinates';
PreviouseDataFilePath = fullfile(pwd,'Data',cat(2,PreviousDataFileName,'.mat'));

matlabFileObject = matfile(PreviouseDataFilePath);
vars = who(matlabFileObject);
expectedVariables = {'PennDOT_LLSegments_cellArray', 'PennDOT_LLSegments_matrix', 'usableTableRows'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end

% The following does not check variables but is more clear (does same thing as above for loop)
if 1==0
    if flag_loadDataFilesWhenPossible && exist(PreviouseDataFilePath,'file')
    	load(PreviouseDataFilePath,'PennDOT_LLSegments_cellArray');
    else
    	error('Unable to load file: \n\t%s\nNeed to obtain this from the PennDOTSHP repo!',PreviouseDataFilePath);
    end
end

allPennDOTPoints = vertcat(PennDOT_LLSegments_cellArray{:});


queryLatLon = allPennDOTPoints(:,1:2);
requiredStrings = {'\DEM\', '\North\ or \South\'};
% requiredStrings = {'DEM'};
mergeMethod = 'mean';

% This folder is where the PASDA zip files will be stored locally
localRootFolder = fullfile(pwd,'LargeData');

warning('backtrace','on');
warning('The following command may take a LONG time (hours). The user must uncomment to continue');
if 1==0
    % Run query
    [queriedElevationsInMeters] = ...
        fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
        (requiredStrings), (mergeMethod), (localRootFolder), (figNum));

    sgtitle(titleString, 'Interpreter','none');

    % Check variable types
    assert(isnumeric(queriedElevationsInMeters));

    % Check variable sizes
    assert(isequal(size(queriedElevationsInMeters,1),size(queryLatLon(:,1),1)));

    % Make sure plot did NOT open up
    figHandles = get(groot, 'Children');
    assert(~any(figHandles==figNum));

    %%%%%%%%%%%%%%%%%%%
    % Save results

    % Save the matrix version
    Npoints = size(PennDOT_LLSegments_matrix,1);
    PennDOT_LLASegments_matrix = ...
        [PennDOT_LLSegments_matrix(:,1:2) nan(Npoints,1) PennDOT_LLSegments_matrix(:,3)];

    validPoints = ~isnan(PennDOT_LLSegments_matrix(:,1));
    PennDOT_LLASegments_matrix(validPoints,3) = queriedElevationsInMeters;

    % Save the cell array version
    indicies_cell_array = fcn_DebugTools_breakArrayByNans(PennDOT_LLASegments_matrix,-1);
    NcellArrays = size(indicies_cell_array,2);
    PennDOT_LLASegments_cellArray = cell(NcellArrays,1);
    for ith_cell = 1:NcellArrays
        PennDOT_LLASegments_cellArray{ith_cell} = ...
            PennDOT_LLASegments_matrix(indicies_cell_array{ith_cell}, :);
    end

    NewDataFileName = 'PennDOT_LLAcoordinates';
    NewDataFilePath = fullfile(pwd,'Data',cat(2,NewDataFileName,'.mat'));

    % Save file
    save(NewDataFilePath,'PennDOT_LLASegments_cellArray', 'PennDOT_LLASegments_matrix', 'usableTableRows');
end

%% Query using PennDOT subsegment data
figNum = 10005;
titleString = sprintf('DEMO case: show query using PennDOT subsegment data');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {'FtLimits', 'LatLonLimits', 'zipPaths'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end


%%%%%%%%%%%%%
% Define query. In this case, using PennDOT subsegments

flag_loadDataFilesWhenPossible = 1;

% Load the PennDOT LL data
PreviousDataFileName = 'PennDOT_Subsegments_ECEF';
PreviouseDataFilePath = fullfile(pwd,'LargeData',cat(2,PreviousDataFileName,'.mat'));

if isfile(PreviouseDataFilePath)
    matlabFileObject = matfile(PreviouseDataFilePath);
    vars = who(matlabFileObject);
    expectedVariables = {...
        'PennDOT_XYZSegments_cellArray', ...
        'PennDOT_XYZsubSegments_cellArray', ...
        'PennDOT_LLSegments_cellArray', ...
        'PennDOT_LLsubSegments_cellArray'};
else
    fprintf(1,'SKIPPED: this case needs a file from the PennDOTSHP repo: %s\n', PreviouseDataFilePath);
    expectedVariables = {};
end

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end


if 1==0
    if flag_loadDataFilesWhenPossible && exist(PreviouseDataFilePath,'file')
    	load(PreviouseDataFilePath,'PennDOT_LLsubSegments_cellArray');
    else
    	error('Unable to load file: \n\t%s\nNeed to obtain this from the PennDOTSHP repo!',PreviouseDataFilePath);
    end
end

%%%%%
%  Extract elevation?

warning('backtrace','on');
warning('The following code can take a LONG time to run (1 hour or more). User must manually uncomment to continue.')

if 1==0
    % Define variables used within the loop
    requiredStrings = {'\DEM\', '\North\ or \South\'};
    % requiredStrings = {'DEM'};
    mergeMethod = 'mean';

    % This folder is where the PASDA zip files will be stored locally
    localRootFolder = fullfile(pwd,'LargeData');

    % Initialize output cell array
    PennDOT_LLAsubSegments_cellArray = PennDOT_LLsubSegments_cellArray;
    Nsegments = size(PennDOT_LLsubSegments_cellArray,1);

    % Loop through subsegments filling in height
    for ith_cell = 1:Nsegments
        fprintf(1,'Checking segment %.0f of %.0f\n',ith_cell,Nsegments);
        thisMatrix = PennDOT_LLsubSegments_cellArray{ith_cell,1};

        if 1==0
            debug_figNum = 11122;
            figure(debug_figNum); 
            clf;

            originalPennDOTData = PennDOT_LLSegments_cellArray{ith_cell};
            geoplot(originalPennDOTData(:,1),originalPennDOTData(:,2),'LineWidth',5, 'MarkerSize',30);
            hold on;
            geoplot(thisMatrix(:,1),thisMatrix(:,2),'.','MarkerSize',10);
            geobasemap('satellite');
            title('LL data from PennDOT segments and subsegments')
            drawnow
        end


        [queriedElevationsInMeters] = ...
        	fcn_DEMImport_queryElevations(thisMatrix(:,1:2), LatLonLimits, zipPaths,...
            (requiredStrings), (mergeMethod), (localRootFolder), (figNum));

        newMatrix = [thisMatrix(:,1:2) queriedElevationsInMeters thisMatrix(:,3:end)];
        PennDOT_LLAsubSegments_cellArray{ith_cell,1} = newMatrix;

    end

    %%%%%%%%%%%%%%%%%%%
    % Save results
    PennDOT_LLAsubSegments_matrix = fcn_DebugTools_stackCellArrayIntoMatrix(PennDOT_LLAsubSegments_cellArray,-1);

    NewDataFileName = 'PennDOT_LLAsubSegment_coordinates';
    NewDataFilePath = fullfile(pwd,'LargeData',cat(2,NewDataFileName,'.mat'));

    % Save file
    save(NewDataFilePath,'PennDOT_LLAsubSegments_cellArray', 'PennDOT_LLAsubSegments_matrix','PennDOT_LLASegments_cellArray', 'PennDOT_LLASegments_matrix');
end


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

%% TEST case: show query using PennDOT data
figNum = 20001;
titleString = sprintf('TEST case: show query using PennDOT data');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/South/2007/30000000/33002190PAS_dem.zip', ...
        'download/pamap/pamap_lidar/cycle1/DEM/South/2008/10000000/19002500PAS_dem.zip', ...
        'download/pamap/pamap_lidar/cycle1/DEM/South/2008/10000000/19002510PAS_dem.zip', ...
        'download/pamap/pamap_lidar/cycle1/DEM/South/2008/20000000/23002570PAS_dem.zip', ...
        'download/pamap/pamap_lidar/cycle1/DEM/South/2008/20000000/28002360PAS_dem.zip', ...
        'download/pamap/pamap_lidar/cycle1/DEM/South/2008/30000000/31002740PAS_dem.zip', ...
        'download/pamap/pamap_lidar/cycle1/DEM/South/2008/30000000/32002260PAS_dem.zip', ...
        'download/pamap/pamap_lidar/cycle1/DEM/South/2008/30000000/33002190PAS_dem.zip', ...
        'download/pamap/pamap_lidar/cycle1/DEM/South/2008/30000000/38002460PAS_dem.zip', ...
        'download/pamap/pamap_lidar/cycle1/DEM/South/2008/30000000/38002470PAS_dem.zip'})
figure(figNum); close(figNum);

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {'FtLimits', 'LatLonLimits', 'zipPaths'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end


%%%%%%%%%%%%%
% Load PennDOT data
PennDOT_LLCoordinatesFile = fullfile(pwd,'Data','PennDOT_LLcoordinates.mat');

matlabFileObject = matfile(PennDOT_LLCoordinatesFile);
vars = who(matlabFileObject);
expectedVariables = {'PennDOT_LLSegments_cellArray', 'PennDOT_LLSegments_matrix', 'usableTableRows'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end

%%%%%%%%%%%%%
% Define query. In this case, using first 8 segments of PennDOT points
% Around 100 points, including NaNs 
LLdata = PennDOT_LLSegments_matrix(1:108,1:2);

queryLatLon = LLdata(:,1:2);
requiredStrings = [];
mergeMethod = [];
localRootFolder = []; 


[queriedElevationsInMeters] = ...
	fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
(requiredStrings), (mergeMethod), (localRootFolder), (figNum));


% Check variable types
assert(isnumeric(queriedElevationsInMeters));

% Check variable sizes
assert(isequal(size(queriedElevationsInMeters),size(LLdata(:,1))));

% Make sure the points are drawn on a map, in this case's own figure
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','scatter')));

end % Ends the part that needs real files

%% TEST case: Test with points on edge of tile (throws bugs)
figNum = 20003;
titleString = sprintf('TEST case: Test with points on edge of tile (throws bugs)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip'})
figure(figNum); close(figNum);

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {'FtLimits', 'LatLonLimits', 'zipPaths'};

for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end

%%%%%%%%%%%%%
% Define query. In this case, using LTI test-track points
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

queryLatLon = LLAdata(:,1:2);
requiredStrings = [];
mergeMethod = [];

% This folder is where the PASDA zip files will be stored locally
localRootFolder = fullfile(pwd,'LargeData');



[queriedElevationsInMeters] = ...
	fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
(requiredStrings), (mergeMethod), (localRootFolder), (figNum));


sgtitle(titleString, 'Interpreter','none');


% Geoid-corrected truth values for comparison
geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
LLAdata(:,3) = LLAdata(:,3) - geoidHeight;
trueAltitude_InMeters = LLAdata(:,3);

% Difference in meters
difference_InMeters = queriedElevationsInMeters - trueAltitude_InMeters;


% Check variable types
assert(isnumeric(queriedElevationsInMeters));

% Check variable sizes
assert(isequal(size(queriedElevationsInMeters),size(trueAltitude_InMeters)));

% Check variable values
assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

% Make sure the points are drawn on a map, in this case's own figure
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','scatter')));

end % Ends the part that needs real files

%% TEST case: optional inputs work in every mode, with two made-up tiles
figNum = 20004;
titleString = sprintf('TEST case: optional inputs work in every mode, with two made-up tiles');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% Two tiles over the same place, 1000 and 2000 feet high, in a folder that is
% not the default one
localRootFolder = tempname;
zipPaths = {'\download\A\DEM\North\99990001PAN_dem.zip'; '\download\B\DEM\North\99990002PAN_dem.zip'};
trueLimits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(50,50));
fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{2}), 2000*ones(50,50));
LatLonLimits = [trueLimits; trueLimits];
queryLatLon = [mean(trueLimits(1:2)) mean(trueLimits(3:4))];
metersPerFoot = 1/3.2808398950131;

% Same answers in normal mode ([]) and in fast mode (-1)
for thisFigNum = {[], -1}
    firstElevation = fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths, [], 'first', localRootFolder, thisFigNum{1});
    meanElevation = fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths, [], 'mean', localRootFolder, thisFigNum{1});
    assert(abs(firstElevation - 1000*metersPerFoot) < 1e-3);
    assert(abs(meanElevation - 1500*metersPerFoot) < 1e-3);
end

% Every number of inputs works. With 3 to 5 inputs the tiles are looked for in
% the default folder, where they are not: the function must say so.
oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','0');
allInputs = {queryLatLon, LatLonLimits, zipPaths, {'\DEM\'}, 'mean', localRootFolder};
errorIDs = strings(1,6);
for Ninputs = 3:6
    try
        meanElevation = fcn_DEMImport_queryElevations(allInputs{1:Ninputs});
    catch ME
        errorIDs(Ninputs) = ME.identifier;
    end
end
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);
rmdir(localRootFolder,'s');
assert(all(errorIDs(3:5)=="DEMImport:downloadNotAllowed"));
assert(errorIDs(6)=="");
assert(abs(meanElevation - 1500*metersPerFoot) < 1e-3);

%% TEST case: a point without elevation gives NaN and a warning
figNum = 20005;
titleString = sprintf('TEST case: a point without elevation gives NaN and a warning');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

localRootFolder = tempname;
zipPaths = {'\download\A\DEM\North\99990001PAN_dem.zip'};
trueLimits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(50,50));
insidePoint = [mean(trueLimits(1:2)) mean(trueLimits(3:4))];

% A point in the tile, a separator between segments, a point outside
queryLatLon = [insidePoint; nan nan; insidePoint + [1 0]];
lastwarn('');
elevations = fcn_DEMImport_queryElevations(queryLatLon, trueLimits, zipPaths, [], [], localRootFolder, -1);
[~, warningID] = lastwarn;
assert(isequal(isnan(elevations),[false; true; true]));
assert(strcmp(warningID,'DEMImport:pointsWithoutElevation'));

% All points far from every tile: NaN too, and no error
elevations = fcn_DEMImport_queryElevations(insidePoint + [5 0; 5 0.1], trueLimits, zipPaths, [], [], localRootFolder, -1);
assert(isequal(size(elevations),[2 1]));
assert(all(isnan(elevations)));

% No warning when only the separator has no elevation
lastwarn('');
fcn_DEMImport_queryElevations(queryLatLon(1:2,:), trueLimits, zipPaths, [], [], localRootFolder, -1);
[~, warningID] = lastwarn;
rmdir(localRootFolder,'s');
assert(isempty(warningID));

%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

localRootFolder = tempname;
zipPaths = {'\download\A\DEM\North\99990001PAN_dem.zip'; '\download\B\DEM\North\99990002PAN_dem.zip'};
limits = fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{1}), 1000*ones(50,50));
fcn_DEMImport_fillSampleTile(fullfile(localRootFolder,zipPaths{2}), 2000*ones(50,50));
queryLatLon = [mean(limits(1:2)) mean(limits(3:4))];
LatLonLimits = [limits; limits];
oldForm = cell(1,4);
newForm = cell(1,4);
[oldForm{:}] = fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths, {'\DEM\'}, ('mean'), (localRootFolder), (-1));
[newForm{:}] = fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths, FigNum=-1, LocalRootFolder=localRootFolder, MergeMethod='mean', RequiredStrings={'\DEM\'});
assert(isequaln(newForm,oldForm));
assert(abs(newForm{1} - 1500/3.2808398950131) < 1e-3);
% A misspelled name is noticed
caughtError = [];
try
    fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths, MergMethod='mean');
catch caughtError
end
assert(strcmp(caughtError.identifier,'DEMImport:unknownInputName'));
rmdir(localRootFolder,'s');

%% TEST case: old code in Functions/DEPRECATED warns, and downloads nothing unasked
figNum = 20091;
titleString = sprintf('TEST case: old code in Functions/DEPRECATED warns');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

functionsFolder = fileparts(which('fcn_DEMImport_queryElevations'));
deprecatedFolder = fullfile(functionsFolder,'DEPRECATED');
oldFiles = dir(fullfile(deprecatedFolder,'*.m'));
assert(~isempty(oldFiles));
for ith_file = 1:length(oldFiles)
    fileText = fileread(fullfile(deprecatedFolder,oldFiles(ith_file).name));
    assert(contains(fileText,'warning(''DEMImport:deprecated''')); % each old file has the warning
end

% The two old importers stop before they do anything, unless downloads are allowed
oldPath = addpath(deprecatedFolder);
oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','0');
caughtErrors = cell(1,2);
warningIDs = cell(1,2);
oldImporters = {@fcn_DEMImport_ImportDEMsFromPAMAP, @fcn_DEMImport_ImportDEMsFromCounty};
for ith_importer = 1:2
    lastwarn('');
    try
        oldImporters{ith_importer}(-1);
    catch caughtError
        caughtErrors{ith_importer} = caughtError.identifier;
    end
    [~, warningIDs{ith_importer}] = lastwarn;
end
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);
path(oldPath);
assert(all(strcmp(caughtErrors,'DEMImport:downloadNotAllowed')));
assert(all(strcmp(warningIDs,'DEMImport:deprecated')));

%% TEST case: README.md describes every function
figNum = 20092;
titleString = sprintf('TEST case: README.md describes every function');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

functionsFolder = fileparts(which('fcn_DEMImport_queryElevations'));
readmeText = fileread(fullfile(fileparts(functionsFolder),'README.md'));
allFunctions = dir(fullfile(functionsFolder,'fcn_DEMImport_*.m'));
for ith_function = 1:length(allFunctions)
    assert(contains(readmeText,['](Functions/' allFunctions(ith_function).name ')']), ...
        'README.md does not describe %s', allFunctions(ith_function).name);
end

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

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {...
    'FtLimits',...
    'LatLonLimits',...
    'zipPaths'...
    };


for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end

%%%%%%%%%%%%%
% Define query. In this case, using LTI test-track points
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

queryLatLon = LLAdata(:,1:2);
requiredStrings = [];
mergeMethod = [];
localRootFolder = [];


[queriedElevationsInMeters] = ...
	fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
(requiredStrings), (mergeMethod), (localRootFolder), ([]));

% Check variable types
assert(isnumeric(queriedElevationsInMeters));

% % Check variable sizes
% assert(isequal(size(queriedElevationsInMeters),size(trueAltitude_InMeters)));
% 
% % Check variable values
% 
% % Geoid-corrected truth values for comparison
% geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
% LLAdata(:,3) = LLAdata(:,3) - geoidHeight;
% trueAltitude_InMeters = LLAdata(:,3);
% 
% % Difference in meters
% difference_InMeters = queriedElevationsInMeters - trueAltitude_InMeters;
% 
% assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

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

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {...
    'FtLimits',...
    'LatLonLimits',...
    'zipPaths'...
    };


for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end

%%%%%%%%%%%%%
% Define query. In this case, using LTI test-track points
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

queryLatLon = LLAdata(:,1:2);
requiredStrings = [];
mergeMethod = [];
localRootFolder = [];

% Call function
[queriedElevationsInMeters] = ...
	fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
(requiredStrings), (mergeMethod), (localRootFolder), (-1));

% Check variable types
assert(isnumeric(queriedElevationsInMeters));

% % Check variable sizes
% assert(isequal(size(queriedElevationsInMeters),size(trueAltitude_InMeters)));
% 
% % Check variable values
% 
% % Geoid-corrected truth values for comparison
% geoidHeight = egm96geoid(LLAdata(:,1), LLAdata(:,2));
% LLAdata(:,3) = LLAdata(:,3) - geoidHeight;
% trueAltitude_InMeters = LLAdata(:,3);
% 
% % Difference in meters
% difference_InMeters = queriedElevationsInMeters - trueAltitude_InMeters;
% 
% assert(all(abs(difference_InMeters(1:9,:)) < 1.0));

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

%%%%%%%%%%%%%
% Load statewide DEM metadata
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');

matlabFileObject = matfile(pamap_lidar_limitsFile);
vars = who(matlabFileObject);
expectedVariables = {...
    'FtLimits',...
    'LatLonLimits',...
    'zipPaths'...
    };


for ith_expectedVariable = 1:length(expectedVariables)
    thisExpectedVariable = expectedVariables{ith_expectedVariable};
    clear(thisExpectedVariable);

    if ismember(thisExpectedVariable, vars)
        commandString = sprintf('%s = matlabFileObject.(''%s'');', thisExpectedVariable, thisExpectedVariable);
        eval(commandString);
    else
        error('Variable %s not found in the limits file: %s.', ...
            thisExpectedVariable, pamap_lidar_limitsFile);
    end

    assert(exist(thisExpectedVariable,'var'));
end

%%%%%%%%%%%%%
% Define query. In this case, using LTI test-track points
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

queryLatLon = LLAdata(:,1:2);
requiredStrings = [];
mergeMethod = [];
localRootFolder = [];

Niterations = 2;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations

    % Call function
    [queriedElevationsInMeters] = ...
    	fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
        (requiredStrings), (mergeMethod), (localRootFolder), ([]));
end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations

    % Call function
    [queriedElevationsInMeters] = ...
    	fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths,...
        (requiredStrings), (mergeMethod), (localRootFolder), (-1));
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
