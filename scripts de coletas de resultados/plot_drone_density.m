clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop';
%cd 'C:/Users/Fabiola/Dropbox/UNICAMP/Pós-doc/UTSim/PSUT_Drones_Simuation-Test-cases-genration';

numberOfExecutions = 30;
tempoEstavel = 1800;

mediasDensidade = [];
intervalosDensidade = [];

%cd 'summaries-FazerNada';
cd 'DoNothing constant3';
[mediasDensidadeFazerNada, intervalosDensidadeFazerNada] = calculateDroneDensity(numberOfExecutions, tempoEstavel);
[mediasDensidade] = composeData(mediasDensidade, mediasDensidadeFazerNada);
[intervalosDensidade] = composeData(intervalosDensidade, intervalosDensidadeFazerNada);

%cd '../summaries-desvio-seo-et-al';
% cd 'SeoKimKimTsourdos constant2';
% [mediasDensidadeDesvioSeoEtAl, intervalosDensidadeDesvioSeoEtAl] = calculateDroneDensity(numberOfExecutions, tempoEstavel);
% [mediasDensidade] = composeData(mediasDensidade, mediasDensidadeDesvioSeoEtAl);
% [intervalosDensidade] = composeData(intervalosDensidade, intervalosDensidadeDesvioSeoEtAl);
% 
% %cd '../summaries-desvio-10';
% cd 'SingleDrone constant2';
% [mediasDensidadeDesvio10, intervalosDensidadeDesvio10] = calculateDroneDensity(numberOfExecutions, tempoEstavel);
% [mediasDensidade] = composeData(mediasDensidade, mediasDensidadeDesvio10);
% [intervalosDensidade] = composeData(intervalosDensidade, intervalosDensidadeDesvio10);
% 
% %cd '../summaries-desvio14';
% cd 'MultiDrone constant2';
% [mediasDensidadeDesvio14, intervalosDensidadeDesvio14] = calculateDroneDensity(numberOfExecutions, tempoEstavel);
% [mediasDensidade] = composeData(mediasDensidade, mediasDensidadeDesvio14);
% [intervalosDensidade] = composeData(intervalosDensidade, intervalosDensidadeDesvio14);
 
%cd '../summaries-geodrone';
cd 'SpeedDrone constant3';
[mediasDensidadeGeoDrone, intervalosDensidadeGeoDrone] = calculateDroneDensity(numberOfExecutions, tempoEstavel);
[mediasDensidade] = composeData(mediasDensidade, mediasDensidadeGeoDrone);
[intervalosDensidade] = composeData(intervalosDensidade, intervalosDensidadeGeoDrone);

% mediasDensidade = [mediasDensidade(:,1) zeros(7,5) mediasDensidade(:,2)];
% intervalosDensidade = [intervalosDensidade(:,1) zeros(7,5) intervalosDensidade(:,2)];

figure
hBar = bar(mediasDensidade,1);   
%hBar(2).FaceColor = [0.635 0.078 0.184];
hBar(2).FaceColor = [0.466 0.674 0.188];
% compute bar centers
xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
hold on
hEB=errorbar(xBar,mediasDensidade,intervalosDensidade,'.k');

