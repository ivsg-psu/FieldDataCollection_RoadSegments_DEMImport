% script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ.m
% tests fcn_DEMImport_extractLatLonLimitsFromLASPRJ.m

% REVISION HISTORY:
%
% 2026_03_21 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Wrote the code originally, using breakDataIntoLaps as starter
%
% 2026_04_10 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Improved output checking to handle limitsFt
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
%   % * Added a case with a made-up file; all others are commented out

% TO-DO:
%
% 2026_03_13 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Set up the workspace
close all

%% TEST case: a small made-up LAS file with its PRJ file
figNum = 20001;
titleString = sprintf('TEST case: a small made-up LAS file with its PRJ file');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% Four points at the corners of a square, in Pennsylvania South feet
testFolder = tempname;
mkdir(testFolder);
lasFilepath = fullfile(testFolder,'madeUp.las');
prjFilepath = fullfile(testFolder,'madeUp.prj');
xFt = [1373700; 1376300; 1373700; 1376300];
yFt = [388000; 388000; 390700; 390700];
lasWriter = lasFileWriter(lasFilepath);
writePointCloud(lasWriter, pointCloud([xFt yFt 1000*ones(4,1)]));
clear lasWriter
fileID = fopen(prjFilepath,'w');
fprintf(fileID,'%s',wktstring(projcrs(2272)));
fclose(fileID);

[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, (-1));
rmdir(testFolder,'s');

[trueLat, trueLon] = projinv(projcrs(2272), xFt, yFt);
assert(isequal(size(limitsLatLon),[1 4]));
assert(max(abs(limitsLatLon - [min(trueLat) max(trueLat) min(trueLon) max(trueLon)])) < 1e-6);
assert(max(abs(limitsFt - [388000 390700 1373700 1376300])) < 0.1); % south north west east

