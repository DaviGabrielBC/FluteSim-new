Sumário

1. Indicação de ferramentas básicas
2. Instruções para instalação
3. Versões e artigos sobre os simuladores
4. Lógica do simulador
5. Como alterar parâmetros das simulações
6. Como executar simulações
    1. Execuções simultâneas
7. Nova Coleta de Resultados (Atual)
    1. Painel de Resultados (Dashboard)
    2. Coleta de Resultados ANTIGA
8. Como depurar/debuggar a simulação
9. Modo de teste
______________________________________________________________________________________________________
1.  Ferramentas básicas

    1. Linguagem de programação: C#
    2. Motor de jogo Unity
        1. Quatro cursos sobre Unity: https://www.coursera.org/specializations/programming-unity-game-development   Não é necessário assistir todas as aulas, mas pode ajudar em algum ponto específico. Esse curso era gratuito, bastando se inscrever em cada curso individualmente. Parece que agora é pago, então você pode procurar outros materiais sobre Unity e C#. 
        2. Este vídeo pode ajudar a iniciar na Unity: https://www.youtube.com/watch?v=lgUIx75fJ_E.
        3. Livro: CHAMILLARD, A.T. Beginning C# Programming with Unity. 1. ed. Colorado Springs, Colorado, EUA: Burning Teddy, 2017. Disponível em: https://github.com/shannonasmith/C_Sharp_books/blob/main/Beginning%20C%23%20Programming%20with%20Unity%20-%20Visual%20Studio%20Edition%20(2017).pdf.
______________________________________________________________________________________________________
2. Requisitos de instalação

    1. Instalar Unity 2022.3.22f1 (64-bit) (versão do simulador original: 2017.3.1f1)
        1. Este processo vai instalar o Visual Studio também
        2. Eu estou usando em Windows, mas tem versões para Mac (testada) e Linux
______________________________________________________________________________________________________
3. Versões do Simulador

    1. UTSim original: https://github.com/AmrBarghouthi/PSUT_Drones_Simuation 
        1. O artigo "UTSim: A framework and simulator for UAV air traffic integration, control, and communication" dá uma boa visão sobre ele.
    2. Artigos: 
        1. CoUrb 2021 (português): https://sol.sbc.org.br/index.php/courb/article/view/17113 
        2. CoUrb 2022 (português): https://sol.sbc.org.br/index.php/courb/article/view/21446 
        3. IEEE T-ITS 2024: https://ieeexplore.ieee.org/document/10318074
            1. Resultados em Paper Results/IEEE T-ITS Drones in the Big City Results.xlsx
        4. FiCloud 2023: https://ieeexplore.ieee.org/document/10410805
        5. SBRC 2024 - Pousos e Decolagens (português): https://sol.sbc.org.br/index.php/sbrc/article/view/29808
        6. SBRC 2024 - Atraso de Comunicação (português): https://sol.sbc.org.br/index.php/sbrc/article/view/29813
______________________________________________________________________________________________________
4. Lógica do simulador

Para acompanhar o código você deve abrir o projeto FluteSim.sln na pasta raiz e o projeto na Unity através do UnityHub, abrindo o projeto pela pasta raiz.

A simulação começa com a cena Assets/startSimulation.unity. Essa cena contém um objeto chamado startSimulationRoot. Quando uma cena é carregada, as funções Start() de todos os scripts anexados a todos os objetos são chamadas. No objeto startSimulationRoot, há o script Simulation Parameters, responsável basicamente pelos parâmetros da simulação e gerenciamento da simulação (arquivo Assets\code\configSimulationScripts\SimulationParameters.cs). 

A função mais importante deste arquivo (SimulationParameters.cs) é a Start(). Ela gerencia as simulações, sendo responsável por 
	1) terminar a execução total (após todas as simulações), 
	2) definir alguns PlayerPrefs (parâmetros que serão usados na próxima simulação, 
	3) definir caminhos e criar pastas para os resultados cada simulação (makeCase()), 
	4) carregar a cena da próxima simulação (emptySpace) e 
	5) iniciá-la (mesma linha).

