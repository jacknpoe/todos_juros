;; Cálculo do juros, sendo que precisa de arrays pra isso
;; Versão 0.1: 14/12/2026: versão iterativa feita sem saber newLISP

;; Variáveis escalares
(set 'Quantidade 300000)
(set 'Composto true)  ;; true, false
(set 'Periodo 30,0)
(set 'Pagamentos (array Quantidade))
(set 'Pesos (array Quantidade))

;; define os elementos do array Pagamentos
(define (definePagamentos)
  (for (indice 0 (- Quantidade 1))
    (setf (Pagamentos indice) (* (+ indice 1) Periodo))
  )
)

;; define os elementos do array Pesos
(define (definePesos)
  (for (indice 0 (- Quantidade 1))
    (setf (Pesos indice) 1,0)
  )
)

;; função que calcula a somatória dos elementos do array Pesos
(define (getPesoTotal)
  (set 'acumulador 0,0)
  (for (indice 0 (- Quantidade 1))
    (set 'acumulador (add acumulador (Pesos indice)))
  )
  acumulador
)

;; função que calcula o acréscimo a partir dos juros e parcelas
(define (jurosParaAcrescimo juros)
  (set 'pesoTotal (getPesoTotal))
  (if (or (< Quantidade 1) (<= Periodo 0,0) (<= pesoTotal 0,0) (<= juros 0,0))
    0,0
    (begin
      (set 'acumulador 0,0)
      (for (indice 0 (- Quantidade 1))
        (if Composto
          (set 'acumulador (add (div (Pesos indice) (pow (add 1,0 (div juros 100,0)) (div (Pagamentos indice) Periodo))) acumulador))
          (set 'acumulador (add (div (Pesos indice) (add 1,0 (mul (div juros 100,0) (div (Pagamentos indice) Periodo)))) acumulador))
        )
      )
      (if (<= acumulador 0,0)
        0,0
        (mul (sub (div pesoTotal acumulador) 1,0) 100,0)
      )
    )
  )
)

;; função que calcula os juros a partir do acréscimo e parcelas
(define (acrescimoParaJuros acrescimo precisao maxIteracoes maxJuros)
  (if (or (< Quantidade 1) (<= Periodo 0,0) (<= acrescimo 0,0) (< precisao 1) (< maxIteracoes 1) (<= maxJuros 0,0) (<= (getPesoTotal) 0,0))
    0,0
    (begin
      (set 'minJuros 0,0)
      (set 'medJuros (div maxJuros 2,0))
      (set 'minDiferenca (pow 0,1 precisao))
      (set 'iteracao 0)
      (while (and (< iteracao maxIteracoes) (> (sub maxJuros minJuros) minDiferenca))
        (if (< (jurosParaAcrescimo medJuros) acrescimo)
          (set 'minJuros medJuros)
          (set 'maxJuros medJuros)
        )
        (set 'medJuros (div (add minJuros maxJuros) 2,0))
        (set 'iteracao (+ iteracao 1))
      )
      medJuros
    )
  )
)

;; inicializa os arrays
(definePagamentos)
(definePesos)

;; calcula e guarda os resultados das funções
(set 'pesoTotal (getPesoTotal))
(set 'acrescimoCalculado (jurosParaAcrescimo 3,0))
(set 'jurosCalculado (acrescimoParaJuros acrescimoCalculado 15 65 50,0))

;; imprime os resultados
(println "Peso total = " pesoTotal)
(println "Acréscimo = " acrescimoCalculado)
(println "Juros = " jurosCalculado)
(exit)
