clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop';

numberOfExecutions = 30;
tempoEstavel = 1800;

medias = [];
intervalos = [];
cd 'DoNothing constant3';
[mediaFazerNada, intervalosFazerNada] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
cd '../SeoKimKImTsourdos constant3';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SingleDrone constant3';
[mediaDesvio10, intervalosDesvio10] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
cd '../MultiDrone constant3';
[mediaDesvio14, intervalosDesvio14] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
cd '../SpeedDrone constant3';
[mediaGeoDrone, intervalosGeoDrone] = calculateMeanOfTimeOfSuccessfulTrips(numberOfExecutions, tempoEstavel);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
cd '..';

% medias = [medias(:,1) zeros(7,2) medias(:,2:5)];
% intervalos = [intervalos(:,1) zeros(7,2) intervalos(:,2:5)]; 

figure
hBar = bar(medias,1);
% hBar(2).FaceColor = [0.494 0.184 0.556];
% hBar(3).FaceColor = [0.466 0.674 0.188];
% hBar(4).FaceColor = [0.301 0.745 0.933];
% hBar(5).FaceColor = [0.635 0.078 0.184];
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,medias,intervalos,'.k');  

set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
xlabel('Number of drones');%, 'Fontsize', 30);
ylabel('Duration of successful trips (s)');
xaxis = axis;
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone','Location', 'best'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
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

        tempoViagensSucesso = table2array(finalSimulationData(:,905:934));%213:242));

        vetorMedias = [];
        for execution = 1:1:numberOfExecutions
            % eliminar NaN das contas
            for drones = 1:1:length(tempoViagensSucesso)
                if (isnan(tempoViagensSucesso(drones,execution)))
                    break;
                end
            end
            if (drones == length(tempoViagensSucesso) && not(isnan(tempoViagensSucesso(drones,execution))))
                vetorMedias = [vetorMedias; mean(tempoViagensSucesso(1:drones,execution))];
            else
                vetorMedias = [vetorMedias; mean(tempoViagensSucesso(1:drones-1,execution))];
            end
        end
  
        figure
        h = histogram(tempoViagensSucesso,'BinWidth',10)
        xlabel('Time (s)');%, 'Fontsize', 30);
        ylabel('Number of drones');
        axis([0 tempoEstavel 0 380])
        
        newValues = zeros(length(h.BinCounts),1);
        for bins = 1:1:length(h.BinCounts)
            newValues(bins) = h.Values(bins)/30;
        end
        figure
        x = 1:10:length(h.BinCounts)*10;
        plot(x, newValues)
        xlabel('Time (s)');%, 'Fontsize', 30);
        ylabel('Number of drones');
        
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

        mediaFinal = [mediaFinal; mean(vetorMedias)];
        desvioPadraoFinal = [desvioPadraoFinal; std(vetorMedias)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal(length(desvioPadraoFinal))];

        cd '..';
    end

    medias = [mediaFinal(3); mediaFinal(6); mediaFinal(1); mediaFinal(4); mediaFinal(7); mediaFinal(2); mediaFinal(5)];
    desvios = [desvioPadraoFinal(3); desvioPadraoFinal(6); desvioPadraoFinal(1); desvioPadraoFinal(4); desvioPadraoFinal(7); desvioPadraoFinal(2); desvioPadraoFinal(5)];
    intervalos = [intervaloConfianca(3); intervaloConfianca(6); intervaloConfianca(1); intervaloConfianca(4); intervaloConfianca(7); intervaloConfianca(2); intervaloConfianca(5)];
    
    cd '..';
end


