clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop';

medias = [];
intervalos = [];
matrizPreenchida = false;
cd 'DoNothing constant3';
[mediaFazerNada, intervalosFazerNada] = calculateNumberOfCollisionsPerSituation();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada, matrizPreenchida);
cd '../SeoKimKimTsourdos constant3';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfCollisionsPerSituation();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl, matrizPreenchida);
cd '../SingleDrone constant3';
[mediaDesvio10, intervalosDesvio10] = calculateNumberOfCollisionsPerSituation();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10, matrizPreenchida);
cd '../MultiDrone constant3';
[mediaDesvio14, intervalosDesvio14] = calculateNumberOfCollisionsPerSituation();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14, matrizPreenchida);
cd '../SpeedDrone constant3';
[mediaGeoDrone, intervalosGeoDrone] = calculateNumberOfCollisionsPerSituation();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone, matrizPreenchida);

% cd 'FazerNada poisson2';
% [mediaFazerNada, intervalosFazerNada] = calculateNumberOfCollisionsPerSituation();
% [medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada, matrizPreenchida);
% cd '../SeoEtAl poisson2';
% [mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfCollisionsPerSituation();
% [medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl, matrizPreenchida);
% cd '../SingleDrone poisson2';
% [mediaDesvio10, intervalosDesvio10] = calculateNumberOfCollisionsPerSituation();
% [medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10, matrizPreenchida);
% cd '../MultiDrone poisson2';
% [mediaDesvio14, intervalosDesvio14] = calculateNumberOfCollisionsPerSituation();
% [medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14, matrizPreenchida);
% cd '../SpeedDrone poisson2';
% [mediaGeoDrone, intervalosGeoDrone] = calculateNumberOfCollisionsPerSituation();
% [medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone, matrizPreenchida);

cd '..';

for numberOfDrones = 1:1:7
    figure

    medias2D(:,:) = medias(:,numberOfDrones,:);
    intervalos2D(:,:) = intervalos(:,numberOfDrones,:);
    hBar = bar(medias2D,1); 
%     hBar(2).FaceColor = [0.494 0.184 0.556];
%     hBar(3).FaceColor = [0.466 0.674 0.188];
%     hBar(4).FaceColor = [0.301 0.745 0.933];
%     hBar(5).FaceColor = [0.635 0.078 0.184];
    % compute bar centers
    xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
    hold on
    hEB=errorbar(xBar,medias2D,intervalos2D,'.k');
    hEB=get(hEB, 'Bar');

    set(gca, 'XTickLabel',{'Takeoff','Landing','Landing and takeoff','Cruise'})
    ylabel('Number of collisions');
    xaxis = axis;
    axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
    legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
    set(gca,'fontname','times','Fontsize', 13)
    set(gcf, 'Position',  [100, 100, 600, 382])
end

function[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, novasMedias, novosIntervalos, matrizPreenchida)
    [d1, d2, d3] = size(medias);
    if (d3 == 1 && matrizPreenchida == false)
        matrizPreenchida = true;
    else
        d3 = d3 + 1;
    end
    medias(:, :, d3) = novasMedias;
    intervalos(:, :, d3) = novosIntervalos;
end

function[medias, intervalos] = calculateNumberOfCollisionsPerSituation()
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    for simulation = 3:1:(length(foldersNames)-1)
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        numeroDeColisoesPorSituacao = table2array(finalSimulationData(:,363:422));
        
        totalDeColisoesPorSituacaoPorExecucao = [];
        for execution = 1:2:60
            totalDeColisoesPorSituacao = zeros(21,1);           
            
            % eliminar NaN das contas
            for drones = 1:1:length(numeroDeColisoesPorSituacao)
                if (isnan(numeroDeColisoesPorSituacao(drones, execution)))
                    break;
                end
            end            
            if (drones ~= length(numeroDeColisoesPorSituacao) || isnan(numeroDeColisoesPorSituacao(drones, execution)))
                drones = drones - 1;
            end
            
            % cria um vetor de colisões por situação de colisão (21 situações)
            for collisions = 1:1:drones
                totalDeColisoesPorSituacao = atualizaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, ...
                    numeroDeColisoesPorSituacao, collisions, execution);
            end
            
            totalDeColisoesPorSituacaoPorExecucao = [totalDeColisoesPorSituacaoPorExecucao totalDeColisoesPorSituacao];
        end        

        vetorMedias = [];
        vetorDesvioPadrao = [];
        vetorIntervaloConfianca = [];
        for situacaoDeColisao = 1:1:21
            vetorMedias = [vetorMedias; mean(totalDeColisoesPorSituacaoPorExecucao(situacaoDeColisao,:))];
            vetorDesvioPadrao = [vetorDesvioPadrao; std(totalDeColisoesPorSituacaoPorExecucao(situacaoDeColisao,:))];
            vetorIntervaloConfianca = [vetorIntervaloConfianca; 0.357838829*vetorDesvioPadrao(length(vetorDesvioPadrao))];
        end
        
        % Transforma as 21 situações de colisão nas 4 situações das figuras dos artigos
        [mediaSituacoes, desvioPadraoSituacoes, intervaloConfiancaSituacoes] = sintetizaSituacoesDeColisao(vetorMedias, ...
            vetorDesvioPadrao, vetorIntervaloConfianca);
        
        mediaFinal = [mediaFinal mediaSituacoes];
        desvioPadraoFinal = [desvioPadraoFinal desvioPadraoSituacoes];
        intervaloConfianca = [intervaloConfianca intervaloConfiancaSituacoes];

        cd '..';
    end

    medias = [mediaFinal(:,3) mediaFinal(:,6) mediaFinal(:,1) mediaFinal(:,4) mediaFinal(:,7) mediaFinal(:,2) mediaFinal(:,5)];
    desvios = [desvioPadraoFinal(:,3) desvioPadraoFinal(:,6) desvioPadraoFinal(:,1) desvioPadraoFinal(:,4) desvioPadraoFinal(:,7) desvioPadraoFinal(:,2) desvioPadraoFinal(:,5)];
    intervalos = [intervaloConfianca(:,3) intervaloConfianca(:,6) intervaloConfianca(:,1) intervaloConfianca(:,4) intervaloConfianca(:,7) intervaloConfianca(:,2) intervaloConfianca(:,5)];
    
    cd '..';
