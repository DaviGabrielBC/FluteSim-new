clear all, close all, clc;

cd 'C:/Users/Fabíola/Desktop/'; %Resultados Extensão de Artigo CoUrb 2022 - Taxa de chegadas Poisson';
%cd 'C:/Users/Fabiola/Dropbox/UNICAMP/Pós-doc/UTSIM/PSUT_Drones_Simuation-Test-cases-genration/';
%cd 'D:\UNICAMP\Pós-doc\Resultados de Colisão Revista IEEE-T-ITS 2023'

numberOfExecutions = 30;

medias = [];
intervalos = [];
mediasNC = [];
mediasND = [];
cd '2 e 5 altitudes poisson para IEEE-T-ITS-Round2';
cd 'SimulationResults-2-altitudes-donothing';
[mediaFazerNada, intervalosFazerNada, mediasNCFazerNada, mediasNDFazerNada, matrizColisoesFN, matrizDronesFN] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
[mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCFazerNada, mediasNDFazerNada);
cd '../SimulationResults-2-altitudes-seokimkimtsourdos';
[mediaSeoEtAl, intervalosSeoEtAl, mediasNCSeoEtAl, mediasNDSeoEtAl, matrizColisoesSKK, matrizDronesSKK] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
[mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCSeoEtAl, mediasNDSeoEtAl);
cd '../SimulationResults-2-altitudes-singledrone';
[mediaDesvio10, intervalosDesvio10, mediasNCDesvio10, mediasNDDesvio10, matrizColisoesSD, matrizDronesSD] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
[mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCDesvio10, mediasNDDesvio10);
cd '../SimulationResults-2-altitudes-multidrone';
[mediaDesvio14, intervalosDesvio14, mediasNCDesvio14, mediasNDDesvio14, matrizColisoesMD, matrizDronesMD] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
[mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCDesvio14, mediasNDDesvio14);
cd '../SimulationResults-2-altitudes-speeddrone';
[mediaGeoDrone, intervalosGeoDrone, mediasNCGeoDrone, mediasNDGeoDrone, matrizColisoesGD, matrizDronesGD] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
[mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCGeoDrone, mediasNDGeoDrone);
cd '../../POT-duplalimitacao-2altitudes';
%cd 'C:/Users/Fabíola/Dropbox/UNICAMP/Pós-doc/UTSIM/PSUT_Drones_Simuation-Test-cases-genration/';
[mediaGeoDrone, intervalosGeoDrone, mediasNCGeoDrone, mediasNDGeoDrone, matrizColisoesGD, matrizDronesGD] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
[mediasNC, mediasND] = composeData(mediasNC, mediasND, mediasNCGeoDrone, mediasNDGeoDrone);
cd '..';

%medias = medias .* 100;
%intervalos = intervalos .* 100;

figure
hBar = bar(medias,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,medias,intervalos,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate (drones/min)');%, 'Fontsize', 30);
ylabel('Altitude (m)');
xaxis = axis;
axis([xaxis(1) xaxis(2) xaxis(3) xaxis(4)]);
legend('DoNothing', 'DoNothing', 'SeoKimKimTsourdos', 'SeoKimKimTsourdos', 'SingleDrone', 'SingleDrone', 'MultiDrone', 'MultiDrone', 'SpeedDrone', 'SpeedDrone', 'POT', 'POT', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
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
    
    for simulation = 3:1:final+1
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        achievedAltitudes = table2array(finalSimulationData(:,1027:1086));
                
        minimumAltitudes = [];
        maximumAltitudes = [];
        for execution = 1:2:60            
            % eliminar NaN das contas
            for drones = 1:1:length(achievedAltitudes)
                if (isnan(achievedAltitudes(drones, execution)))
                    break;
                end
            end            
            if (drones ~= length(achievedAltitudes) || isnan(achievedAltitudes(drones, execution)))
                drones = drones - 1;
            end
            
            minimumAltitudes = [minimumAltitudes mean(achievedAltitudes(1:drones,execution))];
            maximumAltitudes = [maximumAltitudes mean(achievedAltitudes(1:drones,execution+1))];            
        end
        
        mediaMin = mean(minimumAltitudes);        
        mediaMax = mean(maximumAltitudes);

        mediaFinal = [mediaFinal; mediaMin mediaMax];
        desvioPadraoFinal = [desvioPadraoFinal; std(minimumAltitudes) std(maximumAltitudes)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal(1,1) 0.357838829*desvioPadraoFinal(1,2)];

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
    
    for simulation = 3:1:final+1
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