Essa cena (emptySpace) contém três objetos (simulationRoot, Directional Light e Camera). Em simulationRoot, há os scripts Simulation Manager e Communication, responsáveis, respectivamente, pela simulação atual e pela comunicação (arquivos Assets\code\configSimulationScripts\SimulationManager.cs e Assets\code\communicationScripts\Communication.cs).

SimulationManager em Start() define a escala de tempo da simulação (atualmente acelerada em 3x em relação ao tempo de relógio), cria subpastas, arquivos CSV de resultados gerais da simulação (como tempo decorrido, número de colisões, número drones na simulação por passo de tempo e número máximo de drones na simulação), recebe os PlayerPrefs de SimulationParameters, define localizações dos dronepads de início e cria e seta um timer para criação dos drones.

Outra função importante em SimulationManager é a FixedUpdate(), chamada a cada passo de tempo da simulação. Ela gera novos drones (cria os drones com um plano de voo inicial), coleta alguns resultados por passo de simulação, como número de colisões por intervalo (numberOfCollisionsPerInterval) e verifica se todos os drones na simulação terminaram. Se sim ou se o tempo é igual ou maior que maximumStableTime, ela salva diversos resultados gerais da simulação no arquivo CSV generalSimulationData.csv e carrega a cena inicial (StartSimulation).

A cena startSimulation chama SimulationParameters.Start(), que atualiza os PlayerPrefs necessários e vai para a próxima simulação, chamando emptySpace novamente. Este laço ocorre a cada simulação (30 execuções, diferentes taxas de chegadas, etc) até terminar.

Os drones gerais são do tipo droneWithPid (Assets\code\droneScripts\droneWithPid.cs). Nela, estão todas as abordagens de desvio, resultados coletados por drone e (quase) toda a lógica para funcionamento do drone.

![FluteSimDiagram](Images/fluteSimDiagram.png)

______________________________________________________________________________________________________
5. Onde alterar os parâmetros das simulações

Os parâmetros da simulação estão basicamente em SimulationParameters.c (Assets\code\configSimulationScripts\SimulationParameters.cs).

Variáveis importantes nesse arquivo:
- averageArrivalRate: contém as taxas de chegadas de drone na simulação. Essa taxa segue uma distribuição Poisson (exemplo: 2/60f gera uma taxa de 2 drones/min). A definição de quando o próximo drone é gerado ocorre de acordo com um número aleatório gerado e essa taxa em SimulationManager.cs.
- droneNumbers: número máximo de drones em cada simulação. O tamanho desse vetor deve ser igual ao tamanho do vetor de averageArrivalRate (essa variável faz mais sentido para simulações com taxa constante, em que você dá tempo suficiente e espera todos os drones terminarem; para taxa Poisson (a atual), use um número garantidamente grande para o tempo de simulação e taxa, como 2000).
- rangexz: define área de entrega (atualmente de -450 a 450 nos eixos x e z (eixo y é o eixo vertical))
- rangey: define número de altitudes de voo diferenes para voo em cruzeiro (atualmente usamos 1 para obter um cenário mais denso e maior probabilidade de colisões)
- numberOfExecutions: número de execuções para cada taxa de chegadas para medir variações estatísticas entre as simulações (atualmente 30)
- minimumFlightHeight: altitude mínima de voo (atualmente 30)
- collisionAvoidanceApproach: abordagem de desvio (0: FazerNada, 1: Aleatório, 2: à Direita, 3: Seo et al. / SeoKimKimTsourdos, 4: SingleDrone, 5: MultiDrone ou 6: GeoDrone / SpeedDrone)
- droneMaxInitialSpeed: velocidade inicial máxima dos drones em metros por segundo (atualmente 20 m/s)
- simulationTimeInMinutes: tempo máximo de simulação em minutos (atualmente não está sendo usada)
- minimumStableTime: tempo mínimo de simulação até chegar no tempo estável em segundos (deve ser definido empiricamente com algumas simulações para cada cenário)
- maximumStableTime: tempo máximo da simulação em segundos = minimumStableTime + tempo de simulação no tempo estável em segundos (deve ser definido empiricamente com algumas simulações para cada cenário)  (exemplo: 3600 em maximumStableTime demora 20 min do tempo de relógio para executar e simula 1h)

