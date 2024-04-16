clear all, close all, clc;

cd 'C:/Users/Fabíola/Desktop';

% graficos no artigo: execuções 6 e seoetal7
medias = [];
intervalos = [];
cd 'Resultados IEEE T-ITS 2023';
cd 'DoNothing poisson12';
[mediaFazerNada, intervalosFazerNada] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
cd '../SeoKimKimTsourdos poisson13';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SingleDrone poisson12';
[mediaDesvio10, intervalosDesvio10] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
cd '../MultiDrone poisson12';
[mediaDesvio14, intervalosDesvio14] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
cd '../SpeedDrone poisson12';
[mediaGeoDrone, intervalosGeoDrone] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
cd '../../POT-1-altitude';
[mediaGeoDrone, intervalosGeoDrone] = calculateNumberOfDetectedDronesAtCollision();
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
ylabel('Number of detected drones at collision');
xaxis = axis;
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)
set(gcf, 'Position',  [100, 100, 500, 318])

function[medias, intervalos] = composeData(medias, intervalos, novasMedias, novosIntervalos)
    medias = [medias novasMedias];
    intervalos = [intervalos novosIntervalos];
end

function[medias, intervalos] = calculateNumberOfDetectedDronesAtCollision()
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    medias = [];
    desvioPadrao = [];
    intervalos = [];
    for simulation = 3:1:(length(foldersNames)-1)
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        numeroDeDronesDetectadosNaColisao = table2array(finalSimulationData(:,513:542));

        vetorMedias = [];
        for execution = 1:1:30
            % eliminar NaN das contas
            for drones = 1:1:length(numeroDeDronesDetectadosNaColisao)
                if (isnan(numeroDeDronesDetectadosNaColisao(drones,execution)))
                    break;
                end
            end
            if (drones == length(numeroDeDronesDetectadosNaColisao) && not(isnan(numeroDeDronesDetectadosNaColisao(drones,execution))))
                vetorMedias = [vetorMedias; mean(numeroDeDronesDetectadosNaColisao(1:drones,execution))];
            elseif (not(isnan(numeroDeDronesDetectadosNaColisao(1,execution))))
                vetorMedias = [vetorMedias; mean(numeroDeDronesDetectadosNaColisao(1:drones-1,execution))];
            end
        end

        medias = [medias; mean(vetorMedias)];
        desvioPadrao = [desvioPadrao; std(vetorMedias)];
        intervalos = [intervalos; 0.357838829*desvioPadrao(length(desvioPadrao))];

        cd '..';
    end

    cd '..';
end


