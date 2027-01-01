%% script_demo_DEMImport_laserScan
% Demo: color a real laser scan of the Penn State test track by height, by
% intensity, and by whichever of the two stands out more at each point.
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
% fcn_DEMImport_demoPanels. It needs no download: it uses a small piece of a
% real scan from the PASDA website, in Data/testTrackLaserScan.mat. Distances and
% heights are in meters; laser intensity has no unit.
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
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Shows the real test track, in place of a made-up scan (Sean, T002)

% TO-DO:
%
% - (add items here)


%% Settings for this demo
secondsPerStep = 4; % how long each step shows while playing

%% Check that this repo is set up
if ~exist('testTrackLaserScan.mat','file') || ~exist('fcn_DEMImport_demoPanels','file')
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
% The scan: a grid of 1 m by 1 m cells, the first row at the south edge. Each
% cell holds the highest point measured in it: its height above sea level [m],
% and how strongly it sent the laser light back (intensity)
scan = load('testTrackLaserScan.mat','scanHeight','scanIntensity');

% Height and intensity, each as a part of its range: 0 is low, 1 is high
heightPart = fcn_INTERNAL_partOfRange(scan.scanHeight);
intensityPart = fcn_INTERNAL_partOfRange(scan.scanIntensity);

% At each point, keep whichever is further from its own average
useIntensity = abs(intensityPart - mean(intensityPart,'all','omitmissing')) > abs(heightPart - mean(heightPart,'all','omitmissing'));
combinedPart = heightPart;
combinedPart(useIntensity) = intensityPart(useIntensity);

% What the drawing function needs, in one structure
sceneData.Height = scan.scanHeight;
sceneData.Intensity = scan.scanIntensity;
sceneData.CombinedPart = combinedPart;

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
numPoints = sum(~isnan(scan.scanHeight),'all');
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): a laser scan is a cloud of points. Which color shows a road, and which a building?'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the Penn State test track, scanned from the air: %.0f points, one in each square meter', numPoints)}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: colored by height. Trees, buildings and the hill stand out; the road is as high as the grass beside it'}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: colored by intensity, how much light comes back. Dark asphalt stands out from bright grass and roofs'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({'Panel 5: at each point, whichever of the two is further from its average'; ...
	sprintf('Here %.0f%% of the points take their color from intensity, the others from height', 100*mean(useIntensity,'all'))}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({'Panel 6 (summary): intensity shows the road; the mix keeps it, and adds the tall row of trees and the hill.'; ...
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

%% fcn_INTERNAL_partOfRange
function part = fcn_INTERNAL_partOfRange(values)
% Each value as a part of the range, 0 to 1
[lowEnd, highEnd] = fcn_INTERNAL_findRange(values);
part = min(1, max(0, (values - lowEnd)/(highEnd - lowEnd)));
part(isnan(values)) = NaN;
end % Ends fcn_INTERNAL_partOfRange

%% fcn_INTERNAL_findRange
function [lowEnd, highEnd] = fcn_INTERNAL_findRange(values)
% The ends of the range. The lowest and highest 1% are left out, so that a few
% odd points do not stretch it.
sortedValues = sort(values(~isnan(values)));
lowEnd = sortedValues(round(0.01*length(sortedValues)));
highEnd = sortedValues(round(0.99*length(sortedValues)));
end % Ends fcn_INTERNAL_findRange

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws the scan from above (stage 1 the empty scene, 2 the points, 3 by
% height, 4 by intensity, 5 by whichever stands out more) into cleared axes.
stepLines = {};
[numNorth, numEast] = size(sceneData.Height);
grid(demoAxes,'on');
axis(demoAxes,'equal');
xlim(demoAxes,[0 numEast]);
ylim(demoAxes,[0 numNorth]);
xlabel(demoAxes,'East of the corner of the scan [m]');
ylabel(demoAxes,'North of the corner of the scan [m]');

switch stage
	case 1
		return
	case 2
		image('Parent',demoAxes, 'XData',[0.5 numEast-0.5], 'YData',[0.5 numNorth-0.5], ...
			'CData',0.5*ones(numNorth,numEast,3));
		return
	case 3
		colorValues = sceneData.Height;
		colorName = 'Height above sea level [m]';
	case 4
		colorValues = sceneData.Intensity;
		colorName = 'Laser intensity (no unit)';
	otherwise
		colorValues = sceneData.CombinedPart;
		colorName = 'Height or intensity, as a part of its range';
end
image('Parent',demoAxes, 'XData',[0.5 numEast-0.5], 'YData',[0.5 numNorth-0.5], ...
	'CData',colorValues, 'CDataMapping','scaled');
[lowEnd, highEnd] = fcn_INTERNAL_findRange(colorValues);
clim(demoAxes,[lowEnd highEnd]);
colormap(demoAxes, parula);
colorBar = colorbar(demoAxes);
colorBar.Label.String = colorName;
end % Ends fcn_INTERNAL_drawScene