end

function[verdadeiro] = verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, a, b)
    if ((numeroDeColisoesPorSituacao(collisions, execution) == a && ...
            numeroDeColisoesPorSituacao(collisions, execution + 1) == b) || ...
            (numeroDeColisoesPorSituacao(collisions, execution) == b && ...
            numeroDeColisoesPorSituacao(collisions, execution + 1) == a))
        verdadeiro = true;
    else
        verdadeiro = false;
    end
end

function[totalDeColisoesPorSituacao] = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, posicao)
    totalDeColisoesPorSituacao(posicao) = totalDeColisoesPorSituacao(posicao) + 1;
end

function[totalDeColisoesPorSituacao] = atualizaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, ...
    numeroDeColisoesPorSituacao, collisions, execution)
    if (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 4, 1))
        % 4 com 1 ou 1 com 4 (volta com ida ou ida com volta) - Posicao 21
        totalDeColisoesPorSituacao(21) = totalDeColisoesPorSituacao(21) + 1;
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 5, 0))
        % 5 com 0 ou 0 com 5 (pouso com decolagem ou decolagem com pouso) - Posicao 1
        totalDeColisoesPorSituacao(1) = totalDeColisoesPorSituacao(1) + 1;
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 1, 1))
        % 1 com 1 (ida com ida) - Posicao 2
        totalDeColisoesPorSituacao(2) = totalDeColisoesPorSituacao(2) + 1;
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 4, 4))
        % 4 com 4 (volta com volta) - Posicao 3
        totalDeColisoesPorSituacao(3) = totalDeColisoesPorSituacao(3) + 1;
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 4, 0))
        % 4 com 0 ou 0 com 4 (volta com decolagem ou decolagem com volta) - Posicao 4
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 4);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 4, 3))
        % 4 com 3 ou 3 com 4 (volta com decolagem da entrega ou decolagem da entrega com volta) - Posicao 5
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 5);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 3, 1))
        % 3 com 1 ou 1 com 3 (decolagem da entrega com ida ou ida com decolagem da entrega) - Posicao 6
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 6);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 1, 2))
        % 1 com 2 ou 2 com 1 (ida com pouso da entrega ou pouso da entrega com ida) - Posicao 7
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 7);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 0, 0))
        % 0 com 0 (decolagem com decolagem) - Posicao 8
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 8);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 5, 1))
        % 5 com 1 ou 1 com 5 (pouso com ida ou ida com pouso) - Posicao 9
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 9);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 2, 5))
        % 2 com 5 ou 5 com 2 (pouso da entrega com pouso ou pouso com pouso da entrega) - Posicao 10
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 10);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 3, 0))
        % 3 com 0 ou 0 com 3 (decolagem da entrega com decolagem ou decolagem com decolagem da entrega) - Posicao 11
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 11);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 5, 4))
        % 5 com 4 ou 4 com 5 (pouso com volta ou volta com pouso) - Posicao 12
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 12);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 5, 5))
        % 5 com 5 (pouso com pouso) - Posicao 13
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 13);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 2, 2))
        % 2 com 2 (pouso da entrega com pouso da entrega) - Posicao 14
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 14);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 0, 1))
        % 0 com 1 ou 1 com 0 (decolagem com ida ou ida com decolagem) - Posicao 15
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 15);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 0, 2))
        % 0 com 2 ou 2 com 0 (decolagem com pouso da entrega ou pouso da entrega com decolagem) - Posicao 16
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 16);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 2, 3))
        % 2 com 3 ou 3 com 2 (pouso da entrega com decolagem da entrega ou decolagem da entrega com pouso da entrega) - Posicao 17
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 17);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 2, 4))
        % 2 com 4 ou 4 com 2 (pouso da entrega com volta ou volta com pouso da entrega) - Posicao 18
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 18);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 3, 3))
        % 3 com 3 (decolagem da entrega com decolagem da entrega) - Posicao 19
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 19);
    elseif (verificaSituacaoDeColisao(numeroDeColisoesPorSituacao, collisions, execution, 3, 5))
        % 3 com 5 ou 5 com 3 (decolagem da entrega com pouso ou pouso com decolagem da entrega) - Posicao 20
        totalDeColisoesPorSituacao = incrementaTotalDeColisoesPorSituacao(totalDeColisoesPorSituacao, 20);
    end