% %% Code demos start here
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% %
% %   _____                              ____   __    _____          _
% %  |  __ \                            / __ \ / _|  / ____|        | |
% %  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
% %  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
% %  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
% %  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
% %
% %
% % See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % Figures start with 1
% 
% close all;
% fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');
% 
% %% DEMO case: load entire PAMAP database
% figNum = 10001;
% titleString = sprintf('DEMO case: simple demo of extracting limits');
% fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
% figure(figNum); clf;
% 
% 
% % Example PASDA-relative path beginning at download\...
% zipPathEntry = 'download\pamap\pamap_lidar\cycle1\DEM\North\2006\20000000\26001940PAN_dem.zip';
% % thisURL = 'https://www.pasda.psu.edu/download/pamap/pamap_lidar/cycle1/DEM/North/2006/20000000/26001940PAN_dem.zip';
% 
% % Define a file name and directory to save results
% localRootFolder = fullfile(pwd,'LargeData','zipTestFiles_LAS');
% fcn_DebugTools_makeDirectory(localRootFolder);
% 
% % Call the function
% localZipFile = fcn_DEMImport_ensureLocalZipFromPASDAPath(zipPathEntry, localRootFolder, figNum);
% 
% URHERE
% 
% % Create a unique temporary folder
% tmpFolder = fullfile(pwd,'TempExtract');
% if exist(tmpFolder,'dir')
% 	rmdir(tmpFolder, 's');
% end
% 
% % tmpFolder = fullfile(tmpBase, ['ziptmp_' char(java.util.UUID.randomUUID)]);
% mkdir(tmpFolder);
% 
% % For debugging
% % zipFile = 'C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\LargeData\DEMsForPA\pamap\pamap_lidar\cycle1\DEM\North\2006\30000000\30001180PAN_dem.zip';
% 
% % Unzip into temporary folder
% s = dir(zipFile);
% filesize_bytes = s.bytes;
% 
% if filesize_bytes==0
% 	return;
% else
% 	try
% 		unzip(zipFile, tmpFolder);
% 	catch
% 		warning('Invalid zip file found (skipping): %s\n',zipFile);
% 		return;
% 
% 	end
% end
% 
% URHERE
% 
% lasFilepath = "C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\13736E388029N.las";
% prjFilepath = "C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\13736E388029N.prj";
% 
% % Call the function
% [limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, (figNum));
% 
% sgtitle(titleString, 'Interpreter','none');
% 
% % Check variable types
% assert(isnumeric(limitsLatLon));
% assert(isnumeric(limitsFt));
% 
% % Check variable sizes
% assert(isequal(size(limitsLatLon),[1 4]));
% assert(isequal(size(limitsFt),[1 4]));
% 
% % Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));
% assert(isequal(round(limitsFt/1E6,4),round([0.3880    0.3907    1.3737    1.3763],4)));
% 
% % Make sure plot opened up
% assert(isequal(get(gcf,'Number'),figNum));
% 
% 
% %% Test cases start here. These are very simple, usually trivial
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% %
% %  _______ ______  _____ _______ _____
% % |__   __|  ____|/ ____|__   __/ ____|
% %    | |  | |__  | (___    | | | (___
% %    | |  |  __|  \___ \   | |  \___ \
% %    | |  | |____ ____) |  | |  ____) |
% %    |_|  |______|_____/   |_| |_____/
% %
% %
% %
% % See: https://patorjk.com/software/taag/#p=display&f=Big&t=TESTS
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % Figures start with 2
% 
% close all;
% fprintf(1,'Figure: 2XXXXXX: TEST mode cases\n');
% 
% %% TEST case: Weird case 1
% figNum = 20001;
% titleString = sprintf('TEST case: Weird case 1');
% fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
% figure(figNum); clf;
% 
% 
% 
% 
% %% Fast Mode Tests
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% %
% %  ______        _     __  __           _        _______        _
% % |  ____|      | |   |  \/  |         | |      |__   __|      | |
% % | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% % |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% % | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% % |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
% %
% %
% % See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % Figures start with 8
% 
% close all;
% fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');
% 
% %% Basic example - NO FIGURE
% figNum = 80001;
% fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
% figure(figNum); close(figNum);
% 
% lasFilepath = "C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\13736E388029N.las";
% prjFilepath = "C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\13736E388029N.prj";
% 
% % Call the function
% [limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, ([]));
% 
% % Check variable types
% assert(isnumeric(limitsLatLon));
% assert(isnumeric(limitsFt));
% 
% % Check variable sizes
% assert(isequal(size(limitsLatLon),[1 4]));
% assert(isequal(size(limitsFt),[1 4]));
% 
% % Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));
% assert(isequal(round(limitsFt/1E6,4),round([0.3880    0.3907    1.3737    1.3763],4)));
% 
% % Make sure plot did NOT open up
% figHandles = get(groot, 'Children');
% assert(~any(figHandles==figNum));
% 
% 
% %% Basic fast mode - NO FIGURE, FAST MODE
% figNum = 80002;
% fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
% figure(figNum); close(figNum);
% 
% lasFilepath = "C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\13736E388029N.las";
% prjFilepath = "C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\13736E388029N.prj";
% 
% % Call the function
% [limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, (-1));
% 
% % Check variable types
% assert(isnumeric(limitsLatLon));
% assert(isnumeric(limitsFt));
% 
% % Check variable sizes
% assert(isequal(size(limitsLatLon),[1 4]));
% assert(isequal(size(limitsFt),[1 4]));
% 
% % Check variable values
% assert(isequal(round(limitsLatLon,4),[40.3788   40.3862  -79.8856  -79.8759]));
% assert(isequal(round(limitsFt/1E6,4),round([0.3880    0.3907    1.3737    1.3763],4)));
% 
% % Make sure plot did NOT open up
% figHandles = get(groot, 'Children');
% assert(~any(figHandles==figNum));
% 
% 
% %% Compare speeds of pre-calculation versus post-calculation versus a fast variant
% figNum = 80003;
% fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
% figure(figNum);
% close(figNum);
% 
% lasFilepath = "C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\13736E388029N.las";
% prjFilepath = "C:\Users\snb10\Desktop\GitHubRepos\IVSG\FieldDataCollection\RoadSegments\DEMImport\TempExtract\13736E388029N.prj";
% 
% 
% Niterations = 2;
% 
% % Do calculation without pre-calculation
% tic;
% for ith_test = 1:Niterations
% 	% Call the function
% 	[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, ([]));
% end
% slow_method = toc;
% 
% % Do calculation with pre-calculation, FAST_MODE on
% tic;
% for ith_test = 1:Niterations
% 	% Call the function
% 	[limitsLatLon, limitsFt] = fcn_DEMImport_extractLatLonLimitsFromLASPRJ(lasFilepath, prjFilepath, (-1));
% end
% fast_method = toc;
% 
% % Make sure plot did NOT open up
% figHandles = get(groot, 'Children');
% assert(~any(figHandles==figNum));
% 
% % Plot results as bar chart
% figure(373737);
% clf;
% hold on;
% 
% X = categorical({'Normal mode','Fast mode'});
% X = reordercats(X,{'Normal mode','Fast mode'}); % Forces bars to appear in this exact order, not alphabetized
% Y = [slow_method fast_method ]*1000/Niterations;
% bar(X,Y)
% ylabel('Execution time (Milliseconds)')
% 
% 
% % Make sure plot did NOT open up
% figHandles = get(groot, 'Children');
% assert(~any(figHandles==figNum));
% 

