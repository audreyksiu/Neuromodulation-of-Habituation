%% Worm Dispersal Forward and Backward
% looks at forward and backward movement of strains to look at habituation
% and sensitization

clear all

%look at/change these things before running!
strains = 2; %number of strains - change for separation of tables for each strain
taps = 30; %number of taps
start = 600; %time of the first tap
ISI = 10; %
finish = start+(ISI*(taps-1));
window = 20;%amount of data displayed
dispersion_plot = 0; %do you want the dispersion plot (will greatly increase loading time)
visualization = 0; %want to see every single line? (will greatly increase loading time)
max = 1;
maxWorm = 150;
col=[];
col={'k','r','b','m','c','y','g',[0, 0.75, 0.75],[0.75, 0, 0.75],[0.75, 0.75, 0],[0, 0.5, 0],[0.6350, 0.0780, 0.1840]};
%col={'r','k','b','g','m'};

%define the variables
expFolder = cd;
GrandMotherfoldercontents = dir(pwd);
timing = (start-window):window:finish;
wormTable = [];
wormMov = [];
strainname = [];
strainname = string(zeros(1,strains));

%pull out all the data we want from the dat files and put it in a big table (MotherofAllTables)
strain_column = 1;
for n = 1 : numel(GrandMotherfoldercontents)
    if GrandMotherfoldercontents(n).isdir && ~any(strcmp(GrandMotherfoldercontents(n).name, {'.' '..'}))
        strainFolder = GrandMotherfoldercontents(n).name;
        strainFoldernumber = strain_column;
        strainname = [strainname, strainFolder];%strainname needed to separate each strain name by itself
        legendnames = strainname(strains+1:end);
        cd(strcat(expFolder, '/', strainFolder));
        Motherfoldercontents = dir(pwd); 
        nPlate = 0;
        nWorm = 0;
        wormStrainTable = [];
        wormStrainMov = [];
        for i = 1 : numel(Motherfoldercontents)
            if Motherfoldercontents(i).isdir && ~any(strcmp(Motherfoldercontents(i).name, {'.' '..'}))
                nPlate=nPlate+1;
                wormPlateTable = [];
                wormPlateMov = [];
                sprintf('reading plate data %g from %s...', nPlate, legendnames(strain_column))
                plateFolder = Motherfoldercontents(i).name;
                cd(strcat(expFolder, '/', strainFolder, '/', plateFolder));  
                dirDat = dir('*.dat');
                for j = 1:(numel(dirDat)-1)
                    datData = dlmread(dirDat(j).name);
                    if datData(end,1) < start-window%don't even read if worms arent in tap
                        continue
                    else
                        datData(datData(:,1)<start-window,:) = []; %remove all time in which worms are not being tapped
                        nWorm = nWorm+1;
                    end
                    wormData = NaN(1,length(timing(1,:)));%create  vector to plot the speed at specific timepoints
                    for tap = 1:taps+1
                        time_window = [];
                        time_window = datData(:,1) >= start+(ISI*(tap-(window/10+1))) & datData(:,1) < start+(ISI*(tap-(window/10+1)))+window;
                        window_data = [];
                        window_data = datData(time_window,[9,10]);%stores x, y data within the range
                        if isempty(window_data)
                            continue
                        end
                        window_data = window_data-window_data(1,:); %normalize where movement starts
                        displacement = 0;
                        for dis_cell = 1:height(window_data)-1%go through every cell that has reverses to calculate distance
                            x_length = 0;
                            x_length = window_data(dis_cell,1)-window_data(dis_cell+1,1); %subtracting the first x point by the second x point to see how far the worm has gone horizontally
                            y_length = 0;
                            y_length = window_data(dis_cell,2)-window_data(dis_cell+1,2); %subtracting the first y point by the second y point to see how far the worm has gone vertically
                            current_dis = 0;
                            current_dis = sqrt(x_length^2+y_length^2);%find distance between 2 points by a^2+b^2=c^2
                            displacement = displacement+current_dis;%add up all the frame movements together
                        end
                        bodylength = mean(datData(time_window,12),"omitnan");
                        distance_xy = [0 0];
                        distance_xy = [distance_xy; window_data(end,:)-window_data(1,:)];
                        distance = (sqrt(distance_xy(2,1)^2+distance_xy(2,2)^2))/bodylength;%correct by body length
                        displacement = displacement/bodylength;
                        sinuosity_index = [];
                        sinuosity_index = displacement-distance;
                        if dispersion_plot == 1 %save the strain number, tap, worm number, x, y
                            wormPlateTable =[wormPlateTable; zeros(height(window_data),1)+strain_column zeros(height(window_data),1)+(tap-1) zeros(height(window_data),1)+nWorm window_data];%save each tap data in a row, each row being a tap
                        end
                        if visualization == 1
                            figure;
                            plot(window_data(:,1),window_data(:,2),"LineWidth",1.5,"Color","k")
                            hold on;
                            plot(distance_xy(:,1),distance_xy(:,2),"LineWidth",1.5,"Color","r")
                            %xlim([-1 1])
                            %ylim([-1 1])
                            close
                        end
                        %save the strain number, plate number, tap,
                        %displacement, distance, sinuosity_index index
                        wormPlateMov = [wormPlateMov; strain_column nPlate tap-1 displacement distance sinuosity_index];
                    end
                end
                wormStrainTable = [wormStrainTable; wormPlateTable];
                wormStrainMov = [wormStrainMov; wormPlateMov];
            end
        end
        strain_column = strain_column +1;
        wormTable = [wormTable; wormStrainTable];
        wormMov = [wormMov; wormStrainMov];
    end
