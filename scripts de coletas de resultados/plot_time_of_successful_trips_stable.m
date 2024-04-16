clear all, close all, clc;

cd 'C:/Users/Fabíola/Desktop';

numberOfExecutions = 30;
tempoEstavel = 1800;

cd 'Resultados IEEE T-ITS 2023';
% graficos no artigo: execuções 6 e seoetal7
medias = [];
intervalos = [];
cd 'DoNothing poisson12';
[mediaFazerNada, intervalosFazerNada] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
cd '../SeoKimKimTsourdos poisson13';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SingleDrone poisson12';
[mediaDesvio10, intervalosDesvio10] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
cd '../MultiDrone poisson12';
[mediaDesvio14, intervalosDesvio14] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
cd '../SpeedDrone poisson12';
[mediaGeoDrone, intervalosGeoDrone] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
cd '../../POT-até120m-1altitude';
[mediaGeoDrone, intervalosGeoDrone] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
cd '..';

figure
hBar = bar(medias,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,medias,intervalos,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate (drones/min)');%, 'Fontsize', 30);
ylabel('Duration of successful trips (s)');
xaxis = axis;
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'POT', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)
set(gcf, 'Position',  [100, 100, 500, 318])

function[medias, intervalos] = composeData(medias, intervalos, novasMedias, novosIntervalos)
    medias = [medias novasMedias];
    intervalos = [intervalos novosIntervalos];
end

function[medias, intervalos] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel)
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    medias = [];
    desvioPadrao = [];
    intervalos = [];
    if (length(foldersNames) - 1 < 3)
        final = 3;
    else
        final = length(foldersNames) - 1;
    end
    
    for simulation = 3:1:final+1
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        tempoViagensSucessoEstavel = table2array(finalSimulationData(:,905:934));

        vetorMedias = [];
        for execution = 1:1:numberOfExecutions
            % eliminar NaN das contas
            for drones = 1:1:length(tempoViagensSucessoEstavel)
                if (isnan(tempoViagensSucessoEstavel(drones,execution)))
                    break;
                end
            end
            if (drones == length(tempoViagensSucessoEstavel) && not(isnan(tempoViagensSucessoEstavel(drones,execution))))
                vetorMedias = [vetorMedias; mean(tempoViagensSucessoEstavel(1:drones,execution))];
            else
                vetorMedias = [vetorMedias; mean(tempoViagensSucessoEstavel(1:drones-1,execution))];
            end
        end
  
        figure
        h = histogram(tempoViagensSucessoEstavel,'BinWidth',10);
        xlabel('Time (s)');%, 'Fontsize', 30);
        ylabel('Number of drones');
        xyaxis = axis;
        axis([0 tempoEstavel 0 xyaxis(4)])
        
        newValues = zeros(100+length(h.BinCounts),1);
        for bins = 1:1:length(h.BinCounts)
            newValues(bins+100) = h.Values(bins)/numberOfExecutions;
        end
        figure
        x = 1:10:(1000+length(h.BinCounts)*10-1);
        plot(x, newValues)
        xlabel('Time (s)');%, 'Fontsize', 30);
        ylabel('Number of drones');
        xyaxis = axis;
        axis([0 tempoEstavel 0 xyaxis(4)])
        
%         histograms = [];
%         for execution = 1:1:30
%             figure
%             histograms = [histograms histogram(tempoViagensSucesso(:,execution),'BinWidth',10)];
%         end
%         bins = zeros(287,1);
%         for ibins = 1:1:287
%             for execution = 1:1:30
%                 bins(histograms(execution).BinLimits(1)/10 + 1) = bins(histograms(execution).BinLimits(1)/10 + 1) + ...
%                     histograms(execution).Values(ibins);
%             end
%         end

        medias = [medias; mean(vetorMedias)];
        desvioPadrao = [desvioPadrao; std(vetorMedias)];
        intervalos = [intervalos; 0.357838829*desvioPadrao(length(desvioPadrao))];

        cd '..';
    end
    
    cd '..';
end


