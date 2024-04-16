clear all, close all, clc;

% Resultados Taxa Constante
cd 'C:/Users/Fabíola/Desktop/';
 
% cd 'Fazer nada altitude 30'; 
% gatherResults();
% cd '../SimulationResults - desvio seo et al';
% gatherResults();
% cd '../SimulationResults - desvio 10';
% gatherResults();
% cd '../SimulationResults - desvio 14';
% gatherResults();
% cd '../GeoDrone altitude 30';
% gatherResults();

% cd 'Resultados IEEE T-ITS 2023';
% cd 'DoNothing poisson12';
% gatherResults();
% cd '../SeoKimKimTsourdos poisson13';
% gatherResults();
% cd '../SingleDrone poisson12';
% gatherResults();
% cd '../MultiDrone poisson12';
% gatherResults();
% cd '../SpeedDrone poisson12';
% gatherResults();

% cd 'POT-2-altitudes-2'; 
% gatherResults();
% cd 'POT-duplalimitacao-1altitude'; 
% gatherResults();
% cd 'Random constant2';
% gatherResults();
% cd 'Rightward constant3';
% gatherResults();
%cd '2 e 5 altitudes poisson para IEEE-T-ITS-Round2';
cd 'SimulationResults-SIngleDrone-12-sem-ponto-decolagem-e-pouso';
gatherResults();
% cd '../SimulationResults-2-altitudes-singledrone';
% gatherResults();
% cd '../SimulationResults-5-altitudes-singledrone';
% gatherResults();
% cd '../SimulationResults-2-altitudes-multidrone';
% gatherResults();
% cd '../SimulationResults-5-altitudes-multidrone';
% gatherResults();
% cd '../SimulationResults-2-altitudes-speeddrone';
% gatherResults();
% cd '../SimulationResults-5-altitudes-speeddrone';
% gatherResults();
% 
% cd 'C:/Users/Fabíola/Dropbox/UNICAMP/Pós-doc/UTSim/PSUT_Drones_Simuation-Test-cases-genration';
% 
% % Resultados Taxa Poisson
% %cd 'DoNothing poisson12';
% gatherResults();
% cd 'SimulationResults-2-altitudes-donothing';
% %cd 'SeoEtAl poisson2';
% gatherResults();
% cd '..';
% gatherResults();
% cd 'MultiDrone poisson12';
% gatherResults();
% cd 'SpeedDrone poisson12';
% gatherResults();

