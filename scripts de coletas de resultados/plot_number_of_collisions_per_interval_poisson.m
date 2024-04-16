clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop/'; %Resultados Extensão de Artigo CoUrb 2022 - Taxa de chegadas Poisson';

numberOfExecutions = 30;

medias = [];
intervalos = [];
cd 'DoNothing poisson6';
[mediaFazerNada, intervalosFazerNada] = calculateNumberOfCollisionsPerInterval(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
cd '../SeoKimTsourdos poisson6';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfCollisionsPerInterval(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SingleDrone poisson6';
[mediaDesvio10, intervalosDesvio10] = calculateNumberOfCollisionsPerInterval(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
cd '../MultiDrone poisson6';
[mediaDesvio14, intervalosDesvio14] = calculateNumberOfCollisionsPerInterval(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
cd '../SpeedDrone poisson6';
[mediaGeoDrone, intervalosGeoDrone] = calculateNumberOfCollisionsPerInterval(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
cd '..';

figure
hBar = bar(medias,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,medias,intervalos,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate of drones (drones/min.)');%, 'Fontsize', 30);
ylabel('Number of collisions');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

function[medias, intervalos] = composeData(medias, intervalos, novasMedias, novosIntervalos)
    medias = [medias novasMedias];
    intervalos = [intervalos novosIntervalos];
end

function[medias, intervalos] = calculateNumberOfCollisionsPerInterval(numberOfExecutions)
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    
    if (length(foldersNames) - 1 < 3)
        final = 3;
    else
        final = length(foldersNames) - 1;
    end
    
    for simulation = 3:1:final
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        numeroDeColisoesPorIntervalo = table2array(finalSimulationData(1:height(finalSimulationData),875:904));
        
        % time series
        x = 1:10:length(numeroDeColisoesPorIntervalo)*10;
%         plot(x,numeroDeColisoesPorIntervalo)
%         xlabel('Time (s)');%, 'Fontsize', 30);
%         ylabel('Number of collisions');
        
        mediaPorTempo = [];
        for time = 1:1:length(numeroDeColisoesPorIntervalo)
            mediaPorTempo(time) = mean(numeroDeColisoesPorIntervalo(time,:));
        end
        figure, plot(x,mediaPorTempo)
        xlabel('Time (s)');%, 'Fontsize', 30);
        ylabel('Number of collisions');
        xaxis = axis;
        axis([xaxis(1) xaxis(2) 0 1]);
        % end of time series
        
        numeroDeColisoes = zeros(numberOfExecutions, 1);
        mediaNumeroDeColisoesPorIntervalo = [];
        numeroDeColisoesPorMinuto = zeros(numberOfExecutions, floor(length(numeroDeColisoesPorIntervalo)/6) + 1);
        for execution = 1:1:numberOfExecutions
            
            % eliminar NaN das contas
            for intervals = 1:1:length(numeroDeColisoesPorIntervalo)
                if (isnan(numeroDeColisoesPorIntervalo(intervals, execution)))
                    break;
                end
            end            
            if (intervals ~= length(numeroDeColisoesPorIntervalo) || isnan(numeroDeColisoesPorIntervalo(intervals, execution)))
                intervals = intervals - 1;
            end
            
            mediaNumeroDeColisoesPorIntervalo = [mediaNumeroDeColisoesPorIntervalo mean(numeroDeColisoesPorIntervalo(100:intervals, execution))];
            
            for interval = 100:1:intervals
                numeroDeColisoes(execution) = numeroDeColisoes(execution) + numeroDeColisoesPorIntervalo(interval,execution);
            end
            
            % n de colisoes por minuto
            intervalsPerMinute = floor(intervals / 6);
            for interval = 1:1:intervalsPerMinute
                numeroDeColisoesPorMinuto(execution, interval) = ...
                    numeroDeColisoesPorIntervalo((interval - 1) * 6 + 1, execution) + ...
                    numeroDeColisoesPorIntervalo((interval - 1) * 6 + 2, execution) + ...
                    numeroDeColisoesPorIntervalo((interval - 1) * 6 + 3, execution) + ...
                    numeroDeColisoesPorIntervalo((interval - 1) * 6 + 4, execution) + ...
                    numeroDeColisoesPorIntervalo((interval - 1) * 6 + 5, execution) + ...
                    numeroDeColisoesPorIntervalo((interval - 1) * 6 + 6, execution);
            end
            lastIntervals = mod(intervals, 6);
            for i = 1:1:lastIntervals
                numeroDeColisoesPorMinuto(execution, intervalsPerMinute + 1) = ...
                    numeroDeColisoesPorMinuto(execution, intervalsPerMinute + 1) + ...
                    numeroDeColisoesPorIntervalo((lastIntervals - 1) * 6 + i, execution);
            end
            
        end        
        
        x = 1:1:length(numeroDeColisoesPorMinuto);
        mediaNumeroDeColisoesPorMinuto = [];
        for time = 1:1:length(numeroDeColisoesPorMinuto)
            mediaNumeroDeColisoesPorMinuto(time) = mean(numeroDeColisoesPorMinuto(:,time));
        end
        figure, plot(x, mediaNumeroDeColisoesPorMinuto)
        xlabel('Time (s)');%, 'Fontsize', 30);
        ylabel('Number of collisions per minute');
        xaxis = axis;
        axis([xaxis(1) 50 0 4.5]);
        
        media = mean(numeroDeColisoes);

        mediaFinal = [mediaFinal; media];
        desvioPadraoFinal = [desvioPadraoFinal; std(mediaNumeroDeColisoesPorIntervalo)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal(length(desvioPadraoFinal))];

        cd '..';
    end

    medias = mediaFinal;%[mediaFinal(3); mediaFinal(6); mediaFinal(1); mediaFinal(4); mediaFinal(2); mediaFinal(5)];
    desvios = desvioPadraoFinal;%[desvioPadraoFinal(3); desvioPadraoFinal(6); desvioPadraoFinal(1); desvioPadraoFinal(4); desvioPadraoFinal(2); desvioPadraoFinal(5)];
    intervalos = intervaloConfianca;%[intervaloConfianca(3); intervaloConfianca(6); intervaloConfianca(1); intervaloConfianca(4); intervaloConfianca(2); intervaloConfianca(5)];
    
    cd '..';
end


