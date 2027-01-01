function value = fcn_DEMImport_pickInput(optionName, valueByName, valueByPlace, defaultValue, allOptionNames, options)
%% fcn_DEMImport_pickInput
%
% For the functions of this library whose optional inputs can be given in two
% ways: by name, such as MergeMethod='mean', or by place, as in older calls.
% Gives the value of one optional input, from whichever form was used, or its
% default if neither was.
%
% It stops with an error if an input is given both ways, and if an option name
% is misspelled. MATLAB itself does not notice a misspelled name in such a
% function: it takes the name for the value of the next input by place.
%
% FORMAT:
%
%      value = fcn_DEMImport_pickInput(optionName, valueByName, valueByPlace, ...
%          defaultValue, allOptionNames, (FigNum = figNum))
%
% INPUTS:
%
%      optionName: the name of this input, such as "MergeMethod"
%
%      valueByName: its value if it was given by name; empty if not
%
%      valueByPlace: its value if it was given by place; empty if not
%
%      defaultValue: the value to use if both are empty
%
%      allOptionNames: the names of all optional inputs of the calling
%      function, as a string array, to recognize a misspelled one
%
%      (OPTIONAL INPUTS)
%
%      FigNum: there is nothing to plot; -1 skips the input checks.
%
% OUTPUTS:
%
%      value: the value to use
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%     See the script: script_test_fcn_DEMImport_pickInput
%     for a full test suite.
%
% This function was written on 2027_01_01 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_pickInput
%   % * First write of function (Q026)

% TO-DO:
%
% - (add items here)

arguments
    optionName
    valueByName
    valueByPlace
    defaultValue
    allOptionNames
    options.FigNum = []
end

%% Debugging and Input checks
flag_max_speed = isequal(options.FigNum,-1);
flag_check_inputs = ~flag_max_speed && ~strcmp(getenv('MATLABFLAG_DEMIMPORT_FLAG_CHECK_INPUTS'),'0');
flag_do_debug = ~flag_max_speed && strcmp(getenv('MATLABFLAG_DEMIMPORT_FLAG_DO_DEBUG'),'1');

if flag_do_debug
    st = dbstack;
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?
% A value given by place that looks like a misspelled option name: one word with
% a capital letter inside, such as MergMethod, that starts or ends with the same
% three letters as a real option name. (A path or a file name has other
% characters in it, and a word such as CountyMosaics starts and ends otherwise.)
if flag_check_inputs && (ischar(valueByPlace) || (isstring(valueByPlace) && isscalar(valueByPlace)))
    thisText = char(valueByPlace);
    if ~isempty(regexp(thisText,'^[A-Za-z]*[a-z][A-Z][A-Za-z]*$','once')) && length(thisText)>=4
        allOptionNames = string(allOptionNames);
        flagIsAlike = startsWith(allOptionNames,thisText(1:3),'IgnoreCase',true) | endsWith(allOptionNames,thisText(end-2:end),'IgnoreCase',true);
        if any(flagIsAlike)
            error('DEMImport:unknownInputName','There is no input named "%s". The optional inputs are: %s.', thisText, strjoin(allOptionNames,', '));
        end
    end
end

%% Main code
if ~isempty(valueByName) && ~isempty(valueByPlace)
    error('DEMImport:inputGivenTwice','%s is given twice: by name, and by its place among the inputs.', optionName);
elseif ~isempty(valueByName)
    value = valueByName;
elseif ~isempty(valueByPlace)
    value = valueByPlace;
else
    value = defaultValue;
end

%% Plot the results (for debugging)?
% Nothing to plot

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
% (none)