%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% All bug case figures start with the number 9

% close all;

%% BUG 

%% Fail conditions
if 1==0
    %
       
end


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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%§
% 
% function INTERNAL_plot_results(tempXYdata,cell_array_of_entry_indices,cell_array_of_lap_indices,cell_array_of_exit_indices,figNum)
% figure(figNum);
% clf
% 
% % Make first subplot
% subplot(1,3,1);  
% axis square
% hold on;
% title('Laps');
% legend_text = {};
% 
% for ith_lap = 1:length(cell_array_of_lap_indices)
%     plot(tempXYdata(cell_array_of_lap_indices{ith_lap},1),tempXYdata(cell_array_of_lap_indices{ith_lap},2),'.-','Linewidth',3);
%     legend_text = [legend_text, sprintf('Lap %d',ith_lap)]; %#ok<AGROW>    
% end
% h_legend = legend(legend_text);
% set(h_legend,'AutoUpdate','off');
% temp1 = axis;
% 
% % Make second subplot
% subplot(1,3,2);  
% axis square
% hold on;
% title('Entry');
% legend_text = {};
% 
% for ith_lap = 1:length(cell_array_of_entry_indices)
%     plot(tempXYdata(cell_array_of_entry_indices{ith_lap},1),tempXYdata(cell_array_of_entry_indices{ith_lap},2),'.-','Linewidth',3);
%     legend_text = [legend_text, sprintf('Lap %d',ith_lap)]; %#ok<AGROW>    
% end
% h_legend = legend(legend_text);
% set(h_legend,'AutoUpdate','off');
% temp2 = axis;
% 
% % Make third subplot
% subplot(1,3,3);  
% axis square
% hold on;
% title('Exit');
% legend_text = {};
% 
% for ith_lap = 1:length(cell_array_of_exit_indices)
%     plot(tempXYdata(cell_array_of_exit_indices{ith_lap},1),tempXYdata(cell_array_of_exit_indices{ith_lap},2),'.-','Linewidth',3);
%     legend_text = [legend_text, sprintf('Lap %d',ith_lap)]; %#ok<AGROW>    
% end
% h_legend = legend(legend_text);
% set(h_legend,'AutoUpdate','off');
% temp3 = axis;
% 
% % Set all axes to same value, maximum range
% max_axis = max([temp1; temp2; temp3]);
% min_axis = min([temp1; temp2; temp3]);
% good_axis = [min_axis(1) max_axis(2) min_axis(3) max_axis(4)];
% subplot(1,3,1); axis(good_axis);
% subplot(1,3,2); axis(good_axis);
% subplot(1,3,3); axis(good_axis);
% 
% 
% end
% 
% %% fcn_INTERNAL_loadExampleData
% function tempXYdata = fcn_INTERNAL_loadExampleData(dataSetNumber)
% % Call the function to fill in an array of "path" type
% laps_array = fcn_Laps_fillSampleLaps(-1);
% 
% 
% % Use the last data
% tempXYdata = laps_array{dataSetNumber};
% end % Ends fcn_INTERNAL_loadExampleData
