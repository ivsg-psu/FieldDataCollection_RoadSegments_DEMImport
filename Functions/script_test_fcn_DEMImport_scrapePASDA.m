% script_test_fcn_DEMImport_scrapePASDA.m
% tests fcn_DEMImport_scrapePASDA.m

% REVISION HISTORY:
%
% 2026_04_02 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_scrapePASDA
%   % * Wrote the code originally, using script_test_scrapeDirectory as starter
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_scrapePASDA
%   % * Removed commented-out checks of the Laps library
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_scrapePASDA
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed

% TO-DO:
%
% 2026_03_31 by Sean Brennan, sbrennan@psu.edu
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

%% DEMO case: scrape directory
figNum = 10001;
titleString = sprintf('DEMO case: scrape PASDA directory');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
% figure(figNum); clf;

% Call the function
warning('This operation is VERY slow (30 minutes). The user must uncomment to continue');
if 1==0
	fcn_DEMImport_scrapePASDA(-1)
end



%% DEMO case: load usgs (16.2 TB)
figNum = 10002;
titleString = sprintf('DEMO case: load usgs (16.2 TB)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
% figure(figNum); clf;

if ~exist('scrapeDirectoryResultPASDA','var')
	saveFileName = fullfile(pwd,'Data','scrapeDirectoryResultPASDA.mat');
	if exist(saveFileName,'file')
		load(saveFileName,'scrapeDirectoryResultPASDA');
	else
		error('Unable to find load file for directory scrape: %s',saveFileName);
	end
end

dataStringToExtract = 'usgs';
warning('This operation is VERY slow (30 minutes). The user must uncomment to continue');
if 1==0
	% Call the function
	fcn_DEMImport_scrapePASDA(scrapeDirectoryResultPASDA, dataStringToExtract, -1)
end



%% DEMO case: load lidar (23 TB)
figNum = 10003;
titleString = sprintf('DEMO case: load lidar (23 TB)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
% figure(figNum); clf;

if ~exist('scrapeDirectoryResultPASDA','var')
	saveFileName = fullfile(pwd,'Data','scrapeDirectoryResultPASDA.mat');
	if exist(saveFileName,'file')
		load(saveFileName,'scrapeDirectoryResultPASDA');
	else
		error('Unable to find load file for directory scrape: %s',saveFileName);
	end
end

dataStringToExtract = 'lidar';

% Call the function
warning('This operation is VERY slow (30 minutes). The user must uncomment to continue');
if 1==0
	fcn_DEMImport_scrapePASDA(scrapeDirectoryResultPASDA, dataStringToExtract, -1)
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

%% TEST case: This one returns nothing since there is no portion of the path in criteria
figNum = 20001;
titleString = sprintf('TEST case: This one returns nothing since there is no portion of the path in criteria');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;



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
