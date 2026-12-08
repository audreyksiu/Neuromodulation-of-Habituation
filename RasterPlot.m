clear all

%% colour-adjusted raster plot generator %%%%
%%%% output format %%%%
    %%%% white - pause red - forward blue - backward %%%%
   

%% user input %%%%

numberofrasters=30; %tap number

start = 600;
interval=10; %ISI
finish = 600+(interval*(numberofrasters-1));

frameRate = 0.2;

window=20; % time window of each raster

%max=1 means that that the raster plot will go up to a maximum of X.
max=1;
maximum=150; %max number of worms

%%%% user input end %%%%
 
numRaster = numberofrasters-(interval/10);
rasterOnset = start:interval:(finish-window);
rasterOffset = (start+window):interval:finish;

%% loop through strains %%%%
expFolder = cd;
GrandMotherfoldercontents = dir(pwd);
nStrain = 0;
for n = 1 : numel(GrandMotherfoldercontents)
    if GrandMotherfoldercontents(n).isdir && ~any(strcmp(GrandMotherfoldercontents(n).name, {'.' '..'}))
        nStrain=nStrain+1;
        strainFolder = GrandMotherfoldercontents(n).name;
        cd(strcat(expFolder, '/', strainFolder));
        
%rasterdata = (start+frameRate):frameRate:finish; %legacy
rasterdata = (start-window):frameRate:finish;
timepoints = rasterdata;%(start):frameRate:finish;% to note timepoints


%numFrame = size((start+frameRate):frameRate:finish,2); %notes timing for every 0.2s
numFrame = size((start-window):frameRate:finish,2); %notes timing for every 0.2s
%preallocate lots of rows for rasterdata
%rasterdata= [rasterdata; zeros(20000,length(rasterdata(1,:)))];

Motherfoldercontents = dir(pwd); 
nPlate = 0;
nWorm = 0;
jj=1; %1 because you don't want to replace the timestamps

% organize data %%%%
for i = 1 : numel(Motherfoldercontents)
    if Motherfoldercontents(i).isdir && ~any(strcmp(Motherfoldercontents(i).name, {'.' '..'}))
        nPlate=nPlate+1;
        plateFolder = Motherfoldercontents(i).name;
        cd(strcat(expFolder, '/', strainFolder, '/', plateFolder));
        sprintf('reading plate data %g from %s...', nPlate, strainFolder)
        dirDat = dir('*.dat');
        
        for j = 1:(numel(dirDat)-1)
            datData = dlmread(dirDat(j).name);
            if datData(end,1) < start-window%don't even read if worms arent in tap
                continue
            else
                datData(datData(:,1)<start-window,:) = []; %remove all time in which worms are not being tapped
            end
            wormData = NaN(1,length(rasterdata(1,:)));%create  vector to plot the speed at specific timepoints
            for k = 1:numFrame
                time_window = [];
                time_window = datData(:,1) > rasterdata(1,k) & datData(:,1) <= rasterdata(1,k)+frameRate;
                window_data = [];
                window_data = datData(time_window,:);%stores data within the range
                wormData(1,k) = mean(window_data(:,4).*window_data(:,6),"omitnan");%multiple for direction of movement then averaged for the timepoint
            end
            %mean data for each worm for each time window
            jj=jj+1;
            rasterdata(jj,:) = wormData;
        end

cd('..');
%%%% organize data end %%%%
    end
end
%delete empty rows in rasterdata
rasterdata=rasterdata(~all(rasterdata==0,2),:);


% create colour map %%%%
Blue = [0 0 1];
Cyan = [0 1 1];
White = [1 1 1];
Yellow = [1 1 0];
Red = [1 0 0];
Dblue = [0 0 0.5];
Dred = [0.5 0 0];
step1 = 20;
step2 = 60;
Grad1 = [linspace(Dblue(1),Blue(1),step1);linspace(Dblue(2),Blue(2),step1);linspace(Dblue(3),Blue(3),step1)];
Grad2 = [linspace(Blue(1),Cyan(1),step1+step2);linspace(Blue(2),Cyan(2),step1+step2);linspace(Blue(3),Cyan(3),step1+step2)];
Grad3 = [linspace(Yellow(1),Red(1),step2);linspace(Yellow(2),Red(2),step2);linspace(Yellow(3),Red(3),step2)];
Grad4 = [linspace(Red(1),Dred(1),step1);linspace(Red(2),Dred(2),step1);linspace(Red(3),Dred(3),step1)];
colourmap =[Grad2'; White; Grad3'; Grad4'];
%%%% create colour map end %%%%

% generate raster plots %%%%
%rasterdata = rasterdata(2:end,:);
%adjust values to be max 0.8 and min -0.8
rasterdata(rasterdata(2:end,:)>0.8)=0.8;
rasterdata(rasterdata(2:end,:)<-0.8)=-0.8;
rastertimes = (start-window):interval:(finish);
for m = 1:numberofrasters
    rasterwindow = rasterdata(1,:) >= rastertimes(:,m) & rasterdata(1,:) < rastertimes(:,m+window/10);
    rasterFrame = rasterdata(2:end,rasterwindow);
    rasterFrame(any(isnan(rasterFrame(:,2:end)),2),:) = [];
    
    if max==1 & size(rasterFrame,1)> maximum
    %if size(rasterFrame,1)<maximum
    %    rasterFrame = [nan(maximum-size(rasterFrame,1),numFrame/numRaster); rasterFrame];
        rasterFrame(maximum+1:end,:) = [];
    %end 
    end

    rp = figure('Name', sprintf('Tap %g: Dispersal Graph for %s', m-2, strainFolder),'Units', 'pixels', 'Position', [50, 50, 1000, 200]);
    rasterPlot = imagesc(rasterFrame, [-0.8,0.8]);
    c = colorbar;
    c.Label.String = 'Speed (mm/s)';
    colormap(colourmap);
    onset = num2str(rastertimes(:,m));
    offset = num2str(rastertimes(:,m+window/10));
    ylabel("Worms")
    xlabel("Time")
    yticks([]);%remove numbers for y axis
    xticks([0:10:window*10]);%set up where the points are marked
    xticklabels([rastertimes(:,m):2:start+rastertimes(:,m+window/10)]);%rename the x axis
    filename = strcat(strainFolder, '_', onset, '_', offset);
    saveas(rp, filename, 'png');
end
beep
close all;

% generate raster plots end %%%%
cd('..');
    end
end
