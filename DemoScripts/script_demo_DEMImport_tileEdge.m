%% script_demo_DEMImport_tileEdge
% Demo: what happens to a point at the very edge of a tile, with the two ways
% of fcn_DEMImport_queryElevationsFromSingleTile: "interpolate" and
% "extrapolate".
%
% How to run: first run script_demo_DEMImport from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_DEMImport_tileEdge
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_DEMImport_tileEdge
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
% - First write of the script (W014), from cases 20002 and 20003 of
%   % script_test_fcn_DEMImport_queryElevationsFromSingleTile
%
% 2026_12_31 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Checked against demo script template v2.2: solid lines only, and a unit on
%   % every axis and number, were already so; no change to what it shows

% TO-DO:
%
% - (add items here)


%% Settings for this demo
secondsPerStep = 4; % how long each step shows while playing

%% Check that this repo is set up
if ~exist('fcn_DEMImport_queryElevationsFromSingleTile','file') || ~exist('fcn_DEMImport_demoPanels','file')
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
goalText = sprintf('%s: get an elevation at the very edge of a tile', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The tile, and the area it states, [lat_low lat_high lon_low lon_high] [deg]
dataFolder = fileparts(which('latlonLimits_pamap_lidar.mat'));
tileFile = fullfile(dataFolder,'demoTiles','download','DEM','North','testTrackPAN_dem.zip');
[tileElevations, tileEast, tileNorth, tileCorner] = fcn_INTERNAL_readSampleTile(tileFile);
statedLimits = fcn_DEMImport_extractLimitsFromZipFile(tileFile, -1);

% The stated area, in meters east and north of the corner of the grid. The
% grid follows State Plane directions, the stated area latitude and longitude,
% so the two are turned a little against each other.
metersPerFoot = 1200/3937; % US survey foot
tileCRS = projcrs(2271);   % NAD83 / Pennsylvania North, in feet
[areaX, areaY] = projfwd(tileCRS, statedLimits([1 1 2 2 1]), statedLimits([3 4 4 3 3]));
areaEast = (areaX - tileCorner(1))*metersPerFoot;
areaNorth = (areaY - tileCorner(2))*metersPerFoot;

% The point: in the stated area, but 0.4 m outside the grid
pointEast = -0.4;  % [m]
pointNorth = 2.0;  % [m]
[pointLat, pointLon] = projinv(tileCRS, tileCorner(1)+pointEast/metersPerFoot, tileCorner(2)+pointNorth/metersPerFoot);

% Both ways to ask for its elevation
elevationInterpolate = fcn_DEMImport_queryElevationsFromSingleTile(tileFile, [pointLat pointLon], 'interpolate', -1);
elevationExtrapolate = fcn_DEMImport_queryElevationsFromSingleTile(tileFile, [pointLat pointLon], 'extrapolate', -1);

% What the drawing function needs, in one structure
sceneData.TileElevations = tileElevations;
sceneData.TileEast = tileEast;
sceneData.TileNorth = tileNorth;
sceneData.AreaEast = areaEast;
sceneData.AreaNorth = areaNorth;
sceneData.PointEast = pointEast;
sceneData.PointNorth = pointNorth;
sceneData.ElevationExtrapolate = elevationExtrapolate;

%% The panels: one per step of the story
if isnan(elevationInterpolate)
	interpolateText = 'NaN, no elevation';
else
	interpolateText = sprintf('%.2f m', elevationInterpolate);
end
cellSize = tileEast(2)-tileEast(1);
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): a road crosses from one tile to the next: does every point on it get an elevation?'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the south-west corner of a tile, with its cells, each %.2f m wide', cellSize)}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: the area the tile states (blue) reaches %.1f m past its grid here', -min(areaEast))}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: a point between the two, %.1f m outside the grid. With "interpolate" the answer is: %s', abs(pointEast), interpolateText)}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: with "extrapolate" the slope of the nearest cells is carried on: %.2f m', elevationExtrapolate)}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({'Panel 6 (summary): "interpolate" gives no answer outside the grid, "extrapolate" does.'; ...
	'Notice: fcn_DEMImport_queryElevations uses "extrapolate", so points between two tiles are not lost.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_DEMImport_demoPanels(panels, Goal=goalText, FigureTag='script_demo_DEMImport_tileEdge', StartPanel=startPanel);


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
% Draws the scene up to a stage (1 the whole tile, 2 its corner with the
% cells, 3 the stated area, 4 the point, 5 its elevation) into cleared axes.
stepLines = {};
xlabel(demoAxes,'East of the corner of the grid [m]');
ylabel(demoAxes,'North of the corner of the grid [m]');
axis(demoAxes,'equal');

if stage == 1
	% The whole tile
	image('Parent',demoAxes, 'XData',sceneData.TileEast([1 end]), 'YData',sceneData.TileNorth([1 end]), ...
		'CData',sceneData.TileElevations, 'CDataMapping','scaled');
	colormap(demoAxes, parula);
	colorBar = colorbar(demoAxes);
	colorBar.Label.String = 'Elevation above sea level [m]';
	xlim(demoAxes,[-40 820]);
	ylim(demoAxes,[-40 820]);
	plot(demoAxes, 0, 0, 's', 'MarkerSize',16, 'LineWidth',3, 'MarkerEdgeColor','r', 'DisplayName','The next panels look at this corner');
	legend(demoAxes);
	return
end

% The corner: each cell with its elevation
xlim(demoAxes,[-1.6 4]);
ylim(demoAxes,[-1.6 4]);
cellSize = sceneData.TileEast(2)-sceneData.TileEast(1);
numCells = 5;
cornerElevations = sceneData.TileElevations(1:numCells,1:numCells);
image('Parent',demoAxes, 'XData',sceneData.TileEast([1 numCells]), 'YData',sceneData.TileNorth([1 numCells]), ...
	'CData',cornerElevations, 'CDataMapping','scaled');
colormap(demoAxes, 0.5+0.5*parula);
colorBar = colorbar(demoAxes);
colorBar.Label.String = 'Elevation above sea level [m]';
for ith_row = 1:numCells-1
	for ith_column = 1:numCells-1
		text(demoAxes, sceneData.TileEast(ith_column), sceneData.TileNorth(ith_row), sprintf('%.2f m', cornerElevations(ith_row,ith_column)), ...
			'HorizontalAlignment','center', 'FontSize',8, 'Clipping','on');
	end
end
plot(demoAxes, [0 0 numCells*cellSize], [numCells*cellSize 0 0], 'k-', 'LineWidth',3, 'DisplayName','The edge of the grid');

if stage >= 3
	plot(demoAxes, sceneData.AreaEast, sceneData.AreaNorth, '-', 'Color',[0.1 0.3 0.9], 'LineWidth',3, ...
		'DisplayName','The edge of the area the tile states');
end
if stage >= 4
	plot(demoAxes, sceneData.PointEast, sceneData.PointNorth, 'p', 'MarkerSize',18, 'MarkerFaceColor','r', 'MarkerEdgeColor','k', ...
		'DisplayName','The point');
end
if stage == 4
	pointText = 'NaN';
elseif stage >= 5
	pointText = sprintf('%.2f m', sceneData.ElevationExtrapolate);
end
if stage >= 4
	text(demoAxes, sceneData.PointEast-0.4, sceneData.PointNorth+0.4, pointText, 'HorizontalAlignment','center', ...
		'FontWeight','bold', 'BackgroundColor','w', 'Margin',1);
end
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene
