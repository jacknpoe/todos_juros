' Calcula os juros sendo que precisa de arrays para isso
' Versão 0.1: 31/12/2026: versão feita sem muito conhecimento de Freedom Basic

' "booleanos"
global true%, false%
true% = 1
false% = 0

' variáveis globais para somplificar as chamadas
global Quantidade&, Composto%, Periodo#, Pagamentos#, Pesos#
Quantidade& = 3
Composto% = true%
Periodo# = 30.0
dim Pagamentos#(Quantidade& - 1), Pesos#(Quantidade& - 1)

' inicializa os elementos dos arrays Pagamentos# e Pesos#
for indice& = 0 to Quantidade& - 1
    Pagamentos#(indice&) = (indice& + 1) * Periodo#
    Pesos#(indice&) = 1.0
next indice&

' calcula e guarda os resultados
pesoTotal# = getPesoTotal#()
acrescimoCalculado# = jurosParaAcrescimo#(3.0)
jurosCalculado# = acrescimoParaJuros#(acrescimoCalculado#, 15, 65, 50.0)

' imprime os resultados
print "Peso total = "; using("#.###############", pesoTotal#)
print "Acréscimo = "; using("#.###############", acrescimoCalculado#)
print "Juros = "; using("#.###############", jurosCalculado#)

[fim]

' função que calcula os juros a partir do acréscimo e parcelas
function acrescimoParaJuros#(acrescimo#, precisao%, maxIteracoes%, maxJuros#)
    pesoTotal# = getPesoTotal#()
    if Quantidade& < 1 or Periodo# <= 0.0 or pesoTotal# <= 0.0 or acrescimo# <= 0.0 or precisao% < 1 or maxIteracoes% < 1 or maxJuros# <= 0.0 then
        exit function
    end if
    minJuros# = 0.0
    medJuros# = maxJuros# / 2.0
    minDiferenca# = 0.1 ^ precisao%
    for iteracao% = 1 to maxIteracoes%
        if maxJuros# - minJuros# <= minDiferenca# then
            exit for
        end if
        if jurosParaAcrescimo#(medJuros#) < acrescimo# then
            minJuros# = medJuros#
        else
            maxJuros# = medJuros#
        end if
        medJuros# = (minJuros# + maxJuros#) / 2.0
    next iteracao%
    acrescimoParaJuros# = medJuros#
end function

' função que calcula o acréscimo a partir dos juros e parcelas
function jurosParaAcrescimo#(juros#)
    pesoTotal# = getPesoTotal#()
    if Quantidade& < 1 or Periodo# <= 0.0 or pesoTotal# <= 0.0 or juros# <= 0.0 then
        exit function
    end if
    acumulador# = 0.0
    on error goto [erro]
    for indice& = 0 to Quantidade&- 1
        if Composto% = true% then
            acumulador# = acumulador# + Pesos#(indice&) / (1.0 + juros# / 100.0) ^ (Pagamentos#(indice&) / Periodo#)
        else
            acumulador# = acumulador# + Pesos#(indice&) / (1.0 + juros# / 100.0 * Pagamentos#(indice&) / Periodo#)
        end if
        [erro]
    next indice&
    on error goto [fim]
    if acumulador# > 0.0 then
        jurosParaAcrescimo# = (pesoTotal# / acumulador# - 1.0) * 100.0
    end if
end function

' função que calcula a somatória dos elementos em Pessos#
function getPesoTotal#()
    acumulador# = 0.0
    for indice& = 0 to Quantidade& - 1
        acumulador# = acumulador# + Pesos#(indice&)
    next indice&
    getPesoTotal# = acumulador#
end function
