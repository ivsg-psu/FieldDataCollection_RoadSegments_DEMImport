% script_test_fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive.m
% tests fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive.m

% REVISION HISTORY:
%
% 2026_04_02 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Wrote the code originally, using script_test_scrapeDirectory as starter
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Added cases 20001 and 20002, which download nothing
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   % * Moved to IVSG template v1.11: section titles as in the template, each
%   %   % figure number used once; no case was removed
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
%   Added case 20003: a large copy asks first (B004)
%   % * A case for both forms of the optional inputs (Q026)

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

%% DEMO case: load pamap (9 TB)
figNum = 10001;
titleString = sprintf('DEMO case: load pamap (9 TB)');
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

dataStringToExtract = 'pamap';

% Call the function
warning('This function takes a VERY long time to run (hours). The user must uncomment to run it.')
if 1==0
	fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(scrapeDirectoryResultPASDA, dataStringToExtract, -1)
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

% Call the function
warning('This function takes a VERY long time to run (hours). The user must uncomment to run it.')
if 1==0
	fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(scrapeDirectoryResultPASDA, dataStringToExtract, -1)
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
warning('This function takes a VERY long time to run (hours). The user must uncomment to run it.')
if 1==0
	fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(scrapeDirectoryResultPASDA, dataStringToExtract, -1)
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

%% TEST case: folders are made, files already here are skipped, no download
figNum = 20001;
titleString = sprintf('TEST case: folders are made, files already here are skipped, no download');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% A listing as fcn_DEMImport_scrapePASDA makes it: URL, folder URL, date,
% bytes, scanned. The file is already "downloaded", with the right size.
rootURL = 'https://www.pasda.psu.edu/download/';
listing = { ...
    [rootURL 'pamap/'],          rootURL,            '2026', 0,   1; ...
    [rootURL 'pamap/a.zip'],     [rootURL 'pamap/'], '2026', 100, 1; ...
    [rootURL 'otherData/b.zip'], rootURL,            '2026', 100, 1; ...
    [], [], [], [], []};
testFolder = tempname;
mkdir(fullfile(testFolder,'pamap'));
fileID = fopen(fullfile(testFolder,'pamap','a.zip'),'w');
fwrite(fileID, zeros(1,100,'uint8'));
fclose(fileID);

oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','0');

% Only entries with 'pamap' are used, so b.zip is not asked for
fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(listing, 'pamap', testFolder, -1);
assert(~isfolder(fullfile(testFolder,'otherData')));

% b.zip is not here, so this must stop at the download guard
caughtError = [];
try
    fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(listing, 'otherData', testFolder, []);
catch caughtError
end
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);
rmdir(testFolder,'s');
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:downloadNotAllowed'));

%% TEST case: the older form, with the figure number as third input
figNum = 20002;
titleString = sprintf('TEST case: the older form, with the figure number as third input');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% Nothing in the listing matches, so nothing is copied, in either form
listing = {'https://www.pasda.psu.edu/download/x.zip', 'https://www.pasda.psu.edu/download/', '2026', 100, 1};
fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(listing, 'noSuchName');
fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(listing, 'noSuchName', -1);
fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(listing, 'noSuchName', []);


%% TEST case: a large copy starts only after a yes
figNum = 20003;
titleString = sprintf('TEST case: a large copy starts only after a yes');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% 1 GB: more than 2 seconds. Downloads are off, so a yes ends at the download
% guard, and nothing is loaded in any case
listing = {'https://www.pasda.psu.edu/download/pamap/a.zip', 'https://www.pasda.psu.edu/download/pamap/', '2026', 1E9, 1};
testFolder = tempname;
oldSetting = getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS');
oldAnswer = getenv('MATLABFLAG_DEMIMPORT_BULKCOPY_ANSWER');
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','0');

answers = {'N','Y'};
if batchStartupOptionUsed
    answers{3} = ''; % no answer, and no one to ask: counts as no
end
flagWentOn = false(size(answers));
for ith_answer = 1:length(answers)
    setenv('MATLABFLAG_DEMIMPORT_BULKCOPY_ANSWER',answers{ith_answer});
    try
        fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(listing, 'pamap', testFolder, -1);
    catch ME
        flagWentOn(ith_answer) = strcmp(ME.identifier,'DEMImport:downloadNotAllowed');
    end
end
setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS',oldSetting);
setenv('MATLABFLAG_DEMIMPORT_BULKCOPY_ANSWER',oldAnswer);
if isfolder(testFolder), rmdir(testFolder,'s'); end
assert(isequal(flagWentOn,strcmp(answers,'Y')));


%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% A list with one folder, which is made, and no file to download
testFolder = tempname;
listing = {'https://www.pasda.psu.edu/download/testOnly/', 'https://www.pasda.psu.edu/download/', "2026", 0, 1};
fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(listing, 'testOnly', (fullfile(testFolder,'old')), (-1));
fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(listing, 'testOnly', RootOfLargeDataPath=fullfile(testFolder,'new'), FigNum=-1);
assert(isfolder(fullfile(testFolder,'old','testOnly')));
assert(isfolder(fullfile(testFolder,'new','testOnly')));
% A misspelled name is noticed
caughtError = [];
try
    fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(listing, 'testOnly', RootOfDataPath=testFolder);
catch caughtError
end
assert(strcmp(caughtError.identifier,'DEMImport:unknownInputName'));
rmdir(testFolder,'s');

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
