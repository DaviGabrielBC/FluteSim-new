function[medias, intervalos, mediasNC, mediasND, matrizColisoes, matrizDrones] = calculateCollisionRate(numberOfExecutions)
    cd SimulationResults-old;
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
    
    for simulation = 3:1:3%final
        cd(char(foldersNames(simulation)));

        generalSimulationData = readtable('generalSimulationData.csv');

        numeroDeColisoes = table2array(generalSimulationData(1:numberOfExecutions,43));
        
        numeroDeDrones = table2array(generalSimulationData(1:numberOfExecutions,44));
        
        taxaDeColisoes = (numeroDeColisoes ./ numeroDeDrones) * 100;
        
        media = mean(taxaDeColisoes);

        mediaFinal = [mediaFinal; media];
        desvioPadraoFinal = [desvioPadraoFinal; std(taxaDeColisoes)];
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