clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop/'; %Resultados Extensão de Artigo CoUrb 2022 - Taxa de chegadas Poisson';
%cd 'C:/Users/Fabiola/Dropbox/UNICAMP/Pós-doc/UTSIM/PSUT_Drones_Simuation-Test-cases-genration/';

numberOfExecutions = 30;

% antes execução 11 e seoetal 12
medias = [];
intervalos = [];
cd 'DoNothing poisson12';
[mediaFazerNada, intervalosFazerNada, matrizColisoesFN] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
cd '../SeoKimKimTsourdos poisson13';
[mediaSeoEtAl, intervalosSeoEtAl, matrizColisoesSKK] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SingleDrone poisson12';
[mediaDesvio10, intervalosDesvio10, matrizColisoesSD] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
cd '../MultiDrone poisson12';
[mediaDesvio14, intervalosDesvio14, matrizColisoesMD] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
cd '../SpeedDrone poisson12';
[mediaGeoDrone, intervalosGeoDrone, matrizColisoesGD] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
cd '..';

figure
hBar = bar(medias,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,medias,intervalos,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate of drones (drones/min)');%, 'Fontsize', 30);
ylabel('Number of collisions');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)
% % portugues
% xlabel('Taxa de chegadas de drones (drones/min.)');%, 'Fontsize', 30);
% ylabel('Número de drones colidentes');
% legend('FazerNada', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

function[medias, intervalos] = composeData(medias, intervalos, novasMedias, novosIntervalos)
    medias = [medias novasMedias];
    intervalos = [intervalos novosIntervalos];
end

function[medias, intervalos, matrizColisoes] = calculateNumberOfCollisions(numberOfExecutions)
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    matrizColisoesFinal = [];
    
    if (length(foldersNames) - 1 < 3)
        final = 3;
    else
        final = length(foldersNames) - 1;
    end
    
    for simulation = 3:1:final
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        numeroDeColisoes = table2array(finalSimulationData(1:numberOfExecutions,874));
        
        media = mean(numeroDeColisoes);

        mediaFinal = [mediaFinal; media];
        desvioPadraoFinal = [desvioPadraoFinal; std(numeroDeColisoes)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal(length(desvioPadraoFinal))];
        matrizColisoesFinal = [matrizColisoesFinal numeroDeColisoes];

        cd '..';
    end

    medias = mediaFinal;%[mediaFinal(3); mediaFinal(6); mediaFinal(1); mediaFinal(4); mediaFinal(2); mediaFinal(5)];
    desvios = desvioPadraoFinal;%[desvioPadraoFinal(3); desvioPadraoFinal(6); desvioPadraoFinal(1); desvioPadraoFinal(4); desvioPadraoFinal(2); desvioPadraoFinal(5)];
    intervalos = intervaloConfianca;%[intervaloConfianca(3); intervaloConfianca(6); intervaloConfianca(1); intervaloConfianca(4); intervaloConfianca(2); intervaloConfianca(5)];
    matrizColisoes = matrizColisoesFinal; 
    
    cd '..';
end


