clear all, close all, clc;

cd 'C:/Users/Fabíola/Desktop';

numberOfExecutions = 30;
tempoEstavel = 1800;

% graficos no artigo: execuções 6 e seoetal7
% cd 'DoNothing poisson12';
% [mediaFinalNumeroDeViagensPorMinutoFazerNada, mediaFinalNumeroDeColisoesPorMinutoFazerNada] = ...
%     plotAverageDensityCollisionsSuccessfulTrips(numberOfExecutions, tempoEstavel);
% cd '../SeoKimKimTsourdos poisson13';
% [mediaFinalNumeroDeViagensPorMinutoSeoKimTsourdos, mediaFinalNumeroDeColisoesPorMinutoSeoKimTsourdos] = ...
%     plotAverageDensityCollisionsSuccessfulTrips(numberOfExecutions, tempoEstavel);
% cd '../SingleDrone poisson12';
% [mediaFinalNumeroDeViagensPorMinutoSingleDrone, mediaFinalNumeroDeColisoesPorMinutoSingleDrone] = ...
%     plotAverageDensityCollisionsSuccessfulTrips(numberOfExecutions, tempoEstavel);
% cd '../MultiDrone poisson12';
% [mediaFinalNumeroDeViagensPorMinutoMultiDrone, mediaFinalNumeroDeColisoesPorMinutoMultiDrone] = ...
%     plotAverageDensityCollisionsSuccessfulTrips(numberOfExecutions, tempoEstavel);
% cd 'SpeedDrone poisson6';
% [mediaFinalNumeroDeViagensPorMinutoSpeedDrone, mediaFinalNumeroDeColisoesPorMinutoSpeedDrone] = ...
%     plotAverageDensityCollisionsSuccessfulTrips(numberOfExecutions, tempoEstavel);
cd 'POT-1-altitude';
[mediaFinalNumeroDeViagensPorMinutoSpeedDrone, mediaFinalNumeroDeColisoesPorMinutoSpeedDrone] = ...
    plotAverageDensityCollisionsSuccessfulTrips(numberOfExecutions, tempoEstavel);

mediasViagens = [];
mediasColisoes = [];
[mediasViagens, mediasColisoes] = composeData(mediasViagens, mediasColisoes, mediaFinalNumeroDeViagensPorMinutoFazerNada, ...
    mediaFinalNumeroDeColisoesPorMinutoFazerNada);
[mediasViagens, mediasColisoes] = composeData(mediasViagens, mediasColisoes, ...
    mediaFinalNumeroDeViagensPorMinutoSeoKimTsourdos, mediaFinalNumeroDeColisoesPorMinutoSeoKimTsourdos);
[mediasViagens, mediasColisoes] = composeData(mediasViagens, mediasColisoes, mediaFinalNumeroDeViagensPorMinutoSingleDrone, ...
    mediaFinalNumeroDeColisoesPorMinutoSingleDrone);
[mediasViagens, mediasColisoes] = composeData(mediasViagens, mediasColisoes, mediaFinalNumeroDeViagensPorMinutoMultiDrone, ...
    mediaFinalNumeroDeColisoesPorMinutoMultiDrone);
[mediasViagens, mediasColisoes] = composeData(mediasViagens, mediasColisoes, mediaFinalNumeroDeViagensPorMinutoSpeedDrone, ...
    mediaFinalNumeroDeColisoesPorMinutoSpeedDrone);

