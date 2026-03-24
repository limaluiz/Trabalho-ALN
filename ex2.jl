import Pkg
Pkg.activate(".")
Pkg.add("Plots")
using LinearAlgebra
using Plots

# OBSERVAÇÃO: PARTIMOS DA SUPOSIÇÃO QUE HÁ SOLUÇÃO E É ÚNICA:
function solve_tridiag(A, b::Vector)
    A = Matrix{Float64}(A)
    b = Float64.(b)
    n = size(A, 1)
    x = zeros(n)

    # ZERANDO DIAGONAL SECUNDÁRIA INFERIOR
    for i in 1:n-1
        c = A[i + 1, i] / A[i, i] # Coeficiente que será usado ara eliminar A[i + 1, i] = 0
        A[i + 1, i]      = 0
        A[i + 1, i + 1] -= c * A[i, i + 1]
        b[i + 1]        -= c * b[i] # Modificando o vetor b também
    end

    x[n] = b[n] / A[n, n]

    for i in n-1:-1:1 # "ZERANDO" A DIAGONAL SECUNDÁRIA SUPERIOR
        x[i] = (b[i] - A[i, i+1]*x[i+1]) / A[i, i] # Preferi não mecher em A ou b diretamente para poupar operações
    end
    return x
end


# =================================== TESTES =======================================

# Função para gerar matrizes trigiagonais genéricas
# !NÃO PROGRAMEI, ESSA FUNÇÃO EM ESPECÍFICO FOI GERADA POR L.L.M!
function tridiagonal_aleatoria(n; min=-100, max=100)
    d  = rand(min:max, n)
    dl = rand(min:max, n-1)
    du = rand(min:max, n-1)

    A  = Tridiagonal(dl, d, du)
    x  = rand(-5:5, n)
    b  = A * x 

    return A, b, x
end

function verificadora(n::Int, m::Int)
    """
    n: Tamanho da matriz A
    m: Quantidade de vezes testadas
    """

    for k in 1:m
        resultado = tridiagonal_aleatoria(n)

        A  = resultado[1]
        b  = resultado[2]
        x0 = resultado[3]
        x1 = solve_tridiag(A, b)

        if norm(x1 - x0) > 1e-6 # Estava usando x0 != x1 (Mas isso geralmente dar errado por erros de aproximação)
            println("Na iteração $k com A: $A\n b: $b \n x original: $x0 \n x resultado: $x1")
            return false
        end
    end
    return true
end


# COMPARANDO O TEMPO DE EXECUÇÃO DO MEU ALGORITMO COM O ORIGINAL DA LINGUAGEM ("\")
function comparar(u::Vector)

    for k in 1:length(u)  
        resultado = tridiagonal_aleatoria(u[k])

        A  = resultado[1]
        b  = resultado[2]
        x  = resultado[3]
        n  = size(x)


        println("Tempo e alocação do algoritmo nativo de LinearAlgebra para n = $n: ")
        @time (x2 = A \ b)
        println("\n")

        println("Tempo e alocação do meu algoritmo de resolução do sistema tridiagonal para n = $n: ")
        @time (x1 = solve_tridiag(copy(A), copy(b))) # Pois a função altera A e b
        println("\n")
    end
end




u = [5000, 15000, 30000]
verificadora(20, 5) # APARENTEMENTE FUNCIONA!
comparar(u)
   
# ======================== COLETANDO DADOS PARA UMA MELHOR MEDIÇÃO ====================

function tempo_medio(f, k=20) # FUNÇÃO PARA CALCULAR O TEMPO MÉDIO (MELHORA A PRECISÃO DA MEDIÇÃO)
    tempos = zeros(k)
    for i in 1:k
        tempos[i] = @elapsed f() # MUITO MELHOR E MIS PRECISO QUE O @time
    end
    return sum(tempos)/k
end


ns = [1000, 5000, 10000, 20000, 30000]

tempos_meu = Float64[]
tempos_nativo = Float64[]

for n in ns
    A, b, _ = tridiagonal_aleatoria(n)

    A1 = copy(A) # Pois meu método altera a matriz A e o vetor b
    b1 = copy(b)

    t_meu = tempo_medio(() -> solve_tridiag(A1, b1))
    t_nat = tempo_medio(() -> A \ b)

    push!(tempos_meu, t_meu)
    push!(tempos_nativo, t_nat)
end


# PLOTANDO GRÁFICOS (NÃO SABIA PLOTAR TIVE AJUDA DO L.L.M)
plot(ns, tempos_meu, marker=:o, label="Meu método")
plot!(ns, tempos_nativo, marker=:o, label="Nativo (\\)")

xlabel!("Tamanho n")
ylabel!("Tempo (s)")
title!("Tempo de execução vs tamanho do sistema")

savefig("grafico_tridiag.png")


plot(ns, tempos_meu, marker=:o, label="Meu método", yscale=:log10)
plot!(ns, tempos_nativo, marker=:o, label="Nativo (\\)")