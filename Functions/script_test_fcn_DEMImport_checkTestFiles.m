% script_test_fcn_DEMImport_checkTestFiles
% tests fcn_DEMImport_checkTestFiles.m
%
% IVSG template: test script v1.3 (2026-12-28)

% REVISION HISTORY:
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_checkTestFiles
%   % * Wrote the code originally

% TO-DO:
%
% - (add items here)

%% Set up the workspace
close all

%% Code demos start here
% Figures start with 1
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: which real test files are on this computer?
figNum = 10001;
titleString = sprintf('DEMO case: which real test files are on this computer?');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The call, exactly as you would type it:
flagsFileIsRight = fcn_DEMImport_checkTestFiles;

% For automatic testing only: check the results. How many files are here differs
% from computer to computer, so only the form of the answer is checked
assert(islogical(flagsFileIsRight));
assert(isequal(size(flagsFileIsRight),[20 1]));

%% Check assertions for basic path operations and function testing
% Figures start with 2
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: missing, short and damaged files are found
figNum = 20001;
titleString = sprintf('TEST case: missing, short and damaged files are found');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% A list of four small files, each holding "abc" when it is whole. The hash of
% "abc" is a published example of the SHA-256 standard
hashOfABC = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";
testFolder = tempname;
mkdir(testFolder);
File = ["right.zip"; "missing.zip"; "short.zip"; "damaged.zip"];
listFile = fullfile(testFolder,'list.csv');
writetable(table(File, 3*ones(4,1), repmat(hashOfABC,4,1), 'VariableNames',{'File','Bytes','Sha256'}), listFile);
contents = {'abc','','ab','abd'};
for ith_file = [1 3 4]
    fileID = fopen(fullfile(testFolder,File(ith_file)),'w');
    fprintf(fileID,'%s',contents{ith_file});
    fclose(fileID);
end
printedText = evalc('flagsFileIsRight = fcn_DEMImport_checkTestFiles(testFolder, ListFile=listFile);');
rmdir(testFolder,'s');
assert(isequal(flagsFileIsRight,[true; false; false; false]));
assert(contains(printedText,'MISSING') && contains(printedText,'WRONG SIZE') && contains(printedText,'DAMAGED'));

%% TEST case: a folder that does not exist is rejected
figNum = 20002;
titleString = sprintf('TEST case: a folder that does not exist is rejected');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

caughtError = [];
try
    fcn_DEMImport_checkTestFiles(tempname);
catch caughtError
end
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:noSuchFolder'));

%% Fast Mode Tests
% Figures start with 8
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, FigNum=-1\n',figNum);
testFolder = tempname;
mkdir(testFolder);
printedText = evalc('flagsFileIsRight = fcn_DEMImport_checkTestFiles(testFolder, FigNum=-1);');
rmdir(testFolder);
assert(isempty(printedText));
assert(~any(flagsFileIsRight));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %
end

%% Functions follow
% (none)