Outras variáveis:
- numberOfCases influencia no nome das pastas de resultados (nome das pastas é "numeroDeDrones-numberOfCases). Pode ser usada para simular várias abordagens automaticamente, mediante ajuste na implementação. Não muda nada se executar cada abordagem separadamente e concomitantemente. 
_____________________________________________________________________________________________________
6. Como executar simulações

	6.1. Abrir o UnityHub, adicionar o projeto (selecionando a pasta raiz) e abri-lo. 
	6.2. Na Unity, na aba Project (costuma estar na parte inferior esquerda), ir em Assets, abrir a cena "startSimulation" e dar play! 
	6.3. A simulação termina automaticamente. 

Não é necessário abrir o Visual Studio e clicar em "anexar ao Unity" para executar; esse procedimento só é necessário para depurar o código. 

A aba "Game" da Unity mostra e acompanha o objeto ativo, ou seja, o último drone criado. No canto superior esquerdo da simulação nessa aba, é mostrado o nome do último objeto criado (drone x). Abaixo é mostrado o tempo de simulação (que está atualmente acelerado em 3x em relação ao tempo de relógio). Esse tempo vai até maximumStableTime segundos (ver seção 5. Parâmetros da simulação). 

A aba "Scene" mostra o cenário da simulação com todos os drones. Você pode apertar CTRL + selecionar todos os drones que deseja ver na cena. Sempre que um objeto é detectado por um drone, uma linha aparece conectando o drone com o objeto, para facilitar a visualização. 
_____________________________________________________________________________________________________
6a. Execuções simultâneas

Para executar simulações simultâneas numa mesma máquina, é necessário copiar o projeto para uma outra pasta. Após alterar o projeto como desejado e abri-lo na Unity, cada simulação simultânea deve ter um nome de Projeto diferente antes de iniciar a simulação. Para isso, no editor da Unity, vá em Edit -> Project Settings -> Player. A guia Inspector abrirá do lado direito. Nela, mude o nome de Product Name (exemplo: DroneSimulation2, DroneSimulation3, etc), garantindo que todas as simulações simultâneas tenham nomes diferentes. Após isso, inicie a execução de cada simulação. É interessante verificar quanto processamento as simulações estão usando para saber o número de simulações simultâneas possíveis (digite CTRL + ALT + DEL e abra o gerenciador de tarefas, vá na guia processos e veja CPU). Também pode ser interessante monitorar a temperatura dos componentes com algum software como o HWMonitor. Pode ser que não funcione para Unity 2022, mas com Unity 2017 funciona. 
_____________________________________________________________________________________________________
7. Nova Coleta de Resultados (Atual)

Todas as simulações geram uma pasta SimulationResults na pasta raiz do projeto. Se já houver uma subpasta com o mesmo nome que a simulação atual vai usar, a simulação fica dando erro, para não sobrescrever resultados de simulações anteriores. Dentro dessa pasta, alguns arquivos com os resultados das simulações são gerados. 

Para transferir os resultados coletados de uma máquina a outra, recomendo que você comprima os arquivos num zip ou rar e transfira apenas um arquivo. Essa recomendação serve para grandes quantidades de arquivos ou arquivos muito grandes. 

Os scripts para coleta de resultados estão na pasta "scripts para coleta de resultados/Graficos da nova versao do simulador". Todos os scripts contêm caminhos locais para o meu computador em seu início. Você deve alterar esses caminhos para o local onde estiver guardando os resultados. Para executar os scripts, você pode instalar git via: https://git-scm.com/downloads (ele instala um terminal em conjunto). O script em bash "1-collectResults-v2.sh" pré-processa os resultados (junta 
	1) os CSVs por simulação em um único CSV para todas as simulações, 
	2) os CSVs para dados gerais por drones de cada drone em um único CSV para todos os drones e 
	3) os CSVs para dados de colisões por drones de cada drone em um único CSV para todos os drones, além de colocar os rótulos em cada arquivo CSV final). 

