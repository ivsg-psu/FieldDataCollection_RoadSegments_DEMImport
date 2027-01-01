%% script_test_fcn_DEMImport_selectEntriesByZipPathStrings
% Exercises the function: fcn_DEMImport_selectEntriesByZipPathStrings

% REVISION HISTORY:
% 
% 2026_04_08 by Aneesh Batchu, abb6486@psu.edu
% - In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Wrote this code originally
% 
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Improved case testing
% 
% 2026_04_13 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Added North or South testing case
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Plot checks look in the case's own figure
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
%   % * A case that checks which entries are kept, in place of an empty one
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

%% DEMO case: Select the entries when the requiredString is DEM

figNum = 10001;
titleString = sprintf('DEMO case: Select the entries when the requiredString is DEM');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load LatLonLimits and zipPaths (INPUTS)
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

% INPUT
requiredStrings = {'DEM'}; 

% Call the function
[matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(matchingLatLonLimits));
assert(isstring(matchingZipPaths));
assert(islogical(matchingEntriesFlags));

% Check variable sizes
Ninputs = size(LatLonLimits,1);
Nmatches = size(matchingLatLonLimits,1);
assert(size(matchingZipPaths,1)==Nmatches);
assert(size(matchingEntriesFlags,1)==Ninputs);
assert(size(matchingLatLonLimits,2)==4);
assert(size(matchingZipPaths,2)>=0);
assert(size(matchingEntriesFlags,2)==1);

% Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));
% assert(isequal(round(limitsFt/1E6,4),round([0.1900    0.2000    1.8900    1.9000],4)));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure


%% DEMO case: Select the entries when the requiredString is {DEM, North} 

figNum = 10002;
titleString = sprintf('DEMO case:  Select the entries when the requiredString is {DEM, North}');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load LatLonLimits and zipPaths (INPUTS)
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

% INPUT
requiredStrings = {'\DEM\', '\North\'}; 

% Call the function
[matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (figNum));

% Check variable types
assert(isnumeric(matchingLatLonLimits));
assert(isstring(matchingZipPaths));
assert(islogical(matchingEntriesFlags));

% Check variable sizes
Ninputs = size(LatLonLimits,1);
Nmatches = size(matchingLatLonLimits,1);
assert(size(matchingZipPaths,1)==Nmatches);
assert(size(matchingEntriesFlags,1)==Ninputs);
assert(size(matchingLatLonLimits,2)==4);
assert(size(matchingZipPaths,2)>=0);
assert(size(matchingEntriesFlags,2)==1);

% Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));
% assert(isequal(round(limitsFt/1E6,4),round([0.1900    0.2000    1.8900    1.9000],4)));


% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure


%% DEMO case: Select the entries when the requiredString is {DEM, North or South} 

figNum = 10003;
titleString = sprintf('DEMO case:  Select the entries when the requiredString is {DEM, North or South}');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load LatLonLimits and zipPaths (INPUTS)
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

% INPUT
requiredStrings = {'\DEM\', '\North\ or \South\'}; 

% Call the function
[matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (figNum));

% Check variable types
assert(isnumeric(matchingLatLonLimits));
assert(isstring(matchingZipPaths));
assert(islogical(matchingEntriesFlags));

% Check variable sizes
Ninputs = size(LatLonLimits,1);
Nmatches = size(matchingLatLonLimits,1);
assert(size(matchingZipPaths,1)==Nmatches);
assert(size(matchingEntriesFlags,1)==Ninputs);
assert(size(matchingLatLonLimits,2)==4);
assert(size(matchingZipPaths,2)>=0);
assert(size(matchingEntriesFlags,2)==1);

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

%% TEST case: all strings must be found, " or " gives a choice, upper case does not matter
figNum = 20001;
titleString = sprintf('TEST case: all strings must be found, " or " gives a choice');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

zipPaths = ["\DEM\North\a.zip"; "\DEM\South\b.zip"; "\LAS\North\c.zip"; "\DEM\County\d.zip"];
LatLonLimits = [1 2 3 4; 5 6 7 8; 9 10 11 12; 13 14 15 16];

[matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = ...
    fcn_DEMImport_selectEntriesByZipPathStrings({'\DEM\','\North\'}, LatLonLimits, zipPaths);
assert(isequal(matchingEntriesFlags,[true; false; false; false]));
assert(isequal(matchingZipPaths,zipPaths(1)));
assert(isequal(matchingLatLonLimits,LatLonLimits(1,:)));

[~,~,matchingEntriesFlags] = fcn_DEMImport_selectEntriesByZipPathStrings({'\DEM\','\North\ or \South\'}, LatLonLimits, zipPaths);
assert(isequal(matchingEntriesFlags,[true; true; false; false]));
[~,~,matchingEntriesFlags] = fcn_DEMImport_selectEntriesByZipPathStrings("\dem\", LatLonLimits, zipPaths);
assert(isequal(matchingEntriesFlags,[true; true; false; true]));
[matchingLatLonLimits, matchingZipPaths] = fcn_DEMImport_selectEntriesByZipPathStrings("nowhere", LatLonLimits, zipPaths);
assert(isequal(size(matchingLatLonLimits),[0 4]));
assert(isempty(matchingZipPaths));

%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

limits = [1 2 3 4; 5 6 7 8];
paths = ["\DEM\a.zip"; "\LAS\b.zip"];
oldForm = cell(1,3);
newForm = cell(1,3);
[oldForm{:}] = fcn_DEMImport_selectEntriesByZipPathStrings({'\DEM\'}, limits, paths, (-1));
[newForm{:}] = fcn_DEMImport_selectEntriesByZipPathStrings({'\DEM\'}, limits, paths, FigNum=-1);
assert(isequaln(newForm,oldForm));
assert(isequal(newForm{3},[true; false]));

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

% Load LatLonLimits and zipPaths (INPUTS)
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

% INPUT
requiredStrings = {'DEM'}; 

% Call the function
[matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, ([]));

% Check variable types
assert(isnumeric(matchingLatLonLimits));
assert(isstring(matchingZipPaths));
assert(islogical(matchingEntriesFlags));

% Check variable sizes
Ninputs = size(LatLonLimits,1);
Nmatches = size(matchingLatLonLimits,1);
assert(size(matchingZipPaths,1)==Nmatches);
assert(size(matchingEntriesFlags,1)==Ninputs);
assert(size(matchingLatLonLimits,2)==4);
assert(size(matchingZipPaths,2)>=0);
assert(size(matchingEntriesFlags,2)==1);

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

% Load LatLonLimits and zipPaths (INPUTS)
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

% INPUT
requiredStrings = {'DEM'}; 

% Call the function
[matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = ... 
    fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (-1));

% Check variable types
assert(isnumeric(matchingLatLonLimits));
assert(isstring(matchingZipPaths));
assert(islogical(matchingEntriesFlags));

% Check variable sizes
Ninputs = size(LatLonLimits,1);
Nmatches = size(matchingLatLonLimits,1);
assert(size(matchingZipPaths,1)==Nmatches);
assert(size(matchingEntriesFlags,1)==Ninputs);
assert(size(matchingLatLonLimits,2)==4);
assert(size(matchingZipPaths,2)>=0);
assert(size(matchingEntriesFlags,2)==1);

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

% Load LatLonLimits and zipPaths (INPUTS)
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

% INPUT
requiredStrings = {'DEM'}; 


Niterations = 10;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations

	% Call the function
	[matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = ...
		fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, ([]));

end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations

	% Call the function
	[matchingLatLonLimits, matchingZipPaths, matchingEntriesFlags] = ...
		fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, ([]));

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




