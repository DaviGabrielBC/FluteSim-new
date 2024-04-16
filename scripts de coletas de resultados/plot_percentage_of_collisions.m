clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop/'; %Resultados Extensão de Artigo CoUrb 2022 - Taxa de chegadas Poisson';
%cd 'C:/Users/Fabiola/Dropbox/UNICAMP/Pós-doc/UTSIM/PSUT_Drones_Simuation-Test-cases-genration/';

numberOfExecutions = 30;

medias = [];
intervalos = [];
cd 'DoNothing constant3';
[mediaFazerNada, intervalosFazerNada] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
cd '../Random constant2';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../Rightward constant3';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SeoKimKimTsourdos constant3';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SingleDrone constant3';
[mediaDesvio10, intervalosDesvio10] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
cd '../MultiDrone constant3';
[mediaDesvio14, intervalosDesvio14] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
cd '../SpeedDrone constant3';
[mediaGeoDrone, intervalosGeoDrone] = calculateNumberOfCollisions(numberOfExecutions);
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
cd '..';

%medias = medias .* 100;
%intervalos = intervalos .* 100;

figure
hBar = bar(medias,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,medias,intervalos,'.k');
hBar(2).FaceColor = [0.635 0.078 0.184];
hBar(3).FaceColor = [0.301 0.745 0.933];
hBar(4).FaceColor = [0.85 0.325 0.098];
hBar(5).FaceColor = [0.929 0.694 0.125];
hBar(6).FaceColor = [0.494 0.184 0.556];
hBar(7).FaceColor = [0.466 0.674 0.188];

set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
xlabel('Number of drones');%, 'Fontsize', 30);
ylabel('Collision rate (%)');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'Random', 'Rightward', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 14.5)
set(gcf, 'Position',  [100, 100, 600, 382])
% % portugues
% xlabel('Taxa de chegadas de drones (drones/min.)');%, 'Fontsize', 30);
% ylabel('Número de drones colidentes');
% legend('FazerNada', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

function[medias, intervalos] = composeData(medias, intervalos, novasMedias, novosIntervalos)
    medias = [medias novasMedias];
    intervalos = [intervalos novosIntervalos];
end

function[medias, intervalos] = calculateNumberOfCollisions(numberOfExecutions)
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

        numeroDeColisoes = table2array(finalSimulationData(1:numberOfExecutions,1025));
        
        numeroDeDrones = table2array(finalSimulationData(1:numberOfExecutions,1026));
        
        %numeroDeColisoes = numeroDeDrones - numeroDeColisoes;
        
        porcentagemDeColisoes = (numeroDeColisoes ./ numeroDeDrones) * 100;
        
        media = mean(porcentagemDeColisoes);

        mediaFinal = [mediaFinal; media];
        desvioPadraoFinal = [desvioPadraoFinal; std(porcentagemDeColisoes)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal(length(desvioPadraoFinal))];

        cd '..';
    end

    medias = [mediaFinal(3); mediaFinal(6); mediaFinal(1); mediaFinal(4); mediaFinal(7); mediaFinal(2); mediaFinal(5)];
    desvios = [desvioPadraoFinal(3); desvioPadraoFinal(6); desvioPadraoFinal(1); desvioPadraoFinal(4); desvioPadraoFinal(7); desvioPadraoFinal(2); desvioPadraoFinal(5)];
    intervalos = [intervaloConfianca(3); intervaloConfianca(6); intervaloConfianca(1); intervaloConfianca(4); intervaloConfianca(7); intervaloConfianca(2); intervaloConfianca(5)];
    
    cd '..';
end


