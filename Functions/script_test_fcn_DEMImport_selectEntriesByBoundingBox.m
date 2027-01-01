%% script_test_fcn_DEMImport_selectEntriesByBoundingBox
% Exercises the function: fcn_DEMImport_selectEntriesByBoundingBox

% REVISION HISTORY:
% 
% 2026_04_08 by Aneesh Batchu, abb6486@psu.edu
% - In script_test_fcn_DEMImport_selectEntriesByBoundingBox
%   % * Wrote this code originally
% 
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_selectEntriesByBoundingBox
%   % * Improved case testing
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_selectEntriesByBoundingBox
%   % * Plot checks look in the case's own figure
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_selectEntriesByBoundingBox
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_selectEntriesByBoundingBox
%   % * Cases for the margin, both input forms and wrong inputs, in place of
%   %   % an empty case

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

%% DEMO case: Select the entries from matchingZipPaths based on the queryBoundingBox

figNum = 10001;
titleString = sprintf('DEMO case: Select the entries when the requiredString is DEM');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load LatLonLimits and zipPaths 
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');


if 1==0
	% Do dumb load
	load(pamap_lidar_limitsFile);
else
	% Do smart load, one variable at a time with warnings

	matlabFileObject = matfile(pamap_lidar_limitsFile);        % returns matlab.io.MatFile object
	vars = who(matlabFileObject);             % variable names in the file (no full load)
	expectedVariables = {'LatLonLimits', 'zipPaths'};

	for ith_expectedVariable = 1:length(expectedVariables)
		thisExpectedVariable = expectedVariables{ith_expectedVariable};
		% Read a variable only if it exists
		if ismember(thisExpectedVariable, vars)
			% loads only that variable/part
			commandString = sprintf('%s = matlabFileObject.(thisExpectedVariable);',thisExpectedVariable);
			eval(commandString);
		else
			warning('Variable %s not found in the limits file: %s.', thisExpectedVariable, pamap_lidar_limitsFile);
		end
	end
end

% Required strings
requiredStrings = {'\DEM\', '\North\'}; 

% Get the matchingZipPaths
[matchingLatLonLimits, matchingZipPaths, ~] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (-1));

% reference_latitude = 40.86368573;
% reference_longitude = -77.83592832;

queryBoundingBox = [40.86368573 40.86368573  -77.83592832 -77.83592832];

% Call the function
[overlappingLatLonLimits, overlappingZipPaths, overlapEntriesFlags] = ...
      fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, matchingLatLonLimits, matchingZipPaths, (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(overlappingLatLonLimits));
assert(isstring(overlappingZipPaths));
assert(islogical(overlapEntriesFlags));

% Check variable sizes
Ninputs = size(matchingLatLonLimits,1);
Nmatches = size(overlappingLatLonLimits,1);
assert(size(overlappingZipPaths,1)==Nmatches);
assert(size(overlapEntriesFlags,1)==Ninputs);
assert(size(overlappingLatLonLimits,2)==4);
assert(size(overlappingZipPaths,2)>=0);
assert(size(overlapEntriesFlags,2)==1);

% Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));
% assert(isequal(round(limitsFt/1E6,4),round([0.1900    0.2000    1.8900    1.9000],4)));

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

%% TEST case: which tiles are kept, with and without a margin
figNum = 20001;
titleString = sprintf('TEST case: which tiles are kept, with and without a margin');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% Four made-up tiles of 1 by 1 degree: one that holds the area, its neighbor to
% the east, its neighbor to the north, and one far away
LatLonLimits = [40 41 -78 -77; 40 41 -77 -76; 41 42 -78 -77; 45 46 -70 -69];
zipPaths = ["holds.zip"; "east.zip"; "north.zip"; "far.zip"];
queryBoundingBox = [40.4 40.6 -77.3 -77.2];

[selectedLatLonLimits, selectedZipPaths, flagsTileSelected] = ...
    fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths);
assert(islogical(flagsTileSelected));
assert(isequal(flagsTileSelected,[true; false; false; false]));
assert(isequal(selectedZipPaths,"holds.zip"));
assert(isequal(selectedLatLonLimits,[40 41 -78 -77]));

% A margin of 0.3 degrees reaches the tile to the east, one of 0.5 all but the last
[~,~,flagsTileSelected] = fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths, MarginInDegrees=0.3);
assert(isequal(flagsTileSelected,[true; true; false; false]));
[~,~,flagsTileSelected] = fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths, MarginInDegrees=0.5);
assert(isequal(flagsTileSelected,[true; true; true; false]));

