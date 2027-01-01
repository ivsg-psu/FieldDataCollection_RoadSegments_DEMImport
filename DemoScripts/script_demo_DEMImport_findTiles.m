%% script_demo_DEMImport_findTiles
% Demo: find the one file that holds the ground under a point, out of about
% 79,000 files on the PASDA website, in three steps: by name, by area, and by
% point. fcn_DEMImport_queryElevations does these steps inside.
%
% How to run: first run script_demo_DEMImport from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_DEMImport_findTiles
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_DEMImport_findTiles
%
% It shows its work as panels in one figure, played by
% fcn_DEMImport_demoPanels. It needs no download: the list of files is in
% Data/latlonLimits_pamap_lidar.mat.
%
% This script was written on 2026_12_27 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.2 (2026-12-28)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script (W014), from cases 10005 and 10006 of the old
%   % script_demo_DEMImport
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
if ~exist('fcn_DEMImport_selectEntriesByBoundingBox','file') || ~exist('fcn_DEMImport_demoPanels','file')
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
goalText = sprintf('%s: find the file that holds the ground under a point', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The point: on the Penn State test track, latitude and longitude [deg]
queryLatLon = [40.8623058681026 -77.8365273044571];

% The list: the area each file covers, [lat_low lat_high lon_low lon_high]
% [deg], and its path. Files without a stated area hold NaN.
load('latlonLimits_pamap_lidar.mat','LatLonLimits','zipPaths');
numFiles = length(zipPaths);

% Step 1, by name: only elevation tiles, of the North or the South half
[tileLimits, tilePaths] = fcn_DEMImport_selectEntriesByZipPathStrings( ...
	{'\DEM\', '\North\ or \South\'}, LatLonLimits, zipPaths, -1);
hasLimits = ~isnan(tileLimits(:,1));
tileLimits = tileLimits(hasLimits,:);
tilePaths = tilePaths(hasLimits);

% Step 2, by area: only tiles that touch a box around the point
boxMargin = 0.05; % [deg], about 5 km
queryBoundingBox = [queryLatLon(1)+boxMargin*[-1 1], queryLatLon(2)+boxMargin*[-1 1]];
[nearLimits, nearPaths] = fcn_DEMImport_selectEntriesByBoundingBox(queryBoundingBox, tileLimits, tilePaths, -1);

% Step 3, by point: the tile that contains it
matchingTileIndex = fcn_DEMImport_assignTilesToQueryPoints(queryLatLon, nearLimits, -1);
foundLimits = nearLimits(matchingTileIndex(1),:);
[~, foundName] = fileparts(char(nearPaths(matchingTileIndex(1))));

% What the drawing function needs, in one structure
sceneData.QueryLatLon = queryLatLon;
sceneData.AllLimits = LatLonLimits(~isnan(LatLonLimits(:,1)),:);
sceneData.TileLimits = tileLimits;
sceneData.QueryBoundingBox = queryBoundingBox;
sceneData.NearLimits = nearLimits;
sceneData.FoundLimits = foundLimits;
sceneData.FoundName = foundName;

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): one point, and a website with thousands of files: which file holds its elevation?'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the list has %.0f files; %.0f of them state the area they cover, each a dot here', numFiles, size(sceneData.AllLimits,1))}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: by name, "\\DEM\\" in the path: %.0f elevation tiles are left, over the whole state', size(tileLimits,1))}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: by area, a box of %.2f degrees on each side of the point: %.0f tiles touch it', boxMargin, size(nearLimits,1))}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: by point: %.0f tile contains it, %s', sum(~isnan(matchingTileIndex)), foundName)}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): from %.0f files to %.0f tiles, to %.0f near the point, to 1.', numFiles, size(tileLimits,1), size(nearLimits,1)); ...
	'Notice: only this one tile, about 20 MB, is needed to get the elevation of the point.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_DEMImport_demoPanels(panels, Goal=goalText, FigureTag='script_demo_DEMImport_findTiles', StartPanel=startPanel);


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

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws the scene of a stage (1 the point in the state, 2 all files, 3 the
% elevation tiles, 4 the tiles near the point, 5 the one tile) into cleared
% axes.
stepLines = {};
grid(demoAxes,'on');
xlabel(demoAxes,'Longitude [deg]');
ylabel(demoAxes,'Latitude [deg]');

% A degree of longitude is shorter than a degree of latitude
daspect(demoAxes,[1 cosd(sceneData.QueryLatLon(1)) 1]);

if stage <= 3
	xlim(demoAxes,[-80.8 -74.4]);
	ylim(demoAxes,[39.2 42.8]);
	if stage == 2
		plot(demoAxes, mean(sceneData.AllLimits(:,3:4),2), mean(sceneData.AllLimits(:,1:2),2), '.', ...
			'Color',[0.6 0.6 0.6], 'MarkerSize',3, 'DisplayName','A file, at the middle of the area it covers');
	elseif stage == 3
		plot(demoAxes, mean(sceneData.TileLimits(:,3:4),2), mean(sceneData.TileLimits(:,1:2),2), '.', ...
			'Color',[0.2 0.6 0.2], 'MarkerSize',3, 'DisplayName','An elevation tile');
	end
else
	xlim(demoAxes, sceneData.QueryLatLon(2)+[-0.1 0.1]);
	ylim(demoAxes, sceneData.QueryLatLon(1)+[-0.08 0.08]);
	[boxLon, boxLat] = fcn_INTERNAL_outline(sceneData.NearLimits);
	plot(demoAxes, boxLon, boxLat, '-', 'Color',[0.2 0.6 0.2], 'LineWidth',1.5, 'DisplayName','Tiles that touch the box');
	[boxLon, boxLat] = fcn_INTERNAL_outline(sceneData.QueryBoundingBox);
	plot(demoAxes, boxLon, boxLat, '-', 'Color',[0.1 0.3 0.9], 'LineWidth',2.5, 'DisplayName','The box around the point');
	if stage >= 5
		[boxLon, boxLat] = fcn_INTERNAL_outline(sceneData.FoundLimits);
		patch(demoAxes, boxLon(1:4), boxLat(1:4), [1 0.8 0.3], 'EdgeColor',[0.8 0.4 0], 'LineWidth',3, 'FaceAlpha',0.5, ...
			'DisplayName',sprintf('The tile with the point: %s', strrep(sceneData.FoundName,'_','\_')));
	end
end

plot(demoAxes, sceneData.QueryLatLon(2), sceneData.QueryLatLon(1), 'p', 'MarkerSize',16, 'MarkerFaceColor','r', 'MarkerEdgeColor','k', ...
	'DisplayName','The point, on the Penn State test track');
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_outline
function [outlineLon, outlineLat] = fcn_INTERNAL_outline(limits)
% The corners of each area, one after the other, with NaN between areas, so
% that one plot call draws them all
numAreas = size(limits,1);
outlineLon = [limits(:,3) limits(:,4) limits(:,4) limits(:,3) limits(:,3) nan(numAreas,1)]';
outlineLat = [limits(:,1) limits(:,1) limits(:,2) limits(:,2) limits(:,1) nan(numAreas,1)]';
outlineLon = outlineLon(:);
outlineLat = outlineLat(:);
end % Ends fcn_INTERNAL_outline
