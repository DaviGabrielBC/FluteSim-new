clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop';

mediasRazaoEntreColisoesEDensidade = [];
intervalosRazaoEntreColisoesEDensidade = [];
mediasRazaoEntreDensidadeEColisoes = [];
intervalosRazaoEntreDensidadeEColisoes = [];

cd 'Fazer nada altitude 30';
[mediasFazerNada, intervalosFazerNada] = calculateCollisions();
cd '../summaries-fazerNada';
fxyaxis = [-1; 25; 2000; 25; 1200; 20; 900; 15; 350; -1; 250; -1];
[mediasRazaoEntreColisoesEDensidadeFazerNada, intervalosRazaoEntreColisoesEDensidadeFazerNada, ...
    mediasRazaoEntreDensidadeEColisoesFazerNada, intervalosRazaoEntreDensidadeEColisoesFazerNada] = calculateRatios(...
    mediasFazerNada, intervalosFazerNada, fxyaxis);
[mediasRazaoEntreColisoesEDensidade] = composeData(mediasRazaoEntreColisoesEDensidade, ...
    mediasRazaoEntreColisoesEDensidadeFazerNada);
[intervalosRazaoEntreColisoesEDensidade] = composeData(intervalosRazaoEntreColisoesEDensidade, ...
    intervalosRazaoEntreColisoesEDensidadeFazerNada);
[mediasRazaoEntreDensidadeEColisoes] = composeData(mediasRazaoEntreDensidadeEColisoes, ...
    mediasRazaoEntreDensidadeEColisoesFazerNada);
[intervalosRazaoEntreDensidadeEColisoes] = composeData(intervalosRazaoEntreDensidadeEColisoes, ...
    intervalosRazaoEntreDensidadeEColisoesFazerNada);

cd '../SimulationResults - desvio seo et al';
[mediasDesvioSeoEtAl, intervalosDesvioSeoEtAl] = calculateCollisions();
cd '../summaries-desvio-seo-et-al';
[mediasRazaoEntreColisoesEDensidadeDesvioSeoEtAl, intervalosRazaoEntreColisoesEDensidadeDesvioSeoEtAl, ...
    mediasRazaoEntreDensidadeEColisoesDesvioSeoEtAl, intervalosRazaoEntreDensidadeEColisoesDesvioSeoEtAl] = calculateRatios(...
    mediasDesvioSeoEtAl, intervalosDesvioSeoEtAl, fxyaxis);
[mediasRazaoEntreColisoesEDensidade] = composeData(mediasRazaoEntreColisoesEDensidade, ...
    mediasRazaoEntreColisoesEDensidadeDesvioSeoEtAl);
[intervalosRazaoEntreColisoesEDensidade] = composeData(intervalosRazaoEntreColisoesEDensidade, ...
    intervalosRazaoEntreColisoesEDensidadeDesvioSeoEtAl);
[mediasRazaoEntreDensidadeEColisoes] = composeData(mediasRazaoEntreDensidadeEColisoes, ...
    mediasRazaoEntreDensidadeEColisoesDesvioSeoEtAl);
[intervalosRazaoEntreDensidadeEColisoes] = composeData(intervalosRazaoEntreDensidadeEColisoes, ...
    intervalosRazaoEntreDensidadeEColisoesDesvioSeoEtAl);

cd '../SimulationResults - desvio 10';
[mediasDesvio10, intervalosDesvio10] = calculateCollisions();
cd '../summaries-desvio-10';
fxyaxis = [-1; 25; 2000; 25; 1200; 20; 900; 15; 350; -1; 250; -1]; % dados do FazerNada, não é usado nesse script
[mediasRazaoEntreColisoesEDensidadeDesvio10, intervalosRazaoEntreColisoesEDensidadeDesvio10, ...
    mediasRazaoEntreDensidadeEColisoesDesvio10, intervalosRazaoEntreDensidadeEColisoesDesvio10] = calculateRatios(...
    mediasDesvio10, intervalosDesvio10, fxyaxis);
[mediasRazaoEntreColisoesEDensidade] = composeData(mediasRazaoEntreColisoesEDensidade, ...
    mediasRazaoEntreColisoesEDensidadeDesvio10);
[intervalosRazaoEntreColisoesEDensidade] = composeData(intervalosRazaoEntreColisoesEDensidade, ...
    intervalosRazaoEntreColisoesEDensidadeDesvio10);
[mediasRazaoEntreDensidadeEColisoes] = composeData(mediasRazaoEntreDensidadeEColisoes, ...
    mediasRazaoEntreDensidadeEColisoesDesvio10);
[intervalosRazaoEntreDensidadeEColisoes] = composeData(intervalosRazaoEntreDensidadeEColisoes, ...
    intervalosRazaoEntreDensidadeEColisoesDesvio10);

