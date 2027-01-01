% script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ.m
% tests fcn_DEMImport_extractLatLonLimitsFromLASPRJ.m

% REVISION HISTORY:
%
% 2026_03_21 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Wrote the code originally, using breakDataIntoLaps as starter
%
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Improved output checking to handle limitsFt
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Added a case with a made-up file; all others are commented out
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Moved to IVSG template v1.11: sections as in the template
%   % * Cases 10001, 20002, 80001 and 80002 run, with a made-up file; before,
%   %   % all cases but one were commented out
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * A case for both forms of the optional inputs (Q026)

% TO-DO:
%
% 2026_03_13 by Sean Brennan, sbrennan@psu.edu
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

%% DEMO case: the area that a laser scan file covers
figNum = 10001;
titleString = sprintf('DEMO case: the area that a laser scan file covers');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: a small made-up LAS file with its PRJ file, so
% that no download is needed
[testFolder, lasFilepath, prjFilepath, trueLimitsLatLon, trueLimitsFt] = fcn_INTERNAL_fillSampleScan;

% The call, exactly as you would type it:
%   lasFilepath - the full path of the laser scan file (.las)
%   prjFilepath - the full path of the file that names its map projection (.prj)
%   figNum      - the figure to plot into
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, (figNum));

% For automatic testing only: check the results
rmdir(testFolder,'s'); % the folder made for this case, in the temporary folder
assert(isequal(size(limitsLatLon),[1 4]));
assert(max(abs(limitsLatLon - trueLimitsLatLon)) < 1e-6);
assert(max(abs(limitsFt - trueLimitsFt)) < 0.1); % south north west east

% Make sure plot opened up
figHandle = findall(groot,'Type','figure','Number',figNum);
assert(~isempty(findobj(figHandle,'Type','geoaxes')));

%% Check assertions for basic path operations and function testing
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                              _   _                 
%      /\                     | | (_)                
%     /  \   ___ ___  ___ _ __| |_ _  ___  _ __  ___ 
%    / /\ \ / __/ __|/ _ \ '__| __| |/ _ \| '_ \/ __|
%   / ____ \\__ \__ \  __/ |  | |_| | (_) | | | \__ \
%  /_/    \_\___/___/\___|_|   \__|_|\___/|_| |_|___/
%                                                    
%                                                    
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Assertions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: a small made-up LAS file with its PRJ file
figNum = 20001;
titleString = sprintf('TEST case: a small made-up LAS file with its PRJ file');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% Four points at the corners of a square, in Pennsylvania South feet
[testFolder, lasFilepath, prjFilepath, trueLimitsLatLon, trueLimitsFt] = fcn_INTERNAL_fillSampleScan;
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, (-1));
rmdir(testFolder,'s');

assert(isequal(size(limitsLatLon),[1 4]));
assert(max(abs(limitsLatLon - trueLimitsLatLon)) < 1e-6);
assert(max(abs(limitsFt - trueLimitsFt)) < 0.1); % south north west east

%% TEST case: a PRJ file that names no map projection is an error
figNum = 20002;
titleString = sprintf('TEST case: a PRJ file that names no map projection is an error');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

[testFolder, lasFilepath, prjFilepath] = fcn_INTERNAL_fillSampleScan;
fileID = fopen(prjFilepath,'w');
fprintf(fileID,'not a map projection');
fclose(fileID);
errorMessage = '';
try
    fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, (-1));
catch ME
    errorMessage = ME.message;
end
rmdir(testFolder,'s');
assert(contains(errorMessage,'Could not interpret WKT'));

% A real file gave these values before (13736E388029N.las, 25 MB, which is not
% in this repo; it was checked by hand in April 2026):
%   limitsLatLon, to 4 decimals: [40.3788 40.3862 -79.8856 -79.8759]
%   limitsFt/1E6, to 4 decimals: [0.3880 0.3907 1.3737 1.3763]

%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

[testFolder, lasFilepath, prjFilepath] = fcn_INTERNAL_fillSampleScan;
oldForm = cell(1,2);
newForm = cell(1,2);
[oldForm{:}] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, (-1));
[newForm{:}] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, FigNum=-1);
rmdir(testFolder,'s');
assert(isequaln(newForm,oldForm));
assert(~any(isnan(newForm{1})));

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
figure(figNum); close(figNum);

[testFolder, lasFilepath, prjFilepath, trueLimitsLatLon] = fcn_INTERNAL_fillSampleScan;
limitsLatLon = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, ([]));
rmdir(testFolder,'s');
assert(max(abs(limitsLatLon - trueLimitsLatLon)) < 1e-6);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

[testFolder, lasFilepath, prjFilepath, trueLimitsLatLon] = fcn_INTERNAL_fillSampleScan;
limitsLatLon = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, (-1));
rmdir(testFolder,'s');
assert(max(abs(limitsLatLon - trueLimitsLatLon)) < 1e-6);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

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

%% fcn_INTERNAL_fillSampleScan
function [testFolder, lasFilepath, prjFilepath, trueLimitsLatLon, trueLimitsFt] = fcn_INTERNAL_fillSampleScan
% Writes a LAS file of four points, the corners of a square in Pennsylvania
% South feet, and its PRJ file, into a new temporary folder; and gives the limits
testFolder = tempname;
mkdir(testFolder);
lasFilepath = fullfile(testFolder,'madeUp.las');
prjFilepath = fullfile(testFolder,'madeUp.prj');
xFt = [1373700; 1376300; 1373700; 1376300];
yFt = [388000; 388000; 390700; 390700];
lasWriter = lasFileWriter(lasFilepath);
writePointCloud(lasWriter, pointCloud([xFt yFt 1000*ones(4,1)]));
clear lasWriter
fileID = fopen(prjFilepath,'w');
fprintf(fileID,'%s',wktstring(projcrs(2272)));
fclose(fileID);
[trueLat, trueLon] = projinv(projcrs(2272), xFt, yFt);
trueLimitsLatLon = [min(trueLat) max(trueLat) min(trueLon) max(trueLon)];
trueLimitsFt = [min(yFt) max(yFt) min(xFt) max(xFt)]; % south north west east
end % Ends fcn_INTERNAL_fillSampleScan
