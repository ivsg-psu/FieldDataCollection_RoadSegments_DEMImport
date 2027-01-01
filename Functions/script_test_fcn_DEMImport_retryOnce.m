% script_test_fcn_DEMImport_retryOnce
% tests fcn_DEMImport_retryOnce.m
%
% A drive that is asleep cannot be made by a test. Here a file that is not there
% at first, and appears while the function waits, stands for it.
%
% IVSG template: test script v1.3 (2026-12-28)

% REVISION HISTORY:
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_retryOnce
%   % * Wrote the code originally

% TO-DO:
%
% - (add items here)

%% Set up the workspace
close all

%% Code demos start here
% Figures start with 1
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: read a file, with a second try if the drive is asleep
figNum = 10001;
titleString = sprintf('DEMO case: read a file, with a second try if the drive is asleep');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: a small file in the temporary folder
fileName = [tempname '.txt'];
writelines("some text", fileName);

% The call, exactly as you would type it:
%   @() fileread(fileName) - what to do: here, read a file
fileText = fcn_DEMImport_retryOnce(@() fileread(fileName));

% For automatic testing only: check the results
delete(fileName);
assert(strcmp(strtrim(fileText),'some text'));

%% Check assertions for basic path operations and function testing
% Figures start with 2
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: the second try works
figNum = 20001;
titleString = sprintf('TEST case: the second try works');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The file appears after 0.3 seconds, while the function waits
fileName = [tempname '.txt'];
lateWriter = timer('StartDelay',0.3, 'TimerFcn',@(~,~) writelines("late", fileName));
start(lateWriter);
fileText = fcn_DEMImport_retryOnce(@() fileread(fileName), WaitSeconds=1);
delete(lateWriter);
delete(fileName);
assert(strcmp(strtrim(fileText),'late'));

%% TEST case: if the second try fails too, its error is passed on
figNum = 20002;
titleString = sprintf('TEST case: if the second try fails too, its error is passed on');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

caughtError = [];
startTime = tic;
try
    fcn_DEMImport_retryOnce(@() error('testOnly:stillBroken','still broken'), WaitSeconds=0.5);
catch caughtError
end
elapsedSeconds = toc(startTime);
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'testOnly:stillBroken'));
assert(elapsedSeconds >= 0.5); % it waited once

%% TEST case: no output, and several outputs
figNum = 20003;
titleString = sprintf('TEST case: no output, and several outputs');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

testFolder = tempname;
fcn_DEMImport_retryOnce(@() mkdir(testFolder));
assert(isfolder(testFolder));
rmdir(testFolder);
[largest, whereLargest] = fcn_DEMImport_retryOnce(@() max([3 9 4]));
assert(isequal([largest whereLargest],[9 2]));

%% TEST case: a wrong input is rejected
figNum = 20004;
titleString = sprintf('TEST case: a wrong input is rejected');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

caughtError = [];
try
    fcn_DEMImport_retryOnce('fileread');
catch caughtError
end
assert(isa(caughtError,'MException'));
assert(strcmp(caughtError.identifier,'DEMImport:badFunction'));

%% Fast Mode Tests
% Figures start with 8
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, FigNum=-1\n',figNum);
assert(isequal(fcn_DEMImport_retryOnce(@() 1+1, FigNum=-1), 2));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %
end

%% Functions follow
% (none)