function[] = gatherResults()
    numberOfExecutions = 30;

    % read folders names
    cd 'SimulationResults';
    foldersNames = dir('*');
    foldersNames = {foldersNames.name};

    % read folders names
    % foldersNamesFileID = fopen('foldersNames.txt', 'r');
    % foldersName = fgetl(foldersNamesFileID);
    % foldersNames = cell(0,1);
    % while ischar(foldersName)
    %     foldersNames{end+1,1} = foldersName;
    %     foldersName = fgetl(foldersNamesFileID);
    % end
    % fclose(foldersNamesFileID);
    % cd 'SimulationResults';

    % collect all the results of each simulation into a single file with
    % several columns
    if (length(foldersNames) - 1 < 3)
        final = 3;
    else
        final = length(foldersNames);% - 1;
    end
    
    for simulation = 3:1:final
        cd(char(foldersNames(simulation)));
        
        numberOfSuccessfulDrones = [];
        elapsedTime = [];
        simulationTotalTravelTime = [];
        maxLengthTotalTravelTime = 0;
        simulationTotalTravelTimeStable = [];
        maxLengthTotalTravelTimeStable = 0;
        simulationTimeUntilCollision = [];
        maxLengthTimeUntilCollision = 0;
        simulationDeliveryLandingTime = [];
        maxLengthDeliveryLandingTime = 0;
        simulationDeliveryTakeoffTime = [];
        maxLengthDeliveryTakeoffTime = 0;
        simulationOutwardJourneyTime = [];
        maxLengthOutwardJourneyTime = 0;
        simulationReturnTripTime = [];
        maxLengthReturnTripTime = 0;
        simulationLandingTime = [];
        maxLengthLandingTime = 0;
        simulationTakeoffTime = [];
        maxLengthTakeoffTime = 0;
        simulationTravelledDistance = [];
        maxLengthTravelledDistance = 0;
        simulationCollisionDistanceToTheBase = [];
        maxLengthCollisionDistanceToTheBase = 0;
        maxLengthCollisionPosition = 0;
        simulationDeviationStateAtCollision = [];
        maxLengthMaximumDistance = 0;
        simulationMaximumDistance = [];
        maxLengthcollisionTripStep = 0;
        simulationcollisionTripStep = [];
        maxLengthWhichPairOfDronesCollided = 0;
        simulationWhichPairOfDronesCollided = [];
        maxLengthWhichDronesCollided = 0;
        simulationWhichDronesCollided = [];
        maxLengthhasCollidedAfterDeviationAndHowManyDeviations = 0;
        simulationhasCollidedAfterDeviationAndHowManyDeviations = [];
        maxLengthCollidedDroneWasTheFirstDetectedDrone = 0;
        simulationCollidedDroneWasTheFirstDetectedDrone = [];
        maxLengthDronesDirectionOnCollision = 0;
        simulationDronesDirectionOnCollision = [];
        maxLengthTotalDetectedDronesAtCollision = 0;
        simulationTotalDetectedDronesAtCollision = [];
        maxLengthNumberOfDeviations = 0;
        simulationNumberOfDeviations = [];
        maxLengthTotalNumberOfDeviations = 0;
        simulationTotalNumberOfDeviations = [];
        maxLengthTakeoffNumberOfDeviations = 0;
        simulationTakeoffNumberOfDeviations = [];
        maxLengthOutwardJourneyNumberOfDeviations = 0;
        simulationOutwardJourneyNumberOfDeviations = [];
        maxLengthDeliveryNumberOfDeviations = 0;
        simulationDeliveryNumberOfDeviations = [];
        maxLengthReturnTripNumberOfDeviations = 0;
        simulationReturnTripNumberOfDeviations = [];
        maxLengthLandingNumberOfDeviations = 0;
        simulationLandingNumberOfDeviations = [];
        maxLengthMeanNumberOfDeviations = 0;
        simulationMeanNumberOfDeviations = [];
        maximumNumberOfSimultaneousDrones = [];
        simulationDeviationStateAtCollision = [];
        maxLengthDeviationStateAtCollision = 0;
        numberOfCollisions = [];
        simulationNumberOfCollisionsPerInterval = [];
        maxLengthNumberOfCollisionsPerInterval = 0;
        simulationDeadlock = [];
        maxLengthDeadlock = 0;
        simulationNumberOfSuccessfulTripsPerInterval = [];
        maxLengthNumberOfSuccessfulTripsPerInterval = 0;
        simulationNumberOfLaunchedDrones = [];
        simulationProbabilityOfDronesTransitToState = [];
        maxLengthProbabilityOfDronesTransitToState = 0;
        totalNumberOfCollisions = [];
        totalNumberOfDrones = [];  
        simulationAchievedAltitudes = [];
        simulationMinimumAchievedAltitudes = [];
        maxLengthMinimumAchievedAltitudes = 0;
        
        for executionAux = 1:1:numberOfExecutions
            execution = executionAux - 1;
            executionChr = int2str(execution);

            % collect the number of successful drones for each execution
            numberOfSuccessfulDronesFileName = append('numberOfSuccessfulDrones-',executionChr,'.txt');
            numberOfSuccessfulDronesFileID = fopen(numberOfSuccessfulDronesFileName, 'r');
            ExecutionNumberOfSuccessfulDrones = fscanf(numberOfSuccessfulDronesFileID, '%d');
            numberOfSuccessfulDrones = [numberOfSuccessfulDrones; ExecutionNumberOfSuccessfulDrones];
            fclose(numberOfSuccessfulDronesFileID);

            % collect the elapsed time for each execution
            elapsedTimeFileName = append('elapsedTime-',executionChr,'.txt');
            elapsedTimeFileID = fopen(elapsedTimeFileName, 'r');
            ExecutionelapsedTime = fscanf(elapsedTimeFileID, '%d');
            elapsedTime = [elapsedTime; ExecutionelapsedTime];
            fclose(elapsedTimeFileID);

            % collect the total travel time for each drone and each execution
            totalTravelTimeFileNames = dir(append('totalTravelTime-',executionChr,'-*.txt'));
            totalTravelTimeFileNames = {totalTravelTimeFileNames.name};
            executionTotalTravelTime = [];
            for drones = 1:1:length(totalTravelTimeFileNames)
                totalTravelTimeFileID = fopen(char(totalTravelTimeFileNames(drones)), 'r');
                A = fscanf(totalTravelTimeFileID, '%f');
                executionTotalTravelTime = [executionTotalTravelTime; A];
                fclose(totalTravelTimeFileID);
            end   
            lengthExecutionTotalTravelTime = length(executionTotalTravelTime);
            if maxLengthTotalTravelTime < lengthExecutionTotalTravelTime
                [lengthRowsB,lengthB] = size(simulationTotalTravelTime);
                extraRows = lengthExecutionTotalTravelTime - maxLengthTotalTravelTime;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationTotalTravelTime = [simulationTotalTravelTime; extraRowsMatrix];      
                maxLengthTotalTravelTime = lengthExecutionTotalTravelTime;
            elseif maxLengthTotalTravelTime > lengthExecutionTotalTravelTime
                extraRows = maxLengthTotalTravelTime - lengthExecutionTotalTravelTime;
                for r = 1:1:extraRows
                    executionTotalTravelTime = [executionTotalTravelTime; NaN];
                end
            end
            simulationTotalTravelTime = [simulationTotalTravelTime executionTotalTravelTime];

            % collect the time until collision for each drone and each execution
            timeUntilCollisionFileNames = dir(append('timeUntilCollision-',executionChr,'-*.txt'));
            timeUntilCollisionFileNames = {timeUntilCollisionFileNames.name};
            executionTimeUntilCollision = [];
            for drones = 1:1:length(timeUntilCollisionFileNames)
                timeUntilCollisionFileID = fopen(char(timeUntilCollisionFileNames(drones)), 'r');
                A = fscanf(timeUntilCollisionFileID, '%f');
                executionTimeUntilCollision = [executionTimeUntilCollision; A];
                fclose(timeUntilCollisionFileID);
            end   
            lengthExecutionTimeUntilCollision = length(executionTimeUntilCollision);
            if maxLengthTimeUntilCollision < lengthExecutionTimeUntilCollision
                [lengthRowsB,lengthB] = size(simulationTimeUntilCollision);
                extraRows = lengthExecutionTimeUntilCollision - maxLengthTimeUntilCollision;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationTimeUntilCollision = [simulationTimeUntilCollision; extraRowsMatrix];      
                maxLengthTimeUntilCollision = lengthExecutionTimeUntilCollision;
            elseif maxLengthTimeUntilCollision > lengthExecutionTimeUntilCollision
                extraRows = maxLengthTimeUntilCollision - lengthExecutionTimeUntilCollision;
                for r = 1:1:extraRows
                    executionTimeUntilCollision = [executionTimeUntilCollision; NaN];
                end
            end
            simulationTimeUntilCollision = [simulationTimeUntilCollision executionTimeUntilCollision];

            % collect the deliveryLandingTime for each drone and each execution
            DeliveryLandingTimeFileNames = dir(append('deliveryLandingTime-',executionChr,'-*.txt'));
            DeliveryLandingTimeFileNames = {DeliveryLandingTimeFileNames.name};
            executionDeliveryLandingTime = [];
            for drones = 1:1:length(DeliveryLandingTimeFileNames)
                DeliveryLandingTimeFileID = fopen(char(DeliveryLandingTimeFileNames(drones)), 'r');
                A = fscanf(DeliveryLandingTimeFileID, '%f');
                executionDeliveryLandingTime = [executionDeliveryLandingTime; A];
                fclose(DeliveryLandingTimeFileID);
            end   
            lengthExecutionDeliveryLandingTime = length(executionDeliveryLandingTime);
            if maxLengthDeliveryLandingTime < lengthExecutionDeliveryLandingTime
                [lengthRowsB,lengthB] = size(simulationDeliveryLandingTime);
                extraRows = lengthExecutionDeliveryLandingTime - maxLengthDeliveryLandingTime;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationDeliveryLandingTime = [simulationDeliveryLandingTime; extraRowsMatrix];      
                maxLengthDeliveryLandingTime = lengthExecutionDeliveryLandingTime;
            elseif maxLengthDeliveryLandingTime > lengthExecutionDeliveryLandingTime
                extraRows = maxLengthDeliveryLandingTime - lengthExecutionDeliveryLandingTime;
                for r = 1:1:extraRows
                    executionDeliveryLandingTime = [executionDeliveryLandingTime; NaN];
                end
            end
            simulationDeliveryLandingTime = [simulationDeliveryLandingTime executionDeliveryLandingTime];
            %simulationTotalDeliveryTime = collectResult('totalDeliveryTime-',executionChr,maxLengthTotalDeliveryTime,simulationTotalDeliveryTime);

            % collect the deliveryTakeoffTime for each drone and each execution
            DeliveryTakeoffTimeFileNames = dir(append('DeliveryTakeoffTime-',executionChr,'-*.txt'));
            DeliveryTakeoffTimeFileNames = {DeliveryTakeoffTimeFileNames.name};
            executionDeliveryTakeoffTime = [];
            for drones = 1:1:length(DeliveryTakeoffTimeFileNames)
                DeliveryTakeoffTimeFileID = fopen(char(DeliveryTakeoffTimeFileNames(drones)), 'r');
                A = fscanf(DeliveryTakeoffTimeFileID, '%f');
                executionDeliveryTakeoffTime = [executionDeliveryTakeoffTime; A];
                fclose(DeliveryTakeoffTimeFileID);
            end   
            lengthExecutionDeliveryTakeoffTime = length(executionDeliveryTakeoffTime);
            if maxLengthDeliveryTakeoffTime < lengthExecutionDeliveryTakeoffTime
                [lengthRowsB,lengthB] = size(simulationDeliveryTakeoffTime);
                extraRows = lengthExecutionDeliveryTakeoffTime - maxLengthDeliveryTakeoffTime;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationDeliveryTakeoffTime = [simulationDeliveryTakeoffTime; extraRowsMatrix];      
                maxLengthDeliveryTakeoffTime = lengthExecutionDeliveryTakeoffTime;
            elseif maxLengthDeliveryTakeoffTime > lengthExecutionDeliveryTakeoffTime
                extraRows = maxLengthDeliveryTakeoffTime - lengthExecutionDeliveryTakeoffTime;
                for r = 1:1:extraRows
                    executionDeliveryTakeoffTime = [executionDeliveryTakeoffTime; NaN];
                end
            end
            simulationDeliveryTakeoffTime = [simulationDeliveryTakeoffTime executionDeliveryTakeoffTime];

            % collect the OutwardJourney time for each drone and each execution
            OutwardJourneyTimeFileNames = dir(append('outwardJourneyTime-',executionChr,'-*.txt'));
            OutwardJourneyTimeFileNames = {OutwardJourneyTimeFileNames.name};
            executionOutwardJourneyTime = [];
            for drones = 1:1:length(OutwardJourneyTimeFileNames)
                OutwardJourneyTimeFileID = fopen(char(OutwardJourneyTimeFileNames(drones)), 'r');
                A = fscanf(OutwardJourneyTimeFileID, '%f');
                executionOutwardJourneyTime = [executionOutwardJourneyTime; A];
                fclose(OutwardJourneyTimeFileID);
            end   
            lengthExecutionOutwardJourneyTime = length(executionOutwardJourneyTime);
            if maxLengthOutwardJourneyTime < lengthExecutionOutwardJourneyTime
                [lengthRowsB,lengthB] = size(simulationOutwardJourneyTime);
                extraRows = lengthExecutionOutwardJourneyTime - maxLengthOutwardJourneyTime;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationOutwardJourneyTime = [simulationOutwardJourneyTime; extraRowsMatrix];      
                maxLengthOutwardJourneyTime = lengthExecutionOutwardJourneyTime;
            elseif maxLengthOutwardJourneyTime > lengthExecutionOutwardJourneyTime
                extraRows = maxLengthOutwardJourneyTime - lengthExecutionOutwardJourneyTime;
                for r = 1:1:extraRows
                    executionOutwardJourneyTime = [executionOutwardJourneyTime; NaN];
                end
            end
            simulationOutwardJourneyTime = [simulationOutwardJourneyTime executionOutwardJourneyTime];

            % collect the ReturnTrip time for each drone and each execution
            ReturnTripTimeFileNames = dir(append('returnTripTime-',executionChr,'-*.txt'));
            ReturnTripTimeFileNames = {ReturnTripTimeFileNames.name};
            executionReturnTripTime = [];
            for drones = 1:1:length(ReturnTripTimeFileNames)
                ReturnTripTimeFileID = fopen(char(ReturnTripTimeFileNames(drones)), 'r');
                A = fscanf(ReturnTripTimeFileID, '%f');
                executionReturnTripTime = [executionReturnTripTime; A];
                fclose(ReturnTripTimeFileID);
            end   
            lengthExecutionReturnTripTime = length(executionReturnTripTime);
            if maxLengthReturnTripTime < lengthExecutionReturnTripTime
                [lengthRowsB,lengthB] = size(simulationReturnTripTime);
                extraRows = lengthExecutionReturnTripTime - maxLengthReturnTripTime;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationReturnTripTime = [simulationReturnTripTime; extraRowsMatrix];      
                maxLengthReturnTripTime = lengthExecutionReturnTripTime;
            elseif maxLengthReturnTripTime > lengthExecutionReturnTripTime
                extraRows = maxLengthReturnTripTime - lengthExecutionReturnTripTime;
                for r = 1:1:extraRows
                    executionReturnTripTime = [executionReturnTripTime; NaN];
                end
            end
            simulationReturnTripTime = [simulationReturnTripTime executionReturnTripTime];

            % collect the landing time for each drone and each execution
            landingTimeFileNames = dir(append('landingTime-',executionChr,'-*.txt'));
            landingTimeFileNames = {landingTimeFileNames.name};
            executionLandingTime = [];
            for drones = 1:1:length(landingTimeFileNames)
                landingTimeFileID = fopen(char(landingTimeFileNames(drones)), 'r');
                A = fscanf(landingTimeFileID, '%f');
                executionLandingTime = [executionLandingTime; A];
                fclose(landingTimeFileID);
            end   
            lengthExecutionLandingTime = length(executionLandingTime);
            if maxLengthLandingTime < lengthExecutionLandingTime
                [lengthRowsB,lengthB] = size(simulationLandingTime);
                extraRows = lengthExecutionLandingTime - maxLengthLandingTime;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationLandingTime = [simulationLandingTime; extraRowsMatrix];      
                maxLengthLandingTime = lengthExecutionLandingTime;
            elseif maxLengthLandingTime > lengthExecutionLandingTime
                extraRows = maxLengthLandingTime - lengthExecutionLandingTime;
                for r = 1:1:extraRows
                    executionLandingTime = [executionLandingTime; NaN];
                end
            end
            simulationLandingTime = [simulationLandingTime executionLandingTime];

            % collect the take-off time for each drone and each execution
            takeoffTimeFileNames = dir(append('takeoffTime-',executionChr,'-*.txt'));
            takeoffTimeFileNames = {takeoffTimeFileNames.name};
            executionTakeoffTime = [];
            for drones = 1:1:length(takeoffTimeFileNames)
                takeoffTimeFileID = fopen(char(takeoffTimeFileNames(drones)), 'r');
                A = fscanf(takeoffTimeFileID, '%f');
                executionTakeoffTime = [executionTakeoffTime; A];
                fclose(takeoffTimeFileID);
            end   
            lengthExecutionTakeoffTime = length(executionTakeoffTime);
            if maxLengthTakeoffTime < lengthExecutionTakeoffTime
                [lengthRowsB,lengthB] = size(simulationTakeoffTime);
                extraRows = lengthExecutionTakeoffTime - maxLengthTakeoffTime;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationTakeoffTime = [simulationTakeoffTime; extraRowsMatrix];      
                maxLengthTakeoffTime = lengthExecutionTakeoffTime;
            elseif maxLengthTakeoffTime > lengthExecutionTakeoffTime
                extraRows = maxLengthTakeoffTime - lengthExecutionTakeoffTime;
                for r = 1:1:extraRows
                    executionTakeoffTime = [executionTakeoffTime; NaN];
                end
            end
            simulationTakeoffTime = [simulationTakeoffTime executionTakeoffTime];

            % collect the travelled distance for each drone and each execution
            travelledDistanceFileNames = dir(append('travelledDistance-',executionChr,'-*.txt'));
            travelledDistanceFileNames = {travelledDistanceFileNames.name};
            executionTravelledDistance = [];
            for drones = 1:1:length(travelledDistanceFileNames)
                travelledDistanceFileID = fopen(char(travelledDistanceFileNames(drones)), 'r');
                A = fscanf(travelledDistanceFileID, '%f');
                executionTravelledDistance = [executionTravelledDistance; A];
                fclose(travelledDistanceFileID);
            end   
            lengthExecutionTravelledDistance = length(executionTravelledDistance);
            if maxLengthTravelledDistance < lengthExecutionTravelledDistance
                [lengthRowsB,lengthB] = size(simulationTravelledDistance);
                extraRows = lengthExecutionTravelledDistance - maxLengthTravelledDistance;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationTravelledDistance = [simulationTravelledDistance; extraRowsMatrix];      
                maxLengthTravelledDistance = lengthExecutionTravelledDistance;
            elseif maxLengthTravelledDistance > lengthExecutionTravelledDistance
                extraRows = maxLengthTravelledDistance - lengthExecutionTravelledDistance;
                for r = 1:1:extraRows
                    executionTravelledDistance = [executionTravelledDistance; NaN];
                end
            end
            simulationTravelledDistance = [simulationTravelledDistance executionTravelledDistance];

            % collect the collision distance to the base for each drone and each execution
            collisionDistanceToTheBaseFileNames = dir(append('collisionDistanceToTheBase-',executionChr,'-*.txt'));
            collisionDistanceToTheBaseFileNames = {collisionDistanceToTheBaseFileNames.name};
            executionCollisionDistanceToTheBase = [];
            for drones = 1:1:length(collisionDistanceToTheBaseFileNames)
                collisionDistanceToTheBaseFileID = fopen(char(collisionDistanceToTheBaseFileNames(drones)), 'r');
                A = fscanf(collisionDistanceToTheBaseFileID, '%f');
                executionCollisionDistanceToTheBase = [executionCollisionDistanceToTheBase; A];
                fclose(collisionDistanceToTheBaseFileID);
            end   
            lengthExecutionCollisionDistanceToTheBase = length(executionCollisionDistanceToTheBase);
            if maxLengthCollisionDistanceToTheBase < lengthExecutionCollisionDistanceToTheBase
                [lengthRowsB,lengthB] = size(simulationCollisionDistanceToTheBase);
                extraRows = lengthExecutionCollisionDistanceToTheBase - maxLengthCollisionDistanceToTheBase;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationCollisionDistanceToTheBase = [simulationCollisionDistanceToTheBase; extraRowsMatrix];      
                maxLengthCollisionDistanceToTheBase = lengthExecutionCollisionDistanceToTheBase;
            elseif maxLengthCollisionDistanceToTheBase > lengthExecutionCollisionDistanceToTheBase
                extraRows = maxLengthCollisionDistanceToTheBase - lengthExecutionCollisionDistanceToTheBase;
                for r = 1:1:extraRows
                    executionCollisionDistanceToTheBase = [executionCollisionDistanceToTheBase; NaN];
                end
            end
            simulationCollisionDistanceToTheBase = [simulationCollisionDistanceToTheBase executionCollisionDistanceToTheBase];

    %         % collect the numbers of deviations for each drone and each execution
    %         numberOfDeviationsFileNames = dir(append('numberOfDeviations-',executionChr,'-*.txt'));
    %         numberOfDeviationsFileNames = {numberOfDeviationsFileNames.name};
    %         executionTotalNumberOfDeviations = [];
    %         executionTakeoffNumberOfDeviations = [];
    %         executionOutwardJourneyNumberOfDeviations = [];
    %         executionDeliveryNumberOfDeviations = [];
    %         executionReturnTripNumberOfDeviations = [];
    %         executionLandingNumberOfDeviations = [];
    %         executionMeanNumberOfDeviations = [];
    %         for drones = 1:1:length(numberOfDeviationsFileNames)
    %             NumberOfDeviationsFileID = fopen(char(numberOfDeviationsFileNames(drones)), 'r');
    %             numberOfDeviations = readtable(char(numberOfDeviationsFileNames(drones)));%NumberOfDeviationsFileID, '%f,%f,%f,%f,%f,%f,%f');
    %             executionTotalNumberOfDeviations = [executionTotalNumberOfDeviations; numberOfDeviations(1,1)];
    %             executionTakeoffNumberOfDeviations = [executionTakeoffNumberOfDeviations; numberOfDeviations(1,2)];
    %             executionOutwardJourneyNumberOfDeviations = [executionOutwardJourneyNumberOfDeviations; numberOfDeviations(1,3)];
    %             executionDeliveryNumberOfDeviations = [executionDeliveryNumberOfDeviations; numberOfDeviations(1,4)];
    %             executionReturnTripNumberOfDeviations = [executionReturnTripNumberOfDeviations; numberOfDeviations(1,5)];
    %             executionLandingNumberOfDeviations = [executionLandingNumberOfDeviations; numberOfDeviations(1,6)];
    %             executionMeanNumberOfDeviations = [executionMeanNumberOfDeviations; numberOfDeviations(1, 7)];            
    %             fclose(NumberOfDeviationsFileID);
    %         end   
    %         executionTotalNumberOfDeviations = table2array(executionTotalNumberOfDeviations);
    %         executionTakeoffNumberOfDeviations = table2array(executionTakeoffNumberOfDeviations);
    %         executionOutwardJourneyNumberOfDeviations = table2array(executionOutwardJourneyNumberOfDeviations);
    %         executionDeliveryNumberOfDeviations = table2array(executionDeliveryNumberOfDeviations);
    %         executionReturnTripNumberOfDeviations = table2array(executionReturnTripNumberOfDeviations);
    %         executionLandingNumberOfDeviations = table2array(executionLandingNumberOfDeviations);
    %         executionMeanNumberOfDeviations = table2array(executionMeanNumberOfDeviations);
    %                                                         
    %         lengthExecutionTotalNumberOfDeviations = length(executionTotalNumberOfDeviations);
    %         if maxLengthTotalNumberOfDeviations < lengthExecutionTotalNumberOfDeviations
    %             [lengthRowsB,lengthB] = size(simulationTotalNumberOfDeviations);
    %             extraRows = lengthExecutionTotalNumberOfDeviations - maxLengthTotalNumberOfDeviations;
    %             extraRowsMatrix = NaN * ones(extraRows, lengthB);
    %             simulationTotalNumberOfDeviations = [simulationTotalNumberOfDeviations; extraRowsMatrix];      
    %             maxLengthTotalNumberOfDeviations = lengthExecutionTotalNumberOfDeviations;
    %         elseif maxLengthTotalNumberOfDeviations > lengthExecutionTotalNumberOfDeviations
    %             extraRows = maxLengthTotalNumberOfDeviations - lengthExecutionTotalNumberOfDeviations;
    %             for r = 1:1:extraRows
    %                 executionTotalNumberOfDeviations = [executionTotalNumberOfDeviations; NaN];
    %             end
    %         end
    %         simulationTotalNumberOfDeviations = [simulationTotalNumberOfDeviations executionTotalNumberOfDeviations];
    %         
    %         lengthExecutionTakeoffNumberOfDeviations = length(executionTakeoffNumberOfDeviations);
    %         if maxLengthTakeoffNumberOfDeviations < lengthExecutionTakeoffNumberOfDeviations
    %             [lengthRowsB,lengthB] = size(simulationTakeoffNumberOfDeviations);
    %             extraRows = lengthExecutionTakeoffNumberOfDeviations - maxLengthTakeoffNumberOfDeviations;
    %             extraRowsMatrix = NaN * ones(extraRows, lengthB);
    %             simulationTakeoffNumberOfDeviations = [simulationTakeoffNumberOfDeviations; extraRowsMatrix];      
    %             maxLengthTakeoffNumberOfDeviations = lengthExecutionTakeoffNumberOfDeviations;
    %         elseif maxLengthTakeoffNumberOfDeviations > lengthExecutionTakeoffNumberOfDeviations
    %             extraRows = maxLengthTakeoffNumberOfDeviations - lengthExecutionTakeoffNumberOfDeviations;
    %             for r = 1:1:extraRows
    %                 executionTakeoffNumberOfDeviations = [executionTakeoffNumberOfDeviations; NaN];
    %             end
    %         end
    %         simulationTakeoffNumberOfDeviations = [simulationTakeoffNumberOfDeviations executionTakeoffNumberOfDeviations];
    %         
    %         lengthExecutionOutwardJourneyNumberOfDeviations = length(executionOutwardJourneyNumberOfDeviations);
    %         if maxLengthOutwardJourneyNumberOfDeviations < lengthExecutionOutwardJourneyNumberOfDeviations
    %             [lengthRowsB,lengthB] = size(simulationOutwardJourneyNumberOfDeviations);
    %             extraRows = lengthExecutionOutwardJourneyNumberOfDeviations - maxLengthOutwardJourneyNumberOfDeviations;
    %             extraRowsMatrix = NaN * ones(extraRows, lengthB);
    %             simulationOutwardJourneyNumberOfDeviations = [simulationOutwardJourneyNumberOfDeviations; extraRowsMatrix];      
    %             maxLengthOutwardJourneyNumberOfDeviations = lengthExecutionOutwardJourneyNumberOfDeviations;
    %         elseif maxLengthOutwardJourneyNumberOfDeviations > lengthExecutionOutwardJourneyNumberOfDeviations
    %             extraRows = maxLengthOutwardJourneyNumberOfDeviations - lengthExecutionOutwardJourneyNumberOfDeviations;
    %             for r = 1:1:extraRows
    %                 executionOutwardJourneyNumberOfDeviations = [executionOutwardJourneyNumberOfDeviations; NaN];
    %             end
    %         end
    %         simulationOutwardJourneyNumberOfDeviations = [simulationOutwardJourneyNumberOfDeviations executionOutwardJourneyNumberOfDeviations];
    %         
    %         lengthExecutionDeliveryNumberOfDeviations = length(executionDeliveryNumberOfDeviations);
    %         if maxLengthDeliveryNumberOfDeviations < lengthExecutionDeliveryNumberOfDeviations
    %             [lengthRowsB,lengthB] = size(simulationDeliveryNumberOfDeviations);
    %             extraRows = lengthExecutionDeliveryNumberOfDeviations - maxLengthDeliveryNumberOfDeviations;
    %             extraRowsMatrix = NaN * ones(extraRows, lengthB);
    %             simulationDeliveryNumberOfDeviations = [simulationDeliveryNumberOfDeviations; extraRowsMatrix];      
    %             maxLengthDeliveryNumberOfDeviations = lengthExecutionDeliveryNumberOfDeviations;
    %         elseif maxLengthDeliveryNumberOfDeviations > lengthExecutionDeliveryNumberOfDeviations
    %             extraRows = maxLengthDeliveryNumberOfDeviations - lengthExecutionDeliveryNumberOfDeviations;
    %             for r = 1:1:extraRows
    %                 executionDeliveryNumberOfDeviations = [executionDeliveryNumberOfDeviations; NaN];
    %             end
    %         end
    %         simulationDeliveryNumberOfDeviations = [simulationDeliveryNumberOfDeviations executionDeliveryNumberOfDeviations];
    %         
    %         lengthExecutionReturnTripNumberOfDeviations = length(executionReturnTripNumberOfDeviations);
    %         if maxLengthReturnTripNumberOfDeviations < lengthExecutionReturnTripNumberOfDeviations
    %             [lengthRowsB,lengthB] = size(simulationReturnTripNumberOfDeviations);
    %             extraRows = lengthExecutionReturnTripNumberOfDeviations - maxLengthReturnTripNumberOfDeviations;
    %             extraRowsMatrix = NaN * ones(extraRows, lengthB);
    %             simulationReturnTripNumberOfDeviations = [simulationReturnTripNumberOfDeviations; extraRowsMatrix];      
    %             maxLengthReturnTripNumberOfDeviations = lengthExecutionReturnTripNumberOfDeviations;
    %         elseif maxLengthReturnTripNumberOfDeviations > lengthExecutionReturnTripNumberOfDeviations
    %             extraRows = maxLengthReturnTripNumberOfDeviations - lengthExecutionReturnTripNumberOfDeviations;
    %             for r = 1:1:extraRows
    %                 executionReturnTripNumberOfDeviations = [executionReturnTripNumberOfDeviations; NaN];
    %             end
    %         end
    %         simulationReturnTripNumberOfDeviations = [simulationReturnTripNumberOfDeviations executionReturnTripNumberOfDeviations];
    %         
    %         lengthExecutionLandingNumberOfDeviations = length(executionLandingNumberOfDeviations);
    %         if maxLengthLandingNumberOfDeviations < lengthExecutionLandingNumberOfDeviations
    %             [lengthRowsB,lengthB] = size(simulationLandingNumberOfDeviations);
    %             extraRows = lengthExecutionLandingNumberOfDeviations - maxLengthLandingNumberOfDeviations;
    %             extraRowsMatrix = NaN * ones(extraRows, lengthB);
    %             simulationLandingNumberOfDeviations = [simulationLandingNumberOfDeviations; extraRowsMatrix];      
    %             maxLengthLandingNumberOfDeviations = lengthExecutionLandingNumberOfDeviations;
    %         elseif maxLengthLandingNumberOfDeviations > lengthExecutionLandingNumberOfDeviations
    %             extraRows = maxLengthLandingNumberOfDeviations - lengthExecutionLandingNumberOfDeviations;
    %             for r = 1:1:extraRows
    %                 executionLandingNumberOfDeviations = [executionLandingNumberOfDeviations; NaN];
    %             end
    %         end
    %         simulationLandingNumberOfDeviations = [simulationLandingNumberOfDeviations executionLandingNumberOfDeviations];
    %         
    %         lengthExecutionMeanNumberOfDeviations = length(executionMeanNumberOfDeviations);
    %         if maxLengthMeanNumberOfDeviations < lengthExecutionMeanNumberOfDeviations
    %             [lengthRowsB,lengthB] = size(simulationMeanNumberOfDeviations);
    %             extraRows = lengthExecutionMeanNumberOfDeviations - maxLengthMeanNumberOfDeviations;
    %             extraRowsMatrix = NaN * ones(extraRows, lengthB);
    %             simulationMeanNumberOfDeviations = [simulationMeanNumberOfDeviations; extraRowsMatrix];      
    %             maxLengthMeanNumberOfDeviations = lengthExecutionMeanNumberOfDeviations;
    %         elseif maxLengthMeanNumberOfDeviations > lengthExecutionMeanNumberOfDeviations
    %             extraRows = maxLengthMeanNumberOfDeviations - lengthExecutionMeanNumberOfDeviations;
    %             for r = 1:1:extraRows
    %                 executionMeanNumberOfDeviations = [executionMeanNumberOfDeviations; NaN];
    %             end
    %         end
    %         simulationMeanNumberOfDeviations = [simulationMeanNumberOfDeviations executionMeanNumberOfDeviations];

    %         % collect the collision position for each drone and each execution
    %         collisionPositionFileNames = dir(append('collisionPosition-',executionChr,'-*.txt'));
    %         collisionPositionFileNames = {collisionPositionFileNames.name};
    %         executionCollisionPosition = [];
    %         for drones = 1:1:length(collisionPositionFileNames)
    %             collisionPositionFileID = fopen(char(collisionPositionFileNames(drones)), 'r');
    %             A = fscanf(collisionPositionFileID, '(%f');
    %             B = fscanf(collisionPositionFileID, ', %f');
    %             C = [A B(1) B(2)];
    %             executionCollisionPosition = [executionCollisionPosition; C];
    %             fclose(collisionPositionFileID);
    %         end   
    %         lengthExecutionCollisionPosition = length(executionCollisionPosition);
    %         if maxLengthCollisionPosition < lengthExecutionCollisionPosition
    %             [lengthRowsB,lengthB] = size(simulationCollisionPosition);
    %             extraRows = lengthExecutionCollisionPosition - maxLengthCollisionPosition;
    %             extraRowsMatrix = NaN * ones(extraRows, lengthB);
    %             simulationCollisionPosition = [simulationCollisionPosition; extraRowsMatrix];      
    %             maxLengthCollisionPosition = lengthExecutionCollisionPosition;
    %         elseif maxLengthCollisionPosition > lengthExecutionCollisionPosition
    %             extraRows = maxLengthCollisionPosition - lengthExecutionCollisionPosition;
    %             for r = 1:1:extraRows
    %                 executionCollisionPosition = [executionCollisionPosition; NaN NaN NaN];
    %             end
    %         end
    %         simulationCollisionPosition = [simulationCollisionPosition executionCollisionPosition];

            % collect the maximum distance for each drone and each execution
            maximumDistanceFileNames = dir(append('maximumDistance-',executionChr,'-*.txt'));
            maximumDistanceFileNames = {maximumDistanceFileNames.name};
            executionMaximumDistance = [];
            for drones = 1:1:length(maximumDistanceFileNames)
                maximumDistanceFileID = fopen(char(maximumDistanceFileNames(drones)), 'r');
                A = fscanf(maximumDistanceFileID, '%f');
                executionMaximumDistance = [executionMaximumDistance; A];
                fclose(maximumDistanceFileID);
            end   
            lengthExecutionMaximumDistance = length(executionMaximumDistance);
            if maxLengthMaximumDistance < lengthExecutionMaximumDistance
                [lengthRowsB,lengthB] = size(simulationMaximumDistance);
                extraRows = lengthExecutionMaximumDistance - maxLengthMaximumDistance;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationMaximumDistance = [simulationMaximumDistance; extraRowsMatrix];      
                maxLengthMaximumDistance = lengthExecutionMaximumDistance;
            elseif maxLengthMaximumDistance > lengthExecutionMaximumDistance
                extraRows = maxLengthMaximumDistance - lengthExecutionMaximumDistance;
                for r = 1:1:extraRows
                    executionMaximumDistance = [executionMaximumDistance; NaN];
                end
            end
            simulationMaximumDistance = [simulationMaximumDistance executionMaximumDistance];

            % collect the trip step at collision for each drone and each execution
            collisionTripStepFileNames = dir(append('collisionTripStep-',executionChr,'-*.txt'));
            collisionTripStepFileNames = {collisionTripStepFileNames.name};
            executioncollisionTripStep = [];
            for drones = 1:1:length(collisionTripStepFileNames)
                collisionTripStepFileID = fopen(char(collisionTripStepFileNames(drones)), 'r');
                A = fscanf(collisionTripStepFileID, '%f');
                executioncollisionTripStep = [executioncollisionTripStep; A];
                fclose(collisionTripStepFileID);
            end   
            lengthExecutioncollisionTripStep = length(executioncollisionTripStep);
            if maxLengthcollisionTripStep < lengthExecutioncollisionTripStep
                [lengthRowsB,lengthB] = size(simulationcollisionTripStep);
                extraRows = lengthExecutioncollisionTripStep - maxLengthcollisionTripStep;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationcollisionTripStep = [simulationcollisionTripStep; extraRowsMatrix];      
                maxLengthcollisionTripStep = lengthExecutioncollisionTripStep;
            elseif maxLengthcollisionTripStep > lengthExecutioncollisionTripStep
                extraRows = maxLengthcollisionTripStep - lengthExecutioncollisionTripStep;
                for r = 1:1:extraRows
                    executioncollisionTripStep = [executioncollisionTripStep; NaN];
                end
            end
            simulationcollisionTripStep = [simulationcollisionTripStep executioncollisionTripStep];

            % collect WhichPairOfDronesCollided for each drone and each execution
            WhichPairOfDronesCollidedFileNames = dir(append('whichPairOfDronesCollided-',executionChr,'-*.txt'));
            WhichPairOfDronesCollidedFileNames = {WhichPairOfDronesCollidedFileNames.name};
            executionWhichPairOfDronesCollided = [];
            maxLengthDronesWhichPairOfDronesCollided = 0;
            maxLengthExecutionWhichPairOfDronesCollided = [];
            for drones = 1:1:length(WhichPairOfDronesCollidedFileNames)
                WhichPairOfDronesCollidedFileID = fopen(char(WhichPairOfDronesCollidedFileNames(drones)), 'r');
                [A, count] = fscanf(WhichPairOfDronesCollidedFileID, '%f %f %f %f %f');
                dronesWhichPairOfDronesCollided = [];        
                for i = 1:count
                    dronesWhichPairOfDronesCollided = [dronesWhichPairOfDronesCollided A(i)];
                end
                lengthDronesWhichPairOfDronesCollided = length(dronesWhichPairOfDronesCollided);
                if maxLengthDronesWhichPairOfDronesCollided < lengthDronesWhichPairOfDronesCollided
                    [lengthRowsB,lengthB] = size(executionWhichPairOfDronesCollided); 
                    extraColumns = lengthDronesWhichPairOfDronesCollided - maxLengthDronesWhichPairOfDronesCollided;
                    extraColumnsMatrix = NaN * ones(lengthRowsB, extraColumns);
                    executionWhichPairOfDronesCollided = [executionWhichPairOfDronesCollided extraColumnsMatrix];      
                    maxLengthDronesWhichPairOfDronesCollided = lengthDronesWhichPairOfDronesCollided;
                elseif maxLengthDronesWhichPairOfDronesCollided > lengthDronesWhichPairOfDronesCollided
                    extraColumns = maxLengthDronesWhichPairOfDronesCollided - lengthDronesWhichPairOfDronesCollided;
                    [lengthRowsB,lengthB] = size(dronesWhichPairOfDronesCollided); 
                    extraColumnsMatrix = NaN * ones(lengthRowsB, extraColumns);
                    dronesWhichPairOfDronesCollided = [dronesWhichPairOfDronesCollided extraColumnsMatrix];
                end
                executionWhichPairOfDronesCollided = [executionWhichPairOfDronesCollided; dronesWhichPairOfDronesCollided];
                fclose(WhichPairOfDronesCollidedFileID);
            end
            maxLengthExecutionWhichPairOfDronesCollided = [maxLengthExecutionWhichPairOfDronesCollided; maxLengthDronesWhichPairOfDronesCollided];
            [lengthExecutionWhichPairOfDronesCollided, columns] = size(executionWhichPairOfDronesCollided);
            if maxLengthWhichPairOfDronesCollided < lengthExecutionWhichPairOfDronesCollided
                [lengthRowsB,lengthB] = size(simulationWhichPairOfDronesCollided); 
                extraRows = lengthExecutionWhichPairOfDronesCollided - maxLengthWhichPairOfDronesCollided;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationWhichPairOfDronesCollided = [simulationWhichPairOfDronesCollided; extraRowsMatrix];      
                maxLengthWhichPairOfDronesCollided = lengthExecutionWhichPairOfDronesCollided;
            elseif maxLengthWhichPairOfDronesCollided > lengthExecutionWhichPairOfDronesCollided
                extraRows = maxLengthWhichPairOfDronesCollided - lengthExecutionWhichPairOfDronesCollided;
                [lengthRowsB,lengthB] = size(executionWhichPairOfDronesCollided); 
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                executionWhichPairOfDronesCollided = [executionWhichPairOfDronesCollided; extraRowsMatrix];
            end
            simulationWhichPairOfDronesCollided = [simulationWhichPairOfDronesCollided executionWhichPairOfDronesCollided];