end
cd(expFolder)
%% Dispersion Graphs
 if dispersion_plot == 1
for strain_num = 1:strains
    strain_filter = [];
    strain_filter = wormTable(:,1)==strain_num;%filter for strain
    for tap = 0:taps
        wormloop = 0;
        tap_filter = wormTable(:,2)==tap;%filter for strain
        sprintf('loading tap %g of %s...', tap, legendnames(strain_num))
        dispersal = figure('Name', sprintf('Tap %g: Dispersal Graph for %s', tap, legendnames(strain_num)),'Units', 'pixels', 'Position', [10, 10, 750, 750]);box on;
        for worm = 1:height(unique(wormTable(strain_filter,3)))
            worm_filter = wormTable(:,3) == worm;
            dispersal_path = [];
            dispersal_path = wormTable(strain_filter&tap_filter&worm_filter,:);
            if max == 1 && isempty(dispersal_path) == 0
                wormloop = wormloop + 1;
            end
            plot(dispersal_path(:,4),dispersal_path(:,5),'lineWidth',1.5);
            xlim([-6 6]);
            ylim([-6 6]);
            %xlabel("");
            title(append("Tap ", string(tap), " of ", legendnames(strain_num)))
            hold on;
            if wormloop >= maxWorm && max == 1
                break
            end
        end
        filename = append(legendnames(strain_num), "_dispersal_tap_",string(tap));
        saveas(dispersal,filename,'png');
        hold off;
    end
end
end

