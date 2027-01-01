%% script_demo_DEMImport_queryElevation
% Demo: get the elevation at points on the Penn State test track with
% fcn_DEMImport_queryElevations, and compare it with measured heights.
%
% How to run: first run script_demo_DEMImport from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_DEMImport_queryElevation
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_DEMImport_queryElevation
%
% It shows its work as panels in one figure, played by
% fcn_DEMImport_demoPanels. It needs no download: it uses a small piece of a
% real PASDA tile, in Data/demoTiles.
%
% This script was written on 2026_12_27 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.2 (2026-12-28)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script (W014)
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Checked against demo script template v2.2: solid lines only, and a unit on
%   % every axis and number, were already so; no change to what it shows
%
% 2027_01_01 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Says why point 10 differs: the road is on a bridge there (Sean, Q014)

% TO-DO:
%
% - (add items here)


%% Settings for this demo
secondsPerStep = 4; % how long each step shows while playing

%% Check that this repo is set up
if ~exist('fcn_DEMImport_queryElevations','file') || ~exist('fcn_DEMImport_demoPanels','file')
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
goalText = sprintf('%s: get the elevation at points on the test track', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% Points measured on the test track: latitude [deg], longitude [deg], and
% height above the GPS ellipsoid [m]
measuredLLA = [ ...
	40.8623058681026  -77.8365273044571  332.4661031806739
	40.8625826820178  -77.8339477029224  333.1887887573579
	40.8642921349303  -77.8309797211076  334.2002831128628
	40.8652478825565  -77.8305407027021  335.2010458840883
	40.8658264449956  -77.8313133224125  336.2028990680672
	40.8657166946469  -77.8325351582776  337.1905482598103
	40.8655973552879  -77.8330780725765  337.1955903949584
	40.8651149227589  -77.8353022705807  336.1830705141319
	40.8648709961346  -77.8363176280454  335.1862416971704
	40.8642186189148  -77.8372341008792  334.1821632205509
	40.8635182471537  -77.8374202210605  333.1882742721607
	40.8625977026710  -77.8369593792802  332.2871838456281];

% The tile: a small piece of PASDA's tile 26001940PAN, and the area it covers
dataFolder = fileparts(which('latlonLimits_pamap_lidar.mat'));
localRootFolder = fullfile(dataFolder,'demoTiles');
zipPaths = {'\download\DEM\North\testTrackPAN_dem.zip'};
tileFile = fullfile(localRootFolder, zipPaths{1});
[tileElevations, tileEast, tileNorth, tileCorner] = fcn_INTERNAL_readSampleTile(tileFile);
LatLonLimits = fcn_DEMImport_extractLimitsFromZipFile(tileFile, -1);

% The elevations, in meters above sea level
queryLatLon = measuredLLA(:,1:2);
elevationsInMeters = fcn_DEMImport_queryElevations(queryLatLon, LatLonLimits, zipPaths, ...
	{'\DEM\'}, 'first', localRootFolder, -1);

% The measured heights, changed from "above the ellipsoid" to "above sea level"
geoidHeights = egm96geoid(measuredLLA(:,1), measuredLLA(:,2));
measuredElevations = measuredLLA(:,3) - geoidHeights;
differences = elevationsInMeters - measuredElevations;
isClose = abs(differences) < 1;
[~, farPoint] = max(abs(differences));

% What the drawing function needs, in one structure
[pointsX, pointsY] = projfwd(projcrs(2271), queryLatLon(:,1), queryLatLon(:,2));
metersPerFoot = 1200/3937; % US survey foot
sceneData.TileElevations = tileElevations;
sceneData.TileEast = tileEast;
sceneData.TileNorth = tileNorth;
sceneData.PointsEast = (pointsX - tileCorner(1))*metersPerFoot;
sceneData.PointsNorth = (pointsY - tileCorner(2))*metersPerFoot;
sceneData.ElevationsInMeters = elevationsInMeters;
sceneData.MeasuredElevations = measuredElevations;
sceneData.Differences = differences;

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
numPoints = size(queryLatLon,1);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): give a list of latitudes and longitudes, get the height of the ground at each'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f points measured on the test track, on a piece of a tile from the PASDA website', numPoints)}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: the elevation at each point, from %.1f m to %.1f m above sea level', min(elevationsInMeters), max(elevationsInMeters))}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: the measured heights are GPS heights, above an ellipsoid, not above sea level'; ...
	sprintf('At the test track the two differ by about %.1f m, so the measured heights are converted first', abs(mean(geoidHeights)))}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: %.0f of the %.0f points agree within %.2f m; point %.0f is %.1f m lower than measured', ...
	sum(isClose), numPoints, max(abs(differences(isClose))), farPoint, abs(differences(farPoint)))}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): one call gave the elevation of %.0f points, in meters above sea level.', numPoints); ...
	sprintf('Notice point %.0f: the road is on a bridge there, and the map holds the ground below it, not the road.', farPoint); ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_DEMImport_demoPanels(panels, Goal=goalText, FigureTag='script_demo_DEMImport_queryElevation', StartPanel=startPanel);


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

