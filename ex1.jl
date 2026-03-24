# IMPORTANDO A BIBLIOTECA DE ÁLGEBRA LINEAR PARA USAR O PRODUTO INTERNO E MACRO PARA MEDIÇÕES
import Pkg
Pkg.activate(".")

using LinearAlgebra
using Plots
using BenchmarkTools


# ITEM A
function prod_mat(A::Matrix, B::Matrix)
    """
    Função para a multiplicação de matrizes AB.
    """
    C = zeros(size(A, 1), size(B, 2))
    for i in 1:size(A,1)
        for j in 1:size(B, 2)
            c_ij = 0

            for k in 1:size(A, 2)
                c_ij += A[i, k] * B[k, j]

            C[i, j] = c_ij
            end
        end
    end
    C
end


# ITEM C
function prod_mat_dot0(A::Matrix, B::Matrix)
    C = zeros(size(A,1), size(B,2))

    for i in 1:size(A, 1)
        for j in 1:size(B, 2)
            C[i, j] = dot(A[i, :], B[:, j])
        end
    end
    C
end



# =================================== TESTES =======================================

function testar_produto(linhas_A::Int, colunas_A::Int, colunas_B::Int)
    A = rand(-1000:1000, linhas_A, colunas_A)
    B = rand(-1000:1000, colunas_A, colunas_B)

    println("Matriz A ($linhas_A x $colunas_A):\nA\n")
    println("Matriz B ($colunas_A x $colunas_B):\nB\n")

    # Produtos
    println("Tempo e alocação do produto por soma direta: ")
    @time (C1 = prod_mat(A, B))
    println("\n")
    println("Tempo e alocação do produto por produto interno: ")
    @time (C2 = prod_mat_dot0(A, B))
    println("\n")
    println("Tempo e alocação da operação nativa da linguagem: ")
    @time (C3 = A*B)
    println("\n")

    println("Matriz Resultante ($linhas_A x $colunas_B):\nC2\n")
end


# Caso pequeno
testar_produto(4, 5, 3)


# Caso médio
testar_produto(200, 150, 300)


# Caso grande
#testar_produto(3000, 3500, 2709)


# Caso m >>> n
testar_produto(400, 50, 50)


# Caso n >>> m
testar_produto(50, 400, 50)


# ======================== COLETANDO DADOS PARA UMA MELHOR MEDIÇÃO =======================


function tempo_medio(f, k=20)
    tempos = zeros(k)
    for i in 1:k
        tempos[i] = @elapsed f()
    end
    return sum(tempos)/k
end

ns = [50, 100, 200, 300, 400]

tempos_meu = Float64[]
tempos_nativo = Float64[]

for n in ns
    A = rand(-100:100, n, n)
    B = rand(-100:100, n, n)

    push!(tempos_meu, tempo_medio(() -> prod_mat(A, B)))
    push!(tempos_nativo, tempo_medio(() -> A * B))
end


# Gráficos (NÃO SABIA FAZER PLOT DE GRÁFICO EM JULIA)
plot(ns, tempos_meu, marker=:o, label="prod_mat")
plot!(ns, tempos_nativo, marker=:o, label="nativo (*)")

xlabel!("n")
ylabel!("Tempo (s)")
title!("Julia: comparação de métodos")

plot(ns, tempos_meu, marker=:o, label="prod_mat", yscale=:log10)
plot!(ns, tempos_nativo, marker=:o, label="nativo (*)")

savefig("grafico_julia.png")