%             % collect WhichDronesCollided for each drone and each execution
%             WhichDronesCollidedFileNames = dir(append('whichDronesCollided-',executionChr,'-*.txt'));
%             WhichDronesCollidedFileNames = {WhichDronesCollidedFileNames.name};
%             executionWhichDronesCollided = [];
%             maxLengthDronesWhichDronesCollided = 0;
%             maxLengthExecutionWhichDronesCollided = [];
%             for drones = 1:1:length(WhichDronesCollidedFileNames)
%                 WhichDronesCollidedFileID = fopen(char(WhichDronesCollidedFileNames(drones)), 'r');
%                 [A, count] = fscanf(WhichDronesCollidedFileID, '%f %f %f %f %f');
%                 dronesWhichDronesCollided = [];        
%                 for i = 1:count
%                     dronesWhichDronesCollided = [dronesWhichDronesCollided A(i)];
%                 end
%                 lengthDronesWhichDronesCollided = length(dronesWhichDronesCollided);
%                 if maxLengthDronesWhichDronesCollided < lengthDronesWhichDronesCollided
%                     [lengthRowsB,lengthB] = size(executionWhichDronesCollided); 
%                     extraColumns = lengthDronesWhichDronesCollided - maxLengthDronesWhichDronesCollided;
%                     extraColumnsMatrix = NaN * ones(lengthRowsB, extraColumns);
%                     executionWhichDronesCollided = [executionWhichDronesCollided extraColumnsMatrix];      
%                     maxLengthDronesWhichDronesCollided = lengthDronesWhichDronesCollided;
%                 elseif maxLengthDronesWhichDronesCollided > lengthDronesWhichDronesCollided
%                     extraColumns = maxLengthDronesWhichDronesCollided - lengthDronesWhichDronesCollided;
%                     [lengthRowsB,lengthB] = size(dronesWhichDronesCollided); 
%                     extraColumnsMatrix = NaN * ones(lengthRowsB, extraColumns);
%                     dronesWhichDronesCollided = [dronesWhichDronesCollided extraColumnsMatrix];
%                 end
%                 executionWhichDronesCollided = [executionWhichDronesCollided; dronesWhichDronesCollided];
%                 fclose(WhichDronesCollidedFileID);
%             end
%             maxLengthExecutionWhichDronesCollided = [maxLengthExecutionWhichDronesCollided; maxLengthDronesWhichDronesCollided];
%             [lengthExecutionWhichDronesCollided, columns] = size(executionWhichDronesCollided);
%             if maxLengthWhichDronesCollided < lengthExecutionWhichDronesCollided
%                 [lengthRowsB,lengthB] = size(simulationWhichDronesCollided); 
%                 extraRows = lengthExecutionWhichDronesCollided - maxLengthWhichDronesCollided;
%                 extraRowsMatrix = NaN * ones(extraRows, lengthB);
%                 simulationWhichDronesCollided = [simulationWhichDronesCollided; extraRowsMatrix];      
%                 maxLengthWhichDronesCollided = lengthExecutionWhichDronesCollided;
%             elseif maxLengthWhichDronesCollided > lengthExecutionWhichDronesCollided
%                 extraRows = maxLengthWhichDronesCollided - lengthExecutionWhichDronesCollided;
%                 [lengthRowsB,lengthB] = size(executionWhichDronesCollided); 
%                 extraRowsMatrix = NaN * ones(extraRows, lengthB);
%                 executionWhichDronesCollided = [executionWhichDronesCollided; extraRowsMatrix];
%             end
%             simulationWhichDronesCollided = [simulationWhichDronesCollided executionWhichDronesCollided];

            % collect hasCollidedAfterDeviationAndHowManyDeviations for each drone and each execution
            hasCollidedAfterDeviationAndHowManyDeviationsFileNames = dir(append('hasCollidedAfterDeviationAndHowManyDeviations-',executionChr,'-*.txt'));
            hasCollidedAfterDeviationAndHowManyDeviationsFileNames = {hasCollidedAfterDeviationAndHowManyDeviationsFileNames.name};
            executionHasCollidedAfterDeviationAndHowManyDeviations = [];
            for drones = 1:1:length(hasCollidedAfterDeviationAndHowManyDeviationsFileNames)
                hasCollidedAfterDeviationAndHowManyDeviationsFileID = fopen(char(hasCollidedAfterDeviationAndHowManyDeviationsFileNames(drones)), 'r');
                [A, count] = fscanf(hasCollidedAfterDeviationAndHowManyDeviationsFileID, '%f %f');
                %B = [];         
                %for i = 1:count
                    B = [A(1) A(count)];
                %end
                executionHasCollidedAfterDeviationAndHowManyDeviations = [executionHasCollidedAfterDeviationAndHowManyDeviations; B];
                fclose(hasCollidedAfterDeviationAndHowManyDeviationsFileID);
            end   
            [lengthExecutionhasCollidedAfterDeviationAndHowManyDeviations, columns] = size(executionHasCollidedAfterDeviationAndHowManyDeviations);
            if maxLengthhasCollidedAfterDeviationAndHowManyDeviations < lengthExecutionhasCollidedAfterDeviationAndHowManyDeviations
                [lengthRowsB,lengthB] = size(simulationhasCollidedAfterDeviationAndHowManyDeviations); 
                extraRows = lengthExecutionhasCollidedAfterDeviationAndHowManyDeviations - maxLengthhasCollidedAfterDeviationAndHowManyDeviations;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationhasCollidedAfterDeviationAndHowManyDeviations = [simulationhasCollidedAfterDeviationAndHowManyDeviations; extraRowsMatrix];      
                maxLengthhasCollidedAfterDeviationAndHowManyDeviations = lengthExecutionhasCollidedAfterDeviationAndHowManyDeviations;
            elseif maxLengthhasCollidedAfterDeviationAndHowManyDeviations > lengthExecutionhasCollidedAfterDeviationAndHowManyDeviations
                extraRows = maxLengthhasCollidedAfterDeviationAndHowManyDeviations - lengthExecutionhasCollidedAfterDeviationAndHowManyDeviations;
                [lengthRowsB,lengthB] = size(executionHasCollidedAfterDeviationAndHowManyDeviations); 
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                executionHasCollidedAfterDeviationAndHowManyDeviations = [executionHasCollidedAfterDeviationAndHowManyDeviations; extraRowsMatrix];
            end
            simulationhasCollidedAfterDeviationAndHowManyDeviations = [simulationhasCollidedAfterDeviationAndHowManyDeviations executionHasCollidedAfterDeviationAndHowManyDeviations];

            % collect collidedDroneWasTheFirstDetectedDrone for each drone and each execution
            CollidedDroneWasTheFirstDetectedDroneFileNames = dir(append('collidedDroneWasTheFirstDetectedDrone-',executionChr,'-*.txt'));
            CollidedDroneWasTheFirstDetectedDroneFileNames = {CollidedDroneWasTheFirstDetectedDroneFileNames.name};
            executionCollidedDroneWasTheFirstDetectedDrone = [];
            for drones = 1:1:length(CollidedDroneWasTheFirstDetectedDroneFileNames)
                CollidedDroneWasTheFirstDetectedDroneFileID = fopen(char(CollidedDroneWasTheFirstDetectedDroneFileNames(drones)), 'r');
                A = fscanf(CollidedDroneWasTheFirstDetectedDroneFileID, '%f');
                executionCollidedDroneWasTheFirstDetectedDrone = [executionCollidedDroneWasTheFirstDetectedDrone; A];
                fclose(CollidedDroneWasTheFirstDetectedDroneFileID);
            end   
            lengthExecutionCollidedDroneWasTheFirstDetectedDrone = length(executionCollidedDroneWasTheFirstDetectedDrone);
            if maxLengthCollidedDroneWasTheFirstDetectedDrone < lengthExecutionCollidedDroneWasTheFirstDetectedDrone
                [lengthRowsB,lengthB] = size(simulationCollidedDroneWasTheFirstDetectedDrone);
                extraRows = lengthExecutionCollidedDroneWasTheFirstDetectedDrone - maxLengthCollidedDroneWasTheFirstDetectedDrone;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationCollidedDroneWasTheFirstDetectedDrone = [simulationCollidedDroneWasTheFirstDetectedDrone; extraRowsMatrix];      
                maxLengthCollidedDroneWasTheFirstDetectedDrone = lengthExecutionCollidedDroneWasTheFirstDetectedDrone;
            elseif maxLengthCollidedDroneWasTheFirstDetectedDrone > lengthExecutionCollidedDroneWasTheFirstDetectedDrone
                extraRows = maxLengthCollidedDroneWasTheFirstDetectedDrone - lengthExecutionCollidedDroneWasTheFirstDetectedDrone;
                for r = 1:1:extraRows
                    executionCollidedDroneWasTheFirstDetectedDrone = [executionCollidedDroneWasTheFirstDetectedDrone; NaN];
                end
            end
            simulationCollidedDroneWasTheFirstDetectedDrone = [simulationCollidedDroneWasTheFirstDetectedDrone executionCollidedDroneWasTheFirstDetectedDrone];

            % collect dronesDirectionOnCollision for each drone and each execution
            DronesDirectionOnCollisionFileNames = dir(append('dronesDirectionOnCollision-',executionChr,'-*.txt'));
            DronesDirectionOnCollisionFileNames = {DronesDirectionOnCollisionFileNames.name};
            executionDronesDirectionOnCollision = [];
            maxLengthDronesDronesDirectionOnCollision = 0;
            maxLengthExecutionDronesDirectionOnCollision = [];
            for drones = 1:1:length(DronesDirectionOnCollisionFileNames)
                DronesDirectionOnCollisionFileID = fopen(char(DronesDirectionOnCollisionFileNames(drones)), 'r');
                [A, count] = fscanf(DronesDirectionOnCollisionFileID, '%f, %f');
                dronesDronesDirectionOnCollision = [];        
                for i = 1:count
                    dronesDronesDirectionOnCollision = [dronesDronesDirectionOnCollision A(i)];
                end
                lengthDronesDronesDirectionOnCollision = length(dronesDronesDirectionOnCollision);
                if maxLengthDronesDronesDirectionOnCollision < lengthDronesDronesDirectionOnCollision
                    [lengthRowsB,lengthB] = size(executionDronesDirectionOnCollision); 
                    extraColumns = lengthDronesDronesDirectionOnCollision - maxLengthDronesDronesDirectionOnCollision;
                    extraColumnsMatrix = NaN * ones(lengthRowsB, extraColumns);
                    executionDronesDirectionOnCollision = [executionDronesDirectionOnCollision extraColumnsMatrix];      
                    maxLengthDronesDronesDirectionOnCollision = lengthDronesDronesDirectionOnCollision;
                elseif maxLengthDronesDronesDirectionOnCollision > lengthDronesDronesDirectionOnCollision
                    extraColumns = maxLengthDronesDronesDirectionOnCollision - lengthDronesDronesDirectionOnCollision;
                    [lengthRowsB,lengthB] = size(dronesDronesDirectionOnCollision); 
                    extraColumnsMatrix = NaN * ones(lengthRowsB, extraColumns);
                    dronesDronesDirectionOnCollision = [dronesDronesDirectionOnCollision extraColumnsMatrix];
                end
                executionDronesDirectionOnCollision = [executionDronesDirectionOnCollision; dronesDronesDirectionOnCollision];
                fclose(DronesDirectionOnCollisionFileID);
            end
            maxLengthExecutionDronesDirectionOnCollision = [maxLengthExecutionDronesDirectionOnCollision; maxLengthDronesDronesDirectionOnCollision];
            [lengthExecutionDronesDirectionOnCollision, columns] = size(executionDronesDirectionOnCollision);
            if maxLengthDronesDirectionOnCollision < lengthExecutionDronesDirectionOnCollision
                [lengthRowsB,lengthB] = size(simulationDronesDirectionOnCollision); 
                extraRows = lengthExecutionDronesDirectionOnCollision - maxLengthDronesDirectionOnCollision;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationDronesDirectionOnCollision = [simulationDronesDirectionOnCollision; extraRowsMatrix];      
                maxLengthDronesDirectionOnCollision = lengthExecutionDronesDirectionOnCollision;
            elseif maxLengthDronesDirectionOnCollision > lengthExecutionDronesDirectionOnCollision
                extraRows = maxLengthDronesDirectionOnCollision - lengthExecutionDronesDirectionOnCollision;
                [lengthRowsB,lengthB] = size(executionDronesDirectionOnCollision); 
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                executionDronesDirectionOnCollision = [executionDronesDirectionOnCollision; extraRowsMatrix];
            end
            simulationDronesDirectionOnCollision = [simulationDronesDirectionOnCollision executionDronesDirectionOnCollision];

            % collect the maximum number of simultaneous drones for each execution
            maximumNumberOfSimultaneousDronesFileName = append('maximumNumberOfSimultaneousDrones-',executionChr,'.txt');
            maximumNumberOfSimultaneousDronesFileID = fopen(maximumNumberOfSimultaneousDronesFileName, 'r');
            ExecutionMaximumNumberOfSimultaneousDrones = fscanf(maximumNumberOfSimultaneousDronesFileID, '%d');
            maximumNumberOfSimultaneousDrones = [maximumNumberOfSimultaneousDrones; ExecutionMaximumNumberOfSimultaneousDrones];
            fclose(maximumNumberOfSimultaneousDronesFileID);

            % collect TotalDetectedDronesAtCollision for each drone and each execution
            TotalDetectedDronesAtCollisionFileNames = dir(append('totalDetectedDronesAtCollision-',executionChr,'-*.txt'));
            TotalDetectedDronesAtCollisionFileNames = {TotalDetectedDronesAtCollisionFileNames.name};
            executionTotalDetectedDronesAtCollision = [];
            for drones = 1:1:length(TotalDetectedDronesAtCollisionFileNames)
                TotalDetectedDronesAtCollisionFileID = fopen(char(TotalDetectedDronesAtCollisionFileNames(drones)), 'r');
                [A, count] = fscanf(TotalDetectedDronesAtCollisionFileID, '%f');
                executionTotalDetectedDronesAtCollision = [executionTotalDetectedDronesAtCollision; count];
                fclose(TotalDetectedDronesAtCollisionFileID);
            end  
            lengthExecutionTotalDetectedDronesAtCollision = length(executionTotalDetectedDronesAtCollision);
            if maxLengthTotalDetectedDronesAtCollision < lengthExecutionTotalDetectedDronesAtCollision
                [lengthRowsB,lengthB] = size(simulationTotalDetectedDronesAtCollision); 
                extraRows = lengthExecutionTotalDetectedDronesAtCollision - maxLengthTotalDetectedDronesAtCollision;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationTotalDetectedDronesAtCollision = [simulationTotalDetectedDronesAtCollision; extraRowsMatrix];      
                maxLengthTotalDetectedDronesAtCollision = lengthExecutionTotalDetectedDronesAtCollision;
            elseif maxLengthTotalDetectedDronesAtCollision > lengthExecutionTotalDetectedDronesAtCollision
                extraRows = maxLengthTotalDetectedDronesAtCollision - lengthExecutionTotalDetectedDronesAtCollision;
                [lengthRowsB,lengthB] = size(executionTotalDetectedDronesAtCollision); 
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                executionTotalDetectedDronesAtCollision = [executionTotalDetectedDronesAtCollision; extraRowsMatrix];
            end
            simulationTotalDetectedDronesAtCollision = [simulationTotalDetectedDronesAtCollision executionTotalDetectedDronesAtCollision];

            % collect the deviation state for each drone that collided and each execution
            deviationStateAtCollisionFileNames = dir(append('deviationStateAtCollision-',executionChr,'-*.txt'));
            deviationStateAtCollisionFileNames = {deviationStateAtCollisionFileNames.name};
            executionDeviationStateAtCollision = [];
            executionOtherDeviationStateAtCollision = [];
            for drones = 1:1:length(deviationStateAtCollisionFileNames)
                deviationStateAtCollision = readtable(char(deviationStateAtCollisionFileNames(drones)));%NumberOfDeviationsFileID, '%f,%f,%f,%f,%f,%f,%f');
                executionDeviationStateAtCollision = [executionDeviationStateAtCollision; deviationStateAtCollision(1,1) deviationStateAtCollision(1,2)];
                executionOtherDeviationStateAtCollision = [executionOtherDeviationStateAtCollision; deviationStateAtCollision(1,2)];  
            end  
            if (not(isempty(executionDeviationStateAtCollision)))
                executionDeviationStateAtCollision = table2array(executionDeviationStateAtCollision); 
                executionOtherDeviationStateAtCollision = table2array(executionOtherDeviationStateAtCollision);

                [lengthExecutionDeviationStateAtCollision, C] = size(executionDeviationStateAtCollision);
                if maxLengthDeviationStateAtCollision < lengthExecutionDeviationStateAtCollision
                    [lengthRowsB,lengthB] = size(simulationDeviationStateAtCollision);
                    extraRows = lengthExecutionDeviationStateAtCollision - maxLengthDeviationStateAtCollision;
                    extraRowsMatrix = NaN * ones(extraRows, lengthB);
                    simulationDeviationStateAtCollision = [simulationDeviationStateAtCollision; extraRowsMatrix];      
                    maxLengthDeviationStateAtCollision = lengthExecutionDeviationStateAtCollision;
                elseif maxLengthDeviationStateAtCollision > lengthExecutionDeviationStateAtCollision
                    extraRows = maxLengthDeviationStateAtCollision - lengthExecutionDeviationStateAtCollision;
                    for r = 1:1:extraRows
                        executionDeviationStateAtCollision = [executionDeviationStateAtCollision; NaN NaN];
                    end
                end
                simulationDeviationStateAtCollision = [simulationDeviationStateAtCollision executionDeviationStateAtCollision];
            end
            
            % collect the number of collisions for each execution
            numberOfCollisionsFileName = append('numberOfCollisions-',executionChr,'.txt');
            numberOfCollisionsFileID = fopen(numberOfCollisionsFileName, 'r');
            ExecutionNumberOfCollisions = fscanf(numberOfCollisionsFileID, '%d');
            numberOfCollisions = [numberOfCollisions; ExecutionNumberOfCollisions];
            fclose(numberOfCollisionsFileID);
            
            % collect the number of collisions per time interval for each execution
            numberOfCollisionsPerIntervalFileName = append('numberOfCollisionsPerInterval-',executionChr,'.txt');
            numberOfCollisionsPerIntervalFileID = fopen(numberOfCollisionsPerIntervalFileName, 'r');
            executionNumberOfCollisionsPerInterval = fscanf(numberOfCollisionsPerIntervalFileID, '%d');            
            lengthExecutionNumberOfCollisionsPerInterval = length(executionNumberOfCollisionsPerInterval);
            if maxLengthNumberOfCollisionsPerInterval < lengthExecutionNumberOfCollisionsPerInterval
                [~,lengthB] = size(simulationNumberOfCollisionsPerInterval);
                extraRows = lengthExecutionNumberOfCollisionsPerInterval - maxLengthNumberOfCollisionsPerInterval;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationNumberOfCollisionsPerInterval = [simulationNumberOfCollisionsPerInterval; extraRowsMatrix];      
                maxLengthNumberOfCollisionsPerInterval = lengthExecutionNumberOfCollisionsPerInterval;
            elseif maxLengthNumberOfCollisionsPerInterval > lengthExecutionNumberOfCollisionsPerInterval
                extraRows = maxLengthNumberOfCollisionsPerInterval - lengthExecutionNumberOfCollisionsPerInterval;
                for r = 1:1:extraRows
                    executionNumberOfCollisionsPerInterval = [executionNumberOfCollisionsPerInterval; NaN];
                end
            end
            simulationNumberOfCollisionsPerInterval = [simulationNumberOfCollisionsPerInterval executionNumberOfCollisionsPerInterval];
            fclose(numberOfCollisionsPerIntervalFileID);
            
            % collect the total travel time for the stable for each drone and each execution
            totalTravelTimeStableFileNames = dir(append('totalTravelTimeStable-',executionChr,'-*.txt'));
            totalTravelTimeStableFileNames = {totalTravelTimeStableFileNames.name};
            executionTotalTravelTimeStable = [];
            for drones = 1:1:length(totalTravelTimeStableFileNames)
                totalTravelTimeStableFileID = fopen(char(totalTravelTimeStableFileNames(drones)), 'r');
                A = fscanf(totalTravelTimeStableFileID, '%f');
                executionTotalTravelTimeStable = [executionTotalTravelTimeStable; A];
                fclose(totalTravelTimeStableFileID);
            end   
            lengthExecutionTotalTravelTimeStable = length(executionTotalTravelTimeStable);
            if maxLengthTotalTravelTimeStable < lengthExecutionTotalTravelTimeStable
                [~,lengthB] = size(simulationTotalTravelTimeStable);
                extraRows = lengthExecutionTotalTravelTimeStable - maxLengthTotalTravelTimeStable;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationTotalTravelTimeStable = [simulationTotalTravelTimeStable; extraRowsMatrix];      
                maxLengthTotalTravelTimeStable = lengthExecutionTotalTravelTimeStable;
            elseif maxLengthTotalTravelTimeStable > lengthExecutionTotalTravelTimeStable
                extraRows = maxLengthTotalTravelTimeStable - lengthExecutionTotalTravelTimeStable;
                for r = 1:1:extraRows
                    executionTotalTravelTimeStable = [executionTotalTravelTimeStable; NaN];
                end
            end
            simulationTotalTravelTimeStable = [simulationTotalTravelTimeStable executionTotalTravelTimeStable];
            
            % collect the deadlock condition for the stable for each drone and each execution
            deadlockFileNames = dir(append('deadlock-',executionChr,'-*.txt'));
            deadlockFileNames = {deadlockFileNames.name};
            executionDeadlock = [];
            for drones = 1:1:length(deadlockFileNames)
                deadlockFileID = fopen(char(deadlockFileNames(drones)), 'r');
                A = fscanf(deadlockFileID, '%f');
                executionDeadlock = [executionDeadlock; A];
                fclose(deadlockFileID);
            end   
            lengthExecutionDeadlock = length(executionDeadlock);
            if maxLengthDeadlock < lengthExecutionDeadlock
                [~,lengthB] = size(simulationDeadlock);
                extraRows = lengthExecutionDeadlock - maxLengthDeadlock;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationDeadlock = [simulationDeadlock; extraRowsMatrix];      
                maxLengthDeadlock = lengthExecutionDeadlock;
            elseif maxLengthDeadlock > lengthExecutionDeadlock
                extraRows = maxLengthDeadlock - lengthExecutionDeadlock;
                for r = 1:1:extraRows
                    executionDeadlock = [executionDeadlock; NaN];
                end
            end
            simulationDeadlock = [simulationDeadlock executionDeadlock];
            
            % collect the number of sucessful trips per time interval for each execution
            numberOfSuccessfulTripsPerIntervalFileName = append('numberOfSuccessfulTripsPerInterval-',executionChr,'.txt');
            numberOfSuccessfulTripsPerIntervalFileID = fopen(numberOfSuccessfulTripsPerIntervalFileName, 'r');
            executionNumberOfSuccessfulTripsPerInterval = fscanf(numberOfSuccessfulTripsPerIntervalFileID, '%d');            
            lengthExecutionNumberOfSuccessfulTripsPerInterval = length(executionNumberOfSuccessfulTripsPerInterval);
            if maxLengthNumberOfSuccessfulTripsPerInterval < lengthExecutionNumberOfSuccessfulTripsPerInterval
                [~,lengthB] = size(simulationNumberOfSuccessfulTripsPerInterval);
                extraRows = lengthExecutionNumberOfSuccessfulTripsPerInterval - maxLengthNumberOfSuccessfulTripsPerInterval;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationNumberOfSuccessfulTripsPerInterval = [simulationNumberOfSuccessfulTripsPerInterval; extraRowsMatrix];      
                maxLengthNumberOfSuccessfulTripsPerInterval = lengthExecutionNumberOfSuccessfulTripsPerInterval;
            elseif maxLengthNumberOfSuccessfulTripsPerInterval > lengthExecutionNumberOfSuccessfulTripsPerInterval
                extraRows = maxLengthNumberOfSuccessfulTripsPerInterval - lengthExecutionNumberOfSuccessfulTripsPerInterval;
                for r = 1:1:extraRows
                    executionNumberOfSuccessfulTripsPerInterval = [executionNumberOfSuccessfulTripsPerInterval; NaN];
                end
            end
            simulationNumberOfSuccessfulTripsPerInterval = [simulationNumberOfSuccessfulTripsPerInterval ...
                executionNumberOfSuccessfulTripsPerInterval];
            fclose(numberOfSuccessfulTripsPerIntervalFileID);
            
            % collect the number of launched drones for each execution
