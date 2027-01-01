% script_test_fcn_DEMImport_extractLimitsFromZipFile
% tests fcn_DEMImport_extractLimitsFromZipFile.m

% REVISION HISTORY:
%
% 2026_03_26 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_extractLimitsFromZipFile
%   % * Wrote the code originally
%
% 2026_04_17 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_extractLimitsFromZipFile
%   % * Added test case for DEM imports where fields are missing. See Test
%   %   % case 20003
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLimitsFromZipFile
%   % * Files are downloaded only if downloads are allowed
%   % * Added case 20004, with a made-up tile: no download needed
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLimitsFromZipFile
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLimitsFromZipFile
%   Real files are in the same folders as on the PASDA website
%   % * The unzipped files have a folder of their own; added case 20005 (B007)
%   % * Cases 20002 and 20003: with -2 there is no plot; the check expected one
%   % * Cases that need real PASDA files are skipped, and say so, if the files
%   %   % are not on this computer (Sean, 2027-01-01)
%   % * Added case 20006: a tile that cannot be read at first (Q020)
%   % * A case for both forms of the optional inputs (Q026)

% TO-DO:
%
% 2026_03_26 by Sean Brennan, sbrennan@psu.edu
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

%% DEMO case: build files in Data directory
figNum = 10001;
titleString = sprintf('DEMO case: simple demo of extracting limits');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/alleghenycountyimagery2015/LiDAR/ClassifiedLAS/PAALLE_PA_S_SP83_sft/13736E388029N_las.zip'})
figure(figNum); close(figNum);


fcn_plotRoad_plotLL([],[],figNum);
set(gca,'MapCenter',[41.2545 -78.0122], 'ZoomLevel', 6.875); % Entire state

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/alleghenycountyimagery2015/LiDAR/ClassifiedLAS/PAALLE_PA_S_SP83_sft/13736E388029N_las.zip', fullfile(pwd,'LargeData'));

% Call the function
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, figNum);

sgtitle(titleString, 'Interpreter','none');


% Check variable types
assert(isnumeric(limitsLatLon));
assert(isnumeric(limitsFt));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));
assert(isequal(size(limitsFt),[1 4]));

% Check variable values
assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));
assert(isequal(round(limitsFt/1E6,4),round([0.3880    0.3907    1.3737    1.3763],4)));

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

%% TEST case: a zip file without a description of the tile gives NaN
figNum = 20001;
titleString = sprintf('TEST case: a zip file without a description of the tile gives NaN');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
mkdir(testFolder);
writelines("no tile here",fullfile(testFolder,'notes.txt'));
zipFile = fullfile(testFolder,'noTile.zip');
zip(zipFile,'notes.txt',testFolder);
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, -1);
rmdir(testFolder,'s');
assert(isequal(size(limitsLatLon),[1 4]) && all(isnan(limitsLatLon)));
assert(isequal(size(limitsFt),[1 4]) && all(isnan(limitsFt)));

%% TEST case: Test with -2 option to avoid deleting extraction directory
figNum = 20002;
titleString = sprintf('TEST case: Test with -2 option to avoid deleting extraction directory');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/21001790PAN_dem.zip'})
figure(figNum); clf;

% Grab a zip file to use for testing
% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/21001790PAN_dem.zip', fullfile(pwd,'LargeData'));


% Call the function
[limitsLatLon, limitsFt, extractFolder] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, -2);

% Show that the temp folder is now there (was NOT deleted!)
assert(isfolder(extractFolder));
assert(~isempty(dir(fullfile(extractFolder,'*.tif'))));
rmdir(extractFolder,'s'); % the caller removes it

% Check variable types
assert(isnumeric(limitsLatLon));
assert(isnumeric(limitsFt));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));
assert(isequal(size(limitsFt),[1 4]));

% Check variable valueslimit
assert(isequal(round(limitsLatLon,4),[40.7138   40.7414  -78.3941  -78.3578]));
assert(isequal(round(limitsFt/1E6,4),round([0.2000    0.2100    1.7900    1.8000],4)));

% With -2 there is no plot
assert(isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$')));

end % Ends the part that needs real files

%% TEST case: Test with a DEM that has missing info
figNum = 20003;
titleString = sprintf('TEST case: Test with a DEM that has missing info');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/pamap/pamap_lidar/cycle1/DEM/North/2008/30000000/38002680PAN_dem.zip'})
figure(figNum); clf;

% Grab a zip file to use for testing
% thisURL = 'https://www.pasda.psu.edu/download/pamap/pamap_lidar/cycle1/DEM/North/2008/40000000/42002730PAN_dem.zip';
% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/pamap/pamap_lidar/cycle1/DEM/North/2008/30000000/38002680PAN_dem.zip', fullfile(pwd,'LargeData'));


% Call the function
[limitsLatLon, limitsFt, extractFolder] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, -2);

% Show that the temp folder is now there (was NOT deleted!)
assert(isfolder(extractFolder));
assert(~isempty(dir(fullfile(extractFolder,'*.tif'))));
rmdir(extractFolder,'s'); % the caller removes it

% Check variable types
assert(isnumeric(limitsLatLon));
assert(isnumeric(limitsFt));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));
assert(isequal(size(limitsFt),[1 4]));

% Check variable valueslimit
assert(isequal(round(limitsLatLon,4),[41.1522   41.1805  -75.1660  -75.1286]));
assert(isequal(round(limitsFt/1E6,4),round([0.3700    0.3800    2.6800    2.6900],4)));