%% distance/displacement/sinuosity_index
final_si = [];
for strain_num = 1:strains
    strain_data = [];
    strain_data = wormMov(wormMov(:,1) == strain_num,:);%filter for strain
    dist_strain = zeros(height(taps+1),unique(strain_data(end,2)));
    disp_strain = zeros(height(taps+1),unique(strain_data(end,2)));
    si_strain = zeros(height(taps+1),unique(strain_data(end,2)));
    for plate_number = 1:unique(strain_data(end,2))
        plate_data = [];
        plate_data = strain_data(strain_data(:,2)==plate_number, :);%filter for plate
        for tap = 0:taps
            dist_strain(tap+1,plate_number) = mean(plate_data(plate_data(:,3)==tap,4),"omitnan");
            disp_strain(tap+1,plate_number) = mean(plate_data(plate_data(:,3)==tap,5),"omitnan");
            si_strain(tap+1,plate_number) = mean(plate_data(plate_data(:,3)==tap,6),"omitnan");
        end
    end

    %distance: how much ground has it covered
    f_dist = figure('Name', sprintf('distance per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps],dist_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+1]);
    ylim([0 5]);
    mean_dist(:,strain_num) = mean(dist_strain','omitnan')';
    sem_dist(:,strain_num) = (std((dist_strain)','omitnan')/sqrt(width(dist_strain)))';
    errorbar(mean_dist(2:taps+1,strain_num), sem_dist(2:taps+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+1 taps+1 0], [mean_dist(1,strain_num)-sem_dist(1,strain_num) mean_dist(1,strain_num)-sem_dist(1,strain_num) mean_dist(1,strain_num)+sem_dist(1,strain_num) mean_dist(1,strain_num)+sem_dist(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Distance (mm)')
    filename = append(legendnames(strain_num),"_dist");
    saveas(f_dist,filename,'png');
    hold off;

    %displacement: overall change in position
    f_disp = figure('Name', sprintf('displacement per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps],disp_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+1]);
    ylim([0 5]);
    mean_disp(:,strain_num) = mean(disp_strain','omitnan')';
    sem_disp(:,strain_num) = (std((disp_strain)','omitnan')/sqrt(width(disp_strain)))';
    errorbar(mean_disp(2:taps+1,strain_num), sem_disp(2:taps+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+1 taps+1 0], [mean_disp(1,strain_num)-sem_disp(1,strain_num) mean_disp(1,strain_num)-sem_disp(1,strain_num) mean_disp(1,strain_num)+sem_disp(1,strain_num) mean_disp(1,strain_num)+sem_disp(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Displacement (mm)')
    filename = append(legendnames(strain_num),"_disp");
    saveas(f_disp,filename,'png');
    hold off;

    %sinuosity index: how straight is the line
    
    f_si = figure('Name', sprintf('sinuosity index per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps],si_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+1]);
    ylim([0 2]);
    final_si = [final_si mean(si_strain(taps-1:taps+1,:),"omitnan")']; %for stats, put the final level of each strain in a column
    mean_si(:,strain_num) = mean(si_strain','omitnan')';
    sem_si(:,strain_num) = (std((si_strain)','omitnan')/sqrt(width(si_strain)))';
    errorbar(mean_si(2:taps+1,strain_num), sem_si(2:taps+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+1 taps+1 0], [mean_si(1,strain_num)-sem_si(1,strain_num) mean_si(1,strain_num)-sem_si(1,strain_num) mean_si(1,strain_num)+sem_si(1,strain_num) mean_si(1,strain_num)+sem_si(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Sinuosity Index)')
    filename = append(legendnames(strain_num),"_si");
    saveas(f_si,filename,'png');
    hold off;
end

close all

%% strain graphs
dist = figure(Name='Distance per strain');box on;
xlabel('stimulus number')
ylabel('Distance (mm)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_dist(2:taps+1,strain_num), sem_dist(2:taps+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+1]);
ylim([0 5])
filename = ("distance");
saveas(dist,filename,'png');

disp = figure(Name='Displacement per strain');box on;
xlabel('stimulus number')
ylabel('Displacement (mm)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_disp(2:taps+1,strain_num), sem_disp(2:taps+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+1]);
ylim([0 5])
filename = ("displacement");
saveas(disp,filename,'png');

si = figure(Name='Sinuosity Index per strain');box on;
xlabel('stimulus number')
ylabel("Extra Movement (mm)")
for strain_num = 1:strains
    hold on;
    errorbar(mean_si(2:taps+1,strain_num), sem_si(2:taps+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+1]);
ylim([0 3])
filename = ("si");
saveas(si,filename,'png');

%% stats

[~,p,~,stats] = ttest2(final_si(:,1),final_si(:,2));