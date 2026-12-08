%% Peak speed but forward movement
% looks at forward and backward movement of strains to look at habituation
% and sensitization

clear all

%look at/change these things before running!
strains = 3
; %number of strains - change for separation of tables for each strain
taps = 30; %number of taps
firsttap = 600; %time of the first tap
ISI = 10; %ISI
spontaneous_recovery = 1; %1 for including the tap after sr and 0 to exclude
sr_time = 300; %time of sr in seconds
pretaptime = 300;%Seconds of pretap time to consider
bl_corr = 1; %1 to normalize speed by bodylength, 0 for no
separate_graphs = 0;%for the graphs where strains are separated for forward and reverse
plate_figures = 1; %figures of strain with plates
stat = 0;%for stats info
dura_stats = 1;
speed_stats = 0;
col=[];
col={[0, 0, 0], %black
    [0, 0.4470, 0.7410], %blue
    [0.6353, 0.0784, 0.1843], %red
    [0.9290, 0.6940, 0.1250], %yellow
    [0.4940, 0.1840, 0.5560], %purple
    [0.4667, 0.6745, 0.1882], %green
    [0.3020, 0.7451, 0.9333], %cyan
    [0.95, 0.40, 0.77], %pink
    [0.62, 0.89, 0.13], %yellow green
    [0.13, 0.89, 0.70], %turquiose
    [0.24, 0.35, 0.60], %navy
    [0.94, 0.47, 0.00] %orange
    }; 

%other colours
for_col=col;
rev_col={[0.5, 0.5, 0.5], %black
    [0.0627, 0.9216, 0.9216], %blue
    [0.8500, 0.3250, 0.0980], %red
    [0.9098, 0.8353, 0.5294], %yellow
    [0.8353, 0.6078, 0.8784], %purple
    [0.7451, 0.8588, 0.5922], %green
    [0.3020, 0.75, 0.933],%cyan
    [0.94, 0.69, 0.86], %pink
    [0.85, 0.94, 0.69], %yellow green
    [0.61, 0.64, 0.86], %turquiose
    [0.60, 0.71, 0.93], %navy
    [0.90, 0.79, 0.69] %orange
    }; 

fontsize(scale=1.5)

%define the variables
expFolder = cd;
GrandMotherfoldercontents = dir(pwd);
MotherofAllTables = zeros(0,6); %the big table, has all our data
firsttapdata = [];
strainname = string(zeros(1,strains));
plateFoldernumber = [];
datfoldernumber = [];
plateFoldernumber = [];
strainFoldernumber = [];
datfoldernumber = [];
tabledata = [];
taptabledata = [];
columnsofall = [];
filteredcolumns = [];
filterdata = [];
MotherofPlateData = [];
MotherofStrainTables = [];
worm_total = [];
date_collector = [];

