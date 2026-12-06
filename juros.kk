// Calcula o acréscimo a partir dos juros e os juros a partir do acréscimo
// Versão: 0.1: 20/03/2026: feita sem muito conhecimento de Koka
//         0.2: 15/08/2026: alteradas rCriaPagamentos, rCriaPesos, rGetTotalLista, rJurosCompostos e rJurosSimples para propiciar Tail Call Optimization
//                          inversões nas ordens de criação das listas não alteram significativamente o resultado, mas ficam ~200x mais rápidas
//         0.3: 05/12/2026: invertida ordem de pagamentos, o resultado tem uma precisão melhor; validações de variáveis, parâmetros e cálculos
//         0.4: 06/12/2026: melhorias nos comentários

import std/num/float64
import std/num/int64

// variáveis globais escalares para simplificar as chamadas e inicializações
val quantidade: int64 = 3.i64
val composto: bool = True
val periodo: float64 = 30.0

// função recursiva que cria a lista pagamentos (com inversão de operandos em ++, caso contrário o tempo seria O(n²))
fun rCriaPagamentos(indice: int64, acumulador: list<float64>): div list<float64> {
  if indice > quantidade then acumulador
    else rCriaPagamentos(indice + 1.i64, [(indice.float64 * periodo)] ++ acumulador)
}

// função açúcar que cria a lista pagamentos
fun criaPagamentos(): div list<float64> {
  rCriaPagamentos(1.i64, [])
}

// função recursiva que cria a lista pesos (com inversão de operandos em ++, caso contrário o tempo seria O(n²))
fun rCriaPesos(indice: int64, acumulador: list<float64>): div list<float64> {
  if indice < 1.i64 then acumulador
    else rCriaPesos(indice - 1.i64, [1.0] ++ acumulador)
}

// função açúcar de cria a lista pesos
fun criaPesos(): div list<float64> {
  rCriaPesos(quantidade, [])
}

// função recursiva que calcula a somatória dos elementos de uma lista
fun rGetTotalLista(lista: list<float64>, acumulador: float64): div float64 {
  if lista.is-empty then acumulador
    else rGetTotalLista(lista.tail, acumulador + lista.head.default(0.0))
}

// função açúcar que calcula a somatória dos elementos de uma lista
fun getTotalLista(lista: list<float64>): div float64 {
  rGetTotalLista(lista, 0.0)
}

// função recursiva que calcula o somatório das amortizações dos juros compostos
fun rJurosCompostos(pagamentos: list<float64>, pesos: list<float64>, juros: float64, acumulador: float64): div float64 {
  if pagamentos.is-empty then acumulador
    else rJurosCompostos(pagamentos.tail, pesos.tail, juros, acumulador + pesos.head.default(0.0) / pow(1.0 + juros / 100.0, pagamentos.head.default(0.0) / periodo))
}

// função recursiva que calcula o somatório das amortizações dos juros simples
fun rJurosSimples(pagamentos: list<float64>, pesos: list<float64>, juros: float64, acumulador: float64): div float64 {
  if pagamentos.is-empty then acumulador
    else rJurosSimples(pagamentos.tail, pesos.tail, juros, acumulador + pesos.head.default(0.0) / (1.0 + juros / 100.0 * pagamentos.head.default(0.0) / periodo))
}

// função que calcula o acréscimo a partir dos juros e parcelas
fun jurosParaAcrescimo(pagamentos: list<float64>, pesos: list<float64>, juros: float64): div float64 {
  val pesoTotal : float64 = getTotalLista(pesos)
  if quantidade < 1.i64 || periodo <= 0.0 || juros <= 0.0 || pesoTotal <= 0.0 then
    0.0
  else
    val acumulador : float64 =
      if composto then rJurosCompostos(pagamentos, pesos, juros, 0.0)
        else rJurosSimples(pagamentos, pesos, juros, 0.0)
    if acumulador <= 0.0 then
      0.0
    else (pesoTotal / acumulador - 1.0) * 100.0
}

// função recursiva que calcula os juros a partir do acréscimo e parcelas com busca binária (método da bisseção)
fun rAcrescimoParaJuros(pagamentos: list<float64>, pesos: list<float64>, acrescimo: float64, minDiferenca: float64,
                        iteracaoAtual: int64, minJuros: float64, maxJuros: float64, medJuros: float64): div float64 {
  if maxJuros - minJuros < minDiferenca || iteracaoAtual < 1.i64 then return medJuros
  if jurosParaAcrescimo(pagamentos, pesos, medJuros) < acrescimo then
    rAcrescimoParaJuros(pagamentos, pesos, acrescimo, minDiferenca, iteracaoAtual - 1.i64, medJuros, maxJuros, (medJuros + maxJuros) / 2.0)
  else
    rAcrescimoParaJuros(pagamentos, pesos, acrescimo, minDiferenca, iteracaoAtual - 1.i64, minJuros, medJuros, (minJuros + medJuros) / 2.0)
}

// função açúcar que calcula os juros a partir do acréscimo e parcelas
fun acrescimoParaJuros(pagamentos: list<float64>, pesos: list<float64>, acrescimo: float64, precisao: int64, maxIteracoes: int64, maxJuros: float64): div float64 {
  if quantidade < 1.i64 || periodo <= 0.0 || acrescimo <= 0.0 || precisao < 1.i64 || maxIteracoes < 1.i64 || maxJuros <= 0.0 || getTotalLista(pesos) <= 0.0 then 0.0
    else rAcrescimoParaJuros(pagamentos, pesos, acrescimo, pow(0.1, precisao.float64), maxIteracoes, 0.0, maxJuros, maxJuros / 2.0)
}

fun main(): io () {
  // listas que só podem ser declaradas dentro de main, inicializadas dinamicamente
  val pagamentos: list<float64> = criaPagamentos()
  val pesos: list<float64> = criaPesos()

  // calcula e guarda os resultados das funções
  val pesoTotal: float64 = getTotalLista(pesos)
  val acrescimoCalculado: float64 = jurosParaAcrescimo(pagamentos, pesos, 3.0)
  val jurosCalculado: float64 = acrescimoParaJuros(pagamentos, pesos, acrescimoCalculado, 15.i64, 65.i64, 50.0)

  // imprime os resultados
  println("Peso Total = " ++ show(pesoTotal))
  println("Acréscimo = " ++ show(acrescimoCalculado))
  println("Juros = " ++ show(jurosCalculado))
}