cd '../SimulationResults - desvio 14';
[mediasDesvio14, intervalosDesvio14] = calculateCollisions();
cd '../summaries-desvio14';
[mediasRazaoEntreColisoesEDensidadeDesvio14, intervalosRazaoEntreColisoesEDensidadeDesvio14, ...
    mediasRazaoEntreDensidadeEColisoesDesvio14, intervalosRazaoEntreDensidadeEColisoesDesvio14] = calculateRatios(...
    mediasDesvio14, intervalosDesvio14);
[mediasRazaoEntreColisoesEDensidade] = composeData(mediasRazaoEntreColisoesEDensidade, mediasDesvio14);
[intervalosRazaoEntreColisoesEDensidade] = composeData(intervalosRazaoEntreColisoesEDensidade, intervalosDesvio14);
[mediasRazaoEntreDensidadeEColisoes] = composeData(mediasRazaoEntreDensidadeEColisoes, mediasDesvio14);
[intervalosRazaoEntreDensidadeEColisoes] = composeData(intervalosRazaoEntreDensidadeEColisoes, intervalosDesvio14);

cd '../GeoDrone altitude 30';
[mediasGeoDrone, intervalosGeoDrone] = calculateCollisions();
cd '../summaries-geodrone';
[mediasRazaoEntreColisoesEDensidadeGeoDrone, intervalosRazaoEntreColisoesEDensidadeGeoDrone, ...
    mediasRazaoEntreDensidadeEColisoesGeoDrone, intervalosRazaoEntreDensidadeEColisoesGeoDrone] = calculateRatios(...
    mediasGeoDrone, intervalosGeoDrone);
[mediasRazaoEntreColisoesEDensidade] = composeData(mediasRazaoEntreColisoesEDensidade, mediasGeoDrone);
[intervalosRazaoEntreColisoesEDensidade] = composeData(intervalosRazaoEntreColisoesEDensidade, intervalosGeoDrone);
[mediasRazaoEntreDensidadeEColisoes] = composeData(mediasRazaoEntreDensidadeEColisoes, mediasGeoDrone);
[intervalosRazaoEntreDensidadeEColisoes] = composeData(intervalosRazaoEntreDensidadeEColisoes, intervalosGeoDrone);

figure
hBar = bar(mediasRazaoEntreColisoesEDensidade,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,mediasRazaoEntreColisoesEDensidade,intervalosRazaoEntreColisoesEDensidade,'.k');

set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
xlabel('Number of drones');%, 'Fontsize', 30);
ylabel('Ratio between number of collisions and density of drones');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

figure
hBar = bar(mediasRazaoEntreDensidadeEColisoes,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,mediasRazaoEntreDensidadeEColisoes,intervalosRazaoEntreDensidadeEColisoes,'.k');

set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
xlabel('Number of drones');%, 'Fontsize', 30);
ylabel('Ratio between density of drones and number of collisions');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone');%, 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Número de colisões
function[medias, intervalos] = calculateCollisions()
    collisionObj = NumberOfCollisions;
    [medias, intervalos] = collisionObj.calculateNumberOfCollisions();
end

function[mediasRazaoEntreColisoesEDensidade, intervalosRazaoEntreColisoesEDensidade, mediasRazaoEntreDensidadeEColisoes, ...
    intervalosRazaoEntreDensidadeEColisoes] = calculateRatios(mediasColisoes, intervalosColisoes, fxyaxis)

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Densidade de drones

    cd summaries;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    minimoFinal = [];
    maximoFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    for simulation = 3:1:9%length(foldersNames)
        cd(char(foldersNames(simulation)));

        vetorMedias = [];
        vetorMinimos = [];
        vetorMaximos = [];
        vetorIntervalosConfianca = [];
%         figure
        for summaries = 1:1:30
            execution = summaries - 1;
            executionChr = int2str(execution);

            fileName = dir(append('summary-',char(foldersNames(simulation)),'-',executionChr,'.txt'));
            summary3 = readtable(char(fileName.name));
            summary3 = table2array(summary3);
            
%             plot(summary3(:,1), summary3(:,2))
            
            initialTrim = 1;
            finalTrim = length(summary3);
            %xaxis = axis;
            switch str2num(cell2mat(foldersNames(simulation)))
                case 200
                    initialTime = 250;
                    finalTime = 2000;
%                     if (fxyaxis(1) == -1)
%                         fxaxis = xaxis(2);
%                     else
%                         fxaxis = fxyaxis(1);
%                     end
%                     if (fxyaxis(2) == -1)
%                         fyaxis = xaxis(4);
%                     else
%                         fyaxis = fxyaxis(2);
%                     end
                case 100
                    initialTime = 170;
                    finalTime = 1000;
%                     if (fxyaxis(3) == -1)
%                         fxaxis = xaxis(2);
%                     else
%                         fxaxis = fxyaxis(3);
%                     end
%                     if (fxyaxis(4) == -1)
%                         fyaxis = xaxis(4);
%                     else
%                         fyaxis = fxyaxis(4);
%                     end
                case 50
                    initialTime = 130;
                    finalTime = 570;