%pull out all the data we want from the dat files and put it in a big table (MotherofAllTables)
strain_column = 1;
for n = 1 : numel(GrandMotherfoldercontents)
    if GrandMotherfoldercontents(n).isdir && ~any(strcmp(GrandMotherfoldercontents(n).name, {'.' '..'}))
        strainFolder = GrandMotherfoldercontents(n).name;
        strainFoldernumber = strain_column;
        cd(strcat(expFolder, '/', strainFolder));
        Motherfoldercontents = dir(pwd); 
        strainname = [strainname, strainFolder];%strainname needed to separate each strain name by itself
        legendnames = strainname(strains+1:end);
        MotherofStrainTables = [];
        plate_row = 1;
        for i = 1 : numel(Motherfoldercontents)%seeing how many items in the motherfolder (inside a strain folder)
            dirDat = [];
            MotherofPlateData = [];
            if Motherfoldercontents(i).isdir && ~any(strcmp(Motherfoldercontents(i).name, {'.' '..'}))
                sprintf('reading plate data %g from %s...', plate_row, legendnames(strain_column))
                plateFolder = Motherfoldercontents(i).name;
                plateFoldernumber = plate_row; %plateFoldernumber+1 and preallocate somewhere as [] 
                cd(strcat(expFolder, '/', strainFolder, '/', plateFolder));  
                dirDat = dir('*.dat');
                datData = [];
                date_collector = [date_collector; strainFoldernumber plateFoldernumber str2num(plateFolder(1:8))]; %to save folder id
                worm_count = zeros(taps+1+spontaneous_recovery,1);%keep track of number of worms at every tap
                for j = 1:(numel(dirDat))
                    datData = dlmread(dirDat(j).name);
                    datfoldernumber = j; %same as above, datfoldernumber+1
                    tabledata = [];
                    tabledata = datData(:, [1, 4, 6, 9, 10, 12]);%stores time, speed, bias, x, y, bodylength of the dat file
                    tabledata = tabledata(tabledata(:,1) >= firsttap-pretaptime, :); %ensures all worms in the data are after the first tap + some baseline data and reduce loading time
                    if isempty(tabledata)%if data is empty, skip to next dat file
                        continue
                    end
                    filterdata = []; %where filtered tabledata is stored
                    rev_before_tap = 0;
                    for_before_tap = 0;
                    baseline = 0;
                    sr = 0;
                    rev_mean_data = [];
                    for_mean_data = [];
                    pause_mean_data = [];
                    for tap = 1 : taps
                        taptabledata = [];
                        revtaptabledata = [];
                        fortaptabledata = [];
                        pausetaptabledata = [];
                        if baseline == 0 %if it has baseline data, run it once 
                            baseline_data = [];
                            baseline_data = tabledata((tabledata(:,1)<firsttap),:);
                            if isempty(baseline_data) == 0
                                worm_count(1,1) = worm_count(1,1) + 1;%update worm count
                            end
                            reversing = 0;
                            forwarding = 0;
                            pausing = 0;
                            for cell = 1:height(baseline_data)-1; %for every row in taptabledata
                                start_reversal_filter = baseline_data(cell,3) ~= -1 & baseline_data(cell + 1,3) == -1;%reversal_filter when the worm starts reversing
                                start_forward_filter = baseline_data(cell,3) ~= 1 & baseline_data(cell + 1,3) == 1;%reversal_filter when the worm starts reversing
                                if (start_reversal_filter && cell+1 == height(baseline_data)) || (start_forward_filter && cell+1 == height(baseline_data)) %if worm starts reversing or going forward at the last cell, skip
                                    continue
                                end
                                %to find latency, store a table of when the reversals first start
                                if start_reversal_filter == 1
                                    reversing = 1; %mark worm as actively reversing
                                    rev_data = [];
                                end
                                if start_forward_filter == 1
                                    forwarding = 1; %mark worm as actively reversing
                                    for_data = [];
                                end
                                if reversing == 1
                                    end_reversal_filter = baseline_data(cell+1,3) ~= -1;%reversal_filter when the worm starts reversing
                                    if end_reversal_filter == 1 || cell+1 == height(baseline_data) %restart the storage if the reversal ends or if the section ends
                                        rev_distance = 0;
                                        for rev_dis_cell = 1:height(rev_data)-1%go through every cell that has reverses to calculate distance
                                            x_length = 0;
                                            x_length = rev_data(rev_dis_cell,4)-rev_data(rev_dis_cell+1,4); %subtracting the first x point by the second x point to see how far the worm has gone horizontally
                                            y_length = 0;
                                            y_length = rev_data(rev_dis_cell,5)-rev_data(rev_dis_cell+1,5); %subtracting the first y point by the second y point to see how far the worm has gone vertically
                                            current_rev_dis = 0;
                                            current_rev_dis = sqrt(x_length^2+y_length^2);%find distance between 2 points by a^2+b^2=c^2
                                            rev_distance = rev_distance + current_rev_dis;%add up all the frame movements together
                                        end
                                        rev_displacement = 0;
                                        x_length = rev_data(end,4)-rev_data(1,4);
                                        y_length = rev_data(end,5)-rev_data(1,5);
                                        rev_displacement = sqrt(x_length^2+y_length^2);
                                        %save the data by average speed and total distance travelled
                                        if bl_corr == 1 %divide by body length
                                            rev_mean_data = [rev_mean_data; 0 mean(rev_data(:,2),"omitnan")/mean(tabledata(:,6),"omitnan") rev_distance/mean(tabledata(:,6),"omitnan") rev_data(end,1)-rev_data(1,1) NaN rev_displacement/mean(tabledata(:,6),"omitnan")];
                                        else
                                            rev_mean_data = [rev_mean_data; 0 mean(rev_data(:,2),"omitnan") rev_distance rev_data(end,1)-rev_data(1,1) NaN rev_displacement];
                                        end
                                        rev_data = [];
                                        reversing = 0; %worm no longer reversing
                                    else
                                        rev_data = [rev_data; baseline_data(cell+1,:)];%tap(baseline = 0), mean speed, distance travelled, duration
                                    end
                                end
                                if forwarding == 1
                                    end_forward_filter = baseline_data(cell+1,3) ~= 1;%reversal_filter when the worm starts reversing
                                    if end_forward_filter == 1 || cell+1 == height(baseline_data)%restart the storage if the reversal ends or if the section ends
                                        for_distance = 0;
                                        for for_dis_cell = 1:height(for_data)-1%go through every cell that has reverses to calculate distance
                                            x_length = 0;
                                            x_length = for_data(for_dis_cell,4)-for_data(for_dis_cell+1,4); %subtracting the first x point by the second x point to see how far the worm has gone horizontally
                                            y_length = 0;
                                            y_length = for_data(for_dis_cell,5)-for_data(for_dis_cell+1,5); %subtracting the first y point by the second y point to see how far the worm has gone vertically
                                            current_for_dis = 0;
                                            current_for_dis = sqrt(x_length^2+y_length^2);%find distance between 2 points by a^2+b^2=c^2
                                            for_distance = for_distance + current_for_dis;%add up all the frame movements together
                                        end
                                        for_displacement = 0;
                                        x_length = for_data(end,4)-for_data(1,4);
                                        y_length = for_data(end,5)-for_data(1,5);
                                        for_displacement = sqrt(x_length^2+y_length^2);
                                        %save the data by average speed and total distance travelled
                                        if bl_corr == 1 %divide by body length
                                            for_mean_data = [for_mean_data; 0 mean(for_data(:,2),"omitnan")/mean(for_data(:,6),"omitnan") for_distance/mean(for_data(:,6),"omitnan") for_data(end,1)-for_data(1,1) NaN for_displacement/mean(for_data(:,6),"omitnan")];
                                        else
                                            for_mean_data = [for_mean_data; 0 mean(for_data(:,2),"omitnan") for_distance for_data(end,1)-for_data(1,1) NaN for_displacement];
                                        end
                                        for_data = [];
                                        forwarding = 0; %worm no longer reversing
                                    else
                                        for_data = [for_data; baseline_data(cell+1,:)];%tap(baseline = 0), mean speed, distance travelled, duration
                                    end
                                end
                            end
                            baseline = 1;
                        end
                        if spontaneous_recovery == 1 && sr == 0 %if it has sr and you want to run it, run it once 
                            sr_data = [];
                            sr_data = tabledata((tabledata(:,1)>=firsttap+(taps-1)*ISI+sr_time),:);
                            if isempty(sr_data) == 0
                                worm_count(taps+1+spontaneous_recovery,1) = worm_count(taps+1+spontaneous_recovery,1) + 1;%update worm count
                            end
                            reversing = 0;
                            forwarding = 0;
                            pausing = 0;
                            first_rev = 0; %mark for first reversals
                            first_for = 0;
                            first_pause = 0;
                            for cell = 1:height(sr_data)-1; %for every row in taptabledata
                                start_reversal_filter = sr_data(cell,3) ~= -1 & sr_data(cell + 1,3) == -1;%reversal_filter when the worm starts reversing
                                start_forward_filter = sr_data(cell,3) ~= 1 & sr_data(cell + 1,3) == 1;%forward_filter when the worm starts going forward
                                start_pause_filter = sr_data(cell,3) ~= 0 & sr_data(cell + 1,3) == 0; %when the worm pauses
                                if (start_reversal_filter && cell+1 == height(sr_data)) || (start_forward_filter && cell+1 == height(sr_data)) || (start_pause_filter && cell+1 == height(sr_data)) %if worm starts reversing or going forward at the last cell, skip
                                    continue
                                end
                                %to find latency, store a table of when the reversals first start
                                if start_reversal_filter == 1
                                    first_rev = first_rev + 1;%mark how many reversals it's been
                                    reversing = 1; %mark worm as actively reversing
                                    rev_data = [];
                                end
                                if start_forward_filter == 1
                                    forwarding = 1; %mark worm as actively reversing
                                    first_for = first_for + 1;
                                    for_data = [];
                                end
                                if start_pause_filter == 1
                                    pausing = 1; %mark worm as actively reversing
                                    first_pause = first_pause + 1;
                                    pause_data = [];
                                end
                                if reversing == 1
                                    end_reversal_filter = sr_data(cell+1,3) ~= -1;%reversal_filter when the worm starts reversing
                                    if end_reversal_filter == 1 || cell+1 == height(sr_data) %restart the storage if the reversal ends or if the section ends  
                                        if first_rev == 1 %if it is the first tap
                                            rev_distance = 0;
                                            for rev_dis_cell = 1:height(rev_data)-1%go through every cell that has reverses to calculate distance
                                                x_length = 0;
                                                x_length = rev_data(rev_dis_cell,4)-rev_data(rev_dis_cell+1,4); %subtracting the first x point by the second x point to see how far the worm has gone horizontally
                                                y_length = 0;
                                                y_length = rev_data(rev_dis_cell,5)-rev_data(rev_dis_cell+1,5); %subtracting the first y point by the second y point to see how far the worm has gone vertically
                                                current_rev_dis = 0;
                                                current_rev_dis = sqrt(x_length^2+y_length^2);%find distance between 2 points by a^2+b^2=c^2
                                                rev_distance = rev_distance + current_rev_dis;%add up all the frame movements together
                                            end
                                            x_length = rev_data(end,4)-rev_data(1,4);
                                            y_length = rev_data(end,5)-rev_data(1,5);
                                            rev_displacement = sqrt(x_length^2+y_length^2);
                                            if rev_data(1,1)<firsttap+(taps-1)*ISI+sr_time+1 %and the reversal starts within the first second after the tap
                                                time_range = [];
                                                time_range = rev_data(:,1)<rev_data(1,1)+1; %filter for within the first second of reversal
                                                rev_speed = mean(rev_data(time_range,2),"omitnan"); %then average speed in the first second of the reversal 
                                            end
                                            rev_latency = rev_data(1,1)-(firsttap+(taps-1)*ISI+sr_time); %mark when the worm started reversing
                                            rev_duration = rev_data(end,1)-rev_data(1,1);
                                        else
                                            rev_speed = NaN; %if it isn't the first reversal, ignore
                                            rev_latency = NaN;
                                        end
                                        %save the data by average speed and total distance travelled, duration, latency
                                        if bl_corr == 1 %divide by body length
                                            rev_mean_data = [rev_mean_data; taps+1 rev_speed/mean(tabledata(:,6),"omitnan") rev_distance/mean(tabledata(:,6),"omitnan") rev_duration rev_latency rev_displacement/mean(tabledata(:,6),"omitnan")];
                                        else
                                            rev_mean_data = [rev_mean_data; taps+1 rev_speed rev_distance rev_duration rev_latency rev_displacement];
                                        end
                                        rev_data = [];
                                        reversing = 0; %worm no longer reversing
                                    else
                                        rev_data = [rev_data; sr_data(cell+1,:)];%tap(baseline = 0), mean speed, distance travelled
                                    end
                                end
                                if forwarding == 1
                                    end_forward_filter = sr_data(cell+1,3) ~= 1;%reversal_filter when the worm starts reversing
                                    if end_forward_filter == 1 || cell+1 == height(sr_data)%restart the storage if the reversal ends or if the section ends
                                        if first_for == 1 %if it is the first tap
                                            for_distance = 0;
                                            for for_dis_cell = 1:height(for_data)-1%go through every cell that has reverses to calculate distance
                                                x_length = 0;
                                                x_length = for_data(for_dis_cell,4)-for_data(for_dis_cell+1,4); %subtracting the first x point by the second x point to see how far the worm has gone horizontally
                                                y_length = 0;
                                                y_length = for_data(for_dis_cell,5)-for_data(for_dis_cell+1,5); %subtracting the first y point by the second y point to see how far the worm has gone vertically
                                                current_for_dis = 0;
                                                current_for_dis = sqrt(x_length^2+y_length^2);%find distance between 2 points by a^2+b^2=c^2
                                                for_distance = for_distance + current_for_dis;%add up all the frame movements together
                                            end
                                            for_displacement = 0;
                                            x_length = for_data(end,4)-for_data(1,4);
                                            y_length = for_data(end,5)-for_data(1,5);
                                            for_displacement = sqrt(x_length^2+y_length^2);
                                            time_range = [];
                                            time_range = for_data(:,1)<for_data(1,1)+1; %filter for within the first second of reversal
                                            for_speed = mean(for_data(time_range,2),"omitnan"); %then average speed in the first second of the reversal 
                                            for_latency = for_data(1,1)-(firsttap+(taps-1)*ISI+sr_time); %mark when the worm started reversing
                                            for_duration = for_data(end,1)-for_data(1,1);
                                        else
                                            for_speed = NaN; %if it isn't the first reversal, ignore
                                            for_latency = NaN;
                                        end
                                        %save the data by average speed and total distance travelled
                                        if bl_corr == 1 %divide by body length
                                            for_mean_data = [for_mean_data; taps+1 for_speed/mean(for_data(:,6),"omitnan") for_distance/mean(for_data(:,6),"omitnan") for_duration for_latency for_displacement/mean(for_data(:,6),"omitnan")];
                                        else
                                            for_mean_data = [for_mean_data; taps+1 for_speed for_distance for_duration for_latency for_displacement];
                                        end
                                        for_data = [];
                                        forwarding = 0; %worm no longer reversing
                                    else
                                        for_data = [for_data; sr_data(cell+1,:)];%tap(baseline = 0), mean speed, distance travelled
                                    end
                                end
                                if pausing == 1
                                    end_pause_filter = sr_data(cell+1,3) ~= 0;%reversal_filter when the worm starts reversing
                                    if end_pause_filter == 1 || cell+1 == height(sr_data)%restart the storage if the reversal ends or if the section ends
                                        pause_dura = pause_data(end,1) - pause_data(1,1);%get duration of the pause
                                        if first_pause == 1 %if it is the first tap
                                            pause_latency = pause_data(1,1)-(firsttap+(taps-1)*ISI+sr_time); %mark when the worm started reversing
                                        else %if it isn't the first reversal, ignore
                                            pause_latency = NaN;
                                        end
                                        %save the data by duration of pause and latency before pause
                                        pause_mean_data = [pause_mean_data; taps+1 NaN NaN pause_dura pause_latency NaN];
                                        pause_data = [];
                                        pausing = 0; %worm no longer reversing
                                    else
                                        pause_data = [pause_data; sr_data(cell+1,:)];%tap(baseline = 0), mean speed, distance travelled
                                    end
                                end
                            end
                            sr = 1;
                        end
                        %taptabledata is to sore for every tap within every dat file; (1) strain, (2) plate, (3) datfile, (4) time, (5) speed, (6) bias
                        taptabledata =  tabledata((tabledata(:,1)>=(firsttap+(tap-1)*ISI) & tabledata(:,1)<(firsttap+(tap)*ISI)),:);
                        if isempty(taptabledata) == 0 %so that it doesn't load through the filterplatetabledata with the dat file doesn't have the tap
                            reversing = 0;
                            forwarding = 0;
                            pausing = 0;
                            first_rev = 0;
                            first_for = 0;
                            first_pause = 0;
                            end_reversal_filter = 0;
                            for_reversal_filter = 0;
                            worm_count(tap+1,1) = worm_count(tap+1,1) + 1;%update worm count
                            for cell = 1:height(taptabledata)-1; %for every row in taptabledata
                                start_reversal_filter = taptabledata(cell,3) ~= -1 & taptabledata(cell + 1,3) == -1;%reversal_filter when the worm starts reversing
                                start_forward_filter = taptabledata(cell,3) ~= 1 & taptabledata(cell + 1,3) == 1;%reversal_filter when the worm starts reversing
                                start_pause_filter = taptabledata(cell,3) ~= 0 & taptabledata(cell + 1,3) == 0;%reversal_filter when the worm starts reversing
                                if (start_reversal_filter && cell+1 == height(taptabledata)) || (start_forward_filter && cell+1 == height(taptabledata)) || (start_pause_filter && cell+1 == height(taptabledata)) %if worm starts reversing or going forward at the last cell, skip
                                    continue
                                end
                                %to find latency, store a table of when the reversals first start
                                if start_reversal_filter == 1
                                    reversing = 1; %mark worm as actively reversing
                                    first_rev = first_rev + 1;
                                    rev_data = [];
                                end
                                if start_forward_filter == 1
                                    forwarding = 1; %mark worm as actively reversing
                                    first_for = first_for + 1;
                                    for_data = [];
                                end
                                if start_pause_filter == 1
                                    pausing = 1; %mark worm as actively reversing
                                    first_pause = first_pause + 1;
                                    pause_data = [];
                                end
                                if reversing == 1
                                    end_reversal_filter = taptabledata(cell+1,3) ~= -1;%reversal_filter when the worm starts reversing
                                    if end_reversal_filter == 1 || cell+1 == height(taptabledata) %restart the storage if the reversal ends or if the section ends
                                        if first_rev == 1 %if it is the first tap
                                            rev_distance = 0;
                                            for rev_dis_cell = 1:height(rev_data)-1%go through every cell that has reverses to calculate distance
                                                x_length = 0;
                                                x_length = rev_data(rev_dis_cell,4)-rev_data(rev_dis_cell+1,4); %subtracting the first x point by the second x point to see how far the worm has gone horizontally
                                                y_length = 0;
                                                y_length = rev_data(rev_dis_cell,5)-rev_data(rev_dis_cell+1,5); %subtracting the first y point by the second y point to see how far the worm has gone vertically
                                                current_rev_dis = 0;
                                                current_rev_dis = sqrt(x_length^2+y_length^2);%find distance between 2 points by a^2+b^2=c^2
                                                rev_distance = rev_distance + current_rev_dis;%add up all the frame movements together
                                            end
                                            rev_displacement = 0;
                                            x_length = rev_data(end,4)-rev_data(1,4);
                                            y_length = rev_data(end,5)-rev_data(1,5);
                                            rev_displacement = sqrt(x_length^2+y_length^2);
                                            if rev_data(1,1)<firsttap+(tap-1)*ISI+1 %and the reversal starts within the first second after the tap
                                                time_range = [];
                                                time_range = rev_data(:,1)<rev_data(1,1)+1; %filter for within the first second of reversal
                                                rev_speed = mean(rev_data(time_range,2),"omitnan"); %then average speed in the first second of the reversal 
                                            else
                                                rev_speed = NaN;
                                            end
                                            rev_latency = rev_data(1,1)-(firsttap+(tap-1)*ISI); %mark when the worm started reversing
                                            rev_duration = rev_data(end,1)-rev_data(1,1);
                                        else
                                            rev_speed = NaN; %if it isn't the first reversal, ignore
                                            rev_latency = NaN;
                                        end
                                        %save the data by average speed and total distance travelled
                                        if bl_corr == 1 %divide by body length
                                            rev_mean_data = [rev_mean_data; tap rev_speed/mean(tabledata(:,6),"omitnan") rev_distance/mean(tabledata(:,6),"omitnan") rev_duration rev_latency rev_displacement/mean(tabledata(:,6),"omitnan")];
                                        else
                                            rev_mean_data = [rev_mean_data; tap rev_speed rev_distance rev_duration rev_latency rev_displacement];
                                        end
                                        rev_data = [];
                                        reversing = 0; %worm no longer reversing
                                    else
                                        rev_data = [rev_data; taptabledata(cell+1,:)];
                                    end
                                end
                                if forwarding == 1
                                    end_forward_filter = taptabledata(cell+1,3) ~= 1;%reversal_filter when the worm starts reversing
                                    if end_forward_filter == 1 || cell+1 == height(taptabledata)%restart the storage if the reversal ends or if the section ends
                                        if first_for == 1 %if it is the first tap
                                            for_distance = 0;
                                            for for_dis_cell = 1:height(for_data)-1%go through every cell that has reverses to calculate distance
                                                x_length = 0;
                                                x_length = for_data(for_dis_cell,4)-for_data(for_dis_cell+1,4); %subtracting the first x point by the second x point to see how far the worm has gone horizontally
                                                y_length = 0;
                                                y_length = for_data(for_dis_cell,5)-for_data(for_dis_cell+1,5); %subtracting the first y point by the second y point to see how far the worm has gone vertically
                                                current_for_dis = 0;
                                                current_for_dis = sqrt(x_length^2+y_length^2);%find distance between 2 points by a^2+b^2=c^2
                                                for_distance = for_distance + current_for_dis;%add up all the frame movements together
                                            end
                                            for_displacement = 0;
                                            x_length = for_data(end,4)-for_data(1,4);
                                            y_length = for_data(end,5)-for_data(1,5);
                                            for_displacement = sqrt(x_length^2+y_length^2);
                                            time_range = [];
                                            time_range = for_data(:,1)<for_data(1,1)+1; %filter for within the first second of reversal
                                            for_speed = mean(for_data(time_range,2),"omitnan"); %then average speed in the first second of the reversal 
                                            for_latency = for_data(1,1)-(firsttap+(tap-1)*ISI); %mark when the worm started reversing
                                            for_duration = for_data(end,1)-for_data(1,1);
                                        else
                                            for_speed = NaN; %if it isn't the first reversal, ignore
                                            for_latency = NaN;
                                        end
                                        %save the data by average speed and total distance travelled
                                        if bl_corr == 1 %divide by body length
                                            for_mean_data = [for_mean_data; tap for_speed/mean(for_data(:,6),"omitnan") for_distance/mean(for_data(:,6),"omitnan") for_duration for_latency for_displacement/mean(for_data(:,6),"omitnan")];
                                        else
                                            for_mean_data = [for_mean_data; tap for_speed for_distance for_duration for_latency for_displacement];
                                        end
                                        for_data = [];
                                        forwarding = 0; %worm no longer reversing
                                    else
                                        for_data = [for_data; taptabledata(cell+1,:)];
                                    end
                                end
                                if pausing == 1
                                    end_pause_filter = taptabledata(cell+1,3) ~= 0;%reversal_filter when the worm starts reversing
                                    if end_pause_filter == 1 || cell+1 == height(taptabledata)%restart the storage if the reversal ends or if the section ends
                                        pause_dura = pause_data(end,1) - pause_data(1,1);%get duration of the pause
                                        if first_pause == 1 %if it is the first tap
                                            pause_latency = pause_data(1,1)-(firsttap+(tap-1)*ISI); %mark when the worm started reversing
                                        else %if it isn't the first reversal, ignore
                                            pause_latency = NaN;
                                        end
                                        %save the data by duration of pause and latency before pause

                                        pause_mean_data = [pause_mean_data; tap NaN NaN pause_dura pause_latency NaN];
                                        pause_data = [];
                                        pausing = 0; %worm no longer reversing
                                    else
                                        pause_data = [pause_data; taptabledata(cell+1,:)];%tap(baseline = 0), mean speed, distance travelled
                                    end
                                end
                            end 
                        end
                        revtaptabledata = [revtaptabledata; rev_mean_data];
                        fortaptabledata = [fortaptabledata; for_mean_data];
                        pausetaptabledata = [pausetaptabledata; pause_mean_data];
                    end
                    if isempty(revtaptabledata) == 0 || isempty(fortaptabledata) == 0 || isempty(pausetaptabledata) == 0 %only load dat file if there is info after taps start
                        filteredcolumns = zeros(height(revtaptabledata)+height(fortaptabledata)+height(pausetaptabledata),3);
                        filteredcolumns(:,1) = strainFoldernumber;%set up strain numbers
                        filteredcolumns(:,2) = plateFoldernumber;%set up plate number
                        filteredcolumns(:,3) = datfoldernumber;%set up dat number
                        filterdata = [];
                        filterdata = [revtaptabledata zeros(height(revtaptabledata),1)-1;fortaptabledata zeros(height(fortaptabledata),1)+1;pausetaptabledata zeros(height(pausetaptabledata),1)];
                        MotherofPlateData = [MotherofPlateData; filteredcolumns filterdata];%strain, plate, datfile, tap, speed, track distance, track duration, latency, bias
                    end
                end
                tap_num = [0:1:taps+spontaneous_recovery]';
                worm_total = [worm_total; zeros(height(tap_num),1)+strainFoldernumber zeros(height(tap_num),1)+plateFoldernumber tap_num worm_count]; %to look at worm totals
                MotherofStrainTables = [MotherofStrainTables; MotherofPlateData];
                plate_row = plate_row + 1;
            end
        end
        %bodylength = [bodylength; bodylengthstrain];
        MotherofAllTables = [MotherofAllTables; MotherofStrainTables];%strain, plate, datfile, tap, speed, track distance, track duration, latency, bias
        strain_column = strain_column + 1;
    end