set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
xlabel('Number of drones');%, 'Fontsize', 30);
ylabel('Drone density (drones/km²)');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 21]);
legend(... %[hBar(1) hBar(7)],
    'DoNothing', ... %'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', ...
'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)
set(gcf, 'Position',  [100, 100, 500, 318]);

function[medias] = composeData(medias, novasMedias)
    medias = [medias novasMedias];
end

function[medias, intervalos] = calculateDroneDensity(numberOfExecutions, tempoEstavel)
    %cd summaries;
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    minimoFinal = [];
    maximoFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    for simulation = 3:1:9%length(foldersNames)
        cd(char(foldersNames(simulation)));

        %plot 2 summaries
        %summary = readtable(append('summary-',char(foldersNames(simulation)),'-0.txt'));
        %summary = readtable(append('summary-0.txt'));

        %figure,plot(table2array(summary(:,1)), table2array(summary(:,2)))

        %summary1 = readtable(append('summary-',char(foldersNames(simulation)),'-1.txt'));
        %summary1 = readtable(append('summary-1.txt'));

        %hold on
        %plot(table2array(summary1(:,1)), table2array(summary1(:,2)))

%         xlabel('Time (s)');
%         ylabel('Number of drones');
%         title(char(foldersNames(simulation)));

        vetorMedias = [];
        vetorMinimos = [];
        vetorMaximos = [];
        vetorIntervalosConfianca = [];
        summary = [];
        maxLengthSummary = 0;
        for summaries = 1:1:numberOfExecutions
            execution = summaries - 1;
            executionChr = int2str(execution);

            %fileName = dir(append('summary-',char(foldersNames(simulation)),'-',executionChr,'.txt'));
            fileName = dir(append('summary-',executionChr,'.txt'));
            summary3 = readtable(char(fileName.name));
            summary3 = table2array(summary3);
            
            lengthExecutionSummary = length(summary3);
%             if maxLengthSummary < lengthExecutionSummary
%                 [lengthA,~] = size(summary3);
%                 extraRows = lengthExecutionSummary - maxLengthSummary;
%                 extraRowsMatrix = NaN * ones(extraRows, 2, summaries - 1);
%                 summary = [summary; extraRowsMatrix];      
%                 maxLengthSummary = lengthExecutionSummary;
%             elseif maxLengthSummary > lengthExecutionSummary
%                 extraRows = maxLengthSummary - lengthExecutionSummary;
%                 for r = 1:1:extraRows
%                     summary3 = [summary3; NaN NaN];
%                 end
%             end
%            summary(:,:,summaries) = summary3;

            hold on
            plot(summary3(:,1), summary3(:,2))
            xlabel('Time (s)');
            ylabel('Number of drones');
            title(char(foldersNames(simulation)));

            initialTrim = 1;
            finalTrim = length(summary3);
            xaxis = axis;
            switch str2num(cell2mat(foldersNames(simulation)))
                case 200
                    initialTime = 500;
                    finalTime = 1750;
                    fxaxis = xaxis(2);
                    fyaxis = 35;
                case 100
                    initialTime = 400;
                    finalTime = 900;
                    fxaxis = 2000;
                    fyaxis = 30;
                case 50
                    initialTime = 300;
                    finalTime = 475;
                    fxaxis = 1200;
                    fyaxis = 25;
                case 20
                    initialTime = 175;
                    finalTime = 200;
                    fxaxis = 900;
                    fyaxis = 20;
                case 10
                    initialTime = 101;
                    finalTime = 111;
                    fxaxis = 350;
                    fyaxis = xaxis(4);
                otherwise
                    initialTime = 1;
                    finalTime = length(summary3);
                    fxaxis = 400;
                    fyaxis = xaxis(4);
            end

            axis([0 fxaxis xaxis(3) fyaxis]);

            if cell2mat(foldersNames(simulation)) > 10
                for timeStep = 1:1:length(summary3)
                    if summary3(timeStep,1) > initialTime
                        initialTrim = timeStep;
                        break;
                    end
                end

                for timeStep = round(0.5*length(summary3)):1:length(summary3)
                    if summary3(timeStep,1) > finalTime
                        finalTrim = timeStep;
                        break;
                    end
                end
            end

            summary3 = summary3(initialTrim:finalTrim,:);

            %plot(summary3(:,1), summary3(:,2))

            vetorMedias = [vetorMedias; mean(summary3(:,2))];
            vetorMinimos = [vetorMinimos; min(summary3(:,2))];
            vetorMaximos = [vetorMaximos; max(summary3(:,2))];
        end
%         axis([0 tempoEstavel 0 30])
%         
%         mediaPorTempo = [];
%         for time = 1:1:tempoEstavel
%             for execution = 1:1:numberOfExecutions
%                 for timeStamp = 1:1:length(summary)
%                     if ((summary(timeStamp,1,execution) > (time - 0.5)) && (summary(timeStamp,1,execution) < (time + 0.5)))
%                         mediaPorTempo(time,2,execution) = summary(timeStamp,2,execution);
%                         break;
%                     end
%                 end
%             end
%         end
        
%         mediaPorTempo2 = [];
%         for time = 1:1:tempoEstavel
%             mediaPorTempo2 = [mediaPorTempo2; mean(mediaPorTempo(time,2,:))];
%         end
%         figure, plot(mediaPorTempo2)
%         xlabel('Time (s)');
%         ylabel('Number of drones');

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

    x = 1:1:7;

    figure
    bar(x,medias)
    hold on
    errorbar(x,medias,intervalos,'.k')
    set(gca, 'XTickLabel',{'2','5','10','20','50','100','200'})
    xlabel('Number of drones');
    ylabel('Drone density');
    xaxis = axis;
    axis([xaxis(1) xaxis(2) xaxis(3) 21]);
    set(gca,'fontname','times','Fontsize', 12)
    set(gcf, 'Position',  [100, 100, 500, 318])
    % bar(minimos)
    % bar(maximos)
    % bar(desvios)
    % bar(intervalos)
    
    cd '../..';
end


