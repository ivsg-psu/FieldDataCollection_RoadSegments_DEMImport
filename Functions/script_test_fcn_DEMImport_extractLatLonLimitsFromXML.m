% script_test_fcn_DEMImport_extractLatLonLimitsFromXML.m
% tests fcn_DEMImport_extractLatLonLimitsFromXML.m

% REVISION HISTORY:
%
% 2026_03_21 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromXML
%   % * Wrote the code originally, using breakDataIntoLaps as starter
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromXML
%   % * Plot checks look in the case's own figure; removed commented-out
%   %   % checks of the Laps library
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromXML
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromXML
%   Added cases 20005 and 20006: a missing file, and nothing left in the
%     % current folder (B006, B007)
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


%% DEMO case: load 20001890PAN_bl.shp.xml
figNum = 10001;
titleString = sprintf('DEMO case: load 20001890PAN_bl.shp.xml');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

XMLfileName = fullfile(pwd,'Data','XMLexamples','20001890PAN_bl.shp.xml');

% Call the function
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,(figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(limitsLatLon));
assert(isnumeric(limitsFt));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));
assert(isequal(size(limitsFt),[1 4]));

% Check variable values                low       high     left       right
assert(isequal(round(limitsLatLon,4),[40.6878   40.7153  -78.0332  -77.9970]));
assert(isequal(round(limitsFt/1E6,4),round([0.1900    0.2000    1.8900    1.9000],4)));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure

%% DEMO case: load PAMAP_DEM_mosaic_Adams_1m
figNum = 10002;
titleString = sprintf('DEMO case: load PAMAP_DEM_mosaic_Adams_1m');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

XMLfileName = fullfile(pwd,'Data','XMLexamples','PAMAP_DEM_mosaic_Adams_1m.tif.xml');

% Call the function
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,(figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(limitsLatLon));
assert(isnumeric(limitsFt));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));
assert(isequal(size(limitsFt),[1 4]));

% Check variable values
assert(isequal(round(limitsLatLon,4),[39.6872   40.0742  -77.4959  -76.9228]));
assert(isequal(round(limitsFt/1E6,4),round([0.1300    0.2700    2.0400    2.2000],4)));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure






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

%% TEST case: cell array input
figNum = 20001;
titleString = sprintf('TEST case: cell array input');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% clear XMLfileName
% XMLfileName(1,:) = 'C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\PAMAP_DEM3mMosaics.xml          ';
% XMLfileName(2,:) = 'C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\PAMAP_DEM_mosaic_York_3m.tif.xml';
% 
% % Call the function
% [limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,(figNum));
% 
% sgtitle(titleString, 'Interpreter','none');
% 
% % Check variable types
% assert(isnumeric(limitsLatLon));
% assert(isnumeric(limitsFt));
% 
% % Check variable sizes
% assert(isequal(size(limitsLatLon),[1 4]));
% assert(isequal(size(limitsFt),[1 4]));
% 
% % Check variable values
% assert(isequal(round(limitsLatLon,4),[39.6799   40.2378  -77.1762  -76.2045]));
% assert(isequal(round(limitsFt/1E6,4),round([0.1300    0.3300    2.1300    2.4000],4)));
% 
% % Make sure plot opened up
% assert(isequal(get(gcf,'Number'),figNum));

%% TEST case: 24002070PAN_bl.shp.xml
figNum = 20002;
titleString = sprintf('TEST case: 24002070PAN_bl.shp.xml');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

XMLfileName = fullfile(pwd,'Data','XMLexamples','24002070PAN_bl.shp.xml');

% Call the function
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,(figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(limitsLatLon));
assert(isnumeric(limitsFt));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));
assert(isequal(size(limitsFt),[1 4]));

% Check variable values
assert(isequal(round(limitsLatLon,4),[40.7972   40.8248  -77.3834  -77.3471]));
assert(isequal(round(limitsFt/1E6,4),round([0.2300    0.2400    2.0700    2.0800],4)));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure


%% TEST case: bup_20260404034020_17spe165280.tif.xml
figNum = 20003;
titleString = sprintf('TEST case: bup_20260404034020_17spe165280.tif.xml');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

XMLfileName = fullfile(pwd,'Data','XMLexamples','bup_20260404034020_17spe165280.tif.xml');

% Call the function
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,(figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(limitsLatLon));
assert(isnumeric(limitsFt));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));
assert(isequal(size(limitsFt),[1 4]));

% Check variable values
assert(isequal(round(limitsLatLon,4),[39.9939   40.0077  -79.6351  -79.6178]));
assert(all(isnan(limitsFt),'all'));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure


%% TEST case: all of the XML files in XMLsWithProblems
figNum = 20004;
titleString = sprintf('TEST case: all of the XML files in XMLsWithProblems');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