%                     if (fxyaxis(5) == -1)
%                         fxaxis = xaxis(2);
%                     else
%                         fxaxis = fxyaxis(5);
%                     end
%                     if (fxyaxis(6) == -1)
%                         fyaxis = xaxis(4);
%                     else
%                         fyaxis = fxyaxis(6);
%                     end
                case 20
                    initialTime = 107;
                    finalTime = 245;
%                     if (fxyaxis(7) == -1)
%                         fxaxis = xaxis(2);
%                     else
%                         fxaxis = fxyaxis(7);
%                     end
%                     if (fxyaxis(8) == -1)
%                         fyaxis = xaxis(4);
%                     else
%                         fyaxis = fxyaxis(8);
%                     end
                case 10
                    initialTime = 101;
                    finalTime = 111;
%                     if (fxyaxis(9) == -1)
%                         fxaxis = xaxis(2);
%                     else
%                         fxaxis = fxyaxis(9);
%                     end
%                     if (fxyaxis(10) == -1)
%                         fyaxis = xaxis(4);
%                     else
%                         fyaxis = fxyaxis(10);
%                     end
                otherwise
                    initialTime = 1;
                    finalTime = length(summary3);
%                     if (fxyaxis(11) == -1)
%                         fxaxis = xaxis(2);
%                     else
%                         fxaxis = fxyaxis(11);
%                     end
%                     if (fxyaxis(12) == -1)
%                         fyaxis = xaxis(4);
%                     else
%                         fyaxis = fxyaxis(12);
%                     end
            end

            if cell2mat(foldersNames(simulation)) > 10
                for timeStep = 1:1:length(summary3)
                    if summary3(timeStep,1) > initialTime
                        initialTrim = timeStep;
                        break;
                    end
                end

                for timeStep = round(0.7*length(summary3)):1:length(summary3)
                    if summary3(timeStep,1) > finalTime
                        finalTrim = timeStep;
                        break;
                    end
                end
            end

            summary3 = summary3(initialTrim:finalTrim,:);

            vetorMedias = [vetorMedias; mean(summary3(:,2))];
            vetorMinimos = [vetorMinimos; min(summary3(:,2))];
            vetorMaximos = [vetorMaximos; max(summary3(:,2))];
        end

        mediaFinal = [mediaFinal; mean(vetorMedias)];
        minimoFinal = [minimoFinal; min(vetorMinimos)];
        maximoFinal = [maximoFinal; max(vetorMaximos)];
        desvioPadraoFinal = [desvioPadraoFinal; std(vetorMedias)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal];

        cd '..';
    end

    medias = [mediaFinal(3); mediaFinal(6); mediaFinal(1); mediaFinal(4); mediaFinal(7); mediaFinal(2); mediaFinal(5)];
    minimos = [minimoFinal(3); minimoFinal(6); minimoFinal(1); minimoFinal(4); minimoFinal(7); minimoFinal(2); minimoFinal(5)];
    maximos = [maximoFinal(3); maximoFinal(6); maximoFinal(1); maximoFinal(4); maximoFinal(7); maximoFinal(2); maximoFinal(5)];
    desvios = [desvioPadraoFinal(3); desvioPadraoFinal(6); desvioPadraoFinal(1); desvioPadraoFinal(4); desvioPadraoFinal(7); desvioPadraoFinal(2); desvioPadraoFinal(5)];
    intervalos = [intervaloConfianca(3); intervaloConfianca(6); intervaloConfianca(1); intervaloConfianca(4); intervaloConfianca(7); intervaloConfianca(2); intervaloConfianca(5)];

    mediasRazaoEntreColisoesEDensidade = mediasColisoes./medias;
    intervalosRazaoEntreColisoesEDensidade = intervalosColisoes./intervalos;

%     x = 1:1:7;
% 
%     figure
%     bar(x,mediasRazaoEntreColisoesEDensidade)
%     hold on
%     errorbar(x,mediasRazaoEntreColisoesEDensidade,intervalosRazaoEntreColisoesEDensidade,'.k')
%     set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
%     ylabel('Ratio between number of collisions and density of drones');
%     xaxis = axis;
%     %axis([xaxis(1) xaxis(2) xaxis(3) 18]);

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Razão entre densidade e número de colisões

    mediasRazaoEntreDensidadeEColisoes = medias./mediasColisoes;
    intervalosRazaoEntreDensidadeEColisoes = intervalos./intervalosColisoes;

%     x = 1:1:7;
% 
%     figure
%     bar(x,mediasRazaoEntreDensidadeEColisoes)
%     hold on
%     errorbar(x,mediasRazaoEntreDensidadeEColisoes,intervalosRazaoEntreDensidadeEColisoes,'.k')
%     set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
%     ylabel('Ratio between density of drones and number of collisions');
%     xaxis = axis;
%     %axis([xaxis(1) xaxis(2) xaxis(3) 18]);
    
    cd '..';
end

function[medias] = composeData(medias, novasMedias)
    medias = [medias novasMedias];
end

