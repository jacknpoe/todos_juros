// Cálculo do juros, sendo que precisa de listas pra isso
// Versão 0.1: 20/03/2025: versão sem saber muito sobre Flix
//        0.2: 17/10/2026: Flix 0.78.0, listas escaláveis, recursiva alteradas para permitir Tail Call Optimization (TCO)
//        0.3: 04/12/2026: alguns matchs convertidos em ifs; invertida ordem de pagamentos; mais tipificação; validados variáveis, argumentos e cálculos

// função recursiva que gera a lista pagamentos
def rGeraPagamentos(quantidade: Int32, periodo: Float64, indice: Int32, acumulador: List[Float64]): List[Float64] =
    if (indice >= quantidade) {
        acumulador
    } else {
        rGeraPagamentos(quantidade, periodo, indice + 1, (Int32.toFloat64(indice + 1) * periodo) :: acumulador)
    }

/// função açúcar que gera a lista pagamentos
def geraPagamentos(quantidade: Int32, periodo: Float64): List[Float64] =
    rGeraPagamentos(quantidade, periodo, 0, Nil)

// função recursiva que gera a lista pagamentos
def rGeraPesos(quantidade: Int32, indice: Int32, acumulador: List[Float64]): List[Float64] =
    if (indice >= quantidade) {
        acumulador
    } else {
        rGeraPesos(quantidade, indice + 1, 1.0 :: acumulador)
    }

/// função açúcar que gera a lista pagamentos
def geraPesos(quantidade: Int32): List[Float64] =
    rGeraPesos(quantidade, 0, Nil)

/// calcula a somatória de qualquer lista com Float64, mas vai ser usada com Pesos[]
def rGetTotal(lista: List[Float64], acumulador: Float64): Float64 =
	match lista {
		case Nil          => acumulador
		case head :: tail => rGetTotal(tail, acumulador + head)
	}

/// calcula a somatória de qualquer lista com Float64, mas vai ser usada com Pesos[]
def getTotal(lista: List[Float64]): Float64 =
	rGetTotal(lista, 0.0)

/// função recursiva que calcula a soma da amortização de todas as parcelas para juros compostos
 def rJurosCompostos(periodo: Float64, pagamentos: List[Float64], pesos: List[Float64], juros: Float64, acumulador: Float64): Float64 \ IO =
    match (pagamentos, pesos) {
        case (Nil, Nil)         => acumulador
        case (Nil, Cons(_, _))  => acumulador
        case (Cons(_, _), Nil)  => acumulador
        case (hpag :: tpag, hpes :: tpes) => rJurosCompostos(periodo, tpag, tpes, juros, acumulador + hpes / Float64.pow(base = 1.0 + juros / 100.0, hpag / periodo))
    }

/// função recursiva que calcula a soma da amortização de todas as parcelas para juros simples
 def rJurosSimples(periodo: Float64, pagamentos: List[Float64], pesos: List[Float64], juros: Float64, acumulador: Float64): Float64 \ IO =
    match (pagamentos, pesos) {
        case (Nil, Nil)         => acumulador
        case (Nil, Cons(_, _))  => acumulador
        case (Cons(_, _), Nil)  => acumulador
        case (hpag :: tpag, hpes :: tpes) => rJurosSimples(periodo, tpag, tpes, juros, acumulador + hpes / (1.0 + juros / 100.0 * hpag / periodo))
    }

// função que calcula o acréscimo a partir dos juros e dados comuns (como parcelas)
def jurosParaAcrescimo (composto: Bool, periodo: Float64, pagamentos: List[Float64], pesos: List[Float64], juros: Float64): Float64 \ IO =
    let pesoTotal: Float64 = getTotal(pesos);
    if ((periodo <= 0.0) or (juros <= 0.0) or (pesoTotal <= 0.0)) {
        0.0
    } else {
        let acumulador: Float64 = 
            if (composto) {
                rJurosCompostos(periodo, pagamentos, pesos, juros, 0.0)
            } else {
                rJurosSimples(periodo, pagamentos, pesos, juros, 0.0)
            };
        if (acumulador < 0.0) {
            0.0
        } else {
            (pesoTotal / acumulador - 1.0) * 100.0
        }
    }

// função recursiva que calcula os juros a partir do acrescimo e dados comuns (como parcelas)
def rAcrescimoParaJuros(composto: Bool, periodo: Float64, pagamentos: List[Float64], pesos: List[Float64], acrescimo: Float64, minDiferenca: Float64, iteracaoAtual: Int32, minJuros: Float64, maxJuros: Float64, medJuros: Float64): Float64 \ IO =
    if ((iteracaoAtual == 0) or ((maxJuros - minJuros) <= minDiferenca)) {
        medJuros
    } else {
        if (jurosParaAcrescimo(composto, periodo, pagamentos, pesos, medJuros) < acrescimo) {
            rAcrescimoParaJuros(composto, periodo, pagamentos, pesos, acrescimo, minDiferenca, iteracaoAtual - 1, medJuros, maxJuros, (medJuros + maxJuros) / 2.0)
        } else {
            rAcrescimoParaJuros(composto, periodo, pagamentos, pesos, acrescimo, minDiferenca, iteracaoAtual - 1, minJuros, medJuros, (minJuros + medJuros) / 2.0)
        }
    }

// função açúcar que calcula os juros a partir do acrescimo e dados comuns (como parcelas)
def acrescimoParaJuros(composto: Bool, periodo: Float64, pagamentos: List[Float64], pesos: List[Float64], acrescimo: Float64, precisao: Int32, maxIteracoes: Int32, maxJuros: Float64): Float64 \ IO =
    if ((periodo <= 0.0) or (acrescimo <= 0.0) or (precisao < 1) or (maxIteracoes < 1) or (maxJuros <= 0.0) or (getTotal(pesos) <= 0.0)) {
        0.0
    } else {
        rAcrescimoParaJuros(composto, periodo, pagamentos, pesos, acrescimo, Float64.pow(base = 0.1, Int32.toFloat64(precisao)), maxIteracoes, 0.0, maxJuros, maxJuros / 2.0)
    }

def main(): Unit \ IO = 
    // variáveis (invariantes)
    let quantidade: Int32 = 3;
    let composto: Bool = true;
    let periodo: Float64 = 30.0;
    let pagamentos: List[Float64] = geraPagamentos(quantidade, periodo);
    let pesos: List[Float64] = geraPesos(quantidade);

    // calcula e guarda os retornos das funções
    let pesoTotal: Float64 = getTotal(pesos);
    let acrescimoCalculado: Float64 = jurosParaAcrescimo(composto, periodo, pagamentos, pesos, 3.0);
    let jurosCalculado: Float64 = acrescimoParaJuros(composto, periodo, pagamentos, pesos, acrescimoCalculado, 15, 100, 50.0);

    // imprime os resultados
    println("Peso total = ${pesoTotal}");
    println("Acréscimo = ${acrescimoCalculado}");
    println("Juros = ${jurosCalculado}")
