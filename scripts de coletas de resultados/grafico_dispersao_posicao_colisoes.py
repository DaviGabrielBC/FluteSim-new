import os
import matplotlib.pyplot as plt

taxa_poisson = '2'

def obter_arquivos():
    # Diretório onde estão os arquivos
    diretorio = 'C:\\Users\\Fabíola\\Desktop\\colisoes-kamienski'

    padrao_nome_arquivo = 'collisionPosition-'

    arquivos_encontrados = []
    global tuplas

    # Percorre todos os arquivos no diretório
    for nome_arquivo in os.listdir(diretorio):
        if padrao_nome_arquivo in nome_arquivo:
            # Lê o conteúdo do arquivo
            with open(os.path.join(diretorio, nome_arquivo), 'r') as arquivo:
                conteudo = arquivo.read()

            # Verifica se o conteúdo do arquivo é uma tupla válida
            try:
                tupla = eval(conteudo)
                tuplas.append(tupla)
                a, b, c = tupla
                

                # Verifica a condição b < h
                if isinstance(a, float) and isinstance(b, float) and isinstance(c, float) and b < 30.0:
                    arquivos_encontrados.append(nome_arquivo)
            except (SyntaxError, NameError, TypeError):
                pass

    return arquivos_encontrados

# Chama a função para obter os nomes dos arquivos
tuplas = []
nomes_arquivos = obter_arquivos()
#print(tuplas)

# Exibe os nomes dos arquivos encontrados
#for nome_arquivo in nomes_arquivos:
#    print(nome_arquivo)

# Extrai os valores do primeiro e terceiro elemento de cada tupla
x = [tupla[0] for tupla in tuplas]
y = [tupla[2] for tupla in tuplas]

# Plota o gráfico de dispersão
plt.scatter(x, y)
plt.xlabel('Pos. X')
plt.ylabel('Pos. Z')
plt.xlim(-900, 900)  # Limite do eixo x
plt.ylim(-900, 900)  # Limite do eixo y
plt.title('Gráfico de Dispersão Colisões - FICLOUD DREMS - '+ taxa_poisson +'drones/min')

# Desenha o círculo
circulo = plt.Circle((0, -700), 200.0, color='red', fill=False)
plt.gca().add_patch(circulo)

# Desenha o quadrado
quadrado = plt.Rectangle((-450, -450), 900, 900, color='blue', fill=False)
plt.gca().add_patch(quadrado)

plt.show()