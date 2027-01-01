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
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_scrapePASDA
%   Cases 10001, 20001 and 20002 run the function, on a small made-up
%     % website in a temporary folder (B005). Cases 10002 and 10003 are gone:
%     % they were switched off, and called this function with the inputs of
%     % another one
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

%% DEMO case: list a small made-up website
figNum = 10001;
titleString = sprintf('DEMO case: list a small made-up website');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: saved pages in a temporary folder, in PASDA's form
testFolder = fcn_INTERNAL_fillSampleSite;

% The call, as you would type it for a part of the real website:
%   startAddress - the web folder to start from, ending in '/', such as
%                  'https://www.pasda.psu.edu/download/adamscounty/'
startAddress = ['file:///' strrep(testFolder,'\','/') '/download/'];
listing = fcn_DEMImport_scrapePASDA(startAddress);

% For automatic testing only: check the results
rmdir(testFolder,'s');
assert(iscell(listing));
assert(isequal(size(listing),[5 5])); % the start, two folders, two files
assert(isequal(sort(string(listing(:,1))), sort(startAddress + ["";"countyA/";"countyA/one.zip";"countyB/";"countyB/two.zip"])));
bytes = cell2mat(listing(:,4));
assert(isequal(bytes(endsWith(string(listing(:,1)),"one.zip")),1234));
assert(isequal(bytes(endsWith(string(listing(:,1)),"two.zip")),5678));
assert(isequal(cell2mat(listing(:,5)),ones(5,1))); % all folders were looked into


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

%% TEST case: the list is saved only if asked
figNum = 20001;
titleString = sprintf('TEST case: the list is saved only if asked');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = fcn_INTERNAL_fillSampleSite;
startAddress = ['file:///' strrep(testFolder,'\','/') '/download/'];
usualFile = fullfile(pwd,'Data','scrapeDirectoryResultPASDA.mat');
infoBefore = dir(usualFile);
saveFileName = fullfile(testFolder,'list.mat');
listing = fcn_DEMImport_scrapePASDA(startAddress, saveFileName, (-1));
saved = load(saveFileName);
assert(isequal(saved.scrapeDirectoryResultPASDA,listing));
delete(saveFileName);
fcn_DEMImport_scrapePASDA(startAddress, [], (-1));
assert(~isfile(saveFileName));
assert(isequal(dir(usualFile),infoBefore)); % the usual file is not touched
rmdir(testFolder,'s');

%% TEST case: a wrong start address is rejected
figNum = 20002;
titleString = sprintf('TEST case: a wrong start address is rejected');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

for badAddress = ["https://www.pasda.psu.edu/download/adamscounty", "https://www.pasda.psu.edu/"]
    caughtError = [];
    try
        fcn_DEMImport_scrapePASDA(badAddress);
    catch caughtError
    end
    assert(isa(caughtError,'MException'));
    assert(strcmp(caughtError.identifier,'DEMImport:badStartAddress'));
end


%% TEST case: the optional inputs by place (older form) and by name (newer form)
figNum = 20090;
titleString = sprintf('TEST case: the optional inputs by place and by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = fcn_INTERNAL_fillSampleSite;
startAddress = ['file:///' strrep(testFolder,'\','/') '/download/'];
oldForm = fcn_DEMImport_scrapePASDA(startAddress, [], (-1));
newForm = fcn_DEMImport_scrapePASDA(StartAddress=startAddress, FigNum=-1);
assert(isequaln(newForm,oldForm));
% A misspelled name is noticed
caughtError = [];
try
    fcn_DEMImport_scrapePASDA(StartAdress=startAddress);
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

%% fcn_INTERNAL_fillSampleSite
function testFolder = fcn_INTERNAL_fillSampleSite
% Saves pages like those of the PASDA website into a new temporary folder: two
% folders, each with one file
testFolder = tempname;
pages = { ...
    'download/',         '<dir> <A HREF="/download/countyA/">countyA</A><br> 6/15/2017  5:37 PM        <dir> <A HREF="/download/countyB/">countyB</A>'; ...
    'download/countyA/', '1234 <A HREF="/download/countyA/one.zip">one.zip</A>'; ...
    'download/countyB/', '5678 <A HREF="/download/countyB/two.zip">two.zip</A>'};
for ith_page = 1:size(pages,1)
    thisFolder = fullfile(testFolder,pages{ith_page,1});
    mkdir(thisFolder);
    fileID = fopen(fullfile(thisFolder,'index.html'),'w');
    fprintf(fileID,'<html><body><pre><A HREF="/">[To Parent Directory]</A><br><br> 6/15/2017  4:05 AM        %s<br></pre></body></html>', pages{ith_page,2});
    fclose(fileID);
end
end % Ends fcn_INTERNAL_fillSampleSite
