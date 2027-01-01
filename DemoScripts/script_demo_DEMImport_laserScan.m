%% script_demo_DEMImport_laserScan
% Demo: color the points of a laser scan (LAS files) by height, by intensity,
% and by whichever of the two stands out more at each point, so that both the
% buildings and the road can be seen.
%
% How to run: first run script_demo_DEMImport from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_DEMImport_laserScan
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_DEMImport_laserScan
%
% It shows its work as panels in one figure, played by
% fcn_DEMImport_demoPanels. It needs no download: it uses a small MADE-UP
% scan, and says so. If the four laser scan files of the Penn State test
% track are in LargeData/LAS_testTrack, it uses those instead (this needs the
% Lidar Toolbox and the Computer Vision Toolbox). Distances and heights are in
% meters; laser intensity has no unit.
%
% This script was written on 2026_12_31 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.2 (2026-12-28)

% REVISION HISTORY:
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script. It replaces
%   % script_demo_DEMImport_testTrackLidar, now in Functions/DEPRECATED,
%   % which needed files that are not in this repo; the way of coloring is
%   % the same

% TO-DO:
%
% - (add items here)


%% Settings for this demo
secondsPerStep = 4; % how long each step shows while playing
maxPoints = 60000;  % a real scan has millions of points: about this many are drawn

