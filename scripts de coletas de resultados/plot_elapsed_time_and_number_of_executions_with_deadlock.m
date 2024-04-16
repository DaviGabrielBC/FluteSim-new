clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop';

medias = [];
intervalos = [];
numeroImpasses = [];
cd 'DoNothing constant3';
[mediaFazerNada, intervalosFazerNada, numeroImpassesFazerNada] = calculateElapsedTime();
[medias] = composeData(medias, mediaFazerNada);
[intervalos] = composeData(intervalos, intervalosFazerNada);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesFazerNada);
cd '../Random constant2';
[mediaDesvioAleatorio, intervalosDesvioAleatorio, numeroImpassesDesvioAleatorio] = calculateElapsedTime();
[medias] = composeData(medias, mediaDesvioAleatorio);
[intervalos] = composeData(intervalos, intervalosDesvioAleatorio);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesDesvioAleatorio);
cd '../Rightward constant3';
[mediaDesvioADireita, intervalosDesvioADireita, numeroImpassesDesvioADireita] = calculateElapsedTime();
[medias] = composeData(medias, mediaDesvioADireita);
[intervalos] = composeData(intervalos, intervalosDesvioADireita);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesDesvioADireita);
cd '../SeoKimKimTsourdos constant3';
[mediaSeoEtAl, intervalosSeoEtAl, numeroImpassesSeoEtAl] = calculateElapsedTime();
[medias] = composeData(medias, mediaSeoEtAl);
[intervalos] = composeData(intervalos, intervalosSeoEtAl);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesSeoEtAl);
cd '../SingleDrone constant3';
[mediaDesvio10, intervalosDesvio10, numeroImpassesDesvio10] = calculateElapsedTime();
[medias] = composeData(medias, mediaDesvio10);
[intervalos] = composeData(intervalos, intervalosDesvio10);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesDesvio10);
cd '../MultiDrone constant3';
[mediaDesvio14, intervalosDesvio14, numeroImpassesDesvio14] = calculateElapsedTime();
[medias] = composeData(medias, mediaDesvio14);
[intervalos] = composeData(intervalos, intervalosDesvio14);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesDesvio14);
cd '../SpeedDrone constant3';
[mediaGeoDrone, intervalosGeoDrone, numeroImpassesGeoDrone] = calculateElapsedTime();
[medias] = composeData(medias, mediaGeoDrone);
[intervalos] = composeData(intervalos, intervalosGeoDrone);
[numeroImpasses] = composeData(numeroImpasses, numeroImpassesGeoDrone);
cd '..';

figure
hBar = bar(medias,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,medias,intervalos,'.k');

set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
xlabel('Number of drones');%, 'Fontsize', 30);
ylabel('Elapsed time (s)');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'Random', 'Rightward', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

figure
hBar = bar(numeroImpasses,1);   
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres

set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
xlabel('Number of drones');%, 'Fontsize', 30);
ylabel('Number of executions with deadlocks');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 8]);
legend('DoNothing', 'Random', 'Rightward', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

function[medias] = composeData(medias, novasMedias)
    medias = [medias novasMedias];
end

function[medias, intervalos, numeroImpassesFinal] = calculateElapsedTime()
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    numeroImpassesFinal = [];
    
    if (length(foldersNames) - 1 < 3)
        final = 3;
    else
        final = length(foldersNames) - 1;
    end
    
    for simulation = 3:1:final
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        elapsedTime = table2array(finalSimulationData(1:30,2));
        
        media = mean(elapsedTime);

        mediaFinal = [mediaFinal; media];
        desvioPadraoFinal = [desvioPadraoFinal; std(elapsedTime)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal(length(desvioPadraoFinal))];
        
        numberOfDeadlocks = 0;
        for execution = 1:1:30
            if (elapsedTime(execution) >= 1200)
                numberOfDeadlocks = numberOfDeadlocks + 1;
            end
        end
        
        numeroImpassesFinal = [numeroImpassesFinal; numberOfDeadlocks];
        
        cd '..';
    end

    medias = [mediaFinal(3); mediaFinal(6); mediaFinal(1); mediaFinal(4); mediaFinal(7); mediaFinal(2); mediaFinal(5)];
    desvios = [desvioPadraoFinal(3); desvioPadraoFinal(6); desvioPadraoFinal(1); desvioPadraoFinal(4); desvioPadraoFinal(7); ...
        desvioPadraoFinal(2); desvioPadraoFinal(5)];
    intervalos = [intervaloConfianca(3); intervaloConfianca(6); intervaloConfianca(1); intervaloConfianca(4); ...
        intervaloConfianca(7); intervaloConfianca(2); intervaloConfianca(5)];
    numeroImpassesFinal = [numeroImpassesFinal(3); numeroImpassesFinal(6); numeroImpassesFinal(1); numeroImpassesFinal(4); ...
        numeroImpassesFinal(7); numeroImpassesFinal(2); numeroImpassesFinal(5)];
    
    cd '..';
end