figure
hBar = bar(mediasViagens,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
%hold on
%hEB=errorbar(xBar,mediasViagens,intervalos,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate (drones/min.)');%, 'Fontsize', 30);
ylabel('Number of successful trips');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)
set(gcf, 'Position',  [100, 100, 500, 318])

figure
hBar = bar(mediasColisoes,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
%hold on
%hEB=errorbar(xBar,mediasColisoes,intervalos,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate (drones/min.)');%, 'Fontsize', 30);
ylabel('Number of collisions');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)
set(gcf, 'Position',  [100, 100, 500, 318])

function[medias, intervalos] = composeData(medias, intervalos, novasMedias, novosIntervalos)
    medias = [medias novasMedias];
    intervalos = [intervalos novosIntervalos];
end

function[mediaFinalNumeroDeViagensPorMinuto, mediaFinalNumeroDeColisoesPorMinuto] = ...
    plotAverageDensityCollisionsSuccessfulTrips(numberOfExecutions, tempoEstavel)
    cd 'SimulationResults';
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    if (length(foldersNames) - 1 < 3)
        final = 3;
    else
        final = length(foldersNames) - 1;
    end

    mediaFinalNumeroDeViagensPorMinuto = [];
    mediaFinalNumeroDeColisoesPorMinuto = [];
    for simulation = 3:1:final
        cd(char(foldersNames(simulation)));

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % Number of Successful trips
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        finalSimulationData = readtable('finalSimulationData.txt');

        numeroDeViagensSucesso = table2array(finalSimulationData(:,965:(965+numberOfExecutions-1)));

        % número de viagens por segundo (medida a cada 10s)
%         x = 1:10:length(numeroDeViagensSucesso)*10;
% 
%         mediaPorTempo = [];
%         for time = 1:1:length(numeroDeViagensSucesso)
%             mediaPorTempo(time) = mean(numeroDeViagensSucesso(time,1:numberOfExecutions));
%         end
%         figure
%         %yyaxis right
%         plot(x,mediaPorTempo)
        
        numeroDeViagensPorMinuto = zeros(numberOfExecutions, floor(length(numeroDeViagensSucesso)/6) + 1);
        for execution = 1:1:numberOfExecutions
            
            % eliminar NaN das contas
            for intervals = 1:1:length(numeroDeViagensSucesso)
                if (isnan(numeroDeViagensSucesso(intervals, execution)))
                    break;
                end
            end            
            if (intervals ~= length(numeroDeViagensSucesso) || isnan(numeroDeViagensSucesso(intervals, execution)))
                intervals = intervals - 1;
            end

            % n de colisoes por minuto
            intervalsPerMinute = floor(intervals / 6);
            for interval = 1:1:intervalsPerMinute
                numeroDeViagensPorMinuto(execution, interval) = ...
                    numeroDeViagensSucesso((interval - 1) * 6 + 1, execution) + ...
                    numeroDeViagensSucesso((interval - 1) * 6 + 2, execution) + ...
                    numeroDeViagensSucesso((interval - 1) * 6 + 3, execution) + ...
                    numeroDeViagensSucesso((interval - 1) * 6 + 4, execution) + ...
                    numeroDeViagensSucesso((interval - 1) * 6 + 5, execution) + ...
                    numeroDeViagensSucesso((interval - 1) * 6 + 6, execution);
            end
            lastIntervals = mod(intervals, 6);
            for i = 1:1:lastIntervals
                numeroDeViagensPorMinuto(execution, intervalsPerMinute + 1) = ...
                    numeroDeViagensPorMinuto(execution, intervalsPerMinute + 1) + ...
                    numeroDeViagensSucesso((lastIntervals - 1) * 6 + i, execution);
            end
            
        end        
        
        x = 1:1:length(numeroDeViagensSucesso)*10; %numeroDeViagensPorMinuto);
        mediaNumeroDeViagensPorMinuto = [];
        for time = 1:1:length(numeroDeViagensPorMinuto)
            mediaNumeroDeViagensPorMinuto(time) = mean(numeroDeViagensPorMinuto(:,time));
        end
        % para plotar em segundos
        for seconds = 1:1:length(x)
            mediaNumeroDeViagensPorMinutoPorSegundo(seconds) = mediaNumeroDeViagensPorMinuto(floor(seconds / 60) + 1);
        end
        figure, plot(x, mediaNumeroDeViagensPorMinutoPorSegundo)
        xlabel('Time (s)');%, 'Fontsize', 30);
        ylabel('Number of trips per minute');
        xaxis = axis;
        axis([xaxis(1) 50 0 4.5]);
        
        % calcular a média do número de viagens por minuto
        mediaFinalNumeroDeViagensPorMinuto = [mediaFinalNumeroDeViagensPorMinuto; mean(mediaNumeroDeViagensPorMinuto)];

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % Collisions
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        numeroDeColisoesPorIntervalo = table2array(finalSimulationData(:,875:904));%938:967));

        % número de colisões por segundo (medida a cada 10s)
