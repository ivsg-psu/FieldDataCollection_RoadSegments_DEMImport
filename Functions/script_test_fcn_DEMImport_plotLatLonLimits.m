%% script_test_fcn_DEMImport_plotLatLonLimits
% Exercises the function: fcn_DEMImport_plotLatLonLimits

% REVISION HISTORY:
% 
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_plotLatLonLimits
%   % * Wrote this code originally
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_plotLatLonLimits
%   % * Plot checks look in the case's own figure
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_plotLatLonLimits
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_plotLatLonLimits
%   Cases 20001 and 80002 test the output and fast mode (B001, B002);
%     % they were empty or commented out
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

%% DEMO case: Basic demo of one limit region and default plot format

figNum = 10001;
titleString = sprintf('DEMO case: Basic demo of one limit region and default plot format');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Set inputs
limitsLatLon = [40.3788   40.3862  -79.8856  -79.8759];
plotFormat = [];

% Call the function
h_geoplot = fcn_DEMImport_plotLatLonLimits(limitsLatLon, (plotFormat), (figNum)); 

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(ishandle(h_geoplot));

% Check variable sizes
assert(isequal(size(h_geoplot),[1 1]));

% Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure


%% DEMO case: Basic demo of one limit region with user-specified plot format

figNum = 10002;
titleString = sprintf('DEMO case: Basic demo of one limit region with user-specified plot format');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Set inputs
limitsLatLon = [40.3788   40.3862  -79.8856  -79.8759];
clear plotFormat
plotFormat.Color = [0 0.7 0];
plotFormat.Marker = '.';
plotFormat.MarkerSize = 10;
plotFormat.LineStyle = '-';
plotFormat.LineWidth = 3;

% Call the function
h_geoplot = fcn_DEMImport_plotLatLonLimits(limitsLatLon, (plotFormat), (figNum)); 

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(ishandle(h_geoplot));

% Check variable sizes
assert(isequal(size(h_geoplot),[1 1]));

% Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'-regexp','Type','axes$'))); % looks in this case's own figure

%% DEMO case: Basic demo of many limit regions with user-specified plot format

figNum = 10003;
titleString = sprintf('DEMO case: Basic demo of many limit regions with user-specified plot format');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Set inputs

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
limitsLatLon = fcn_DEMImport_selectEntriesByZipPathStrings(requiredStrings, LatLonLimits, zipPaths, (-1));


clear plotFormat
plotFormat.Color = [0 0.7 0];
plotFormat.Marker = '.';
plotFormat.MarkerSize = 10;
plotFormat.LineStyle = '-';
plotFormat.LineWidth = 3;

% Call the function
limitsLatLon = limitsLatLon(~isnan(limitsLatLon(:,1)),:);

h_geoplot = fcn_DEMImport_plotLatLonLimits(limitsLatLon, (plotFormat), (figNum)); 

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(ishandle(h_geoplot));

% Check variable sizes
assert(isequal(size(h_geoplot),[1 1]));

% Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));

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

%% TEST case: the output is the handle of the plot, so the plot can be changed
figNum = 20001;
titleString = sprintf('TEST case: the output is the handle of the plot, so the plot can be changed');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

limitsLatLon = [40.3788   40.3862  -79.8856  -79.8759];
h_geoplot = fcn_DEMImport_plotLatLonLimits(limitsLatLon, [], (figNum));

assert(isgraphics(h_geoplot,'line'));
assert(isequal(ancestor(h_geoplot,'figure'), findall(groot,'Type','figure','Number',figNum)));
set(h_geoplot,'LineWidth',5);
assert(isequal(get(h_geoplot,'LineWidth'),5));
assert(max(abs([min(h_geoplot.LatitudeData) max(h_geoplot.LatitudeData) min(h_geoplot.LongitudeData) max(h_geoplot.LongitudeData)] - limitsLatLon)) < 1e-9);


%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

limits = [40 41 -78 -77];
% 'p', a five-pointed star, would be lost if the option were named PlotFormat:
% MATLAB would take it for the start of that name
oldForm = fcn_DEMImport_plotLatLonLimits(limits, ('p'), (figNum));
assert(strcmp(oldForm.Marker,'pentagram'));
newForm = fcn_DEMImport_plotLatLonLimits(limits, LineSpec='p', FigNum=figNum);
assert(strcmp(newForm.Marker,'pentagram'));
assert(isequal(ancestor(newForm,'figure').Number,figNum));
for thisHandle = {fcn_DEMImport_plotLatLonLimits(limits, 'p'), fcn_DEMImport_plotLatLonLimits(limits, 'p', [])}
    assert(strcmp(thisHandle{1}.Marker,'pentagram'));
    close(ancestor(thisHandle{1},'figure')); % a new figure, since no number was given
end
% A misspelled name is noticed
caughtError = [];
try
    fcn_DEMImport_plotLatLonLimits(limits, LineSpc='r-');
catch caughtError
end
assert(strcmp(caughtError.identifier,'DEMImport:unknownInputName'));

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

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

NfiguresBefore = length(findall(groot,'Type','figure'));
h_geoplot = fcn_DEMImport_plotLatLonLimits([40.3788 40.3862 -79.8856 -79.8759], [], (-1));
assert(isempty(h_geoplot));

% Make sure no figure opened up, whatever its number
assert(isequal(length(findall(groot,'Type','figure')), NfiguresBefore));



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