Detalhes e os passos para coleta de resultados estão a seguir:

1. Primeiro, copie 1-collectResults-v2.sh para a mesma pasta de SimulationResults e executá-lo (se necessário alterar nome das pastas no script). Exemplo: usando Git Bash, executar "bash 1-collectResults-v2.sh". Este script gera os arquivos "generalSimulationData.csv", "droneGeneralData.csv" e "droneCollisionData.csv" com os devidos rótulos. 

2. Se quiser usar um editor de planilhas, importe os arquivos gerados para o editor. A planilha anexa "Desvio  GeoDrone - 2, 5, 10, 20, 50, 100 e 200 drones" contém as planilhas (Médias*), que calcula a média de médias e intervalo de confiança para alguns resultados coletados (formato antigo; você deve adaptá-la para o formato novo seguindo a mesma ideia). As planilhas anexas de 3 a 7 contêm alguns gráficos.  

3. Para gerar gráficos no MATLAB, abrir o script para a geração do gráfico desejado, alterar os caminhos e executá-lo (pode estar em qualquer pasta). Os scripts desta pasta (Graficos da nova versao do simulador) já estão convertidos para a nova versão do simulador (eles leem os CSVs atuais). Os scripts na pasta acima (para coleta de resultados) ainda precisam ser convertidos para ler os CSVs atuais. Isso será feito sob demanda (caso você converta um script ou crie novos, compartilhe na sua branch do projeto) 

4. Alguns arquivos ainda são salvos separadamente (mas bem menos arquivos do que antes):  
	1. Por drone: drones em deadlock ao fim da simulação (caso raro)
	2. Por simulação (porque possuem tamanhos variáveis de acordo com o tempo de simulação, mas podem ser unidos em um único CSV no futuro):
		1. Número de colisões acumulado por intervalo de tempo
		2. Número de colisões por intervalo de tempo 
		3. Número de viagens bem-sucedidas por intervalo de tempo
_____________________________________________________________________________________________________
7a. Painel de Resultados (Dashboard)

O Israel S. Barros (aluno de mestrado da UFABC) implementou um painel de resultados em Python, que aceita como entrada os três arquivos de resultados compilados pelo arquivo "1-collectResults-v2.sh" e plota os principais gráficos. Esse painel pode ajudar iniciantes no simulador e a ter uma visualização rápida dos resultados. Seu repositório está armazenado em: https://github.com/raelbarros/Streamlit_FluteSim. 
_____________________________________________________________________________________________________
7b. Coleta de Resultados ANTIGA

Todas as simulações geram uma pasta SimulationResults na pasta raiz do projeto. Se já houver uma subpasta com o mesmo nome que a simulação atual vai usar, a simulação fica dando erro, para não sobrescrever resultados de simulações anteriores. Dentro dessa pasta, diversos arquivos com os resultados das simulações são gerados. 

Para transferir os resultados coletados de uma máquina a outra, recomendo que você comprima os arquivos num zip ou rar e transfira apenas um arquivo. 

Os scripts para coleta de resultados estão na pasta "scripts para coleta de resultados". Todos os scripts contêm caminhos locais para o meu computador em seu início. Você deve alterar esses caminhos para o local onde estiver guardando os resultados. O script em bash "collectResults.sh" pré-processa os resultados e o script em MATLAB "collectResults.m" gera uma espécie de csv com todos os resultados. 

Detalhes e os passos para coleta de resultados estão a seguir:

1. Primeiro você precisa copiar collectResults.sh para a mesma pasta de SimulationResults e executá-lo (se necessário alterar nome das pastas no script). Exemplo: usando Git Bash (instalar via: https://git-scm.com/downloads), executar "bash collectResults.sh". 
2. Abrir collectResults.m no MATLAB, alterar os caminhos necessários e o número de execuções (se for diferente de 30) e executar (ele pode estar em qualquer pasta). 
   collectResults.m gera um arquivo "finalSimulationData.txt" na pasta de cada experimento (Exemplo: SimulationResults/2000-0/finalSimulationData.txt). Esse arquivo é um csv sem o cabeçalho com os rótulos. 
3. Se quiser usar um editor de planilhas, importe o arquivo "finalSimulationData.txt" para o editor. A planilha "Desvio  GeoDrone - 2, 5, 10, 20, 50, 100 e 200 drones" contém exemplos do conteúdo de finalSimulationData e os rótulos (ela está em scripts de coleta de resultados). Também contém as planilhas (Médias*), que contém cálculos de médias e intervalo de confiança para alguns resultados coletados. As planilhas de 3 a 7 contêm alguns gráficos.
4. Para continuar no MATLAB, abrir o script para a geração do gráfico desejado, alterar os caminhos e executar (também pode estar em qualquer pasta).

O arquivo "rotulos_csv.txt" contém os rótulos para o arquivo "finalSimulationData.txt" e os respectivos índices (em português). 
	- Quando um rótulo ocupa apenas uma coluna, esse resultado é composto por 30 linhas referentes às 30 simulações (por exemplo, número de colisões: cada linha contém o número de colisões de cada uma das 30 simulações). 
	- Quando um rótulo ocupa 30 colunas, cada coluna contém o resultado de cada simulação (exemplo: distância da colisão à base, 30 colunas para as 30 simulações, cada coluna contém um número de linhas equivalente ao número de drones que colidiu naquela simulação e o valor da "célula" é a distância da colisão à base em metros daquele drone daquela simulação. 
	- Quando um rótulo ocupa 60 colunas, cada 2 colunas formam os resultados de cada simulação. Nesse caso, o resultado é par a par (exemplo: etapa da viagem dos pares de drones que colidiram, a coluna 1 contém a etapa da viagem do drone que colidiu com o drone na mesma linha da coluna 2). 
	- A ideia de conter dados por simulação é calcular média de médias para uma análise estatística correta. 
	- O MATLAB trabalha com matrizes cheias, então quando não há resultados as células são preenchidas por NaN (isso não necessariamente é um erro, mas pode ser) (exemplo: número de colisões que ocupa apenas 30 linhas, as linhas restantes são preenchidas por NaN). 
______________________________________________________________________________________________________
8. Como depurar/debuggar a simulação

Para depurar a simulação, basta clicar em Anexar ao Unity no Visual Studio com o projeto aberto e com o Unity aberto e iniciar a simulação. É possível colocar breakpoints, executar linha a linha e ver valores de variáveis. 
______________________________________________________________________________________________________
9. Modo de teste

É possível executar testes com dois drones apenas, para testar novas abordagens. Para isso, é necessário modificar dois arquivos, SimulationManager.cs e SimulationParameters.cs. Em SimulationManager, descomente as linhas:

- 156 (int testI = 0;)
- 162-179 
- 239-245
- 257-280 e 
- troque a atribuição da linha 312 por 0.01f (este valor está comentado no final da linha). 

Em SimulationParameters.cs, altere droneNumbers de 2000 para 2.

Recomendo alterar Time.timeScale para 1 (linha 345 em Start() em loadEnv) em testes, para facilitar a visualização. timeScale pode acelerar (> 1) ou retardar a simulação (< 1), caso o computador tenha recursos suficientes (processamento).

testI = 0 faz o teste de dois drones voando um em direção ao outro a 180º (colisão frontal). Eles têm o mesmo plano de voo: decolar, voar ao destino, pousar, esperar, decolar, voltar e pousar. Eles começam nas posições (0,1,0) e (200,1,0) e vão para (200,1,0) e (0,1,0).
 
testI = 3 faz o teste de dois drones voando de forma que suas trajetórias se cruzam a 90º (colisão lateral). Além do mesmo plano de voo, eles começam em (0,1,0) e (0,1,100) e vão para (100,1,100) e (0,1,100). 

TODO: implementar uma função modo de teste. 
