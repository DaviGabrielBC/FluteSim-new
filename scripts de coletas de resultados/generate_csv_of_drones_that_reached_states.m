clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop';

numberOfExecutions = 30;

medias = [];
intervalos = [];
cd 'DoNothing poisson12';
[mediaFazerNada, intervalosFazerNada] = generateCSVofProbabilityOfDronesTransitToState(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
cd '../SeoKimKimTsourdos poisson13';
[mediaSeoEtAl, intervalosSeoEtAl] = generateCSVofProbabilityOfDronesTransitToState(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SingleDrone poisson12';
[mediaDesvio10, intervalosDesvio10] = generateCSVofProbabilityOfDronesTransitToState(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
cd '../MultiDrone poisson12';
[mediaDesvio14, intervalosDesvio14] = generateCSVofProbabilityOfDronesTransitToState(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
cd '../SpeedDrone poisson12';
[mediaGeoDrone, intervalosGeoDrone] = generateCSVofProbabilityOfDronesTransitToState(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
cd '..';

% figure
% hBar = bar(medias,1);   
% % compute bar centers
% xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
% hold on
% hEB=errorbar(xBar,medias,intervalos,'.k');
% 
% set(gca, 'XTickLabel',{'2','4','6','12'})
% xlabel('Arrival rate of drones (drones/min.)');%, 'Fontsize', 30);
% ylabel('Time of successful trips (s)');
% xaxis = axis;
% legend('DoNothing', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

header = "p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16,p17,p18,p19,p20,p21,p22,p23,p24,p25,p26,p27,p28,p29,p30,p31,p32,p33,p34,p35,p36,p37";
writematrix([medias; intervalos]);

function[medias, intervalos] = composeData(medias, intervalos, novasMedias, novosIntervalos)
    medias = [medias; novasMedias];
    intervalos = [intervalos; novosIntervalos];
end

function[medias, intervalos] = generateCSVofProbabilityOfDronesTransitToState(numberOfExecutions)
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
    
    for simulation = 3:1:final
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');
        
        probabilityOfDronesTransitToState = table2array(finalSimulationData(1:38,996:1025));
        
        for execution = 1:1:numberOfExecutions
            probabilityOfTransition(:,execution) = probabilityOfDronesTransitToState(:,execution);
        end
        
        for numberOfProbabilities = 1:1:length(probabilityOfDronesTransitToState)
            meanProbabilityOfState(:,numberOfProbabilities) = mean(probabilityOfTransition(numberOfProbabilities,:));
            desvioPadraoProbabilidades(:,numberOfProbabilities) = std(probabilityOfTransition(numberOfProbabilities,:));
            intervaloConfianca(:,numberOfProbabilities) = ...
                0.357838829*desvioPadraoProbabilidades(length(desvioPadraoProbabilidades));
        end
  
        figure
        h = histogram(meanProbabilityOfState, 10);
        xlabel('Probability of states');%, 'Fontsize', 30);
        ylabel('Number of states');
        xyaxis = axis;
        %axis([0 tempoEstavel 0 xyaxis(4)])
        
%         newValues = zeros(100+length(h.BinCounts),1);
%         for bins = 1:1:length(h.BinCounts)
%             newValues(bins+100) = h.Values(bins)/numberOfExecutions;
%         end
%         figure
%         x = 1:10:(1000+length(h.BinCounts)*10-1);
%         plot(x, newValues)
%         xlabel('Time (s)');%, 'Fontsize', 30);
%         ylabel('Number of drones');
%         xyaxis = axis;
%         axis([0 tempoEstavel 0 xyaxis(4)])
        
        medias = [medias; meanProbabilityOfState];
        desvioPadrao = [desvioPadrao; desvioPadraoProbabilidades];
        intervalos = [intervalos; intervaloConfianca];

        cd '..';
    end
    
    cd '..';
end


