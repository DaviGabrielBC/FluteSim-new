clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop';

medias = [];
intervalos = [];
cd 'Fazer nada altitude 30';
[mediaFazerNada, intervalosFazerNada] = calculateNumberOfCollisions();
[medias, intervalos] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada);
cd '../SimulationResults - desvio aleatorio';
[mediaDesvioAleatorio, intervalosDesvioAleatorio] = calculateNumberOfCollisions();
[medias, intervalos] = composeData(medias, intervalos, mediaDesvioAleatorio, intervalosDesvioAleatorio);
cd '../Desvio à direita altitude 30';
[mediaDesvioADireita, intervalosDesvioADireita] = calculateNumberOfCollisions();
[medias, intervalos] = composeData(medias, intervalos, mediaDesvioADireita, intervalosDesvioADireita);
cd '../SimulationResults - desvio seo et al';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfCollisions();
[medias, intervalos] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl);
cd '../SimulationResults - desvio 10';
[mediaDesvio10, intervalosDesvio10] = calculateNumberOfCollisions();
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10);
cd '../SimulationResults - desvio 14';
[mediaDesvio14, intervalosDesvio14] = calculateNumberOfCollisions();
[medias, intervalos] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14);
cd '../GeoDrone altitude 30';
[mediaGeoDrone, intervalosGeoDrone] = calculateNumberOfCollisions();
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
ylabel('Number of collisions');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 55]);
legend('DoNothing', 'Random', 'Rightward', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)
% portugues
% xlabel('Número de drones');%, 'Fontsize', 30);
% ylabel('Número de colisões');
% legend('FazerNada', 'Aleatório', 'À Direita', 'SeoKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

function[medias, intervalos] = composeData(medias, intervalos, novasMedias, novosIntervalos)
    medias = [medias novasMedias];
    intervalos = [intervalos novosIntervalos];
end

function[medias, intervalos] = calculateNumberOfCollisions()
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    for simulation = 3:1:(length(foldersNames)-1)
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        numeroDeColisoes = table2array(finalSimulationData(1:30,1));
        
        switch simulation
            case 3
                numeroDeDrones = 10;
            case 4
                numeroDeDrones = 100;
            case 5
                numeroDeDrones = 2;
            case 6
                numeroDeDrones = 20;
            case 7
                numeroDeDrones = 200;
            case 8
                numeroDeDrones = 5;
            case 9
                numeroDeDrones = 50;
        end
        
        numeroDeColisoes = numeroDeDrones - numeroDeColisoes;

        media = mean(numeroDeColisoes);

        mediaFinal = [mediaFinal; media];
        desvioPadraoFinal = [desvioPadraoFinal; std(numeroDeColisoes)];
        intervaloConfianca = [intervaloConfianca; 0.357838829*desvioPadraoFinal(length(desvioPadraoFinal))];

        cd '..';
    end

    medias = [mediaFinal(3); mediaFinal(6); mediaFinal(1); mediaFinal(4); mediaFinal(7); mediaFinal(2); mediaFinal(5)];
    desvios = [desvioPadraoFinal(3); desvioPadraoFinal(6); desvioPadraoFinal(1); desvioPadraoFinal(4); desvioPadraoFinal(7); desvioPadraoFinal(2); desvioPadraoFinal(5)];
    intervalos = [intervaloConfianca(3); intervaloConfianca(6); intervaloConfianca(1); intervaloConfianca(4); intervaloConfianca(7); intervaloConfianca(2); intervaloConfianca(5)];
    
    cd '..';
end


