import numpy as np
from timer import timer
import matplotlib.pyplot as plt
import time


# Criando uma estrutura para matriz:
class Matriz:
    def __init__(self, dados: list[list[float]]):
        self.dados = dados

    def __repr__(self):
        return f"{np.array(self.dados)}"

    @property
    def dimensao(self):
        n_linhas = len(self.dados)
        n_colunas = len(self.dados[0])

        return n_linhas, n_colunas
    
    @property
    def transposta(self):
        n_linhas, n_colunas = self.dimensao

        # Criando a espaço para a matriz transposta:
        transposta_dados = [[0 for _ in range(n_linhas)]for _ in range(n_colunas)]
        transposta = Matriz(transposta_dados)

        for i in range(n_linhas):
            for j in range(n_colunas):
                transposta.dados[j][i] = self.dados[i][j] 

        return transposta



# ITEM A

@timer
def prod_mat(A: Matriz, B: Matriz) -> Matriz:
    if A.dimensao[1] != B.dimensao[0]: # Verificando se é possível realizar a operação
        raise ValueError
    
    C_dados = [] # Criando local onde será armazenado os dados da matriz resultado C

    for i in range(A.dimensao[0]):
        linha_i = []
        c_ij = 0

        for j in range(B.dimensao[1]):
            for k in range(A.dimensao[1]):
                c_ij += A.dados[i][k] * B.dados[k][j]
            linha_i.append(c_ij)
        C_dados.append(linha_i)

    C = Matriz(C_dados)
    return C



# ITEM C

@timer
def prod_mat_dot0(A: Matriz, B: Matriz) -> Matriz:
    """
    Realiza o produto de matrizes por produto interno (produto interno do numpy).
    """

    if A.dimensao[1] != B.dimensao[0]: # Verificando se é possível realizar a operação
        raise ValueError
    
    # Usei list_comprehension para aumentar a velocidade do algoritmo
    C_dados = [[np.dot(A.dados[i], B.transposta.dados[j]) for j in range(B.dimensao[1])]for i in range(A.dimensao[0])]
    C = Matriz(C_dados)
    return C


# Função auxiliar de mat_prod_dot1  
def produto_interno(u: list[float], v: list[float]) -> int:
    tamanho_vetores = len(u)
    resultado = 0

    for i in range(tamanho_vetores):
        resultado += u[i] * v[i]

    return resultado


# OBSERVAÇÃO: CADA ENTRADA C_ij AINDA É UMA SOMA, 
# EU SÓ USEI PRODUTO INTERNO E LIST COMPREHENSION
# PARA DIMINUIR O ACOPLAMENTO E FACILITAR A LEGIBILIDADE. 

@timer
def prod_mat_dot1(A: Matriz, B: Matriz) -> Matriz:
    """
    Realiza o produto de matrizes sem focar tanto no custo (produto interno própria).
    """

    if A.dimensao[1] != B.dimensao[0]: # Verificando se é possível realizar a operação
        raise ValueError
    
    C_dados = [[produto_interno(A.dados[i], B.transposta.dados[j]) for j in range(B.dimensao[1])]for i in range(A.dimensao[0])]
    C = Matriz(C_dados)
    return C



# ===================================== TESTES ========================================

def testar_produto(linhas_A, colunas_A, colunas_B):

    # Geração das matrizes
    A = Matriz(np.random.randint(-1000, 1000, size=(linhas_A, colunas_A)).tolist())
    B = Matriz(np.random.randint(-1000, 1000, size=(colunas_A, colunas_B)).tolist())

    print(f"Matriz A ({linhas_A}x{colunas_A}):\n{A}\n")
    print(f"Matriz B ({colunas_A}x{colunas_B}):\n{B}\n")

    # Produtos
    C1 = prod_mat(A, B)
    C2 = prod_mat_dot0(A, B)
    C3 = prod_mat_dot1(A, B)

    print(f"Matriz Resultante ({linhas_A}x{colunas_B}):\n")


# Caso pequeno
testar_produto(4, 5, 3)
# prod_mat executou em 0.000026 segundos
# prod_mat_dot0 executou em 0.000124 segundos
# prod_mat_dot1 executou em 0.000063 segundos

# Caso médio
testar_produto(200, 150, 300)
# prod_mat executou em 0.588024 segundos
# prod_mat_dot0 executou em 98.124759 segundos
# prod_mat_dot1 executou em 95.530716 segundos

# Caso grande
#testar_produto(3000, 3500, 2709)

# Caso m >>> n
testar_produto(400, 50, 50)
# prod_mat executou em 0.063832 segundos
# prod_mat_dot0 executou em 1.787779 segundos
# prod_mat_dot1 executou em 1.782838 segundos

# Caso m <<< n
testar_produto(50, 400, 50)
# prod_mat executou em 0.064293 segundos
# prod_mat_dot0 executou em 1.891443 segundos
# prod_mat_dot1 executou em 1.910959 segundos


# ======================== COLETANDO DADOS PARA UMA MELHOR MEDIÇÃO =======================


def tempo_medio(f, k=3):
    tempos = []
    for _ in range(k):
        start = time.perf_counter()
        f()
        tempos.append(time.perf_counter() - start)
    return sum(tempos)/k


ns = [20, 50, 80, 100, 150]

tempos_mat = []
tempos_dot0 = []
tempos_dot1 = []
tempos_numpy = []

for n in ns:
    A_np = np.random.randint(-100, 100, size=(n,n))
    B_np = np.random.randint(-100, 100, size=(n,n))

    A = Matriz(A_np.tolist())
    B = Matriz(B_np.tolist())

    tempos_mat.append(tempo_medio(lambda: prod_mat(A, B)))
    tempos_dot0.append(tempo_medio(lambda: prod_mat_dot0(A, B)))
    tempos_dot1.append(tempo_medio(lambda: prod_mat_dot1(A, B)))
    tempos_numpy.append(tempo_medio(lambda: A_np @ B_np))


# Plotagem do Gráfico
plt.plot(ns, tempos_mat, marker='o', label='prod_mat')
plt.plot(ns, tempos_dot0, marker='o', label='dot numpy')
plt.plot(ns, tempos_dot1, marker='o', label='dot manual')
plt.plot(ns, tempos_numpy, marker='o', label='numpy @')

plt.xlabel("n")
plt.ylabel("Tempo (s)")
plt.title("Python: comparação de métodos")

plt.yscale("log")
plt.legend()

plt.savefig("grafico_python.png")
plt.show()