function varargout = fcn_DEMImport_retryOnce(functionToCall, options)
%% fcn_DEMImport_retryOnce
%
% Calls a function; if it stops with an error, waits a few seconds and calls it
% once more. Use it for the first access to a file on a data drive: a large
% spinning drive that is asleep needs 2 to 3 seconds to start, and Windows does
% not wait for it, but gives an error such as "fatal device hardware error". The
% second try nearly always works. If it fails too, its error is a real one, and
% is passed on.
%
% FORMAT:
%
%      [outputs] = fcn_DEMImport_retryOnce(functionToCall, (WaitSeconds = seconds), (FigNum = figNum))
%
% INPUTS:
%
%      functionToCall: what to do, as a function without inputs, for example
%      @() unzip(zipFile, folder)
%
%      (OPTIONAL INPUTS)
%
%      WaitSeconds: how long to wait before the second try. Default: 5
%
%      FigNum: there is nothing to plot; -1 skips the input checks.
%
% OUTPUTS:
%
%      The outputs of functionToCall, as many as are asked for
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%     See the script: script_test_fcn_DEMImport_retryOnce
%     for a full test suite.
%
% This function was written on 2027_01_01 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_retryOnce
%   % * First write of function

% TO-DO:
%
% - (add items here)

arguments
    functionToCall
    options.WaitSeconds = 5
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
if flag_check_inputs
    if ~isa(functionToCall,'function_handle')
        error('DEMImport:badFunction','functionToCall must be a function, such as @() unzip(zipFile, folder).');
    end
end

%% Main code
varargout = cell(1,nargout);
try
    [varargout{1:nargout}] = functionToCall();
catch firstError
    fprintf(1,'\nA file could not be read or written: %s\nIn case its drive is still starting up: waiting %.0f s, then trying once more.\n', ...
        firstError.message, options.WaitSeconds);
    pause(options.WaitSeconds);
    [varargout{1:nargout}] = functionToCall();
    fprintf(1,'The second try worked.\n');
end

%% Plot the results (for debugging)?
% Nothing to plot

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
% (none)
