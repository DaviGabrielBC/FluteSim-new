clear all, close all, clc;

cd 'C:/Users/Fabíola/Downloads/';%Desktop/'; %Resultados Extensão de Artigo CoUrb 2022 - Taxa de chegadas Poisson';
%cd 'C:/Users/Fabiola/Dropbox/UNICAMP/Pós-doc/UTSIM/PSUT_Drones_Simuation-Test-cases-genration/';
%cd 'D:\UNICAMP\Pós-doc\Resultados de Colisão Revista IEEE-T-ITS 2023'

numberOfExecutions = 30;

medias = [];
intervalos = [];
mediasNC = [];
mediasND = [];
% cd 'Resultados IEEE T-ITS 2023';
% cd 'DoNothing poisson12';
% [mediaFazerNada, intervalosFazerNada, mediasNCFazerNada, mediasNDFazerNada, matrizColisoesFN, matrizDronesFN] = calculateNumberOfCollisions(numberOfExecutions);
% [medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
% [mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCFazerNada, mediasNDFazerNada);
% cd '../SeoKimKimTsourdos poisson13';
% [mediaSeoEtAl, intervalosSeoEtAl, mediasNCSeoEtAl, mediasNDSeoEtAl, matrizColisoesSKK, matrizDronesSKK] = calculateNumberOfCollisions(numberOfExecutions);
% [medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
% [mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCSeoEtAl, mediasNDSeoEtAl);
% cd '../SingleDrone poisson12';
% [mediaDesvio10, intervalosDesvio10, mediasNCDesvio10, mediasNDDesvio10, matrizColisoesSD, matrizDronesSD] = calculateNumberOfCollisions(numberOfExecutions);
% [medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
% [mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCDesvio10, mediasNDDesvio10);
% cd '../MultiDrone poisson12';
% [mediaDesvio14, intervalosDesvio14, mediasNCDesvio14, mediasNDDesvio14, matrizColisoesMD, matrizDronesMD] = calculateNumberOfCollisions2(numberOfExecutions);
% [medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
% [mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCDesvio14, mediasNDDesvio14);
% cd '../SpeedDrone poisson12';
% [mediaGeoDrone, intervalosGeoDrone, mediasNCGeoDrone, mediasNDGeoDrone, matrizColisoesGD, matrizDronesGD] = calculateNumberOfCollisions(numberOfExecutions);
% [medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
% [mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCGeoDrone, mediasNDGeoDrone);
% cd '../../POT-até120m-1altitude';
% %cd 'C:/Users/Fabíola/Dropbox/UNICAMP/Pós-doc/UTSIM/PSUT_Drones_Simuation-Test-cases-genration/';
% [mediaGeoDrone, intervalosGeoDrone, mediasNCGeoDrone, mediasNDGeoDrone, matrizColisoesGD, matrizDronesGD] = calculateNumberOfCollisions2(numberOfExecutions);
% [medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
% [mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCGeoDrone, mediasNDGeoDrone);
cd 'C:/Users/Fabíola/Downloads/';
cd 'SimulationResults';
[mediaGeoDrone, intervalosGeoDrone, mediasNCGeoDrone, mediasNDGeoDrone, matrizColisoesGD, matrizDronesGD] = calculateNumberOfCollisions2(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
[mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCGeoDrone, mediasNDGeoDrone);
cd '..';

%medias = medias .* 100;
%intervalos = intervalos .* 100;

figure
hBar = bar(medias,1);   
% compute bar centers
%xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
%hEB=errorbar(xBar,medias,intervalos,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate (drones/min)');%, 'Fontsize', 30);
ylabel('Collision rate (%)');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)
set(gcf, 'Position',  [100, 100, 500, 318])
% % portugues
% xlabel('Taxa de chegadas de drones (drones/min.)');%, 'Fontsize', 30);
% ylabel('Número de drones colidentes');
% legend('FazerNada', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

function[medias, intervalos] = composeData(medias, intervalos, novasMedias, novosIntervalos)
    medias = [medias novasMedias];
    intervalos = [intervalos novosIntervalos];
end

function[medias, intervalos, mediasNC, mediasND, matrizColisoes, matrizDrones] = calculateNumberOfCollisions(numberOfExecutions)
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    mediaFinalNC = [];
    mediaFinalND = [];
    matrizColisoesFinal = [];
    matrizDronesFinal = [];
    
    if (length(foldersNames) - 1 < 3)
        final = 3;
    else
        final = length(foldersNames) - 1;
    end
    
    for simulation = 3:1:final
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        numeroDeColisoes = table2array(finalSimulationData(1:numberOfExecutions,1026));
        
        numeroDeDrones = table2array(finalSimulationData(1:numberOfExecutions,1027));
        
        porcentagemDeColisoes = (numeroDeColisoes ./ numeroDeDrones) * 100;
        
        media = mean(porcentagemDeColisoes);

        mediaFinal = [mediaFinal; media];
        desvioPadraoFinal = [desvioPadraoFinal; std(porcentagemDeColisoes)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal(length(desvioPadraoFinal))];
        
        mediaNumeroDeColisoes = mean(numeroDeColisoes);
        mediaNumeroDeDrones = mean(numeroDeDrones);
        mediaFinalNC = [mediaFinalNC; mediaNumeroDeColisoes];
        mediaFinalND = [mediaFinalND; mediaNumeroDeDrones];
        matrizColisoesFinal = [matrizColisoesFinal numeroDeColisoes];
        matrizDronesFinal = [matrizDronesFinal numeroDeDrones];

        cd '..';
    end

    medias = mediaFinal;%[mediaFinal(3); mediaFinal(6); mediaFinal(1); mediaFinal(4); mediaFinal(2); mediaFinal(5)];
    desvios = desvioPadraoFinal;%[desvioPadraoFinal(3); desvioPadraoFinal(6); desvioPadraoFinal(1); desvioPadraoFinal(4); desvioPadraoFinal(2); desvioPadraoFinal(5)];
    intervalos = intervaloConfianca;%[intervaloConfianca(3); intervaloConfianca(6); intervaloConfianca(1); intervaloConfianca(4); intervaloConfianca(2); intervaloConfianca(5)];
    mediasNC = mediaFinalNC;
    mediasND = mediaFinalND;
    matrizColisoes = matrizColisoesFinal;
    matrizDrones = matrizDronesFinal;
    
    cd '..';
end

function[medias, intervalos, mediasNC, mediasND, matrizColisoes, matrizDrones] = calculateNumberOfCollisions2(numberOfExecutions)
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    mediaFinalNC = [];
    mediaFinalND = [];
    matrizColisoesFinal = [];
    matrizDronesFinal = [];
    
    if (length(foldersNames) - 1 < 3)
        final = 3;
    else
        final = length(foldersNames) - 1;
    end
    
    for simulation = 3:1:final
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        numeroDeColisoes = table2array(finalSimulationData(1:numberOfExecutions,1025));
        
        numeroDeDrones = table2array(finalSimulationData(1:numberOfExecutions,1026));
        
        porcentagemDeColisoes = (numeroDeColisoes ./ numeroDeDrones) * 100;
        
        media = mean(porcentagemDeColisoes);

        mediaFinal = [mediaFinal; media];
        desvioPadraoFinal = [desvioPadraoFinal; std(porcentagemDeColisoes)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal(length(desvioPadraoFinal))];
        
        mediaNumeroDeColisoes = mean(numeroDeColisoes);
        mediaNumeroDeDrones = mean(numeroDeDrones);
        mediaFinalNC = [mediaFinalNC; mediaNumeroDeColisoes];
        mediaFinalND = [mediaFinalND; mediaNumeroDeDrones];
        matrizColisoesFinal = [matrizColisoesFinal numeroDeColisoes];
        matrizDronesFinal = [matrizDronesFinal numeroDeDrones];

        cd '..';
    end

    medias = mediaFinal;%[mediaFinal(3); mediaFinal(6); mediaFinal(1); mediaFinal(4); mediaFinal(2); mediaFinal(5)];
    desvios = desvioPadraoFinal;%[desvioPadraoFinal(3); desvioPadraoFinal(6); desvioPadraoFinal(1); desvioPadraoFinal(4); desvioPadraoFinal(2); desvioPadraoFinal(5)];
    intervalos = intervaloConfianca;%[intervaloConfianca(3); intervaloConfianca(6); intervaloConfianca(1); intervaloConfianca(4); intervaloConfianca(2); intervaloConfianca(5)];
    mediasNC = mediaFinalNC;
    mediasND = mediaFinalND;
    matrizColisoes = matrizColisoesFinal;
    matrizDrones = matrizDronesFinal;
    
    cd '..';
end


