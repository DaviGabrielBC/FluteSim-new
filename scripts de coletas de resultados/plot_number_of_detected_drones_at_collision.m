clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop';

medias = [];
intervalos = [];
cd 'DoNothing constant3';
[mediaFazerNada, intervalosFazerNada] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
cd '../SeoKimKimTsourdos constant3';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SingleDrone constant3';
[mediaDesvio10, intervalosDesvio10] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
cd '../MultiDrone constant3';
[mediaDesvio14, intervalosDesvio14] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
cd '../SpeedDrone constant3';
[mediaGeoDrone, intervalosGeoDrone] = calculateNumberOfDetectedDronesAtCollision();
[medias, intervalos] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone);
cd '..';

figure
hBar = bar(medias,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,medias,intervalos,'.k');

set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
xlabel('Number of drones');%, 'Fontsize', 30);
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

    mediaFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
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