end
cd(expFolder)

%% plate data

mean_for_speed = [];
mean_rev_speed = [];
mean_for_dist = [];
mean_rev_dist = [];
mean_for_dura = [];
mean_rev_dura = [];
sem_for_speed = [];
sem_rev_speed = [];
sem_for_dist = [];
sem_rev_dist = [];
sem_for_dura = [];
sem_rev_dura = [];
stat_levels = [];
baseline_levels = [];
for strain_num = 1:strains
    strain_data = [];
    strain_data = MotherofAllTables(MotherofAllTables(:,1) == strain_num,:);%filter for strain
    worm_strain_filter = worm_total(:,1) == strain_num;
    forward_speed_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    reverse_speed_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    forward_dist_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    reverse_dist_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    forward_disp_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    reverse_disp_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    forward_dura_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    reverse_dura_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    forward_latency_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    reverse_latency_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    forward_prob_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    reverse_prob_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    forward_rate_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    reverse_rate_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    pause_dura_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    pause_latency_strain = zeros(taps+spontaneous_recovery+1,unique(strain_data(end,2)));
    for plate_number = 1:unique(strain_data(end,2))
        plate_data = [];
        forward_data = [];
        reverse_data = [];
        pause_data = [];
        plate_data = strain_data(strain_data(:,2)==plate_number, :);%filter for plate
        worm_plate_filter = worm_total(:,2) == plate_number;
        forward_data = plate_data(plate_data(:,10) == 1,:);%filter for forward movement
        reverse_data = plate_data(plate_data(:,10) == -1,:);%filter for forward movement
        pause_data = plate_data(plate_data(:,10) == 0,:);%filter for pauses
        for tap = 0:taps+spontaneous_recovery
            %(1) strain, (2) plate, (3) datfile, (4) tap, (5) speed, (6) track distance, (7) track duration, (8) latency, (9) bias
            forward_speed_strain(tap+1,plate_number) = mean(forward_data(forward_data(:,4)==tap,5),"omitnan");
            reverse_speed_strain(tap+1,plate_number) = mean(reverse_data(reverse_data(:,4)==tap,5),"omitnan");
            forward_dist_strain(tap+1,plate_number) = mean(forward_data(forward_data(:,4)==tap,6),"omitnan");
            reverse_dist_strain(tap+1,plate_number) = mean(reverse_data(reverse_data(:,4)==tap,6),"omitnan");
            forward_dura_strain(tap+1,plate_number) = mean(forward_data(forward_data(:,4)==tap,7),"omitnan");
            reverse_dura_strain(tap+1,plate_number) = mean(reverse_data(reverse_data(:,4)==tap,7),"omitnan");
            forward_latency_strain(tap+1,plate_number) = mean(forward_data(forward_data(:,4)==tap,8),"omitnan");
            reverse_latency_strain(tap+1,plate_number) = mean(reverse_data(reverse_data(:,4)==tap,8),"omitnan");
            forward_disp_strain(tap+1,plate_number) = mean(forward_data(forward_data(:,4)==tap,9),"omitnan");
            reverse_disp_strain(tap+1,plate_number) = mean(reverse_data(reverse_data(:,4)==tap,9),"omitnan");
            worm_tap_filter = worm_total(:,3) == tap;
            worm_tap_total = worm_total(worm_strain_filter & worm_plate_filter & worm_tap_filter,4);
            forward_prob_strain(tap+1,plate_number) = height(unique(forward_data(forward_data(:,4)==tap,3)))/worm_tap_total; %calculate prob by number of worms that moved divided by number of worms present at the tap
            reverse_prob_strain(tap+1,plate_number) = height(unique(reverse_data(reverse_data(:,4)==tap,3)))/worm_tap_total;
            forward_rate_strain(tap+1,plate_number) = height(forward_data(forward_data(:,4)==tap,3))/worm_tap_total;%calculate prob by all movements divided by number of worms present at the tap
            reverse_rate_strain(tap+1,plate_number) = height(reverse_data(reverse_data(:,4)==tap,3))/worm_tap_total;
            pause_dura_strain(tap+1,plate_number) = mean(pause_data(pause_data(:,4)==tap,7),"omitnan");
            pause_latency_strain(tap+1,plate_number) = mean(pause_data(pause_data(:,4)==tap,8),"omitnan");
        end
    end

    %Values for stats calculation
    %each row is a plate, marked by strain then level of hab/sen
    %calculate habituation by mean of all taps
    baseline_for_speed = [];
    baseline_rev_speed = []; 
    baseline_for_dura = [];
    baseline_rev_dura = [];
    baseline_for_speed = forward_speed_strain(1,:)';
    baseline_rev_speed = reverse_speed_strain(1,:)';
    baseline_for_dura = forward_dura_strain(1,:)';
    baseline_rev_dura = reverse_dura_strain(1,:)';
    initial_for_speed = [];
    initial_rev_speed = []; 
    initial_for_dura = [];
    initial_rev_dura = [];
    initial_sen_level_lat = [];
    initial_hab_level_lat = [];
    initial_for_speed = forward_speed_strain(2,:)';
    initial_rev_speed = reverse_speed_strain(2,:)';
    initial_for_dura = forward_dura_strain(2,:)';
    initial_rev_dura = reverse_dura_strain(2,:)';
    initial_for_lat = forward_latency_strain(2,:)';
    initial_rev_lat = reverse_latency_strain(2,:)';
    hab_level_speed = [];
    hab_level_dist = [];
    final_rev_dura = [];
    hab_level_lat = [];
    sen_level_speed = [];
    sen_level_dist = [];
    final_for_dura = [];
    sen_level_lat = [];    
    hab_level_speed = (mean(reverse_speed_strain(taps-1:taps+1,:),"omitnan"))';
    hab_level_dist = (mean(reverse_dist_strain(taps-1:taps+1,:),"omitnan"))';
    final_rev_dura = (mean(reverse_dura_strain(taps-1:taps+1,:),"omitnan"))';
    hab_level_lat = (mean(reverse_latency_strain(taps-1:taps+1,:),"omitnan"))';
    %calculate sensitization by mean of all taps
    sen_level_speed = (mean(forward_speed_strain(taps-1:taps+1,:),"omitnan"))';
    sen_level_dist = (mean(forward_dist_strain(taps-1:taps+1,:),"omitnan"))';
    final_for_dura = (mean(forward_dura_strain(taps-1:taps+1,:),"omitnan"))';
    sen_level_lat = (mean(forward_latency_strain(taps-1:taps+1,:),"omitnan"))';
    sen_level_dura = [];
    hab_level_dura = [];
    sen_level_dura = ((mean(forward_dura_strain(taps-1:taps+1,:),"omitnan"))-forward_dura_strain(2,:))';
    hab_level_dura = (reverse_dura_strain(2,:)-(mean(reverse_dura_strain(taps-1:taps+1,:),"omitnan")))';
    for_dura67 = [];
    for_dura67 = (mean(forward_dura_strain(7:8,:),"omitnan")-forward_dura_strain(2,:))';
    strain_label = [];
    strain_label = zeros(width(reverse_speed_strain),1)+strain_num;
    date_label = [];
    date_label = date_collector(date_collector(:,1) == strain_num,3);
    strain_stats_table = table(strain_label,date_label,baseline_for_speed,baseline_rev_speed,baseline_for_dura,baseline_rev_dura,initial_for_speed,initial_rev_speed,initial_for_dura,initial_rev_dura,initial_for_lat,initial_rev_lat,hab_level_speed,final_rev_dura,hab_level_lat,sen_level_speed,final_for_dura,sen_level_lat,sen_level_dura,hab_level_dura,for_dura67);
    stat_levels = [stat_levels; strain_stats_table];
    %stat_levels = [stat_levels; zeros(width(reverse_speed_strain),1)+strain_num date_collector(date_collector(:,1) == strain_num,3) hab_level_speed hab_level_dist final_rev_dura hab_level_lat sen_level_speed sen_level_dist final_for_dura sen_level_lat]; %save date plate was tracked along with mean levels of habituation/sensitization

    %Forward Speed
    if plate_figures == 1
    f_for_speed = figure('Name', sprintf('Forward speed per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery],forward_speed_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 0.25]);
    mean_for_speed(:,strain_num) = mean(forward_speed_strain','omitnan')';
    sem_for_speed(:,strain_num) = (std((forward_speed_strain)','omitnan')/sqrt(width(forward_speed_strain)))';
    errorbar(mean_for_speed(2:taps+spontaneous_recovery+1,strain_num), sem_for_speed(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+spontaneous_recovery+1 taps+spontaneous_recovery+1 0], [mean_for_speed(1,strain_num)-sem_for_speed(1,strain_num) mean_for_speed(1,strain_num)-sem_for_speed(1,strain_num) mean_for_speed(1,strain_num)+sem_for_speed(1,strain_num) mean_for_speed(1,strain_num)+sem_for_speed(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Forward Speed (mm/s)')
    filename = append(legendnames(strain_num),"_forward_speed");
    saveas(f_for_speed,filename,'png');
    hold off;

    %Reverse Speed
    f_rev_speed = figure('Name', sprintf('Reverse speed per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery],reverse_speed_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 0.4]);
    mean_rev_speed(:,strain_num) = mean(reverse_speed_strain','omitnan')';
    sem_rev_speed(:,strain_num) = (std((reverse_speed_strain)','omitnan')/sqrt(width(reverse_speed_strain)))';
    errorbar(mean_rev_speed(2:taps+spontaneous_recovery+1,strain_num), sem_rev_speed(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+spontaneous_recovery+1 taps+spontaneous_recovery+1 0], [mean_rev_speed(1,strain_num)-sem_rev_speed(1,strain_num) mean_rev_speed(1,strain_num)-sem_rev_speed(1,strain_num) mean_rev_speed(1,strain_num)+sem_rev_speed(1,strain_num) mean_rev_speed(1,strain_num)+sem_rev_speed(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Reverse Speed (mm/s)')
    filename = append(legendnames(strain_num),"_reverse_speed");
    saveas(f_rev_speed,filename,'png');
    hold off;

    %Forward Distance
    f_for_dist = figure('Name', sprintf('Forward distance per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery],forward_dist_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 1.25]);
    mean_for_dist(:,strain_num) = mean(forward_dist_strain','omitnan')';
    sem_for_dist(:,strain_num) = (std((forward_dist_strain)','omitnan')/sqrt(width(forward_dist_strain)))';
    errorbar(mean_for_dist(2:taps+spontaneous_recovery+1,strain_num), sem_for_dist(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+spontaneous_recovery+1 taps+spontaneous_recovery+1 0], [mean_for_dist(1,strain_num)-sem_for_dist(1,strain_num) mean_for_dist(1,strain_num)-sem_for_dist(1,strain_num) mean_for_dist(1,strain_num)+sem_for_dist(1,strain_num) mean_for_dist(1,strain_num)+sem_for_dist(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Forward Distance (mm)')
    filename = append(legendnames(strain_num),"_forward_dist");
    saveas(f_for_dist,filename,'png');
    hold off;

    %Reverse Distance
    f_rev_dist = figure('Name', sprintf('Reverse distance per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery],reverse_dist_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 1.25]);
    mean_rev_dist(:,strain_num) = mean(reverse_dist_strain','omitnan')';
    sem_rev_dist(:,strain_num) = (std((reverse_dist_strain)','omitnan')/sqrt(width(reverse_dist_strain)))';
    errorbar(mean_rev_dist(2:taps+spontaneous_recovery+1,strain_num), sem_rev_dist(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+spontaneous_recovery+1 taps+spontaneous_recovery+1 0], [mean_rev_dist(1,strain_num)-sem_rev_dist(1,strain_num) mean_rev_dist(1,strain_num)-sem_rev_dist(1,strain_num) mean_rev_dist(1,strain_num)+sem_rev_dist(1,strain_num) mean_rev_dist(1,strain_num)+sem_rev_dist(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Reverse Distance (mm)')
    filename = append(legendnames(strain_num),"_reverse_dist");
    saveas(f_rev_dist,filename,'png');
    hold off;

    %Forward Displacement
    f_for_disp = figure('Name', sprintf('Forward displacement per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery],forward_disp_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 1.25]);
    mean_for_disp(:,strain_num) = mean(forward_disp_strain','omitnan')';
    sem_for_disp(:,strain_num) = (std((forward_disp_strain)','omitnan')/sqrt(width(forward_disp_strain)))';
    errorbar(mean_for_disp(2:taps+spontaneous_recovery+1,strain_num), sem_for_disp(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+spontaneous_recovery+1 taps+spontaneous_recovery+1 0], [mean_for_disp(1,strain_num)-sem_for_disp(1,strain_num) mean_for_disp(1,strain_num)-sem_for_disp(1,strain_num) mean_for_disp(1,strain_num)+sem_for_disp(1,strain_num) mean_for_disp(1,strain_num)+sem_for_disp(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Forward Displacement (mm)')
    filename = append(legendnames(strain_num),"_forward_disp");
    saveas(f_for_disp,filename,'png');
    hold off;

    %Reverse Displacement
    f_rev_disp = figure('Name', sprintf('Reverse displacement per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery],reverse_disp_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 1.25]);
    mean_rev_disp(:,strain_num) = mean(reverse_disp_strain','omitnan')';
    sem_rev_disp(:,strain_num) = (std((reverse_disp_strain)','omitnan')/sqrt(width(reverse_disp_strain)))';
    errorbar(mean_rev_disp(2:taps+spontaneous_recovery+1,strain_num), sem_rev_disp(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+spontaneous_recovery+1 taps+spontaneous_recovery+1 0], [mean_rev_disp(1,strain_num)-sem_rev_disp(1,strain_num) mean_rev_disp(1,strain_num)-sem_rev_disp(1,strain_num) mean_rev_disp(1,strain_num)+sem_rev_disp(1,strain_num) mean_rev_disp(1,strain_num)+sem_rev_disp(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Reverse Displacement (mm)')
    filename = append(legendnames(strain_num),"_reverse_disp");
    saveas(f_rev_disp,filename,'png');
    hold off;
    
    %Forward Duration
    f_for_dura = figure('Name', sprintf('Forward duration per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',forward_dura_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 6]);
    mean_for_dura(:,strain_num) = mean(forward_dura_strain','omitnan')';
    sem_for_dura(:,strain_num) = (std((forward_dura_strain)','omitnan')/sqrt(width(forward_dura_strain)))';
    errorbar(mean_for_dura(2:taps+spontaneous_recovery+1,strain_num), sem_for_dura(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+spontaneous_recovery+1 taps+spontaneous_recovery+1 0], [mean_for_dura(1,strain_num)-sem_for_dura(1,strain_num) mean_for_dura(1,strain_num)-sem_for_dura(1,strain_num) mean_for_dura(1,strain_num)+sem_for_dura(1,strain_num) mean_for_dura(1,strain_num)+sem_for_dura(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Forward Duration (s)')
    filename = append(legendnames(strain_num),"_forward_dura");
    saveas(f_for_dura,filename,'png');
    hold off;

    %Reverse Duration
    f_rev_dura = figure('Name', sprintf('Reverse duration per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',reverse_dura_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 6]);
    mean_rev_dura(:,strain_num) = mean(reverse_dura_strain','omitnan')';
    sem_rev_dura(:,strain_num) = (std((reverse_dura_strain)','omitnan')/sqrt(width(reverse_dura_strain)))';
    errorbar(mean_rev_dura(2:taps+spontaneous_recovery+1,strain_num), sem_rev_dura(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    patch([0 taps+spontaneous_recovery+1 taps+spontaneous_recovery+1 0], [mean_rev_dura(1,strain_num)-sem_rev_dura(1,strain_num) mean_rev_dura(1,strain_num)-sem_rev_dura(1,strain_num) mean_rev_dura(1,strain_num)+sem_rev_dura(1,strain_num) mean_rev_dura(1,strain_num)+sem_rev_dura(1,strain_num)],'k','EdgeColor','none','FaceAlpha',0.2);%mark baseline
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Reverse Duration (s)')
    filename = append(legendnames(strain_num),"_reverse_dura");
    saveas(f_rev_dura,filename,'png');
    hold off;

    %Reverse Latency
    f_rev_latency = figure('Name', sprintf('Reverse Latency per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',reverse_latency_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 3]);
    mean_rev_latency(:,strain_num) = mean(reverse_latency_strain','omitnan')';
    sem_rev_latency(:,strain_num) = (std((reverse_latency_strain)','omitnan')/sqrt(width(reverse_latency_strain)))';
    errorbar(mean_rev_latency(2:taps+spontaneous_recovery+1,strain_num), sem_rev_latency(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Reverse Latency (s)')
    filename = append(legendnames(strain_num),"_reverse_latency");
    saveas(f_rev_latency,filename,'png');
    hold off;

    %Forward Latency
    f_for_latency = figure('Name', sprintf('Forward Latency per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',forward_latency_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 6]);
    mean_for_latency(:,strain_num) = mean(forward_latency_strain','omitnan')';
    sem_for_latency(:,strain_num) = (std((forward_latency_strain)','omitnan')/sqrt(width(forward_latency_strain)))';
    errorbar(mean_for_latency(2:taps+spontaneous_recovery+1,strain_num), sem_for_latency(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Forward Latency (s)')
    filename = append(legendnames(strain_num),"_forward_latency");
    saveas(f_for_latency,filename,'png');
    hold off;

    %Reverse Prob
    f_rev_prob = figure('Name', sprintf('Reverse Proportion per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',reverse_prob_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 1]);
    mean_rev_prob(:,strain_num) = mean(reverse_prob_strain','omitnan')';
    sem_rev_prob(:,strain_num) = (std((reverse_prob_strain)','omitnan')/sqrt(width(reverse_prob_strain)))';
    errorbar(mean_rev_prob(2:taps+spontaneous_recovery+1,strain_num), sem_rev_prob(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Proportion')
    filename = append(legendnames(strain_num),"_reverse_probability");
    saveas(f_rev_prob,filename,'png');
    hold off;

    %Forward Prob
    f_for_prob = figure('Name', sprintf('Forward Proportion per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',forward_prob_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 1]);
    mean_for_prob(:,strain_num) = mean(forward_prob_strain','omitnan')';
    sem_for_prob(:,strain_num) = (std((forward_prob_strain)','omitnan')/sqrt(width(forward_prob_strain)))';
    errorbar(mean_for_prob(2:taps+spontaneous_recovery+1,strain_num), sem_for_prob(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Proportion')
    filename = append(legendnames(strain_num),"_forward_probability");
    saveas(f_for_prob,filename,'png');
    hold off;

    %Reverse Rate
    f_rev_rate = figure('Name', sprintf('Reverse Rate per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',reverse_rate_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 3]);
    mean_rev_rate(:,strain_num) = mean(reverse_rate_strain','omitnan')';
    sem_rev_rate(:,strain_num) = (std((reverse_rate_strain)','omitnan')/sqrt(width(reverse_rate_strain)))';
    errorbar(mean_rev_rate(2:taps+spontaneous_recovery+1,strain_num), sem_rev_rate(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Rate')
    filename = append(legendnames(strain_num),"_reverse_rate");
    saveas(f_rev_rate,filename,'png');
    hold off;

    %Forward Rate
    f_for_rate = figure('Name', sprintf('Forward Rate per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',forward_rate_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 5]);
    mean_for_rate(:,strain_num) = mean(forward_rate_strain','omitnan')';
    sem_for_rate(:,strain_num) = (std((forward_rate_strain)','omitnan')/sqrt(width(forward_rate_strain)))';
    errorbar(mean_for_rate(2:taps+spontaneous_recovery+1,strain_num), sem_for_rate(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Rate')
    filename = append(legendnames(strain_num),"_forward_rate");
    saveas(f_for_rate,filename,'png');
    hold off;

    %Pause Duration
    f_pause_duration = figure('Name', sprintf('Pause Duration per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',pause_dura_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 1.5]);
    mean_pause_dura(:,strain_num) = mean(pause_dura_strain','omitnan')';
    sem_pause_dura(:,strain_num) = (std((pause_dura_strain)','omitnan')/sqrt(width(pause_dura_strain)))';
    errorbar(mean_pause_dura(2:taps+spontaneous_recovery+1,strain_num), sem_pause_dura(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Pause Duration (s)')
    filename = append(legendnames(strain_num),"_pause_duration");
    saveas(f_pause_duration,filename,'png');
    hold off;

    %Pause Latency
    f_pause_latency = figure('Name', sprintf('Pause Latency per plate for %s', legendnames(strain_num)));
    for plate_number = 1:unique(strain_data(end,2))
        plot([0:1:taps+spontaneous_recovery]',pause_latency_strain(:,plate_number));
        box on;
        hold on;
    end
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 6]);
    mean_pause_latency(:,strain_num) = mean(pause_latency_strain','omitnan')';
    sem_pause_latency(:,strain_num) = (std((pause_latency_strain)','omitnan')/sqrt(width(pause_latency_strain)))';
    errorbar(mean_pause_latency(2:taps+spontaneous_recovery+1,strain_num), sem_pause_latency(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
    fontsize(scale=1.5);
    title(legendnames(strain_num))
    xlabel('stimulus number')
    ylabel('Pause Latency (s)')
    filename = append(legendnames(strain_num),"_pause_latency");
    saveas(f_pause_latency,filename,'png');
    hold off;
    end

end

close all

%% graphs
if separate_graphs == 1
% Plotting forward and reverse of the same strain on the same graph

for strain_num = 1:strains
    speed = figure('Name', sprintf('Forward and Reverse Speed for %s', legendnames(strain_num)));box on;
    xlabel('stimulus number')
    hold on;
    ylabel('Speed (mm/s)')    
    errorbar(mean_for_speed(2:taps+spontaneous_recovery+1,strain_num), sem_for_speed(2:taps+spontaneous_recovery+1,strain_num), 'r', 'Linewidth', 1.5);
    errorbar(mean_rev_speed(2:taps+spontaneous_recovery+1,strain_num), sem_rev_speed(2:taps+spontaneous_recovery+1,strain_num), 'b', 'Linewidth', 1.5);
    legend(["Forward", "Reverse"],"Location","southeast")
    fontsize(scale=1.5);
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 0.4 ]);
    title(legendnames(strain_num));
    filename = append(legendnames(strain_num), "_for_rev_speed");
    saveas(speed,filename,'png');

    dist = figure('Name', sprintf('Forward and Reverse Distance for %s', legendnames(strain_num)));box on;
    xlabel('stimulus number')
    hold on;
    ylabel('Distance (mm)')    
    errorbar(mean_for_dist(2:taps+spontaneous_recovery+1,strain_num), sem_for_dist(2:taps+spontaneous_recovery+1,strain_num), 'r', 'Linewidth', 1.5);
    errorbar(mean_rev_dist(2:taps+spontaneous_recovery+1,strain_num), sem_rev_dist(2:taps+spontaneous_recovery+1,strain_num), 'b', 'Linewidth', 1.5);
    legend(["Forward", "Reverse"],"Location","southeast")
    fontsize(scale=1.5);
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 2]);
    title(legendnames(strain_num));
    filename = append(legendnames(strain_num), "_for_rev_distance");
    saveas(dist,filename,'png');

    dura = figure('Name', sprintf('Forward and Reverse Duration for %s', legendnames(strain_num)));box on;
    xlabel('stimulus number')
    hold on;
    ylabel('Duration (s)')    
    errorbar(mean_for_dura(2:taps+spontaneous_recovery+1,strain_num), sem_for_dura(2:taps+spontaneous_recovery+1,strain_num), 'r', 'Linewidth', 1.5);
    errorbar(mean_rev_dura(2:taps+spontaneous_recovery+1,strain_num), sem_rev_dura(2:taps+spontaneous_recovery+1,strain_num), 'b', 'Linewidth', 1.5);
    legend(["Forward", "Reverse"],"Location","southeast")
    fontsize(scale=1.5);
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 7]);
    title(legendnames(strain_num));
    filename = append(legendnames(strain_num), "_for_rev_duration");
    saveas(dura,filename,'png');

    latency = figure('Name', sprintf('Forward and Reverse Latency for %s', legendnames(strain_num)));box on;
    xlabel('stimulus number')
    hold on;
    ylabel('Latency (s)')    
    errorbar(mean_for_latency(2:taps+spontaneous_recovery+1,strain_num), sem_for_latency(2:taps+spontaneous_recovery+1,strain_num), 'r', 'Linewidth', 1.5);
    errorbar(mean_rev_latency(2:taps+spontaneous_recovery+1,strain_num), sem_rev_latency(2:taps+spontaneous_recovery+1,strain_num), 'b', 'Linewidth', 1.5);
    legend(["Forward", "Reverse"],"Location","northeast")
    fontsize(scale=1.5);
    xlim([0 taps+spontaneous_recovery+1]);
    ylim([0 6]);
    title(legendnames(strain_num));
    filename = append(legendnames(strain_num), "_for_rev_latency");
    saveas(latency,filename,'png');
end

% Plotting different Strain on the same graph
for_speed = figure(Name='Forward Speed per strain');box on;
xlabel('stimulus number')
ylabel('Forward Speed (mm/s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_speed(2:taps+spontaneous_recovery+1,strain_num), sem_for_speed(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 1])
filename = ("forward_speed");
saveas(for_speed,filename,'png');

rev_speed = figure(Name='Reverse Speed per strain');box on;
xlabel('stimulus number')
ylabel('Reverse Speed (mm/s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_speed(2:taps+spontaneous_recovery+1,strain_num), sem_rev_speed(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 0.4])
filename = ("reverse_speed");
saveas(rev_speed,filename,'png');

for_dist = figure(Name='Forward Distance per strain');box on;
xlabel('stimulus number')
ylabel('Forward Distance (mm)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_dist(2:taps+spontaneous_recovery+1,strain_num), sem_for_dist(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 2])
filename = ("forward_distance");
saveas(for_dist,filename,'png');

rev_dist = figure(Name='Reverse Distance per strain');box on;
xlabel('stimulus number')
ylabel('Reverse Distance (mm)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_dist(2:taps+spontaneous_recovery+1,strain_num), sem_rev_dist(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 0.6])
filename = ("reverse_distance");
saveas(rev_dist,filename,'png');

for_dura = figure(Name='Forward Duration per strain');box on;
xlabel('stimulus number')
ylabel('Forward Duration (s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_dura(2:taps+spontaneous_recovery+1,strain_num), sem_for_dura(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 7])
filename = ("forward_duration");
saveas(for_dura,filename,'png');

rev_dura = figure(Name='Reverse Duration per strain');box on;
xlabel('stimulus number')
ylabel('Reverse Duration (s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_dura(2:taps+spontaneous_recovery+1,strain_num), sem_rev_dura(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 3])
filename = ("reverse_duration");
saveas(rev_dura,filename,'png');

for_latency = figure(Name='Forward Latency per strain');box on;
xlabel('stimulus number')
ylabel('Forward Latency (s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_latency(2:taps+spontaneous_recovery+1,strain_num), sem_for_latency(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 7])
filename = ("forward_latency");
saveas(for_latency,filename,'png');

rev_latency = figure(Name='Reverse Latency per strain');box on;
xlabel('stimulus number')
ylabel('Reverse Latency (s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_latency(2:taps+spontaneous_recovery+1,strain_num), sem_rev_latency(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 3])
filename = ("reverse_latency");
saveas(rev_latency,filename,'png');

rev_prob = figure(Name='Forward Proportion per strain');box on;
xlabel('stimulus number')
ylabel('Proportion')
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_prob(2:taps+spontaneous_recovery+1,strain_num), sem_rev_prob(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 1])
filename = ("reverse_prob");
saveas(rev_prob,filename,'png');

for_prob = figure(Name='Reverse Proportion per strain');box on;
xlabel('stimulus number')
ylabel('Proportion')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_prob(2:taps+spontaneous_recovery+1,strain_num), sem_for_prob(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 1])
filename = ("forward_prob");
saveas(for_prob,filename,'png');

rev_rate = figure(Name='Reverse Rate per strain');box on;
xlabel('stimulus number')
ylabel('Rate')
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_rate(2:taps+spontaneous_recovery+1,strain_num), sem_rev_rate(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 5])
filename = ("reverse_rate");
saveas(rev_prob,filename,'png');

for_rate = figure(Name='Forward Rate per strain');box on;
xlabel('stimulus number')
ylabel('Rate')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_rate(2:taps+spontaneous_recovery+1,strain_num), sem_for_rate(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 5])
filename = ("forward_rate");
saveas(for_prob,filename,'png');

pause_duration = figure(Name='Pause Duration per strain');box on;
xlabel('stimulus number')
ylabel('Pause Duration (s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_pause_dura(2:taps+spontaneous_recovery+1,strain_num), sem_pause_dura(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","northeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 1.5])
filename = ("pause_duration");
saveas(pause_duration,filename,'png');

pause_latency = figure(Name='Pause Latency per strain');box on;
xlabel('stimulus number')
ylabel('Pause Latency (s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_pause_latency(2:taps+spontaneous_recovery+1,strain_num), sem_pause_latency(2:taps+spontaneous_recovery+1,strain_num), 'color', col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend(legendnames(1:strains),"Location","southeast")
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 5])
filename = ("pause_latency");
saveas(pause_latency,filename,'png');
end

%% for rev of different strains on the same graph
speed = figure(Name='Speed of each strain',Units='inches',Position=[0 0 7 8]);box on;
xlabel('stimulus number')
ylabel('Speed (mm/s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_speed(2:taps+spontaneous_recovery+1,strain_num), sem_for_speed(2:taps+spontaneous_recovery+1,strain_num), 'color', for_col{strain_num}, 'Linewidth', 1.5);
end
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_speed(2:taps+spontaneous_recovery+1,strain_num), sem_rev_speed(2:taps+spontaneous_recovery+1,strain_num), 'color', rev_col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend([append(legendnames(1:strains), " forward"),append(legendnames(1:strains), " reverse")],"Location","southoutside",'NumColumns', 2)
lgd.NumColumns = 2;
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 0.4])
filename = ("for_rev_speed");
saveas(speed,filename,'png');

dura = figure(Name='Duration of each strain',Units='inches',Position=[0 0 7 8]);box on;
xlabel('stimulus number')
ylabel('Duration (s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_dura(2:taps+spontaneous_recovery+1,strain_num), sem_for_dura(2:taps+spontaneous_recovery+1,strain_num), 'color', for_col{strain_num}, 'Linewidth', 1.5);
end
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_dura(2:taps+spontaneous_recovery+1,strain_num), sem_rev_dura(2:taps+spontaneous_recovery+1,strain_num), 'color', rev_col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend([append(legendnames(1:strains), " forward"),append(legendnames(1:strains), " reverse")],"Location","southoutside",'NumColumns', 2)
lgd.NumColumns = 2;
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 6.5])
filename = ("for_rev_duration");
saveas(dura,filename,'png');

prob = figure(Name='Proportion of each strain',Units='inches',Position=[0 0 7 8]);box on;
xlabel('stimulus number')
ylabel('Proportion (s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_prob(2:taps+spontaneous_recovery+1,strain_num), sem_for_prob(2:taps+spontaneous_recovery+1,strain_num), 'color', for_col{strain_num}, 'Linewidth', 1.5);
end
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_prob(2:taps+spontaneous_recovery+1,strain_num), sem_rev_prob(2:taps+spontaneous_recovery+1,strain_num), 'color', rev_col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend([append(legendnames(1:strains), " forward"),append(legendnames(1:strains), " reverse")],"Location","southoutside",'NumColumns', 2)
lgd.NumColumns = 2;
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 1])
filename = ("for_rev_probability");
saveas(prob,filename,'png');

rate = figure(Name='Rate of each strain',Units='inches',Position=[0 0 7 8]);box on;
xlabel('stimulus number')
ylabel('Rate (movement/s)')
for strain_num = 1:strains
    hold on;
    errorbar(mean_for_rate(2:taps+spontaneous_recovery+1,strain_num), sem_for_rate(2:taps+spontaneous_recovery+1,strain_num), 'color', for_col{strain_num}, 'Linewidth', 1.5);
end
for strain_num = 1:strains
    hold on;
    errorbar(mean_rev_rate(2:taps+spontaneous_recovery+1,strain_num), sem_rev_rate(2:taps+spontaneous_recovery+1,strain_num), 'color', rev_col{strain_num}, 'Linewidth', 1.5);
end
hold on;
legend([append(legendnames(1:strains), " forward"),append(legendnames(1:strains), " reverse")],"Location","southoutside",'NumColumns', 2)
lgd.NumColumns = 2;
fontsize(scale=1.5);
xlim([0 taps+spontaneous_recovery+1]);
ylim([0 4])
filename = ("for_rev_rate");
saveas(rate,filename,'png');

%% stats figures
%stat_levels = strain num, plate_id, hab_level_speed, hab_level_dist, final_rev_dura, hab_level_lat, sen_level_speed, sen_level_dist, final_for_dura, sen_level_lat
if stat > 0
shapes = ["o", "square","diamond","^",">","<","v"]
%all duration currently
%baseline for and rev
corr_dura_base_for_rev = figure(Name='Baseline Foward Duration to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.baseline_for_dura, strain_filter.baseline_rev_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Duration: Baseline Backward Duration by Forward Duration");
xlabel("Duration Backward");
ylabel("Duration Forward");
[rho,pval] = corr(stat_levels.baseline_for_dura,stat_levels.baseline_rev_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.baseline_for_dura,stat_levels.baseline_rev_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_base_for_rev");
saveas(corr_dura_base_for_rev,filename,'png');

%initial for and rev
corr_dura_initial_for_rev = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.initial_for_dura, strain_filter.initial_rev_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","northwest");
title("Duration: Initial Backward Duration by Initial Duration");
xlabel("Initial Backward");
ylabel("Initial Forward");
[rho,pval] = corr(stat_levels.initial_for_dura,stat_levels.initial_rev_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.initial_for_dura,stat_levels.initial_rev_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_initial_for_rev");
saveas(corr_dura_initial_for_rev,filename,'png');

%sensitization to habituation
corr_dura_final = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.final_rev_dura, strain_filter.final_for_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Duration: Final Backward Level by Final Forward Level");
xlabel("Duration Final Backward Level");
ylabel("Duration Final Forward Level");
[rho,pval] = corr(stat_levels.final_rev_dura,stat_levels.final_for_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.final_rev_dura,stat_levels.final_for_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_sen_hab");
saveas(corr_dura_final,filename,'png');

%sensitization to habituation change
corr_dura_sen_hab = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.hab_level_dura, strain_filter.sen_level_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
[rho,pval] = corr(stat_levels.hab_level_dura,stat_levels.sen_level_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.hab_level_dura,stat_levels.sen_level_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.4, max(ylim)*0.95,text1)
text(max(xlim)*0.4, max(ylim)*0.9,text2)
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Habituation Level by Sensitization Level");
xlabel("Duration Habituation Level (s)");
ylabel("Duration Sensitization Level (s)");
filename = ("corr_dura_sen_hab");
saveas(corr_dura_sen_hab,filename,'png');

%habituation to baseline backward
corr_dura_hab_base_rev = figure(Name='Habituaiton to Baseline',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.hab_level_dura, strain_filter.baseline_rev_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
[rho,pval] = corr(stat_levels.hab_level_dura,stat_levels.baseline_rev_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.hab_level_dura,stat_levels.baseline_rev_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
NE = [max(xlim) max(ylim)]-[diff(xlim) diff(ylim)]*0.05;
text(max(xlim)*0.4, max(ylim)*0.95,text1)
text(max(xlim)*0.4, max(ylim)*0.9,text2)
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Habituation Level by Baseline Backward Duration");
xlabel("Duration Habituation Level (s)");
ylabel("Baseline Backward Duration (s)");
filename = ("corr_dura_hab_base_rev");
saveas(corr_dura_hab_base_rev,filename,'png');

%sensitization to baseline forward
corr_dura_sen_base_for = figure(Name='Sensitization to Baseline',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.sen_level_dura, strain_filter.baseline_for_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
[rho,pval] = corr(stat_levels.sen_level_dura,stat_levels.baseline_for_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.sen_level_dura,stat_levels.baseline_for_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.4, max(ylim)*0.95,text1)
text(max(xlim)*0.4, max(ylim)*0.9,text2)
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Sensitization Level by Baseline Forward Duration");
xlabel("Duration Sensitization Level (s)");
ylabel("Baseline Forward Duration (s)");
filename = ("corr_dura_sen_base_for");
saveas(corr_dura_sen_base_for,filename,'png');

%Forward Baseline to final
corr_dura_base_final_for = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.baseline_for_dura, strain_filter.final_for_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Duration: Baseline Forward by Sensitization Level");
xlabel("Baseline Forward Duration");
ylabel("Final Forward Level");
[rho,pval] = corr(stat_levels.baseline_for_dura,stat_levels.final_for_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.baseline_for_dura,stat_levels.final_for_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_base_final_for");
saveas(corr_dura_base_final_for,filename,'png');

%Initial duration to final
corr_dura_initial_final_for = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.initial_for_dura, strain_filter.final_for_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Duration: Initial Forward by Final Forward");
xlabel("Initial Forward Duration");
ylabel("Final Forward Duration");
[rho,pval] = corr(stat_levels.initial_for_dura,stat_levels.final_for_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.initial_for_dura,stat_levels.final_for_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_initial_final_for");
saveas(corr_dura_initial_final_for,filename,'png');

%Reverse Baseline to final
corr_dura_base_final_rev = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.baseline_rev_dura, strain_filter.final_rev_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","northwest");
title("Duration: Baseline Backward by Final Backward Duration");
xlabel("Baseline Backward Duration");
ylabel("Final Backward Duration");
[rho,pval] = corr(stat_levels.baseline_rev_dura,stat_levels.final_rev_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.baseline_rev_dura,stat_levels.final_rev_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_base_final_rev");
saveas(corr_dura_base_final_rev,filename,'png');

%Initial forward to sensitization
corr_dura_inital_for_sen = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.initial_for_dura,strain_filter.sen_level_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Duration: Initial forward Duration by Sensitization");
xlabel("Initial Forward Duration (s)");
ylabel("Sensitization Level (s)");
[rho,pval] = corr(stat_levels.initial_for_dura,stat_levels.sen_level_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.initial_for_dura,stat_levels.sen_level_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_inital_for_sen");
saveas(corr_dura_inital_for_sen,filename,'png');

%Reverse initial to hbaituion
corr_dura_inital_rev_hab = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.initial_rev_dura,strain_filter.hab_level_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Duration: Initial Backward Duration by Habituation");
xlabel("Initial Backward Duration (s)");
ylabel("Habituation Level (s)");
[rho,pval] = corr(stat_levels.initial_rev_dura,stat_levels.hab_level_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.initial_rev_dura,stat_levels.hab_level_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_inital_rev_hab");
saveas(corr_dura_inital_rev_hab,filename,'png');

%initial backward to final
corr_dura_initial_final_rev = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.initial_rev_dura, strain_filter.final_rev_dura,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Duration: Initial Backward Duration by Final Backward Duration");
xlabel("Initial Backward Duration");
ylabel("Final Backward Duration");
[rho,pval] = corr(stat_levels.initial_rev_dura,stat_levels.final_rev_dura,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.initial_rev_dura,stat_levels.final_rev_dura,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_initial_final_rev");
saveas(corr_dura_initial_final_rev,filename,'png');

%sensitization level to 67 peak
corr_dura_sen_67_peak = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.sen_level_dura, strain_filter.for_dura67,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Duration: Sensitization Level by Sensitization Peak");
xlabel("Sensitization Level");
ylabel("Sensitization Peak Level");
[rho,pval] = corr(stat_levels.sen_level_dura,stat_levels.for_dura67,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.sen_level_dura,stat_levels.for_dura67,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_sen_67_peak");
saveas(corr_dura_sen_67_peak,filename,'png');

%inital forward duration to 67 peak
corr_dura_initial_for_67_peak = figure(Name='Habituaiton to Sensitization',Units='inches',Position=[1 0 7 8]);box on;
for strain_num = 1:strains
    strain_filter = stat_levels(stat_levels.strain_label == strain_num,:);%filter for strain
    scatter(strain_filter.initial_for_dura, strain_filter.for_dura67,MarkerFaceColor=col{strain_num},MarkerEdgeColor="none",Marker=shapes{strain_num});
    hold on;
end
legend(legendnames(1:strains),"Location","southoutside",'NumColumns', 4)
title("Duration: Initial forward duration by Sensitization Peak");
xlabel("Initial Forward Duration (s)");
ylabel("Sensitization Peak Level (s)");
[rho,pval] = corr(stat_levels.initial_for_dura,stat_levels.for_dura67,"Type","Pearson",Rows="pairwise")
text1 = append("Pearson's r = ",string(rho),", p = ",string(pval));
[rho,pval] = corr(stat_levels.initial_for_dura,stat_levels.for_dura67,"Type","Spearman",Rows="pairwise")
text2 = append("Spearman's r = ",string(rho),", p = ",string(pval));
text(max(xlim)*0.6, max(ylim)*0.95,text1)
text(max(xlim)*0.6, max(ylim)*0.9,text2)
filename = ("corr_dura_initial_for_67_peak");
saveas(corr_dura_initial_for_67_peak,filename,'png');

end

%% t tests
%locate which strain number N2 is and extract a table of just N2
if stat == 1 %for independent t-tests
N2_position = 0;
for cell = 1:width(legendnames)
    N2_position = N2_position +1;
    if legendnames(1,cell) == "N2"
        break
    end
end

N2_table = [];
N2_table = stat_levels(stat_levels.strain_label == N2_position,:);

mutant_p = [];
mean_diff = [1 0 0];

for strain = 1:strains
    if strain == N2_position %skip N2 test
        continue %go onto the next strain
    end
    strain_table = [];
    strain_table = stat_levels(stat_levels.strain_label == strain,:);%filter for strain
    strain_table1 = stat_levels(stat_levels.strain_label == 5,:);
    strain_table2 = stat_levels(stat_levels.strain_label == 6,:);
    exp_dates = [];
    exp_dates = unique(strain_table(:,2));
    exp_N2 = [];
    for exp = 1:height(exp_dates)
        date_filter = [];
        date_filter = N2_table.date_label == table2array(exp_dates(exp,1));%filter for date
        exp_N2 = [exp_N2; N2_table(date_filter,:)];%data of N2 tracked on the same day as the mutant
    end
    %look for significant differences ((3)hab_level_speed hab_level_dist final_rev_dura hab_level_lat sen_level_speed sen_level_dist final_for_dura sen_level_lat)
    if dura_stats == 1
        [~,base_for_p,~,stats] = ttest2(exp_N2.baseline_for_dura,strain_table.baseline_for_dura);%t test for duration forward baseline
        [~,base_rev_p,~,stats] = ttest2(exp_N2.baseline_rev_dura,strain_table.baseline_rev_dura);%t test for duration backward baseline
        [~,initial_for_p,~,stats] = ttest2(exp_N2.initial_for_dura,strain_table.initial_for_dura);%t test for initial forward duration
        [~,initial_rev_p,~,stats] = ttest2(exp_N2.initial_rev_dura,strain_table.initial_rev_dura);%t test for initial backward duration
        [~,final_rev_p,~,stats] = ttest2(exp_N2.final_rev_dura,strain_table.final_rev_dura);%t test for duration backward final
        [~,final_for_p,~,stats] = ttest2(exp_N2.final_for_dura,strain_table.final_for_dura);%t test for duration forward final
        [~,hab_p,~,stats] = ttest2(exp_N2.hab_level_dura,strain_table.hab_level_dura);%t test for duration habituation (overall change)
        [~,sen_p,~,stats] = ttest2(exp_N2.sen_level_dura,strain_table.sen_level_dura);%t test for duration sensitization (overall change)
        [~,peak_p,~,stats] = ttest2(exp_N2.for_dura67,strain_table.for_dura67);%t test for duration sensitization (overall change)
        strain_p = [];
        strain_p = table(base_for_p,base_rev_p,initial_for_p,initial_rev_p,final_rev_p,final_for_p,hab_p,sen_p,peak_p);%marking strain number, type of level, p value
        mutant_p = [mutant_p; table(strain) strain_p];
        mean_diff = [mean_diff; strain mean(strain_table.final_rev_dura,"omitnan")-mean(exp_N2.final_rev_dura,"omitnan") mean(strain_table.final_for_dura,"omitnan")-mean(exp_N2.final_for_dura,"omitnan")]; %store mutant-wildtype habituation and sensitization with each row being strain
    end
end

if strains > 2
%baseline forward
[FDR,Q] = mafdr(mutant_p.base_for_p);%adjusted p value is q value
ordered_p = [];
[ordered_p, sortOrder] = sort(mutant_p.base_for_p,"ascend");%rank order for p-value
corrected_p = ordered_p + Q; %corrected p value through false discovery rate
corrected_p(corrected_p > 0.05) = 1;%adjust value of nonsignificant p values
mutant_p = mutant_p(sortOrder,:);
mutant_p.base_for_p = corrected_p;

%baseline backward
[FDR,Q] = mafdr(mutant_p.base_rev_p);%adjusted p value is q value
ordered_p = [];
[ordered_p, sortOrder] = sort(mutant_p.base_rev_p,"ascend");%rank order for p-value
corrected_p = ordered_p + Q; %corrected p value through false discovery rate
corrected_p(corrected_p > 0.05) = 1;%adjust value of nonsignificant p values
mutant_p = mutant_p(sortOrder,:);
mutant_p.base_rev_p = corrected_p;

%initial forward
[FDR,Q] = mafdr(mutant_p.initial_for_p);%adjusted p value is q value
ordered_p = [];
[ordered_p, sortOrder] = sort(mutant_p.initial_for_p,"ascend");%rank order for p-value
corrected_p = ordered_p + Q; %corrected p value through false discovery rate
corrected_p(corrected_p > 0.05) = 1;%adjust value of nonsignificant p values
mutant_p = mutant_p(sortOrder,:);
mutant_p.initial_for_p = corrected_p;

%initial backward
[FDR,Q] = mafdr(mutant_p.initial_rev_p);%adjusted p value is q value
ordered_p = [];
[ordered_p, sortOrder] = sort(mutant_p.initial_rev_p,"ascend");%rank order for p-value
corrected_p = ordered_p + Q; %corrected p value through false discovery rate
corrected_p(corrected_p > 0.05) = 1;%adjust value of nonsignificant p values
mutant_p = mutant_p(sortOrder,:);
mutant_p.initial_rev_p = corrected_p;

%FInal
[FDR,Q] = mafdr(mutant_p.final_rev_p);%adjusted p value is q value
ordered_p = [];
[ordered_p, sortOrder] = sort(mutant_p.final_rev_p,"ascend");%rank order for p-value
corrected_p = ordered_p + Q; %corrected p value through false discovery rate
corrected_p(corrected_p > 0.05) = 1;%adjust value of nonsignificant p values
mutant_p = mutant_p(sortOrder,:);
mutant_p.final_rev_p = corrected_p;

%Final
[FDR,Q] = mafdr(mutant_p.final_for_p);%adjusted p value is q value
ordered_p = [];
[ordered_p, sortOrder] = sort(mutant_p.final_for_p,"ascend");%rank order for p-value
corrected_p = ordered_p + Q; %corrected p value through false discovery rate
corrected_p(corrected_p > 0.05) = 1;%adjust value of nonsignificant p values
mutant_p = mutant_p(sortOrder,:);
mutant_p.final_for_p = corrected_p;

%habituation
[FDR,Q] = mafdr(mutant_p.hab_p);%adjusted p value is q value
ordered_p = [];
[ordered_p, sortOrder] = sort(mutant_p.hab_p,"ascend");%rank order for p-value
corrected_p = ordered_p + Q; %corrected p value through false discovery rate
corrected_p(corrected_p > 0.05) = 1;%adjust value of nonsignificant p values
mutant_p = mutant_p(sortOrder,:);
mutant_p.hab_p = corrected_p;

%sensitization
[FDR,Q] = mafdr(mutant_p.sen_p);%adjusted p value is q value
ordered_p = [];
[ordered_p, sortOrder] = sort(mutant_p.sen_p,"ascend");%rank order for p-value
corrected_p = ordered_p + Q; %corrected p value through false discovery rate
corrected_p(corrected_p > 0.05) = 1;%adjust value of nonsignificant p values
mutant_p = mutant_p(sortOrder,:);
mutant_p.sen_p = corrected_p;

%sensitization peak (67)
[FDR,Q] = mafdr(mutant_p.peak_p);%adjusted p value is q value
ordered_p = [];
[ordered_p, sortOrder] = sort(mutant_p.peak_p,"ascend");%rank order for p-value
corrected_p = ordered_p + Q; %corrected p value through false discovery rate
corrected_p(corrected_p > 0.05) = 1;%adjust value of nonsignificant p values
mutant_p = mutant_p(sortOrder,:);
mutant_p.peak_p = corrected_p;
else
    sig_filter = [];
    sig_filter = [0 mutant_p{:,2:10}>0.05];%adjust value of nonsignificant p values
    mutant_p(:,logical(sig_filter)) = table(1);
end

if stat == 2 % for anova and post-hoc dunnet
    mutant_p = [];
    [p,~,stats] = anova1(stat_levels.baseline_for_dura,stat_levels.strain_label,'off');
    [results,m,h,gnames] = multcompare(stats,"CriticalValueType","dunnett",Display = 'off');
    mutant_p = [mutant_p results(:,6)];

    [p,~,stats] = anova1(stat_levels.baseline_rev_dura,stat_levels.strain_label,'off');
    [results,m,h,gnames] = multcompare(stats,"CriticalValueType","dunnett",Display = 'off');
    mutant_p = [mutant_p results(:,6)];

    [p,~,stats] = anova1(stat_levels.initial_for_dura,stat_levels.strain_label,'off');
    [results,m,h,gnames] = multcompare(stats,"CriticalValueType","dunnett",Display = 'off');
    mutant_p = [mutant_p results(:,6)];

    [p,~,stats] = anova1(stat_levels.initial_rev_dura,stat_levels.strain_label,'off');
    [results,m,h,gnames] = multcompare(stats,"CriticalValueType","dunnett",Display = 'off');
    mutant_p = [mutant_p results(:,6)];
    
    [p,~,stats] = anova1(stat_levels.final_for_dura,stat_levels.strain_label,'off');
    [results,m,h,gnames] = multcompare(stats,"CriticalValueType","dunnett",Display = 'off');
    mutant_p = [mutant_p results(:,6)];

    [p,~,stats] = anova1(stat_levels.final_rev_dura,stat_levels.strain_label,'off');
    [results,m,h,gnames] = multcompare(stats,"CriticalValueType","dunnett",Display = 'off');
    mutant_p = [mutant_p results(:,6)];

    [p,~,stats] = anova1(stat_levels.hab_level_dura,stat_levels.strain_label,'off');
    [results,m,h,gnames] = multcompare(stats,"CriticalValueType","dunnett",Display = 'off');
    mutant_p = [mutant_p results(:,6)];

    [p,~,stats] = anova1(stat_levels.sen_level_dura,stat_levels.strain_label,'off');
    [results,m,h,gnames] = multcompare(stats,"CriticalValueType","dunnett",Display = 'off');
    mutant_p = [mutant_p results(:,6)];

    [p,~,stats] = anova1(stat_levels.for_dura67,stat_levels.strain_label,'off');
    [results,m,h,gnames] = multcompare(stats,"CriticalValueType","dunnett",Display = 'off');
    mutant_p = [mutant_p results(:,6)];

    mutant_p(mutant_p>0.05) = 1;
    mutant_p = [results(:,1) mutant_p];

    mutant_p = array2table(mutant_p,"VariableNames", ...
        ["strain","base_for_p","base_rev_p","initial_for_p","initial_rev_p","final_for_p","final_rev_p","hab_p","sen_p","peak_p"]);
end
end

%% bar graphs
if stat > 0
%baseline forward
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean(strain_table.baseline_for_dura,"omitnan") std(strain_table.baseline_for_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.base_for_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_for_base = figure(Name='Baseline Forward Duration',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Baseline Forward Duration");
xlabel("Strains");
ylabel("Baseline Forward Duration (s)");
filename = ("dura_for_base");
saveas(dura_for_base,filename,'png');

%baseline forward
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean(strain_table.baseline_rev_dura,"omitnan") std(strain_table.baseline_rev_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.base_rev_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_rev_base = figure(Name='Baseline Backward Duration',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Baseline Backward Duration");
xlabel("Strains");
ylabel("Baseline Backward Duration (s)");
filename = ("dura_rev_base");
saveas(dura_rev_base,filename,'png');

%Initial Backward
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean(strain_table.initial_rev_dura,"omitnan") std(strain_table.initial_rev_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.initial_rev_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_rev_initial = figure(Name='Initial Backward Duration',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Initial Backward Duration");
xlabel("Strains");
ylabel("Baseline Backward Duration (s)");
filename = ("dura_rev_initial");
saveas(dura_rev_initial,filename,'png');

%Initial Forward
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean(strain_table.initial_for_dura,"omitnan") std(strain_table.initial_for_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.initial_for_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_for_initial = figure(Name='Initial Forward Duration',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Initial Forward Duration");
xlabel("Strains");
ylabel("Initial Forward Duration (s)");
filename = ("dura_for_initial");
saveas(dura_for_initial,filename,'png');

%habituation
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean(strain_table.final_rev_dura,"omitnan") std(strain_table.final_rev_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.final_rev_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_rev_final = figure(Name='Final Reversal Duration"',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Final Backward Duration");
xlabel("Strains");
ylabel("Final Backward Duration (s)");
filename = ("dura_rev_final");
saveas(dura_rev_final,filename,'png');

%final for
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean(strain_table.final_for_dura,"omitnan") std(strain_table.final_for_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.final_for_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_for_final = figure(Name='Final Forward Duration',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Final Forward Duration");
xlabel("Strains");
ylabel("Final Forward Duration (s)");
filename = ("dura_for_final");
saveas(dura_for_final,filename,'png');

%habituation
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean(strain_table.hab_level_dura,"omitnan") std(strain_table.hab_level_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.hab_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_hab = figure(Name='Duration Habituation',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Duration Habituation");
xlabel("Strains");
ylabel("Duration Habituation Level (s)");
filename = ("dura_hab");
saveas(dura_hab,filename,'png');

%sensitization
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean(strain_table.sen_level_dura,"omitnan") std(strain_table.sen_level_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.sen_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_sen = figure(Name='Duration sensitization',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Duration Sensitization");
xlabel("Strains");
ylabel("Duration Sensitization Level (s)");
filename = ("dura_sen");
saveas(dura_sen,filename,'png');

%habituation
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean_diff(mean_diff(:,1)==strain,2) std(strain_table.hab_level_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.hab_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_hab = figure(Name='Duration Habituation',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Duration Habituation");
xlabel("Strains");
ylabel("Duration Habituation Level (s)");
filename = ("dura_hab_better");
saveas(dura_hab,filename,'png');

%sensitization mean diff
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean_diff(mean_diff(:,1)==strain,3) std(strain_table.sen_level_dura,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.sen_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_sen = figure(Name='Duration sensitization',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Duration Sensitization");
xlabel("Strains");
ylabel("Duration Sensitization Level (s)");
filename = ("dura_sen_better");
saveas(dura_sen,filename,'png');

%sensitization peak
bar_table = [];
sig_strains = [];

for strain = 1:strains
    strain_table = stat_levels(stat_levels.strain_label == strain,:);
    bar_table = [bar_table; mean(strain_table.for_dura67,"omitnan") std(strain_table.for_dura67,"omitnan")/sqrt(height(strain_table))];%each row is a strain and the first column is mean and the second sem
    %mark down significant strains
    sig_strains = mutant_p.strain(mutant_p.peak_p == 1,1);
end
[sorted_bar, sortOrder] = sort(bar_table(:,1), 'ascend'); %to sort it so that bar graphs are in ascending order
sortedlegend = legendnames(sortOrder);
sem = bar_table(:,2);
sortedsem = sem(sortOrder);
%set colours so that only the significant ones are orange
barColorMap = zeros(strains,3)+[0.96 0.47 0.16];
%to find which bar should be labeled as significant
for sigs = 1:height(sig_strains)
    for strain = 1:strains
        if sortOrder(strain,1) == sig_strains(sigs,1)
            barColorMap(strain,:) = [0.15 0.55 0.87];
        end
        if sortOrder(strain,1) == N2_position
            barColorMap(strain,:) = [0 0 0];
        end
    end
end
dura_sen_peak = figure(Name='Duration peak sensitization',Units='inches',Position=[1 1 7 7]);box on;
for b = 1 : strains
    % Plot one single bar as a separate bar series.
    handle(b) = bar(sortedlegend(b),sorted_bar(b));
    % Apply the color to this bar series.
    set(handle(b), 'FaceColor', barColorMap(b,:));
    hold on;
end
hold on;
errorbar([1:1:strains],sorted_bar,sortedsem,'LineStyle', 'none','Color', 'k', 'LineWidth', 1);
title("Duration Peak Sensitization");
xlabel("Strains");
ylabel("Duration Peak Sensitization Level (s)");
filename = ("dura_sen_peak");
saveas(dura_sen_peak,filename,'png');
end