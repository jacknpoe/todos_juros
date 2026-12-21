-- Cálculo dos juros, sendo que precisa de listas para isso
-- Versão 0.1: 20/12/2026: versão feita sem muito conhecimento de Gofer
--                         foi tentada uma outra versão, com as recursões em posição de cauda, mas ela gera erro de Garbagge Collection antes dessa versão
-- a versão 1.02 (2.30a) do compilador Gofer dá os seguintes erros, de acordo com a quantidade de parcelas: precisão ruim, divisão por zero e falha de segmentação

-- variáveis escalares globais para simplificar as chamadas
quantidade :: Int
quantidade = 3
composto :: Bool
composto = True
periodo :: Float
periodo = 30.0

-- função recursiva que cria a lista pagamentos
rGeraPagamentos :: Int -> [Float]
rGeraPagamentos indice = if indice > quantidade then [] else (fromInteger indice * periodo) : rGeraPagamentos (indice + 1)

-- função açúcar que cria a lista pagamentos
geraPagamentos :: () -> [Float]
geraPagamentos () = rGeraPagamentos 1

-- função recursiva que cria a lista pesos
rGeraPesos :: Int -> [Float]
rGeraPesos indice = if indice > quantidade then [] else 1.0 : rGeraPesos (indice + 1)

-- função açúcar que cria a lista pesos
geraPesos :: () -> [Float]
geraPesos () = rGeraPesos 1

-- listas globais para simplificar as chamadas
pagamentos :: [Float]
pagamentos = geraPagamentos ()
pesos :: [Float]
pesos = geraPesos ()

-- função recursiva que calcula a somatória da lista pesos
rGetPesoTotal :: [Float] -> Float
rGetPesoTotal [] = 0.0
rGetPesoTotal (hpes:tpes) = hpes + rGetPesoTotal tpes

-- função açúcar que calcula a somatória da lista pesos
getPesoTotal :: () -> Float
getPesoTotal () = rGetPesoTotal pesos

-- função recursiva que calcula a amortização dos juros compostos
rJurosCompostos :: Float -> [Float] -> [Float] -> Float
rJurosCompostos _ [] [] = 0.0
rJurosCompostos juros (hpag:tpag) (hpes:tpes) = hpes / exp(log(1.0 + juros / 100.0) * (hpag / periodo)) + rJurosCompostos juros tpag tpes

-- função recursiva que calcula a amortização dos juros simples
rJurosSimples :: Float -> [Float] -> [Float] -> Float
rJurosSimples _ [] [] = 0.0
rJurosSimples juros (hpag:tpag) (hpes:tpes) = hpes / (1.0 + (juros / 100.0) * (hpag / periodo)) + rJurosSimples juros tpag tpes

-- função que calcula o acréscimo a partir dos juros e parcelas
jurosParaAcrescimo :: Float -> Float
jurosParaAcrescimo juros =
    let pesoTotal :: Float
        pesoTotal = getPesoTotal ()
    in if quantidade < 1 || periodo <= 0.0 || juros <= 0.0 || pesoTotal <= 0.0 then 0.0
        else let acumulador :: Float
                 acumulador = if composto then rJurosCompostos juros pagamentos pesos
                                          else rJurosSimples juros pagamentos pesos
            in if acumulador <= 0.0 then 0.0
                else (pesoTotal / acumulador - 1.0) * 100.0

-- função recursiva que calcula os juros a partir do acréscimo e parcelas
rAcrescimoParaJuros :: Float -> Float -> Int -> Float -> Float -> Float -> Float
rAcrescimoParaJuros acrescimo minDiferenca iteracao minJuros maxJuros medJuros =
    if iteracao < 1 || maxJuros - minJuros <= minDiferenca then medJuros
        else if jurosParaAcrescimo medJuros < acrescimo
            then rAcrescimoParaJuros acrescimo minDiferenca (iteracao - 1) medJuros maxJuros ((medJuros + maxJuros) / 2.0)
            else rAcrescimoParaJuros acrescimo minDiferenca (iteracao - 1) minJuros medJuros ((minJuros + medJuros) / 2.0)

-- função açúcar que calcula os juros a partir do acréscimo e parcelas
acrescimoParaJuros :: Float -> Int -> Int -> Float -> Float
acrescimoParaJuros acrescimo precisao maxIteracoes maxJuros =
    if quantidade < 1 || periodo <= 0.0 || acrescimo <= 0.0 || precisao < 1 || maxIteracoes < 1 || maxJuros <= 0.0 || getPesoTotal () <= 0.0 then 0.0
        else rAcrescimoParaJuros acrescimo (exp(log(0.1) * fromInteger precisao)) maxIteracoes 0.0 maxJuros (maxJuros / 2.0)

-- calcula e guarda os retornos das funções
pesoTotal :: Float
pesoTotal = getPesoTotal ()
acrescimoCalculado :: Float
acrescimoCalculado = jurosParaAcrescimo 3.0
jurosCalculado :: Float
jurosCalculado = acrescimoParaJuros acrescimoCalculado 15 65 50.0

-- imprime os resultados
main :: Dialogue
main =
    appendChan "stdout" ("Peso total = " ++ show pesoTotal ++ "\n") exit
    (appendChan "stdout" ("Acr\xC3\xA9scimo = " ++ show acrescimoCalculado ++ "\n") exit
    (appendChan "stdout" ("Juros = " ++ show jurosCalculado ++ "\n") exit done))