% An area that only shares an edge with a tile keeps it; an area without tiles
% gives empty results
[~,~,flagsTileSelected] = fcn_DEMImport_selectEntriesByBoundingBox([40.4 40.6 -77 -76.9], LatLonLimits, zipPaths);
assert(isequal(flagsTileSelected,[true; true; false; false]));
[selectedLatLonLimits, selectedZipPaths] = fcn_DEMImport_selectEntriesByBoundingBox([10 11 10 11], LatLonLimits, zipPaths);
assert(isequal(size(selectedLatLonLimits),[0 4]));
assert(isempty(selectedZipPaths));

%% TEST case: the older and the newer form of the inputs give the same results
figNum = 20002;
titleString = sprintf('TEST case: the older and the newer form of the inputs give the same results');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

LatLonLimits = [40 41 -78 -77; 40 41 -77 -76];
zipPaths = ["one.zip"; "two.zip"];
queryBoundingBox = [40.4 40.6 -77.3 -77.2];

% Fast mode, and a margin together with the older form
results = cell(4,3);
[results{1,:}] = fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths);
[results{2,:}] = fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths, -1);
[results{3,:}] = fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths, FigNum=-1);
[results{4,:}] = fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths, [], MarginInDegrees=0);
for ith_form = 2:4
    assert(isequal(results(ith_form,:),results(1,:)));
end
[~,~,flagsTileSelected] = fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths, -1, MarginInDegrees=0.3);
assert(isequal(flagsTileSelected,[true; true]));

% The figure number by name opens the plot
assert(isempty(findall(groot,'Type','figure','Number',figNum)));
fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, LatLonLimits, zipPaths, FigNum=figNum);
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$')));

%% TEST case: wrong inputs are rejected
figNum = 20003;
titleString = sprintf('TEST case: wrong inputs are rejected');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

LatLonLimits = [40 41 -78 -77];
zipPaths = "one.zip";
for badMargin = {-1, [1 2], NaN, 'a'}
    caughtError = [];
    try
        fcn_DEMImport_selectEntriesByBoundingBox(LatLonLimits, LatLonLimits, zipPaths, MarginInDegrees=badMargin{1});
    catch caughtError
    end
    assert(strcmp(caughtError.identifier,'DEMImport:badMargin'));
end
caughtError = [];
try
    fcn_DEMImport_selectEntriesByBoundingBox(LatLonLimits, LatLonLimits, zipPaths, figNum, FigNum=figNum);
catch caughtError
end
assert(strcmp(caughtError.identifier,'DEMImport:inputGivenTwice'));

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

% Load LatLonLimits and zipPaths 
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');


if 1==0
	% Do dumb load
	load(pamap_lidar_limitsFile);
else
	% Do smart load, one variable at a time with warnings

	matlabFileObject = matfile(pamap_lidar_limitsFile);        % returns matlab.io.MatFile object
	vars = who(matlabFileObject);             % variable names in the file (no full load)
	expectedVariables = {'LatLonLimits', 'zipPaths'};

	for ith_expectedVariable = 1:length(expectedVariables)
		thisExpectedVariable = expectedVariables{ith_expectedVariable};
		% Read a variable only if it exists
		if ismember(thisExpectedVariable, vars)
			% loads only that variable/part
			commandString = sprintf('%s = matlabFileObject.(thisExpectedVariable);',thisExpectedVariable);
			eval(commandString);
		else
			warning('Variable %s not found in the limits file: %s.', thisExpectedVariable, pamap_lidar_limitsFile);
		end
	end
end

% Required strings
requiredStrings = {'\DEM\', '\North\'}; 

% Get the matchingZipPaths
[matchingLatLonLimits, matchingZipPaths, ~] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (-1));

% reference_latitude = 40.86368573;
% reference_longitude = -77.83592832;

queryBoundingBox = [40.86368573 40.86368573  -77.83592832 -77.83592832];

% Call the function
[overlappingLatLonLimits, overlappingZipPaths, overlapEntriesFlags] = ...
      fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, matchingLatLonLimits, matchingZipPaths, ([]));

% Check variable types
assert(isnumeric(overlappingLatLonLimits));
assert(isstring(overlappingZipPaths));
assert(islogical(overlapEntriesFlags));