%             subfolderName = append('2000-', executionChr, '/output');
%             cd(char(subfolderName))
%             numberOfLaunchedDrones = floor((length(dir('*')) - 2) / 3);
%             simulationNumberOfLaunchedDrones = [simulationNumberOfLaunchedDrones; numberOfLaunchedDrones];
%             cd ../..
            
            % collect the number of drones that reached each state for each execution
            probabilityOfDronesTransitToStateFileName = append('probabilityOfDronesTransitToState-',executionChr,'.txt');
            probabilityOfDronesTransitToStateFileID = fopen(probabilityOfDronesTransitToStateFileName, 'r');
            executionProbabilityOfDronesTransitToState = fscanf(probabilityOfDronesTransitToStateFileID, '%f');            
            lengthExecutionProbabilityOfDronesTransitToState = length(executionProbabilityOfDronesTransitToState);
            if maxLengthProbabilityOfDronesTransitToState < lengthExecutionProbabilityOfDronesTransitToState
                [~,lengthB] = size(simulationProbabilityOfDronesTransitToState);
                extraRows = lengthExecutionProbabilityOfDronesTransitToState - maxLengthProbabilityOfDronesTransitToState;
                extraRowsMatrix = NaN * ones(extraRows, lengthB);
                simulationProbabilityOfDronesTransitToState = [simulationProbabilityOfDronesTransitToState; extraRowsMatrix];      
                maxLengthProbabilityOfDronesTransitToState = lengthExecutionProbabilityOfDronesTransitToState;
            elseif maxLengthProbabilityOfDronesTransitToState > lengthExecutionProbabilityOfDronesTransitToState
                extraRows = maxLengthProbabilityOfDronesTransitToState - lengthExecutionProbabilityOfDronesTransitToState;
                for r = 1:1:extraRows
                    executionProbabilityOfDronesTransitToState = [executionProbabilityOfDronesTransitToState; NaN];
                end
            end
            simulationProbabilityOfDronesTransitToState = [simulationProbabilityOfDronesTransitToState ...
                executionProbabilityOfDronesTransitToState];
            fclose(probabilityOfDronesTransitToStateFileID);
            
            % collect the total number of collisions and drones for each execution
            totalNumberOfCollisionsAndDronesFileName = append('totalNumberOfCollisionsAndDrones-',executionChr,'.txt');
            totalNumberOfCollisionsAndDronesFileID = fopen(totalNumberOfCollisionsAndDronesFileName, 'r');
            executionTotalNumberOfCollisions = fscanf(totalNumberOfCollisionsAndDronesFileID, '%d, %d');     
            totalNumberOfDrones = [totalNumberOfDrones; executionTotalNumberOfCollisions(2)];
            totalNumberOfCollisions = [totalNumberOfCollisions; executionTotalNumberOfCollisions(1)];
            
            % collect minimum and maximum altitudes for each drone and execution
            achievedAltitudesFileNames = dir(append('achievedAltitudes-',executionChr,'-*.txt'));
            achievedAltitudesFileNames = {achievedAltitudesFileNames.name};
            executionMinimumAchievedAltitudes = [];
            executionMaximumAchievedAltitudes = [];
            for drones = 1:1:length(achievedAltitudesFileNames)
                achievedAltitudes = readtable(char(achievedAltitudesFileNames(drones)));%NumberOfDeviationsFileID, '%f,%f,%f,%f,%f,%f,%f');
                executionMinimumAchievedAltitudes = [executionMinimumAchievedAltitudes; achievedAltitudes(1,1)];
                executionMaximumAchievedAltitudes = [executionMaximumAchievedAltitudes; achievedAltitudes(1,2)];  
            end  
            if (not(isempty(executionMaximumAchievedAltitudes)))
                executionMinimumAchievedAltitudes = table2array(executionMinimumAchievedAltitudes); 
                executionMaximumAchievedAltitudes = table2array(executionMaximumAchievedAltitudes);

                [lengthExecutionMinimumAchievedAltitudes, C] = size(executionMinimumAchievedAltitudes);
                if maxLengthMinimumAchievedAltitudes < lengthExecutionMinimumAchievedAltitudes
                    [lengthRowsB,lengthB] = size(simulationAchievedAltitudes);
                    extraRows = lengthExecutionMinimumAchievedAltitudes - maxLengthMinimumAchievedAltitudes;
                    extraRowsMatrix = NaN * ones(extraRows, lengthB);
                    simulationAchievedAltitudes = [simulationAchievedAltitudes; extraRowsMatrix];
                    maxLengthMinimumAchievedAltitudes = lengthExecutionMinimumAchievedAltitudes;
                elseif maxLengthMinimumAchievedAltitudes > lengthExecutionMinimumAchievedAltitudes
                    extraRows = maxLengthMinimumAchievedAltitudes - lengthExecutionMinimumAchievedAltitudes;
                    for r = 1:1:extraRows
                        executionMinimumAchievedAltitudes = [executionMinimumAchievedAltitudes; NaN];
                        executionMaximumAchievedAltitudes = [executionMaximumAchievedAltitudes; NaN];
                    end
                end
                simulationAchievedAltitudes = [simulationAchievedAltitudes executionMinimumAchievedAltitudes executionMaximumAchievedAltitudes];
            end
            
        end

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % make each result with numberOfExecutions columns
        [nRows, nColumns] = size(simulationCollisionDistanceToTheBase);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationCollisionDistanceToTheBase = [simulationCollisionDistanceToTheBase extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationTimeUntilCollision);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationTimeUntilCollision = [simulationTimeUntilCollision extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationOutwardJourneyTime);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationOutwardJourneyTime = [simulationOutwardJourneyTime extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationReturnTripTime);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationReturnTripTime = [simulationReturnTripTime extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationDeliveryLandingTime);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationDeliveryLandingTime = [simulationDeliveryLandingTime extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationDeliveryTakeoffTime);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationDeliveryTakeoffTime = [simulationDeliveryTakeoffTime extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationLandingTime);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationLandingTime = [simulationLandingTime extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationMaximumDistance);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationMaximumDistance = [simulationMaximumDistance extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationcollisionTripStep);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationcollisionTripStep = [simulationcollisionTripStep extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationTakeoffTime);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationTakeoffTime = [simulationTakeoffTime extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationTotalTravelTime);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationTotalTravelTime = [simulationTotalTravelTime extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationTravelledDistance);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationTravelledDistance = [simulationTravelledDistance extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationWhichPairOfDronesCollided);
        if nColumns < 2 * numberOfExecutions
            extraColumns = 2 * numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationWhichPairOfDronesCollided = [simulationWhichPairOfDronesCollided extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationhasCollidedAfterDeviationAndHowManyDeviations);
        if nColumns < 2 * numberOfExecutions
            extraColumns = 2 * numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationhasCollidedAfterDeviationAndHowManyDeviations = [simulationhasCollidedAfterDeviationAndHowManyDeviations extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationCollidedDroneWasTheFirstDetectedDrone);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationCollidedDroneWasTheFirstDetectedDrone = [simulationCollidedDroneWasTheFirstDetectedDrone extraRowsMatrix];
        end
    %     [nRows, nColumns] = size(maxLengthExecutionTDDAC);
    %     if nColumns < numberOfExecutions
    %         extraColumns = numberOfExecutions - nColumns;
    %         extraRowsMatrix = NaN * ones(nRows, extraColumns);
    %         maxLengthExecutionTDDAC = [maxLengthExecutionTDDAC extraRowsMatrix];
    %     end
