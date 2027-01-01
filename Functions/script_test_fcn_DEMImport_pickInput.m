% script_test_fcn_DEMImport_pickInput
% tests fcn_DEMImport_pickInput.m
%
% IVSG template: test script v1.3 (2026-12-28)

% REVISION HISTORY:
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_pickInput
%   % * Wrote the code originally

% TO-DO:
%
% - (add items here)

%% Set up the workspace
close all

%% Code demos start here
% Figures start with 1
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: one optional input, given by name
figNum = 10001;
titleString = sprintf('DEMO case: one optional input, given by name');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The call, exactly as you would type it in a function with two optional inputs:
%   "MergeMethod"            - the name of this input
%   'mean'                   - its value as given by name ([] if it was not)
%   []                       - its value as given by place ([] if it was not)
%   'first'                  - the default
%   ["MergeMethod" "FigNum"] - the names of all optional inputs of the function
value = fcn_DEMImport_pickInput("MergeMethod", 'mean', [], 'first', ["MergeMethod" "FigNum"]);

% For automatic testing only: check the results
assert(strcmp(value,'mean'));

%% Check assertions for basic path operations and function testing
% Figures start with 2
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: by place, and the default
figNum = 20001;
titleString = sprintf('TEST case: by place, and the default');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

allNames = ["MergeMethod" "FigNum"];
assert(strcmp(fcn_DEMImport_pickInput("MergeMethod", [], 'median', 'first', allNames),'median'));
assert(strcmp(fcn_DEMImport_pickInput("MergeMethod", [], [], 'first', allNames),'first'));
assert(isempty(fcn_DEMImport_pickInput("FigNum", [], [], [], allNames)));
assert(isequal(fcn_DEMImport_pickInput("FigNum", -1, [], [], allNames),-1));
assert(isequal(fcn_DEMImport_pickInput("Anything", 0, [], 5, "Anything"),0)); % 0 and false are values, not "empty"

%% TEST case: an input that is given twice is rejected
figNum = 20002;
titleString = sprintf('TEST case: an input that is given twice is rejected');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

caughtError = [];
try
    fcn_DEMImport_pickInput("FigNum", 5, 6, [], "FigNum");
catch caughtError
end
assert(strcmp(caughtError.identifier,'DEMImport:inputGivenTwice'));

%% TEST case: a misspelled name is rejected, other text is not
figNum = 20003;
titleString = sprintf('TEST case: a misspelled name is rejected, other text is not');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

allNames = ["RequiredStrings" "MergeMethod" "LocalRootFolder" "FigNum"];
for misspelled = ["RequirdStrings" "MergMethod" "RootFolder" "FigNumber" "FigNm" "mergeMethd"]
    caughtError = [];
    try
        fcn_DEMImport_pickInput("RequiredStrings", [], misspelled, [], allNames);
    catch caughtError
    end
    assert(strcmp(caughtError.identifier,'DEMImport:unknownInputName'));
    assert(contains(caughtError.message,misspelled) && contains(caughtError.message,'LocalRootFolder'));
end
for goodText = ["DEM" "\DEM\" "North" "CountyMosaics" "mean" "D:\LargeData" "interpolate" "r-" "p"]
    assert(isequal(fcn_DEMImport_pickInput("RequiredStrings", [], goodText, [], allNames),goodText));
end

%% Fast Mode Tests
% Figures start with 8
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, FigNum=-1\n',figNum);
assert(strcmp(fcn_DEMImport_pickInput("MergeMethod", 'mean', [], 'first', "MergeMethod", FigNum=-1),'mean'));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %
end

%% Functions follow
% (none)