%% Check that this repo is set up
if ~exist('latlonLimits_pamap_lidar.mat','file') || ~exist('fcn_DEMImport_demoPanels','file')
	error('Run script_demo_DEMImport first, from the repo root: it puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number.
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: color a laser scan so that the road and the buildings stand out', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The scan: one row per point, [east north height] in meters, and how strongly
% the ground sent the laser light back (intensity)
repoFolder = fileparts(fileparts(which('latlonLimits_pamap_lidar.mat')));
lasFiles = fullfile(repoFolder,'LargeData','LAS_testTrack', ...
	{'255019425.las','255019450.las','257519425.las','257519450.las'});
if all(isfile(lasFiles))
	fprintf(1,'Reading four laser scan files (this can take a minute)...\n');
	[scanENU, scanIntensity] = fcn_INTERNAL_readScan(lasFiles, maxPoints);
	scanName = 'the Penn State test track';
else
	[scanENU, scanIntensity] = fcn_INTERNAL_fillMadeUpScan(maxPoints);
	scanName = 'a made-up place, since the real files are not on this computer';
end

% Height and intensity, each as a part of its range: 0 is low, 1 is high
heightPart = fcn_INTERNAL_partOfRange(scanENU(:,3));
intensityPart = fcn_INTERNAL_partOfRange(scanIntensity);

% At each point, keep whichever is further from its own average
useIntensity = abs(intensityPart - mean(intensityPart)) > abs(heightPart - mean(heightPart));
combinedPart = heightPart;
combinedPart(useIntensity) = intensityPart(useIntensity);

% What the drawing function needs, in one structure
sceneData.ENU = scanENU;
sceneData.Intensity = scanIntensity;
sceneData.CombinedPart = combinedPart;

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): a laser scan is a cloud of points. Which color shows a road, and which a building?'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f points, seen from above, of %s', size(scanENU,1), scanName)}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: colored by height. Buildings stand out; a road is as high as the grass beside it'}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: colored by intensity, how much light comes back. Dark asphalt and painted lines stand out'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({'Panel 5: at each point, whichever of the two is further from its average'; ...
	sprintf('Here %.0f%% of the points take their color from intensity, the others from height', 100*mean(useIntensity))}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({'Panel 6 (summary): height shows buildings, intensity shows the road, and the mix shows both.'; ...
	'Notice that the mix has no unit: use it to find things, not to measure them.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_DEMImport_demoPanels(panels, Goal=goalText, FigureTag='script_demo_DEMImport_laserScan', StartPanel=startPanel);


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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_DEMImport_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_readScan
function [scanENU, scanIntensity] = fcn_INTERNAL_readScan(lasFiles, maxPoints)
% Reads LAS files in Pennsylvania State Plane feet, keeps about maxPoints
% points, and gives them in meters, east and north of the south-west corner
metersPerFoot = 1200/3937; % US survey foot
pointsFt = [];
scanIntensity = [];
for ith_file = 1:length(lasFiles)
	ptCloud = readPointCloud(lasFileReader(lasFiles{ith_file}));
	pointsFt = [pointsFt; double(ptCloud.Location)]; %#ok<AGROW>
	scanIntensity = [scanIntensity; double(ptCloud.Intensity)]; %#ok<AGROW>
end
keep = 1:max(1,ceil(size(pointsFt,1)/maxPoints)):size(pointsFt,1);
scanIntensity = scanIntensity(keep,1);
scanENU = (pointsFt(keep,:) - [min(pointsFt(:,1:2),[],1) 0])*metersPerFoot;
end % Ends fcn_INTERNAL_readScan

%% fcn_INTERNAL_fillMadeUpScan
function [scanENU, scanIntensity] = fcn_INTERNAL_fillMadeUpScan(numPoints)
% A made-up scan of 240 m by 160 m: sloping grass, a curved road with painted
% edge lines, and two buildings whose roofs send back as much light as grass
randomStream = RandStream('mt19937ar','Seed',1); % its own, so yours is left alone
east = 240*rand(randomStream, numPoints, 1);
north = 160*rand(randomStream, numPoints, 1);
height = 350 + 0.02*east + sin(north/40);
scanIntensity = 1000 + 80*randn(randomStream, numPoints, 1); % grass

distanceToRoad = abs(north - (80 + 25*sin(east/60)));
isRoad = distanceToRoad < 5;
isLine = distanceToRoad > 3.8 & distanceToRoad < 4.6;
scanIntensity(isRoad) = 300 + 40*randn(randomStream, sum(isRoad), 1); % asphalt
scanIntensity(isLine) = 1900 + 60*randn(randomStream, sum(isLine), 1); % paint

isBuilding = (east>40 & east<75 & north>20 & north<45) | (east>160 & east<185 & north>110 & north<145);
height(isBuilding) = height(isBuilding) + 9;
scanENU = [east north height];
end % Ends fcn_INTERNAL_fillMadeUpScan

%% fcn_INTERNAL_partOfRange
function part = fcn_INTERNAL_partOfRange(values)
% Each value as a part of the range, 0 to 1. The lowest and highest 1% count
% as the ends, so that a few odd points do not stretch the range.
sortedValues = sort(values);
lowEnd = sortedValues(max(1,round(0.01*length(values))));
highEnd = sortedValues(round(0.99*length(values)));
if highEnd > lowEnd
	part = min(1, max(0, (values - lowEnd)/(highEnd - lowEnd)));
else
	part = zeros(size(values)); % all values are the same
end
end % Ends fcn_INTERNAL_partOfRange

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws the scan from above (stage 1 the empty scene, 2 the points, 3 by
% height, 4 by intensity, 5 by whichever stands out more) into cleared axes.
stepLines = {};
grid(demoAxes,'on');
axis(demoAxes,'equal');
xlim(demoAxes,[0 max(sceneData.ENU(:,1))]);
ylim(demoAxes,[0 max(sceneData.ENU(:,2))]);
xlabel(demoAxes,'East of the corner of the scan [m]');
ylabel(demoAxes,'North of the corner of the scan [m]');

markerSize = 5;
switch stage
	case 1
		return
	case 2
		scatter(demoAxes, sceneData.ENU(:,1), sceneData.ENU(:,2), markerSize, [0.5 0.5 0.5], 'filled');
		return
	case 3
		colorValues = sceneData.ENU(:,3);
		colorName = 'Height above sea level [m]';
	case 4
		colorValues = sceneData.Intensity;
		colorName = 'Laser intensity (no unit)';
	otherwise
		colorValues = sceneData.CombinedPart;
		colorName = 'Height or intensity, as a part of its range';
end
scatter(demoAxes, sceneData.ENU(:,1), sceneData.ENU(:,2), markerSize, colorValues, 'filled');
colormap(demoAxes, parula);
colorBar = colorbar(demoAxes);
colorBar.Label.String = colorName;
end % Ends fcn_INTERNAL_drawScene
