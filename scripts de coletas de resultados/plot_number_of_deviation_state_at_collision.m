clear all, close all, clc;

cd 'C:/Users/Fabiola/Desktop';

medias = [];
intervalos = [];
matrizPreenchida = false;
cd 'DoNothing constant3';
[mediaFazerNada, intervalosFazerNada] = calculateNumberOfDeviationStateAtCollision();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaFazerNada, intervalosFazerNada, matrizPreenchida);
cd '../SeoKimKimTsourdos constant3';
[mediaSeoEtAl, intervalosSeoEtAl] = calculateNumberOfDeviationStateAtCollision();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaSeoEtAl, intervalosSeoEtAl, matrizPreenchida);
cd '../SingleDrone constant3';
[mediaDesvio10, intervalosDesvio10] = calculateNumberOfDeviationStateAtCollision();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaDesvio10, intervalosDesvio10, matrizPreenchida);
cd '../MultiDrone constant3';
[mediaDesvio14, intervalosDesvio14] = calculateNumberOfDeviationStateAtCollision();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaDesvio14, intervalosDesvio14, matrizPreenchida);
cd '../SpeedDrone constant3';
[mediaGeoDrone, intervalosGeoDrone] = calculateNumberOfDeviationStateAtCollision();
[medias, intervalos, matrizPreenchida] = composeData(medias, intervalos, mediaGeoDrone, intervalosGeoDrone, matrizPreenchida);
cd '..';

for numberOfDrones = 1:1:7
    figure
    medias2D(:,:) = medias(:,numberOfDrones,:);
    intervalos2D(:,:) = intervalos(:,numberOfDrones,:);
    hBar = bar(medias2D,1);   
    % compute bar centers
    xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
    hold on
    hEB=errorbar(xBar,medias2D,intervalos2D,'.k');

    %set(gca, 'XTickLabel',{'No deviation','Both in horizontal deviation','Horizontal with vertical deviation','Horizontal deviation with deviation interrupt','Both in vertical deviation', 'Vertical deviation with deviation interrupt', 'Both in deviation interrupt', 'No deviation with horizontal deviation', 'No deviation with vertical deviation', 'No deviation with deviation interrupt'})
    set(gca, 'XTickLabel',{'F F','H H','H V','V V', 'F H','F V'})
    ylabel('Number of colliding drones');
    xaxis = axis;
    axis([xaxis(1) xaxis(2) 0 21]);
    legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
    set(gca,'fontname','times','Fontsize', 13)
    set(gcf, 'Position',  [100, 100, 600, 382])
    % portugues
    %ylabel('Número de drones colidentes');
    %legend('FazerNada', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');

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

function[medias, intervalos] = calculateNumberOfDeviationStateAtCollision()
    cd SimulationResults;
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    mediaFinal = [];
    desvioPadraoFinal = [];
    intervaloConfianca = [];
    for simulation = 3:1:(length(foldersNames)-1)
        cd(char(foldersNames(simulation)));

        finalSimulationData = readtable('finalSimulationData.txt');

        estadoDoDesvioNaColisao = table2array(finalSimulationData(:,814:873));%874:933));
        
        totalDeEstadoDoDesvioNaColisaoPorExecucao = [];
        for execution = 1:2:60
            
            % eliminar NaN das contas
            [numeroDeDrones,~] = size(estadoDoDesvioNaColisao);
            for drones = 1:1:numeroDeDrones
                if (isnan(estadoDoDesvioNaColisao(drones, execution)))
                    break;
                end
            end            
            if (drones ~= numeroDeDrones || isnan(estadoDoDesvioNaColisao(drones, execution)))
                drones = drones - 1;
            end
            
            % cria um vetor de estados de desvio na colisão (10 estados (pares de 4 estados))
            numeroDeEstados = 10;
            totalDeEstadoDoDesvioNaColisao = zeros(numeroDeEstados,1);   
            for collisions = 1:1:drones
                totalDeEstadoDoDesvioNaColisao = atualizaTotalDeEstadoDoDesvioNaColisao(totalDeEstadoDoDesvioNaColisao, ...
                    estadoDoDesvioNaColisao, collisions, execution);
            end
            