%         x = 1:10:length(numeroDeColisoesPorIntervalo)*10;
% 
%         mediaNumeroDeColisoesPorIntervalo = [];
%         for time = 1:1:length(numeroDeColisoesPorIntervalo)
%             mediaNumeroDeColisoesPorIntervalo(time) = mean(numeroDeColisoesPorIntervalo(time,1:numberOfExecutions));
%         end
%         hold on
%         %yyaxis right
%         plot(x,mediaNumeroDeColisoesPorIntervalo)
%         xlabel('Time (s)');%, 'Fontsize', 30);
%         ylabel('Number of collisions or drones');
        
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
        
        x = 1:1:length(numeroDeColisoesPorIntervalo)*10; %numeroDeColisoesPorMinuto);
        mediaNumeroDeColisoesPorMinuto = [];
        for time = 1:1:length(numeroDeColisoesPorMinuto)
            mediaNumeroDeColisoesPorMinuto(time) = mean(numeroDeColisoesPorMinuto(:,time));
        end
        % para plotar em segundos
        for seconds = 1:1:length(x)
            mediaNumeroDeColisoesPorMinutoPorSegundo(seconds) = mediaNumeroDeColisoesPorMinuto(floor(seconds / 60) + 1);
        end
        hold on, plot(x, mediaNumeroDeColisoesPorMinutoPorSegundo)
        xlabel('Time (s)');%, 'Fontsize', 30);
        ylabel('Number of collisions per minute');
        xaxis = axis;
        axis([xaxis(1) 50 0 4.5]);
        
        % calcular a média do número de colisoes por minuto
        mediaFinalNumeroDeColisoesPorMinuto = [mediaFinalNumeroDeColisoesPorMinuto; mean(mediaNumeroDeColisoesPorMinuto)];

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % Density
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        summary = [];
        maxLengthSummary = 0;
        for summaries = 1:1:numberOfExecutions
            execution = summaries - 1;
            executionChr = int2str(execution);

            %fileName = dir(append('summary-',char(foldersNames(simulation)),'-',executionChr,'.txt'));
            fileName = dir(append('summary-',executionChr,'.txt'));
            summary3 = readtable(char(fileName.name));
            summary3 = table2array(summary3);

            lengthExecutionSummary = length(summary3);
            if maxLengthSummary < lengthExecutionSummary
                [lengthA,~] = size(summary3);
                extraRows = lengthExecutionSummary - maxLengthSummary;
                extraRowsMatrix = NaN * ones(extraRows, 2, summaries - 1);
                summary = [summary; extraRowsMatrix];      
                maxLengthSummary = lengthExecutionSummary;
            elseif maxLengthSummary > lengthExecutionSummary
                extraRows = maxLengthSummary - lengthExecutionSummary;
                for r = 1:1:extraRows
                    summary3 = [summary3; NaN NaN];
                end
            end
            summary(:,:,summaries) = summary3;

        %     hold on
        %     plot(summary3(:,1), summary3(:,2))
        %     xlabel('Time (s)');
        %     ylabel('Number of drones');
        %     title(char(foldersNames(3)));
        end

        mediaPorTempo = [];
        for time = 1:1:1000+tempoEstavel
            for execution = 1:1:numberOfExecutions
                for timeStamp = 1:1:length(summary)
                    if ((summary(timeStamp,1,execution) > (time - 0.5)) && (summary(timeStamp,1,execution) < (time + 0.5)))
                        mediaPorTempo(time,2,execution) = summary(timeStamp,2,execution);
                        break;
                    end
                end
            end
        end

        mediaPorTempo2 = [];
        for time = 1:1:1000+tempoEstavel
            mediaPorTempo2 = [mediaPorTempo2; mean(mediaPorTempo(time,2,:))];
        end
        %hold on
        %yyaxis left
        plot(mediaPorTempo2)
        ylabel('Number of drones');
        legend('Successful trips','Collisions','Drones','Location','Northwest');
        axis([0 1000+tempoEstavel 0 120])
        set(gca,'fontname','times','Fontsize', 12)
        set(gcf, 'Position',  [100, 100, 500, 318])
        
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % Number of Successful trips
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        
        
        cd '..';
    end
    
    cd '..';
end