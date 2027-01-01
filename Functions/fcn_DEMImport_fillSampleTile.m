function limitsLatLon = fcn_DEMImport_fillSampleTile(zipFile, elevationsInFeet, options)
%% fcn_DEMImport_fillSampleTile
%
% Makes a small made-up elevation tile, built like those of PASDA: a zip file
% with a GeoTIFF grid in Pennsylvania State Plane feet and an XML file that
% states its limits. Tests use it, so they need no download, and the right
% answer is known exactly.
%
% FORMAT:
%
%      limitsLatLon = fcn_DEMImport_fillSampleTile(zipFile, elevationsInFeet, ...
%          (LowerLeftFt = [x y]), (TileSizeFt = size), (StatedLimits = limits), ...
%          (MissingDataIndicator = value), (FigNum = figNum))
%
% INPUTS:
%
%      zipFile: full path of the zip file to write. The name must end in
%      PAN_dem.zip (Pennsylvania North) or PAS_dem.zip (South).
%
%      elevationsInFeet: N x M grid of elevations in feet. The first row is
%      the north edge, the first column the west edge.
%
%      (OPTIONAL INPUTS)
%
%      LowerLeftFt: [x y] of the south-west corner, in State Plane feet.
%      Default: [1940000 250000], the tile of the Penn State test track
%
%      TileSizeFt: length of each side in feet. Default: 10000, as PASDA
%
%      StatedLimits: [lat_low lat_high lon_low lon_high] to write in the XML
%      file. Default: the true limits. Give wrong ones to test for them.
%
%      MissingDataIndicator: the fill value that the grid file names for cells
%      without data. Default: none named
%
%      FigNum: there is nothing to plot; -1 skips the input checks.
%
% OUTPUTS:
%
%      limitsLatLon: the true limits, [lat_low lat_high lon_low lon_high]
%
% DEPENDENCIES:
%
%      Mapping Toolbox
%
% EXAMPLES:
%
%     See the script: script_test_fcn_DEMImport_fillSampleTile
%     for a full test suite.
%
% This function was written on 2026_12_27 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_fillSampleTile
%   % * First write of function
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_DEMImport_fillSampleTile
%   % * Moved to IVSG template v1.11: section titles and the ends of inner
%   %   % functions as in the template; no change to the results

% TO-DO:
%
% - (add items here)

arguments
    zipFile
    elevationsInFeet
    options.LowerLeftFt = [1940000 250000]
    options.TileSizeFt = 10000
    options.StatedLimits = []
    options.MissingDataIndicator = []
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
    if ~endsWith(zipFile,["PAN_dem.zip","PAS_dem.zip"])
        error('DEMImport:badTileName','The name of zipFile must end in PAN_dem.zip or PAS_dem.zip.');
    end
    if ~isnumeric(elevationsInFeet) || ~ismatrix(elevationsInFeet) || any(size(elevationsInFeet)<2)
        error('DEMImport:badGrid','elevationsInFeet must be a grid of numbers, at least 2 by 2.');
    end
end

%% Main code
zipFile = char(zipFile);
[zipFolder, tileName] = fileparts(zipFile);
if ~isfolder(zipFolder)
    mkdir(zipFolder);
end

if endsWith(tileName,'PAN_dem')
    crsCode = 2271; % NAD83 / Pennsylvania North (ftUS)
else
    crsCode = 2272; % NAD83 / Pennsylvania South (ftUS)
end

xLimits = options.LowerLeftFt(1) + [0 options.TileSizeFt];
yLimits = options.LowerLeftFt(2) + [0 options.TileSizeFt];

% True limits: the four corners, converted to latitude and longitude
[latCorners, lonCorners] = projinv(projcrs(crsCode), xLimits([1 2 1 2]), yLimits([1 1 2 2]));
limitsLatLon = [min(latCorners) max(latCorners) min(lonCorners) max(lonCorners)];

statedLimits = options.StatedLimits;
if isempty(statedLimits)
    statedLimits = limitsLatLon;
end

% Work in a folder of its own, removed at the end
workFolder = tempname;
mkdir(workFolder);
cleanupObject = onCleanup(@() rmdir(workFolder,'s'));

tifFile = fullfile(workFolder,[tileName '.tif']);
Rmap = maprefcells(xLimits, yLimits, size(elevationsInFeet), 'ColumnsStartFrom','north');
geotiffwrite(tifFile, single(elevationsInFeet), Rmap, 'CoordRefSysCode', crsCode);
if ~isempty(options.MissingDataIndicator)
    fcn_INTERNAL_nameFillValue(tifFile, options.MissingDataIndicator);
end

xmlFile = [tifFile '.xml'];
fileID = fopen(xmlFile,'w');
fprintf(fileID,'<?xml version="1.0"?>\n<metadata>\n');
fprintf(fileID,'<geoBox esriExtentType="decdegrees">\n');
fprintf(fileID,'<westBL>%.9f</westBL>\n<eastBL>%.9f</eastBL>\n<northBL>%.9f</northBL>\n<southBL>%.9f</southBL>\n', ...
    statedLimits(3), statedLimits(4), statedLimits(2), statedLimits(1));
fprintf(fileID,'</geoBox>\n<nativeExtBox>\n');
fprintf(fileID,'<westBL>%.3f</westBL>\n<eastBL>%.3f</eastBL>\n<northBL>%.3f</northBL>\n<southBL>%.3f</southBL>\n', ...
    xLimits(1), xLimits(2), yLimits(2), yLimits(1));
fprintf(fileID,'</nativeExtBox>\n</metadata>\n');
fclose(fileID);

zip(zipFile, {tifFile, xmlFile});

%% Plot the results (for debugging)?
% Nothing to plot

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow

%% fcn_INTERNAL_nameFillValue
function fcn_INTERNAL_nameFillValue(tifFile, fillValue)
% Adds the tag 42113 to a TIFF file. It holds, as text, the value of cells
% without data. MATLAB can read this tag, but not write it. The list of tags is
% copied to the end of the file, with the new one added as the last.
fileID = fopen(tifFile,'r','ieee-le');
fileBytes = fread(fileID,Inf,'*uint8')';
fclose(fileID);
if ~isequal(fileBytes(1:4), uint8([73 73 42 0]))
    error('DEMImport:notLittleEndianTIFF','Only little-endian TIFF files are supported.');
end

listStart = double(typecast(fileBytes(5:8),'uint32')); % counted from 0
Ntags = double(typecast(fileBytes(listStart+(1:2)),'uint16'));
oldTags = fileBytes(listStart+2+(1:12*Ntags));
nextList = fileBytes(listStart+2+12*Ntags+(1:4));

if mod(length(fileBytes),2)==1
    fileBytes(end+1) = 0; % lists must start at an even place
end
fillText = [uint8(sprintf('%.10g',fillValue)) 0];
fillText = [fillText zeros(1,max(0,6-length(fillText)),'uint8')]; % longer than 4, so it is stored outside the list
textStart = length(fileBytes);
fileBytes = [fileBytes fillText];
if mod(length(fileBytes),2)==1
    fileBytes(end+1) = 0;
end
newListStart = length(fileBytes);
newTag = [typecast(uint16([42113 2]),'uint8') typecast(uint32([length(fillText) textStart]),'uint8')];
fileBytes = [fileBytes typecast(uint16(Ntags+1),'uint8') oldTags newTag nextList];
fileBytes(5:8) = typecast(uint32(newListStart),'uint8');

fileID = fopen(tifFile,'w');
fwrite(fileID, fileBytes, 'uint8');
fclose(fileID);
end % Ends fcn_INTERNAL_nameFillValue
