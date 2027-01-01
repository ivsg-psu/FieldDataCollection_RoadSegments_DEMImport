function flagsFileIsRight = fcn_DEMImport_checkTestFiles(localRootFolder, options)
%% fcn_DEMImport_checkTestFiles
%
% Checks that the real PASDA files that the tests use are on this computer, whole.
% The list, with the size and the SHA-256 hash of each file (a fingerprint of its
% contents), is Data/testFiles.csv. It reads every byte of 2 GB. Use it after the
% files were copied, for example into the shared folder of the team.
%
% FORMAT:
%
%      flagsFileIsRight = fcn_DEMImport_checkTestFiles((localRootFolder), (ListFile = listFile), (FigNum = figNum))
%
% INPUTS:
%
%      (OPTIONAL INPUTS)
%      
%      localRootFolder: the folder that holds "download". Default: look where a query
%      looks, in fullfile(pwd,'LargeData') and then in the shared folder (see
%      fcn_DEMImport_findLocalFile)
%      
%      ListFile: the list to check against. Default: Data/testFiles.csv
%
%      FigNum: there is nothing to plot; -1 prints nothing.
%
% OUTPUTS:
%
%      flagsFileIsRight: one true or false for each file of the list: true if it is
%      there with the right size and contents
%
% DEPENDENCIES:
%
%      fcn_DEMImport_findLocalFile
%
% EXAMPLES:
%
%     See the script: script_test_fcn_DEMImport_checkTestFiles
%     for a full test suite.
%
% This function was written on 2027_01_01 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_checkTestFiles
%   % * First write of function

% TO-DO:
%
% - (add items here)

arguments
    localRootFolder = []
    options.ListFile = ''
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
    if ~isempty(localRootFolder) && ~isfolder(localRootFolder)
        error('DEMImport:noSuchFolder','This folder does not exist: %s', localRootFolder);
    end
end

%% Main code
listFile = options.ListFile;
if isempty(listFile)
    listFile = which('testFiles.csv');
end
testFiles = readtable(listFile,'TextType','string','Delimiter',',');
Nfiles = height(testFiles);
flagsFileIsRight = false(Nfiles,1);
for ith_file = 1:Nfiles
    if isempty(localRootFolder)
        thisFile = fcn_DEMImport_findLocalFile(testFiles.File(ith_file), [], FigNum=-1);
    else
        thisFile = fullfile(localRootFolder, testFiles.File(ith_file));
    end
    fileInfo = dir(thisFile);
    if ~isscalar(fileInfo)
        result = 'MISSING';
    elseif fileInfo.bytes~=testFiles.Bytes(ith_file)
        result = sprintf('WRONG SIZE: %.0f bytes, not %.0f', fileInfo.bytes, testFiles.Bytes(ith_file));
    elseif ~strcmpi(fcn_INTERNAL_hashFile(thisFile), testFiles.Sha256(ith_file))
        result = 'DAMAGED: right size, other contents';
    else
        result = 'ok';
        flagsFileIsRight(ith_file) = true;
    end
    if ~flag_max_speed
        fprintf(1,'%-9s %s\n', result, testFiles.File(ith_file));
    end
end
if ~flag_max_speed
    fprintf(1,'%.0f of %.0f test files are here and whole.\n', sum(flagsFileIsRight), Nfiles);
end

%% Plot the results (for debugging)?
% Nothing to plot

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow

%% fcn_INTERNAL_hashFile
function hashText = fcn_INTERNAL_hashFile(fileName)
% The SHA-256 hash of a file, as 64 letters and digits. Reads the file in pieces, so
% that a large file does not fill the memory.
digester = java.security.MessageDigest.getInstance('SHA-256');
fileID = fopen(fileName,'r');
cleanupObject = onCleanup(@() fclose(fileID));
while ~feof(fileID)
    piece = fread(fileID, 64*2^20, '*uint8');
    if ~isempty(piece)
        digester.update(piece);
    end
end
hashText = lower(reshape(dec2hex(typecast(digester.digest,'uint8'),2)',1,[]));
end % Ends fcn_INTERNAL_hashFile