%         [nRows, nColumns] = size(simulationWhichDronesCollided);
%         if nColumns < 2 * numberOfExecutions
%             extraColumns = 2 * numberOfExecutions - nColumns;
%             extraRowsMatrix = NaN * ones(nRows, extraColumns);
%             simulationWhichDronesCollided = [simulationWhichDronesCollided extraRowsMatrix];
%         end
        [nRows, nColumns] = size(simulationDronesDirectionOnCollision);
        if nColumns < 2 * numberOfExecutions
            extraColumns = 2 * numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationDronesDirectionOnCollision = [simulationDronesDirectionOnCollision extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationTotalDetectedDronesAtCollision);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationTotalDetectedDronesAtCollision = [simulationTotalDetectedDronesAtCollision extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationTotalNumberOfDeviations);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationTotalNumberOfDeviations = [simulationTotalNumberOfDeviations extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationTakeoffNumberOfDeviations);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationTakeoffNumberOfDeviations = [simulationTakeoffNumberOfDeviations extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationOutwardJourneyNumberOfDeviations);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationOutwardJourneyNumberOfDeviations = [simulationOutwardJourneyNumberOfDeviations extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationDeliveryNumberOfDeviations);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationDeliveryNumberOfDeviations = [simulationDeliveryNumberOfDeviations extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationReturnTripNumberOfDeviations);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationReturnTripNumberOfDeviations = [simulationReturnTripNumberOfDeviations extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationLandingNumberOfDeviations);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationLandingNumberOfDeviations = [simulationLandingNumberOfDeviations extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationMeanNumberOfDeviations);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationMeanNumberOfDeviations = [simulationMeanNumberOfDeviations extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationDeviationStateAtCollision);
        if nColumns < 2 * numberOfExecutions
            extraColumns = 2 * numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationDeviationStateAtCollision = [simulationDeviationStateAtCollision extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationNumberOfCollisionsPerInterval);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationNumberOfCollisionsPerInterval = [simulationNumberOfCollisionsPerInterval extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationTotalTravelTimeStable);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationTotalTravelTimeStable = [simulationTotalTravelTimeStable extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationDeadlock);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationDeadlock = [simulationDeadlock extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationNumberOfSuccessfulTripsPerInterval);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationNumberOfSuccesfulTripsPerInterval = [simulationNumberOfSuccesfulTripsPerInterval extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationProbabilityOfDronesTransitToState);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationProbabilityOfDronesTransitToState = [simulationProbabilityOfDronesTransitToState extraRowsMatrix];
        end
        [nRows, nColumns] = size(simulationAchievedAltitudes);
        if nColumns < numberOfExecutions
            extraColumns = numberOfExecutions - nColumns;
            extraRowsMatrix = NaN * ones(nRows, extraColumns);
            simulationAchievedAltitudes = [simulationAchievedAltitudes extraRowsMatrix];
        end
        
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % collect all results of one simulation into one matrix
        finalSimulationData = [numberOfSuccessfulDrones elapsedTime];
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationCollisionDistanceToTheBase);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationCollisionDistanceToTheBase = [simulationCollisionDistanceToTheBase; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationCollisionDistanceToTheBase];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationTakeoffTime);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationTakeoffTime = [simulationTakeoffTime; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationTakeoffTime];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationOutwardJourneyTime);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationOutwardJourneyTime = [simulationOutwardJourneyTime; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end            
        finalSimulationData = [finalSimulationData simulationOutwardJourneyTime];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationDeliveryLandingTime);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationDeliveryLandingTime = [simulationDeliveryLandingTime; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationDeliveryLandingTime];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationDeliveryTakeoffTime);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationDeliveryTakeoffTime = [simulationDeliveryTakeoffTime; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationDeliveryTakeoffTime];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationReturnTripTime);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationReturnTripTime = [simulationReturnTripTime; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end            
        finalSimulationData = [finalSimulationData simulationReturnTripTime];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationLandingTime);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationLandingTime = [simulationLandingTime; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationLandingTime];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationTotalTravelTime);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationTotalTravelTime = [simulationTotalTravelTime; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationTotalTravelTime];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationTimeUntilCollision);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationTimeUntilCollision = [simulationTimeUntilCollision; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationTimeUntilCollision];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationMaximumDistance);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationMaximumDistance = [simulationMaximumDistance; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationMaximumDistance];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationTravelledDistance);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationTravelledDistance = [simulationTravelledDistance; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationTravelledDistance];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationcollisionTripStep);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationcollisionTripStep = [simulationcollisionTripStep; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationcollisionTripStep];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationWhichPairOfDronesCollided);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationWhichPairOfDronesCollided = [simulationWhichPairOfDronesCollided; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationWhichPairOfDronesCollided];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationhasCollidedAfterDeviationAndHowManyDeviations);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationhasCollidedAfterDeviationAndHowManyDeviations = [simulationhasCollidedAfterDeviationAndHowManyDeviations; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationhasCollidedAfterDeviationAndHowManyDeviations];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationCollidedDroneWasTheFirstDetectedDrone);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationCollidedDroneWasTheFirstDetectedDrone = [simulationCollidedDroneWasTheFirstDetectedDrone; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationCollidedDroneWasTheFirstDetectedDrone];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationTotalDetectedDronesAtCollision);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationTotalDetectedDronesAtCollision = [simulationTotalDetectedDronesAtCollision; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationTotalDetectedDronesAtCollision];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationDronesDirectionOnCollision);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationDronesDirectionOnCollision = [simulationDronesDirectionOnCollision; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationDronesDirectionOnCollision];

    %    [finalNRows, finalNColumns] = size(finalSimulationData);
    %     [nRows, nColumns] = size(maxLengthExecutionTDDAC);
    %     if nRows < finalNRows
    %         extraRows = finalNRows - nRows;
    %         extraRowsMatrix = NaN * ones(extraRows, nColumns);
    %         maxLengthExecutionTDDAC = [maxLengthExecutionTDDAC; extraRowsMatrix];
    %     elseif nRows > finalNRows
    %         extraRows = nRows - finalNRows;
    %         extraRowsMatrix = NaN * ones(extraRows, 1);
    %         finalSimulationData = [finalSimulationData; extraRowsMatrix];
    %     end 
    %     finalSimulationData = [finalSimulationData maxLengthExecutionTDDAC];