% Check variable sizes
Ninputs = size(matchingLatLonLimits,1);
Nmatches = size(overlappingLatLonLimits,1);
assert(size(overlappingZipPaths,1)==Nmatches);
assert(size(overlapEntriesFlags,1)==Ninputs);
assert(size(overlappingLatLonLimits,2)==4);
assert(size(overlappingZipPaths,2)>=0);
assert(size(overlapEntriesFlags,2)==1);

% Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));
% assert(isequal(round(limitsFt/1E6,4),round([0.1900    0.2000    1.8900    1.9000],4)));


% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

% Load LatLonLimits and zipPaths 
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');


if 1==0
	% Do dumb load
	load(pamap_lidar_limitsFile);
else
	% Do smart load, one variable at a time with warnings

	matlabFileObject = matfile(pamap_lidar_limitsFile);        % returns matlab.io.MatFile object
	vars = who(matlabFileObject);             % variable names in the file (no full load)
	expectedVariables = {'LatLonLimits', 'zipPaths'};

	for ith_expectedVariable = 1:length(expectedVariables)
		thisExpectedVariable = expectedVariables{ith_expectedVariable};
		% Read a variable only if it exists
		if ismember(thisExpectedVariable, vars)
			% loads only that variable/part
			commandString = sprintf('%s = matlabFileObject.(thisExpectedVariable);',thisExpectedVariable);
			eval(commandString);
		else
			warning('Variable %s not found in the limits file: %s.', thisExpectedVariable, pamap_lidar_limitsFile);
		end
	end
end

% Required strings
requiredStrings = {'\DEM\', '\North\'}; 

% Get the matchingZipPaths
[matchingLatLonLimits, matchingZipPaths, ~] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (-1));

% reference_latitude = 40.86368573;
% reference_longitude = -77.83592832;

queryBoundingBox = [40.86368573 40.86368573  -77.83592832 -77.83592832];

% Call the function
[overlappingLatLonLimits, overlappingZipPaths, overlapEntriesFlags] = ...
      fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, matchingLatLonLimits, matchingZipPaths, (-1));

% Check variable types
assert(isnumeric(overlappingLatLonLimits));
assert(isstring(overlappingZipPaths));
assert(islogical(overlapEntriesFlags));

% Check variable sizes
Ninputs = size(matchingLatLonLimits,1);
Nmatches = size(overlappingLatLonLimits,1);
assert(size(overlappingZipPaths,1)==Nmatches);
assert(size(overlapEntriesFlags,1)==Ninputs);
assert(size(overlappingLatLonLimits,2)==4);
assert(size(overlappingZipPaths,2)>=0);
assert(size(overlapEntriesFlags,2)==1);

% Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));
% assert(isequal(round(limitsFt/1E6,4),round([0.1900    0.2000    1.8900    1.9000],4)));



% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);
% Load LatLonLimits and zipPaths 
pamap_lidar_limitsFile = fullfile(pwd,'Data','latlonLimits_pamap_lidar.mat');


if 1==0
	% Do dumb load
	load(pamap_lidar_limitsFile);
else
	% Do smart load, one variable at a time with warnings

	matlabFileObject = matfile(pamap_lidar_limitsFile);        % returns matlab.io.MatFile object
	vars = who(matlabFileObject);             % variable names in the file (no full load)
	expectedVariables = {'LatLonLimits', 'zipPaths'};

	for ith_expectedVariable = 1:length(expectedVariables)
		thisExpectedVariable = expectedVariables{ith_expectedVariable};
		% Read a variable only if it exists
		if ismember(thisExpectedVariable, vars)
			% loads only that variable/part
			commandString = sprintf('%s = matlabFileObject.(thisExpectedVariable);',thisExpectedVariable);
			eval(commandString);
		else
			warning('Variable %s not found in the limits file: %s.', thisExpectedVariable, pamap_lidar_limitsFile);
		end
	end
end

% Required strings
requiredStrings = {'\DEM\', '\North\'}; 

% Get the matchingZipPaths
[matchingLatLonLimits, matchingZipPaths, ~] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (-1));

% reference_latitude = 40.86368573;
% reference_longitude = -77.83592832;

queryBoundingBox = [40.86368573 40.86368573  -77.83592832 -77.83592832];

Niterations = 10;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations

	% Call the function
	[overlappingLatLonLimits, overlappingZipPaths, overlapEntriesFlags] = ...
		fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, matchingLatLonLimits, matchingZipPaths, ([]));
end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations

	% Call the function
	[overlappingLatLonLimits, overlappingZipPaths, overlapEntriesFlags] = ...
		fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, matchingLatLonLimits, matchingZipPaths, (-1));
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