folderToCheck = fullfile(pwd,'XMLsWithProblems');
filesToCheck = dir(cat(2,folderToCheck,filesep,'*.xml'));
NfilesChecked = length(filesToCheck);
filesBroken = false(NfilesChecked,1);
for ith_file = 1:NfilesChecked
	thisFile = filesToCheck(ith_file).name;
	XMLfileName = fullfile(pwd,'XMLsWithProblems',thisFile);
	
	% Call the function
	[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,(figNum));

	% Check variable types
	assert(isnumeric(limitsLatLon));
	assert(isnumeric(limitsFt));

	% Check variable sizes
	assert(isequal(size(limitsLatLon),[1 4]));
	assert(isequal(size(limitsFt),[1 4]));

	% % Check variable values
	% assert(isequal(round(limitsLatLon,4),[39.9939   40.0077  -79.6351  -79.6178]));
	% assert(all(isnan(limitsFt),'all'));

	% These are files that gave problems: some still cannot be read, and then
	% there is nothing to plot
	if all(isnan(limitsLatLon),'all')
		filesBroken(ith_file,1) = true;
		fprintf(1,'This file is broken: %s \n',thisFile);
	else
		fprintf(1,'This file works: %s \n',thisFile);
		% Make sure plot opened up, in this case's own figure
		axesHandle = findobj(findall(groot,'Type','figure','Number',figNum),'Type','geoaxes');
		assert(~isempty(axesHandle));
		set(axesHandle,'MapCenter',[41.2545 -78.0122], 'ZoomLevel', 6.875); % Entire state
		drawnow
	end
end
fprintf(1,'%.0f of %.0f files cannot be read.\n',sum(filesBroken),NfilesChecked);

%% TEST case: a file that does not exist gives NaN and a warning
figNum = 20005;
titleString = sprintf('TEST case: a file that does not exist gives NaN and a warning');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

lastwarn('');
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML('noSuchFile.xml',(-1));
[~, warningID] = lastwarn;
assert(strcmp(warningID,'DEMImport:noXMLfile'));
assert(isequal(size(limitsLatLon),[1 4]) && all(isnan(limitsLatLon)));
assert(isequal(size(limitsFt),[1 4]) && all(isnan(limitsFt)));

%% TEST case: nothing is left behind in the current folder
figNum = 20006;
titleString = sprintf('TEST case: nothing is left behind in the current folder');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% A file that is one long line (it needs a work file), and one of an unknown
% kind, read from a folder without an XMLsWithProblems folder
testFolder = tempname;
mkdir(testFolder);
XMLtext = fileread(fullfile(pwd,'Data','XMLexamples','PAMAP_DEM_mosaic_Adams_1m.tif.xml'));
XMLfileName = fullfile(testFolder,'oneLine.xml');
fileID = fopen(XMLfileName,'w');
fprintf(fileID,'%s',regexprep(XMLtext,'[\r\n]+',' '));
fclose(fileID);
fileID = fopen(fullfile(testFolder,'unknownKind.xml'),'w');
fprintf(fileID,'<?xml version="1.0"?>\n<other>\n<thing>1</thing>\n</other>\n');
fclose(fileID);
oldFolder = cd(testFolder);
cleanupObject = onCleanup(@() cd(oldFolder));
goodLimits = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,(-1));
unknownLimits = fcn_DEMImport_extractLatLonLimitsFromXML(fullfile(testFolder,'unknownKind.xml'),(-1));
filesAfter = dir(testFolder);
clear cleanupObject % goes back to the old folder
rmdir(testFolder,'s');

assert(~any(isnan(goodLimits)));
assert(all(isnan(unknownLimits)));
assert(isequal({filesAfter(~[filesAfter.isdir]).name},{'oneLine.xml','unknownKind.xml'}));


%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

XMLfileName = fullfile(pwd,'Data','XMLexamples','PAMAP_DEM_mosaic_Adams_1m.tif.xml');
oldForm = cell(1,2);
newForm = cell(1,2);
[oldForm{:}] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName, (-1));
[newForm{:}] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName, FigNum=-1);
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

XMLfileName = fullfile(pwd,'Data','XMLexamples','20001890PAN_bl.shp.xml');

% Call the function
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,([]));


% Check variable types
assert(isnumeric(limitsLatLon));
assert(isnumeric(limitsFt));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));
assert(isequal(size(limitsFt),[1 4]));

% Check variable values                low       high     left       right
assert(isequal(round(limitsLatLon,4),[40.6878   40.7153  -78.0332  -77.9970]));
assert(isequal(round(limitsFt/1E6,4),round([0.1900    0.2000    1.8900    1.9000],4)));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

XMLfileName = fullfile(pwd,'Data','XMLexamples','20001890PAN_bl.shp.xml');

% Call the function
[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,(-1));


% Check variable types
assert(isnumeric(limitsLatLon));
assert(isnumeric(limitsFt));

% Check variable sizes
assert(isequal(size(limitsLatLon),[1 4]));
assert(isequal(size(limitsFt),[1 4]));

% Check variable values                low       high     left       right
assert(isequal(round(limitsLatLon,4),[40.6878   40.7153  -78.0332  -77.9970]));
assert(isequal(round(limitsFt/1E6,4),round([0.1900    0.2000    1.8900    1.9000],4)));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);


XMLfileName = fullfile(pwd,'Data','XMLexamples','20001890PAN_bl.shp.xml');

% Call the function

Niterations = 5;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations
    % Call the function
	[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,([]));
end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations
    % Call the function
    [limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromXML(XMLfileName,(-1));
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