end

function[mediaSituacoes, desvioPadraoSituacoes, intervaloConfiancaSituacoes] = sintetizaSituacoesDeColisao(vetorMedias, ...
    vetorDesvioPadrao, vetorIntervaloConfianca)

    mediaSituacoes = zeros(4,1);
    desvioPadraoSituacoes = zeros(4,1);
    intervaloConfiancaSituacoes = zeros(4,1);

    % Cruzeiro com decolagem (Fig. 1)
    mediaSituacoes(1,1) = vetorMedias(4,1) + vetorMedias(5,1) + vetorMedias(6,1) + vetorMedias(15,1);
    desvioPadraoSituacoes(1,1) = vetorDesvioPadrao(4,1) + vetorDesvioPadrao(5,1) + vetorDesvioPadrao(6,1) + ...
        vetorDesvioPadrao(15,1);
    intervaloConfiancaSituacoes(1,1) = vetorIntervaloConfianca(4,1) + vetorIntervaloConfianca(5,1) + ...
        vetorIntervaloConfianca(6,1) + vetorIntervaloConfianca(15,1);

    % Cruzeiro com pouso (Fig. 2)
    mediaSituacoes(2,1) = vetorMedias(7,1) + vetorMedias(9,1) + vetorMedias(12,1) + vetorMedias(18,1);
    desvioPadraoSituacoes(2,1) = vetorDesvioPadrao(7,1) + vetorDesvioPadrao(9,1) + vetorDesvioPadrao(12,1) + ...
        vetorDesvioPadrao(18,1);
    intervaloConfiancaSituacoes(2,1) = vetorIntervaloConfianca(7,1) + vetorIntervaloConfianca(9,1) + ...
        vetorIntervaloConfianca(12,1) + vetorIntervaloConfianca(18,1);

    % Pouso com decolagem (Fig. 3)
    mediaSituacoes(3,1) = vetorMedias(1,1) + vetorMedias(8,1) + vetorMedias(10,1) + vetorMedias(11,1) + ...
        vetorMedias(13,1) + vetorMedias(14,1) + vetorMedias(16,1) + vetorMedias(17,1) + vetorMedias(19,1) + ...
        vetorMedias(20,1);
    desvioPadraoSituacoes(3,1) = vetorDesvioPadrao(1,1) + vetorDesvioPadrao(8,1) + vetorDesvioPadrao(10,1) + ...
        vetorDesvioPadrao(11,1) + vetorDesvioPadrao(13,1) + vetorDesvioPadrao(14,1) + vetorDesvioPadrao(16,1) + ...
        vetorDesvioPadrao(17,1) + vetorDesvioPadrao(19,1) + vetorDesvioPadrao(20,1);
    intervaloConfiancaSituacoes(3,1) = vetorIntervaloConfianca(1,1) + vetorIntervaloConfianca(8,1) + ...
        vetorIntervaloConfianca(10,1) + vetorIntervaloConfianca(11,1) + vetorIntervaloConfianca(13,1) + ...
        vetorIntervaloConfianca(14,1) + vetorIntervaloConfianca(16,1) + vetorIntervaloConfianca(17,1) + ...
        vetorIntervaloConfianca(19,1) + vetorIntervaloConfianca(20,1);        

    % Cruzeiro (Fig. 4)
    mediaSituacoes(4,1) = vetorMedias(21,1) + vetorMedias(2,1) + vetorMedias(3,1);
    desvioPadraoSituacoes(4,1) = vetorDesvioPadrao(21,1) + vetorDesvioPadrao(2,1) + vetorDesvioPadrao(3,1);
    intervaloConfiancaSituacoes(4,1) = vetorIntervaloConfianca(21,1) + vetorIntervaloConfianca(2,1) + ...
        vetorIntervaloConfianca(3,1);           
end
