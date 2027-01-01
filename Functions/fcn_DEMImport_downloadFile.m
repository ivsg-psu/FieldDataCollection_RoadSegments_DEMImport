function saveTime = fcn_DEMImport_downloadFile(thisURL, localFile, options)
%% fcn_DEMImport_downloadFile
%
% Downloads one file from the web, but only if downloads are allowed. Every
% file download in this repo goes through this function, so no test, demo or
% elevation query can start one that nobody asked for.
%
% Downloads are OFF unless this setting is '1':
%
%      setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','1');
%
% When they are off, the function stops with the error
% 'DEMImport:downloadNotAllowed', which names the file and the line to type.
%
% FORMAT:
%
%      saveTime = fcn_DEMImport_downloadFile(thisURL, localFile, (FigNum = figNum))
%
% INPUTS:
%
%      thisURL: the web address of the file (text)
%
%      localFile: the full path of the file to write (text). Its folder is
%      made if it does not exist.
%
%      (OPTIONAL INPUTS)
%
%      FigNum: there is nothing to plot; -1 skips the input checks.
%
% OUTPUTS:
%
%      saveTime: how long the download took, in seconds
%
% DEPENDENCIES:
%
%      fcn_DEMImport_retryOnce
%
% EXAMPLES:
%
%     See the script: script_test_fcn_DEMImport_downloadFile
%     for a full test suite.
%
% This function was written on 2026_12_27 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_downloadFile
%   % * First write of function
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_downloadFile
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_downloadFile
%   % * The message says first that nothing is broken
%   % * If a data drive does not answer, for example since it is starting up,
%   %   % waits and tries once more (Q020)

% TO-DO:
%
% - (add items here)

arguments
    thisURL
    localFile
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
    if ~(ischar(thisURL) || (isstring(thisURL) && isscalar(thisURL)))
        error('DEMImport:badURL','thisURL must be text: one web address.');
    end
    if ~(ischar(localFile) || (isstring(localFile) && isscalar(localFile)))
        error('DEMImport:badLocalFile','localFile must be text: one file path.');
    end
end

%% Main code
thisURL = char(thisURL);
localFile = char(localFile);

if ~strcmp(getenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS'),'1')
    error('DEMImport:downloadNotAllowed', ...
        ['Nothing is broken: this file is not on this computer, and downloads are turned off.\n' ...
        '  file:         %s\n' ...
        '  available at: %s\n' ...
        'To allow downloads in this MATLAB session, type:\n' ...
        '  setenv(''MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS'',''1'');'], ...
        localFile, thisURL);
end

localFolder = fileparts(localFile);
if ~isempty(localFolder) && ~isfolder(localFolder)
    fcn_DEMImport_retryOnce(@() mkdir(localFolder));
end

% Download under a temporary name first, so that a download that breaks off
% never leaves a partial file that looks complete
temporaryFile = [localFile '.part'];
startTime = tic;
try
    websave(temporaryFile, thisURL);
catch ME
    if isfile(temporaryFile)
        delete(temporaryFile);
    end
    error('DEMImport:downloadFailed', ...
        'Unable to download a file.\n  from:   %s\n  to:     %s\n  reason: %s', ...
        thisURL, localFile, ME.message);
end
movefile(temporaryFile, localFile, 'f');
saveTime = toc(startTime);

%% Plot the results (for debugging)?
% Nothing to plot

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
% (none)