%         [finalNRows, finalNColumns] = size(finalSimulationData);
%         [nRows, nColumns] = size(simulationWhichDronesCollided);
%         if nRows < finalNRows
%             extraRows = finalNRows - nRows;
%             extraRowsMatrix = NaN * ones(extraRows, nColumns);
%             simulationWhichDronesCollided = [simulationWhichDronesCollided; extraRowsMatrix];
%         elseif nRows > finalNRows
%             extraRows = nRows - finalNRows;
%             extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
%             finalSimulationData = [finalSimulationData; extraRowsMatrix];
%         end 
%         finalSimulationData = [finalSimulationData simulationWhichDronesCollided];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationTotalNumberOfDeviations);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationTotalNumberOfDeviations = [simulationTotalNumberOfDeviations; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationTotalNumberOfDeviations];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationTakeoffNumberOfDeviations);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationTakeoffNumberOfDeviations = [simulationTakeoffNumberOfDeviations; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationTakeoffNumberOfDeviations];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationOutwardJourneyNumberOfDeviations);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationOutwardJourneyNumberOfDeviations = [simulationOutwardJourneyNumberOfDeviations; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationOutwardJourneyNumberOfDeviations];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationDeliveryNumberOfDeviations);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationDeliveryNumberOfDeviations = [simulationDeliveryNumberOfDeviations; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationDeliveryNumberOfDeviations];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationReturnTripNumberOfDeviations);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationReturnTripNumberOfDeviations = [simulationReturnTripNumberOfDeviations; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationReturnTripNumberOfDeviations];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationLandingNumberOfDeviations);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationLandingNumberOfDeviations = [simulationLandingNumberOfDeviations; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationLandingNumberOfDeviations];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationMeanNumberOfDeviations);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationMeanNumberOfDeviations = [simulationMeanNumberOfDeviations; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationMeanNumberOfDeviations];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(maximumNumberOfSimultaneousDrones);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            maximumNumberOfSimultaneousDrones = [maximumNumberOfSimultaneousDrones; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData maximumNumberOfSimultaneousDrones];

        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationDeviationStateAtCollision);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationDeviationStateAtCollision = [simulationDeviationStateAtCollision; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationDeviationStateAtCollision];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(numberOfCollisions);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            numberOfCollisions = [numberOfCollisions; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData numberOfCollisions];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationNumberOfCollisionsPerInterval);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationNumberOfCollisionsPerInterval = [simulationNumberOfCollisionsPerInterval; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationNumberOfCollisionsPerInterval];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationTotalTravelTimeStable);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationTotalTravelTimeStable = [simulationTotalTravelTimeStable; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationTotalTravelTimeStable];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationDeadlock);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationDeadlock = [simulationDeadlock; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationDeadlock];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationNumberOfSuccessfulTripsPerInterval);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationNumberOfSuccessfulTripsPerInterval = [simulationNumberOfSuccessfulTripsPerInterval; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationNumberOfSuccessfulTripsPerInterval];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationNumberOfLaunchedDrones);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationNumberOfLaunchedDrones = [simulationNumberOfLaunchedDrones; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationNumberOfLaunchedDrones];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationProbabilityOfDronesTransitToState);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationProbabilityOfDronesTransitToState = [simulationProbabilityOfDronesTransitToState; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationProbabilityOfDronesTransitToState];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(totalNumberOfCollisions);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            totalNumberOfCollisions = [totalNumberOfCollisions; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData totalNumberOfCollisions];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(totalNumberOfDrones);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            totalNumberOfDrones = [totalNumberOfDrones; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData totalNumberOfDrones];
        
        [finalNRows, finalNColumns] = size(finalSimulationData);
        [nRows, nColumns] = size(simulationAchievedAltitudes);
        if nRows < finalNRows
            extraRows = finalNRows - nRows;
            extraRowsMatrix = NaN * ones(extraRows, nColumns);
            simulationAchievedAltitudes = [simulationAchievedAltitudes; extraRowsMatrix];
        elseif nRows > finalNRows
            extraRows = nRows - finalNRows;
            extraRowsMatrix = NaN * ones(extraRows, finalNColumns);
            finalSimulationData = [finalSimulationData; extraRowsMatrix];
        end 
        finalSimulationData = [finalSimulationData simulationAchievedAltitudes];

        writematrix(finalSimulationData)
        cd '..';
    end
    cd '..';
