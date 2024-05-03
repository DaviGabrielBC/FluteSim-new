#cd SimulationResults
for folder in 2000-0 2000-1 2000-2 2000-3; do
        cd $folder

	# remove a palavra drone, os caracteres "(" e ")" e quebras de linha
	find . -type f -iname "droneCollisionData-*.txt" -exec sed -i 's/drone //g' {} +
	find . -type f -iname "droneCollisionData-*.txt" -exec sed -i 's/drone //g' {} +
	find . -type f -iname "droneCollisionData-*.txt" -exec sed -i 's/drone //g' {} +
	find . -type f -iname "droneCollisionData-*.txt" -exec sed -i 's/ /\n/g' {} +
	find . -type f -iname "droneCollisionData-*.txt" | while read FILE; do sort --unique "${FILE}" --output="${FILE}" ; done
	find . -type f -iname "droneCollisionData-*.txt" | while read FILE; do uniq "${FILE}" > "${FILE}" ; done

	# remove CSVs finais existentes e junta os sub-CSVs em um único CSV de cada tipo com os respectivos rótulos
	rm generalSimulationData.csv
	rm generalDroneData.csv
	rm droneCollisionData.csv

	find . -type f -name 'generalSimulationData-*.csv' -exec cat {} + > generalSimulationData.csv
	find . -type f -name 'generalDroneData-*.csv' -exec cat {} + >> generalDroneData.csv
	find . -type f -name 'droneCollisionData-*.csv' -exec cat {} + >> droneCollisionData.csv
	#cat "generalSimulationData-*.csv" >> generalSimulationData.csv
	#cat "generalDroneData-*.csv" >> generalDroneData.csv

	sed -i '1s/^/Numero da execucao, numero total de drones com sucesso, tempo de relogio decorrido, numero maximo de drones simultaneos, numero de drones colidentes no tempo estavel, probabilidade dos drones transitarem para um estado - p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33, p34, p35, p36, p37, numero total de drones colidentes, numero total de drones lancados, numero de drones lancados no tempo estavel, numero de drones lancados no tempo estavel - numero de drones em viagem ao final da simulacao\n/' generalSimulationData.csv
	sed -i '1s/^/Numero da execucao, drone ID, distancia maxima atingida, distancia viajada, tempo de decolagem, tempo de ida, tempo de pouso da entrega, tempo de decolagem da entrega, tempo de retorno, tempo de pouso, numero total de desvios, numero de desvios na decolagem, numero de desvios na viagem de ida, numero de desvios na entrega, numero de desvios na viagem de retorno, numero de desvios no pouso, numero medio de desvios, altitude minima atingida, altitude maxima atingida, porcentagem do voo fora do volume de controle, tempo de viagem total dos drones no tempo estavel, tempo de viagem total dos drones fora do tempo estavel\n/' generalDroneData.csv
	sed -i '1s/^/Numero da execucao, drone ID, distancia da colisao a base, tempo ate colisao, posicao da colisao no eixo x, posicao da colisao no eixo y (altitude), posicao da colisao no eixo z, etapa da viagem na colisao, etapa da viagem dos pares que colidiram1, etapa da viagem dos pares que colidiram2, pares que colidiram1, pares que colidiram2, direcao do drone na colisao, direcao do outro drone na colisao, estado de desvio na colisao, estado de desvio do outro drone na colisao, colidiu apos desvio, numero de desvios ate colisao, colidiu com o primeiro drone detectado, numero de drones detectados na colisao, numero total de desvios, numero de desvios na decolagem, numero de desvios na viagem de ida, numero de desvios na entrega, numero de desvios na viagem de retorno, numero de desvios no pouso, numero medio de desvios\n/' droneCollisionData.csv
	cd ..
done
