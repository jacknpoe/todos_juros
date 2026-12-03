-- Cálculo dos juros, sendo que precisa de parcelas pra isso
-- Versão 0.1: 20/06/2024: versão feita sem muito conhecimento de Lean
--        0.2: 10/11/2026: comentários melhorados; variáveis para inicializar a estrutura; excluídos casos especiais
--        0.3: 02/12/2026: define arrays dinamicamente; validações de elementos, parâmetros e cálculos; pagamentos invertidos
--                         funções recursivas alteradas para permitirem Tail Call Optimization (TCO)

-- estrutura básica de propriedades para simplificar as chamadas
structure Juros where
  quantidade : Nat
  composto : Bool
  periodo : Float
  pagamentos : Array Float
  pesos : Array Float

-- função que formata um número com até 15 casas decimais (adaptado do ChatGPT)
def formataReal (valor : Float) : String := Id.run do
  if valor = 0  then
    "0.0"
  else
    let absoluto : Float := valor.abs
    let digitos : Nat := 16 - (Float.log absoluto / Float.log 10.0).toInt64.toNatClampNeg
    let escala : Int64 := 10 ^ digitos
    let arredondado : Int64 := (absoluto * escala.toFloat + 0.5).toInt64
    let inteiro : Int64 := arredondado / escala
    let decimal : Int64 := arredondado % escala
    let sinal : String := if valor < 0.0 then "-" else ""
    let fracao : String := toString decimal
    let zeros : String := String.ofList (List.replicate (digitos - fracao.length) '0')
    sinal ++ toString inteiro ++ "." ++ zeros ++ fracao

-- função recursiva que cria o array Pagamentos
def rCriaPagamentos (indice : Nat) (quantidade : Nat) (periodo : Float) (acumulador : Array Float): Array Float :=
  if indice = 0 then
    acumulador
  else
    rCriaPagamentos (indice-1) quantidade periodo (acumulador.set! (indice - 1) ((quantidade - indice + 1).toFloat * periodo))

-- função açúcar que cria o array Pagamentos
def criaPagamentos (quantidade : Nat) (periodo : Float) : Array Float :=
  rCriaPagamentos quantidade quantidade periodo (Array.replicate quantidade 0.0)

-- função recursiva que cria o array Pesos
def rCriaPesos (indice : Nat) (quantidade : Nat) (acumulador : Array Float) : Array Float :=
  if indice = 0 then
    acumulador
  else
    rCriaPesos (indice-1) quantidade (acumulador.set! (indice - 1) 1.0)

-- função açúcar que cria o array Pesos
def criaPesos (quantidade : Nat) : Array Float :=
  rCriaPesos quantidade quantidade (Array.replicate quantidade 0.0)

-- função recursiva que realmente calcula a somatória de Pesos[]
def rGetPesoTotal (oJuros : Juros) (indice : Nat) (acumulador : Float): Float :=
  if indice = 0 then
    acumulador
  else
    rGetPesoTotal oJuros (indice - 1) (oJuros.pesos[indice - 1]! + acumulador)

-- função açúcar que calcula a somatória de Pesos[]
def getPesoTotal (oJuros : Juros) : Float :=
  rGetPesoTotal oJuros oJuros.quantidade 0.0

-- função recursiva que calcula o amortecimento das parcelas em juros compostos
def rJurosCompostos (oJuros : Juros) (indice : Nat) (juros : Float) (acumulador : Float) : Float :=
  if indice = 0 then
    acumulador
  else
    rJurosCompostos oJuros (indice - 1) juros (oJuros.pesos[indice - 1]! / (1.0 + juros / 100.0) ^ (oJuros.pagamentos[indice - 1]! / oJuros.periodo) + acumulador)

-- função recursiva que calcula o amortecimento das parcelas em juros simples
def rJurosSimples (oJuros : Juros) (indice : Nat) (juros : Float) (acumulador : Float) : Float :=
  if indice = 0 then
    acumulador
  else
    rJurosSimples oJuros (indice - 1) juros (oJuros.pesos[indice - 1]! / (1.0 + juros / 100.0 * oJuros.pagamentos[indice - 1]! / oJuros.periodo) + acumulador)

-- função que calcula o acréscimo a partir dos juros e dados comuns (como parcelas)
def jurosParaAcrescimo (oJuros : Juros) (juros : Float) : Float :=
  let pesoTotal : Float := getPesoTotal oJuros
  if oJuros.quantidade < 1 || oJuros.periodo <= 0.0 || juros <= 0.0 || pesoTotal <= 0.0 then
    0.0
  else
    let acumulador := if oJuros.composto then
      rJurosCompostos oJuros oJuros.quantidade juros 0.0
    else
      rJurosSimples oJuros oJuros.quantidade juros 0.0
    if acumulador <= 0.0 then
      0.0
    else
      (getPesoTotal oJuros / acumulador - 1.0) * 100.0

-- função recursiva que calcula os juros a partir do acréscimo e dados comuns (como parcelas)
def rAcrescimoParaJuros (oJuros : Juros) (acrescimo : Float) (minDiferenca : Float) (iteracaoAtual : Nat) (minJuros : Float) (maxJuros : Float) (medJuros : Float) : Float :=
  if iteracaoAtual = 0 then
    medJuros
  else
    if (maxJuros - minJuros) < minDiferenca then
      medJuros
    else
      if jurosParaAcrescimo oJuros medJuros < acrescimo then
        rAcrescimoParaJuros oJuros acrescimo minDiferenca (iteracaoAtual - 1) medJuros maxJuros ((medJuros + maxJuros) / 2.0)
      else
        rAcrescimoParaJuros oJuros acrescimo minDiferenca (iteracaoAtual - 1) minJuros medJuros ((minJuros + medJuros) / 2.0)

-- função açúcar que calcula os juros a partir do acréscimo e dados comuns (como parcelas)
def acrescimoParaJuros (oJuros : Juros) (acrescimo : Float) (precisao : Nat) (maxIteracoes : Nat) (maxJuros : Float) : Float :=
  if oJuros.quantidade < 1 || oJuros.periodo <= 0.0 || acrescimo <= 0.0 || precisao < 1 || maxIteracoes < 1 || maxJuros <= 0.0 || (getPesoTotal oJuros <= 0.0) then
    0.0
  else
    rAcrescimoParaJuros oJuros acrescimo (0.1 ^ precisao.toFloat) maxIteracoes 0.0 maxJuros (maxJuros / 2.0)

def main : IO Unit := do
  let stdout ← IO.getStdout

  -- variáveis para a criação da estrutura (alterer os parâmetros aqui)
  let Quantidade : Nat := 300000
  let Composto : Bool := true
  let Periodo : Float := 30.0
  let mut Pagamentos : Array Float := criaPagamentos Quantidade Periodo
  let mut Pesos : Array Float := criaPesos Quantidade

  -- cria um objeto oJuros da estrutura e inicializa as propriedades
  let oJuros : Juros := { quantidade := Quantidade, composto := Composto, periodo := Periodo, pagamentos := Pagamentos, pesos := Pesos }

  -- calcula e guarda os resultados das funções
  let pesoTotal : Float := getPesoTotal oJuros
  let acrescimoCalculado : Float := jurosParaAcrescimo oJuros 3.0
  let jurosCalculado : Float := acrescimoParaJuros oJuros acrescimoCalculado 15 65 50.0

  -- imprime os resultados
  stdout.putStrLn ("Peso total = " ++ formataReal pesoTotal)
  stdout.putStrLn ("Acrescimo = " ++ formataReal acrescimoCalculado)
  stdout.putStrLn ("Juros = " ++ formataReal jurosCalculado)