end

% classdef collectResults < handle
%     properties
%         maxLengthData
%         simulationData
%     end
%     methods
%         function results = collectResults()
%             results.maxLengthData = 0;
%             results.simulationData = [];
%         end
%         % collect the set of files of some measure for each drone
%         function simulationData = collectResult(filePrefix, execChr)
%             fileNames = dir(append(filePrefix,execChr,'-*.txt'));
%             fileNames = {fileNames.name};
%             executionData = [];
%             for drones = 1:1:length(fileNames)
%                 fileID = fopen(char(fileNames(drones)), 'r');
%                 A = fscanf(fileID, '%f');
%                 executionData = [executionData; A];
%                 fclose(fileID);
%             end   
%             lengthExecutionData = length(executionData);
%             if maxLengthData < lengthExecutionData
%                 [~,lengthB] = size(simulationData);
%                 extraRows = lengthExecutionData - maxLengthData;
%                 extraRowsMatrix = NaN * ones(extraRows, lengthB);
%                 simulationData = [simulationData; extraRowsMatrix];      
%                 maxLengthData = lengthExecutionData;
%             elseif maxLengthData > lengthExecutionData
%                 extraRows = maxLengthData - lengthExecutionData;
%                 for r = 1:1:extraRows
%                     executionData = [executionData; NaN];
%                 end
%             end
%             simulationData = [simulationData executionData];
%         end    
%     end
% end
