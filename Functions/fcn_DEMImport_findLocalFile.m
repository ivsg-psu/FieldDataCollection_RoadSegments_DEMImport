function localFile = fcn_DEMImport_findLocalFile(pasdaPath, localRootFolder, options)
%% fcn_DEMImport_findLocalFile
%
% Finds a file of the PASDA website on this computer. It looks first in the
% given folder, then in the shared folder of the team, if this setting names one:
% 
%      setenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER','<folder>');
% 
% Both hold the files in the same folders as on the PASDA website, from
% "download" down. It never downloads.
%
% FORMAT:
%
%      localFile = fcn_DEMImport_findLocalFile(pasdaPath, (localRootFolder), (FigNum = figNum))
%
% INPUTS:
%
%      pasdaPath: the path of the file on the PASDA website, from "download" on, with
%      either kind of slash (text)
%      
%      (OPTIONAL INPUTS)
%      
%      localRootFolder: the folder that holds "download". Default:
%      fullfile(pwd,'LargeData')
%      
%      FigNum: there is nothing to plot; -1 skips the input checks.
%
% OUTPUTS:
%
%      localFile: the full path of the file, or '' if it is in neither folder. A file of
%      0 bytes counts as missing, with a warning: it is what a failed copy leaves.
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%     See the script: script_test_fcn_DEMImport_findLocalFile
%     for a full test suite.
%
% This function was written on 2027_01_01 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_findLocalFile
%   % * First write of function

% TO-DO:
%
% - (add items here)

arguments
    pasdaPath
    localRootFolder = []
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
    if ~(ischar(pasdaPath) || (isstring(pasdaPath) && isscalar(pasdaPath)))
        error('DEMImport:badPasdaPath','pasdaPath must be text: one path.');
    end
end

%% Main code
if isempty(localRootFolder)
    localRootFolder = fullfile(pwd,'LargeData');
end
relativePath = regexp(strrep(char(pasdaPath),'/','\'), 'download\\.*$', 'match', 'once');
if isempty(relativePath)
    error('DEMImport:badPasdaPath','pasdaPath must contain "download" and a file name. It is: %s', char(pasdaPath));
end
relativePath = strrep(relativePath,'\',filesep);

localFile = '';
for folder = {char(localRootFolder), getenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER')}
    if isempty(folder{1})
        continue; % no shared folder is named
    end
    thisFile = fullfile(folder{1}, relativePath);
    fileInfo = dir(thisFile);
    if isscalar(fileInfo) && fileInfo.bytes==0
        warning('DEMImport:emptyZipFile','This file is here, but it is empty (0 bytes), so it counts as missing:\n%s', thisFile);
    elseif isscalar(fileInfo)
        localFile = thisFile;
        break;
    end
end

%% Plot the results (for debugging)?
% Nothing to plot

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
% (none)