%             totalDeEstadoDoDesvioNaColisaoReordenado = [totalDeEstadoDoDesvioNaColisao(10); totalDeEstadoDoDesvioNaColisao(1); ...
%                 totalDeEstadoDoDesvioNaColisao(2); totalDeEstadoDoDesvioNaColisao(3); totalDeEstadoDoDesvioNaColisao(4); ...
%                 totalDeEstadoDoDesvioNaColisao(5); totalDeEstadoDoDesvioNaColisao(6); totalDeEstadoDoDesvioNaColisao(7); ...
%                 totalDeEstadoDoDesvioNaColisao(8); 
%                 totalDeEstadoDoDesvioNaColisao(9)];
            
            totalDeEstadoDoDesvioNaColisaoPorExecucao = [totalDeEstadoDoDesvioNaColisaoPorExecucao ...
                totalDeEstadoDoDesvioNaColisao];
        end        

        vetorMedias = [];
        vetorDesvioPadrao = [];
        vetorIntervaloConfianca = [];
        for estadoDoDesvioNaColisao = 1:1:numeroDeEstados
            vetorMedias = [vetorMedias; mean(totalDeEstadoDoDesvioNaColisaoPorExecucao(estadoDoDesvioNaColisao,:))];
            vetorDesvioPadrao = [vetorDesvioPadrao; std(totalDeEstadoDoDesvioNaColisaoPorExecucao(estadoDoDesvioNaColisao,:))];
            vetorIntervaloConfianca = [vetorIntervaloConfianca; 0.357838829*vetorDesvioPadrao(length(vetorDesvioPadrao))];
        end
        
        % Transforma os 10 estados de desvio em 6 estados para remover os casos de interrupção de desvio
        [mediaSituacoes, desvioPadraoSituacoes, intervaloConfiancaSituacoes] = sintetizaEstadosDeDesvio(vetorMedias, ...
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

function[totalDeEstadoDoDesvioNaColisao] = atualizaTotalDeEstadoDoDesvioNaColisao(totalDeEstadoDoDesvioNaColisao, ...
    numeroDeEstadoDoDesvioNaColisao, collisions, execution)
    % -1: não está desviando; 0: desvio horizontal; 1: desvio vertical; 2: interrupção do desvio
    if (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, -1, -1))
        % -1 com -1 (não está desviando) - Posicao 10
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 10);
    elseif (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, 0, 0))
        % 0 com 0 (ambos em desvio horizontal) - Posicao 1
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 1);
    elseif (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, 0, 1))
        % 0 com 1 (desvio horizontal com vertical) - Posicao 2
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 2);
    elseif (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, 0, 2))
        % 0 com 2 (desvio horizontal com interrupção do desvio) - Posicao 3
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 3);
    elseif (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, 1, 1))
        % 1 com 1 (ambos em desvio vertical) - Posicao 4
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 4);
    elseif (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, 1, 2))
        % 1 com 2 (desvio vertical com interrupção do desvio) - Posicao 5
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 5);
    elseif (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, 2, 2))
        % 2 com 2 (ambos em interrupção do desvio) - Posicao 6
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 6);
    elseif (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, -1, 0))
        % -1 com 0 (sem desvio com desvio horizontal) - Posicao 7
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 7);
    elseif (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, -1, 1))
        % -1 com 1 (sem desvio com desvio vertical) - Posicao 8
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 8);
    elseif (verificaSituacaoDeColisao(numeroDeEstadoDoDesvioNaColisao, collisions, execution, -1, 2))
        % -1 com 2 (sem desvio com interrupção do desvio) - Posicao 9
        totalDeEstadoDoDesvioNaColisao = incrementaTotalDeColisoesPorSituacao(totalDeEstadoDoDesvioNaColisao, 9);
    end
end

function[mediaSituacoes, desvioPadraoSituacoes, intervaloConfiancaSituacoes] = sintetizaEstadosDeDesvio(vetorMedias, ...
    vetorDesvioPadrao, vetorIntervaloConfianca)

    mediaSituacoes = zeros(6,1);
    desvioPadraoSituacoes = zeros(6,1);
    intervaloConfiancaSituacoes = zeros(6,1);
    
    % 'F F',
    mediaSituacoes(1,1) = vetorMedias(10,1);
    desvioPadraoSituacoes(1,1) = vetorDesvioPadrao(10,1);
    intervaloConfiancaSituacoes(1,1) = vetorIntervaloConfianca(10,1);
    
    % 'H H',
    mediaSituacoes(2,1) = vetorMedias(1,1);
    desvioPadraoSituacoes(2,1) = vetorDesvioPadrao(1,1);
    intervaloConfiancaSituacoes(2,1) = vetorIntervaloConfianca(1,1);
    
    % 'H V', 'H I',
    mediaSituacoes(3,1) = vetorMedias(2,1) + vetorMedias(3,1);
    desvioPadraoSituacoes(3,1) = vetorDesvioPadrao(2,1) + vetorDesvioPadrao(3,1);
    intervaloConfiancaSituacoes(3,1) = vetorIntervaloConfianca(2,1) + vetorIntervaloConfianca(3,1);
    
    % 'V V', 'V I', 'I I', 
    mediaSituacoes(4,1) = vetorMedias(4,1) + vetorMedias(5,1) + vetorMedias(6,1);
    desvioPadraoSituacoes(4,1) = vetorDesvioPadrao(4,1) + vetorDesvioPadrao(5,1) + vetorDesvioPadrao(6,1);
    intervaloConfiancaSituacoes(4,1) = vetorIntervaloConfianca(4,1) + vetorIntervaloConfianca(5,1) + vetorIntervaloConfianca(6,1);
    
    % 'F H', 
    mediaSituacoes(5,1) = vetorMedias(7,1);
    desvioPadraoSituacoes(5,1) = vetorDesvioPadrao(7,1);
    intervaloConfiancaSituacoes(5,1) = vetorIntervaloConfianca(7,1);
    
    % 'F V', 'F I'
    mediaSituacoes(6,1) = vetorMedias(8,1) + vetorMedias(9,1);
    desvioPadraoSituacoes(6,1) = vetorDesvioPadrao(8,1) + vetorDesvioPadrao(9,1);
    intervaloConfiancaSituacoes(6,1) = vetorIntervaloConfianca(8,1) + vetorIntervaloConfianca(9,1);         
end