%% fcn_INTERNAL_readSampleTile
function [elevationsInMeters, eastCenters, northCenters, cornerFt] = fcn_INTERNAL_readSampleTile(zipFile)
% Reads the grid of a tile, for drawing: heights [m], and the centers of its
% cells [m] east and north of the tile's south-west corner, in State Plane feet
metersPerFoot = 1200/3937;
workFolder = tempname;
unzip(zipFile, workFolder);
[~, tileName] = fileparts(zipFile);
[Z, Rmap] = readgeoraster(fullfile(workFolder,[tileName '.tif']));
rmdir(workFolder,'s');
elevationsInMeters = flipud(double(Z))/3.2808398950131; % first row is now the south edge
cornerFt = [Rmap.XWorldLimits(1) Rmap.YWorldLimits(1)];
eastCenters = ((1:size(Z,2))-0.5)*Rmap.CellExtentInWorldX*metersPerFoot;
northCenters = ((1:size(Z,1))-0.5)*Rmap.CellExtentInWorldY*metersPerFoot;
end % Ends fcn_INTERNAL_readSampleTile

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws the scene up to a stage (1 the goal, 2 the tile and the points, 3 the
% elevations, 4 both heights at each point, 5 their difference) into cleared
% axes.
stepLines = {};
numPoints = length(sceneData.PointsEast);
grid(demoAxes,'on');

if stage <= 3
	% The ground, seen from above, colored by height
	axis(demoAxes,'equal');
	xlim(demoAxes,[-100 880]);
	ylim(demoAxes,[0 780]);
	xlabel(demoAxes,'East of the corner of the tile [m]');
	ylabel(demoAxes,'North of the corner of the tile [m]');
end
if stage == 2 || stage == 3
	image('Parent',demoAxes, 'XData',sceneData.TileEast([1 end]), 'YData',sceneData.TileNorth([1 end]), ...
		'CData',sceneData.TileElevations, 'CDataMapping','scaled');
	colormap(demoAxes, parula);
	colorBar = colorbar(demoAxes);
	colorBar.Label.String = 'Elevation above sea level [m]';
	plot(demoAxes, sceneData.PointsEast, sceneData.PointsNorth, 'o', 'MarkerSize',8, ...
		'MarkerFaceColor','r', 'MarkerEdgeColor','w', 'LineWidth',1.5, 'DisplayName','Points on the test track');
	% Where each name goes, east and north of its point [m]: outside the loop
	% of points, and clear of the other names
	labelGap = [0 -45; 0 -45; 16 0; 16 0; 16 12; 0 50; -16 14; -16 16; -16 -4; -16 0; -16 0; -16 6];
	labelAlignment = {'center','center','left','left','left','center','right','right','right','right','right','right'};
	for ith_point = 1:numPoints
		if stage == 2
			pointText = sprintf('%.0f', ith_point);
		else
			pointText = sprintf('%.0f: %.1f m', ith_point, sceneData.ElevationsInMeters(ith_point));
		end
		text(demoAxes, sceneData.PointsEast(ith_point)+labelGap(ith_point,1), sceneData.PointsNorth(ith_point)+labelGap(ith_point,2), pointText, ...
			'HorizontalAlignment',labelAlignment{ith_point}, 'BackgroundColor','w', 'Margin',1, 'FontSize',8);
	end
	legend(demoAxes);
end

if stage == 4
	plot(demoAxes, 1:numPoints, sceneData.MeasuredElevations, '-s', 'Color',[0 0.5 0], 'LineWidth',1.5, 'MarkerSize',10, ...
		'DisplayName','Measured on the track, converted to sea level');
	plot(demoAxes, 1:numPoints, sceneData.ElevationsInMeters, '-o', 'Color',[0.85 0.1 0.1], 'LineWidth',1.5, ...
		'MarkerFaceColor',[0.85 0.1 0.1], 'MarkerSize',5, 'DisplayName','From fcn\_DEMImport\_queryElevations');
	ylabel(demoAxes,'Elevation above sea level [m]');
	ylim(demoAxes,[360 374]);
end

if stage == 5
	bar(demoAxes, 1:numPoints, sceneData.Differences, 'FaceColor',[0.3 0.5 0.8], 'DisplayName','Elevation from the tile, minus measured');
	for ith_point = 1:numPoints
		thisDifference = round(sceneData.Differences(ith_point),2) + 0; % + 0 turns -0 into 0
		if thisDifference < 0
			verticalAlignment = 'top';
		else
			verticalAlignment = 'bottom';
		end
		text(demoAxes, ith_point, thisDifference, sprintf('%.2f m', thisDifference), ...
			'HorizontalAlignment','center', 'VerticalAlignment',verticalAlignment, 'FontSize',9);
	end
	ylabel(demoAxes,'Difference in height [m]');
	ylim(demoAxes,[-8 2]);
end

if stage >= 4
	xlabel(demoAxes,'Point number, around the track');
	xlim(demoAxes,[0.3 numPoints+0.7]);
	xticks(demoAxes,1:numPoints);
	legend(demoAxes);
end
end % Ends fcn_INTERNAL_drawScene