% With -2 there is no plot
assert(isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$')));

end % Ends the part that needs real files

%% TEST case: a made-up tile, in every mode
figNum = 20004;
titleString = sprintf('TEST case: a made-up tile, in every mode');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
zipFile = fullfile(testFolder,'99990001PAN_dem.zip');
trueLimits = fcn_DEMImport_fillSampleTile(zipFile, 1000*ones(5,5));
% [] is normal mode, -1 is fast mode, -2 keeps the unzipped files
for thisFigNum = {[], -1, -2}
    [limitsLatLon, limitsFt, extractFolder] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, thisFigNum{1});
    assert(isequal(size(limitsLatLon),[1 4]));
    assert(max(abs(limitsLatLon - trueLimits)) < 1e-6);
    assert(isequal(limitsFt,[250000 260000 1940000 1950000])); % south north west east
    assert(isfolder(extractFolder)==isequal(thisFigNum{1},-2));
end
rmdir(extractFolder,'s');
rmdir(testFolder,'s');

%% TEST case: two calls do not disturb each other, or a folder named TempExtract
figNum = 20005;
titleString = sprintf('TEST case: two calls do not disturb each other, or a folder named TempExtract');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
zipFile = fullfile(testFolder,'99990001PAN_dem.zip');
fcn_DEMImport_fillSampleTile(zipFile, 1000*ones(5,5));
mkdir(fullfile(testFolder,'TempExtract')); % a folder of the user's own
oldFolder = cd(testFolder);
cleanupObject = onCleanup(@() cd(oldFolder));
[~, ~, folder1] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, -2);
[~, ~, folder2] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, -2);
clear cleanupObject % goes back to the old folder
assert(~strcmp(folder1,folder2));
assert(isfolder(folder1) && isfolder(folder2));
assert(isfolder(fullfile(testFolder,'TempExtract')));
rmdir(folder1,'s');
rmdir(folder2,'s');
rmdir(testFolder,'s');


%% TEST case: a tile that cannot be read at first is tried again
figNum = 20006;
titleString = sprintf('TEST case: a tile that cannot be read at first is tried again');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% A drive that is asleep gives an error at the first read. Here the file is no zip
% file at first, and is replaced by a good one while the function waits
testFolder = tempname;
goodFile = fullfile(testFolder,'good','99990001PAN_dem.zip');
zipFile = fullfile(testFolder,'99990001PAN_dem.zip');
trueLimits = fcn_DEMImport_fillSampleTile(goodFile, 1000*ones(5,5));
writelines("not a zip file", zipFile);
lateCopy = timer('StartDelay',2, 'TimerFcn',@(~,~) copyfile(goodFile, zipFile));
start(lateCopy);
limitsLatLon = fcn_DEMImport_extractLimitsFromZipFile(zipFile, (-1));
delete(lateCopy);
rmdir(testFolder,'s');
assert(max(abs(limitsLatLon - trueLimits)) < 1e-6);

%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
zipFile = fullfile(testFolder,'99990001PAN_dem.zip');
fcn_DEMImport_fillSampleTile(zipFile, 1000*ones(5,5));
oldForm = cell(1,2);
newForm = cell(1,2);
[oldForm{:}] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, (-1));
[newForm{:}] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, FigNum=-1);
[~, ~, extractFolder] = fcn_DEMImport_extractLimitsFromZipFile(zipFile, FigNum=-2);
assert(isfolder(extractFolder)); % -2 keeps the unzipped files
rmdir(extractFolder,'s');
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
if fcn_INTERNAL_filesAreHere({'download/alleghenycountyimagery2015/LiDAR/ClassifiedLAS/PAALLE_PA_S_SP83_sft/13736E388029N_las.zip'})
figure(figNum); close(figNum);

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/alleghenycountyimagery2015/LiDAR/ClassifiedLAS/PAALLE_PA_S_SP83_sft/13736E388029N_las.zip', fullfile(pwd,'LargeData'));

% Call the function
limitsLatLon = fcn_DEMImport_extractLimitsFromZipFile(zipFile, []);

% Check variable types
assert(isnumeric(limitsLatLon));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));

% Check variable values
assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));


% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

end % Ends the part that needs real files

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/alleghenycountyimagery2015/LiDAR/ClassifiedLAS/PAALLE_PA_S_SP83_sft/13736E388029N_las.zip'})
figure(figNum); close(figNum);

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/alleghenycountyimagery2015/LiDAR/ClassifiedLAS/PAALLE_PA_S_SP83_sft/13736E388029N_las.zip', fullfile(pwd,'LargeData'));

% Call the function
limitsLatLon = fcn_DEMImport_extractLimitsFromZipFile(zipFile, (-1));

% Check variable types
assert(isnumeric(limitsLatLon));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));

% Check variable values
assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

end % Ends the part that needs real files

%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);

% The rest of this case needs real files. Without them it is skipped.
if fcn_INTERNAL_filesAreHere({'download/alleghenycountyimagery2015/LiDAR/ClassifiedLAS/PAALLE_PA_S_SP83_sft/13736E388029N_las.zip'})
figure(figNum);
close(figNum);

% The file, in the LargeData folder. If it is missing, this stops here, unless
% downloads are allowed
zipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath('download/alleghenycountyimagery2015/LiDAR/ClassifiedLAS/PAALLE_PA_S_SP83_sft/13736E388029N_las.zip', fullfile(pwd,'LargeData'));



Niterations = 2;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations
	% Call the function
	limitsLatLon = fcn_DEMImport_extractLimitsFromZipFile(zipFile, ([]));
end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations
	% Call the function
	limitsLatLon = fcn_DEMImport_extractLimitsFromZipFile(zipFile, (-1));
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
