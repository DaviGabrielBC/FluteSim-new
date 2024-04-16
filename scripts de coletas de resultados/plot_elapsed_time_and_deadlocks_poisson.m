clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop'; %/Resultados Extensão de Artigo CoUrb 2022 - Taxa de chegadas Poisson';

numberOfExecutions = 30;

medias = [];
intervalos = [];
numeroImpasses = [];
intervaloConfiancaImpasses = [];
cd 'DoNothing poisson12';
[mediaFazerNada, intervalosFazerNada, numeroImpassesFazerNada, intervalosImpassesFazerNada] = calculateElapsedTime(...
    numberOfExecutions);
[medias] = composeData(medias, mediaFazerNada);
[intervalos] = composeData(intervalos, intervalosFazerNada);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesFazerNada);
[intervaloConfiancaImpasses] = composeData(intervaloConfiancaImpasses, intervalosImpassesFazerNada);
cd '../SeoKimKimTsourdos poisson13';
[mediaSeoEtAl, intervalosSeoEtAl, numeroImpassesSeoEtAl, intervalosImpassesSeoEtAl] = calculateElapsedTime(...
    numberOfExecutions);
[medias] = composeData(medias, mediaSeoEtAl);
[intervalos] = composeData(intervalos, intervalosSeoEtAl);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesSeoEtAl);
[intervaloConfiancaImpasses] = composeData(intervaloConfiancaImpasses, intervalosImpassesSeoEtAl);
cd '../SingleDrone poisson12';
[mediaDesvio10, intervalosDesvio10, numeroImpassesDesvio10, intervalosImpassesDesvio10] = calculateElapsedTime(...
    numberOfExecutions);
[medias] = composeData(medias, mediaDesvio10);
[intervalos] = composeData(intervalos, intervalosDesvio10);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesDesvio10);
[intervaloConfiancaImpasses] = composeData(intervaloConfiancaImpasses, intervalosImpassesDesvio10);
cd '../MultiDrone poisson12';
[mediaDesvio14, intervalosDesvio14, numeroImpassesDesvio14, intervalosImpassesDesvio14] = calculateElapsedTime(...
    numberOfExecutions);
[medias] = composeData(medias, mediaDesvio14);
[intervalos] = composeData(intervalos, intervalosDesvio14);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesDesvio14);
[intervaloConfiancaImpasses] = composeData(intervaloConfiancaImpasses, intervalosImpassesDesvio14);
cd '../SpeedDrone poisson12';
[mediaGeoDrone, intervalosGeoDrone, numeroImpassesGeoDrone, intervalosImpassesGeoDrone] = calculateElapsedTime(...
    numberOfExecutions);
[medias] = composeData(medias, mediaGeoDrone);
[intervalos] = composeData(intervalos, intervalosGeoDrone);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesGeoDrone);
[intervaloConfiancaImpasses] = composeData(intervaloConfiancaImpasses, intervalosImpassesGeoDrone);
cd '..';

figure
hBar = bar(medias,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,medias,intervalos,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate of drones (drones/min.)');%, 'Fontsize', 30);
ylabel('Elapsed time (s)');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)

figure
hBar = bar(numeroImpasses,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,numeroImpasses,intervaloConfiancaImpasses,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate of drones (drones/min.)');%, 'Fontsize', 30);
ylabel('Number of drones in deadlocks');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 1]);
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)

function[medias] = composeData(medias, novasMedias)
    medias = [medias novasMedias];
end

function[medias, intervalosConfianca, mediaImpasses, intervaloConfiancaImpasses] = calculateElapsedTime(numberOfExecutions)
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    medias = [];
    desvioPadrao = [];
    intervalosConfianca = [];
    
    mediaImpasses = [];
    desvioPadraoImpasses = [];
    intervaloConfiancaImpasses = [];
    
    if (length(foldersNames) - 1 < 3)
        final = 3;
    else
        final = length(foldersNames) - 1;
    end
    
    for simulation = 3:1:final
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        elapsedTime = table2array(finalSimulationData(1:numberOfExecutions,2));
        
        media = mean(elapsedTime);

        medias = [medias; media];
        desvioPadrao = [desvioPadrao; std(elapsedTime)];
        intervalosConfianca = [intervalosConfianca; 0.357838829*desvioPadrao(length(desvioPadrao))];
        
        deadlocks = table2array(finalSimulationData(1:numberOfExecutions,935:964));
        
        totalDeadlocks = zeros(numberOfExecutions, 1);
        for execution = 1:1:numberOfExecutions
            
            % eliminar NaN das contas
            for drones = 1:1:length(deadlocks)
                if (isnan(deadlocks(drones, execution)))
                    break;
                end
            end            
            if (drones ~= length(deadlocks) || isnan(deadlocks(drones, execution)))
                drones = drones - 1;
            end
            
            for interval = 1:1:drones
                totalDeadlocks(execution) = totalDeadlocks(execution) + deadlocks(interval,execution);
            end            
        end
        
        mediaImpasses = [mediaImpasses; mean(totalDeadlocks)];
        desvioPadraoImpasses = [desvioPadraoImpasses; std(totalDeadlocks)];
        intervaloConfiancaImpasses = [intervaloConfiancaImpasses; 0.357838829*desvioPadraoImpasses(length(...
            desvioPadraoImpasses))];
        
        cd '..';
    end
    
    cd '..';
end


