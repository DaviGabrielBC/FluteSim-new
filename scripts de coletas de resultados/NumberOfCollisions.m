classdef NumberOfCollisions
    methods (Static)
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
    end
end