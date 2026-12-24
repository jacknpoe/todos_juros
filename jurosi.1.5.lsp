;; Cálculo dos juros, sendo que precisa de listas para isso
;; Versão 0.1: 22/12/2026: versão sem muito conhecimento de Lamedh Lisp 1.5
;;        0.2: 23/12/2026: versão iterativa
;; a versão para MacLisp dessa solução roda em Lamedh, mas usa DEFUN que não é padrão Lisp 1.5

;; variáveis escalares globais para simplificar chamadas
(SETQ Quantidade 3)
(SETQ Composto T)  ;; T = true, NIL = false (em Lamedh Lisp, pode ter que ser alterado para F em outras implementações)
(SETQ Periodo 30.0)

;; função que cria a lista Pagamentos
(DEFINE ((criaPagamentos (LAMBDA NIL
  (PROG (indice acumulador)
    (SETQ indice 1)
    (SETQ acumulador NIL)
  INICIO
    (COND ((> indice Quantidade) (RETURN acumulador)))
    (SETQ acumulador (CONS (TIMES indice Periodo) acumulador))
    (SETQ indice (ADD1 indice))
    (GO INICIO)
  )
))))

;; função que cria a lista Pesos
(DEFINE ((criaPesos (LAMBDA NIL
  (PROG (indice acumulador)
    (SETQ indice 1)
    (SETQ acumulador NIL)
  INICIO
    (COND ((> indice Quantidade) (RETURN acumulador)))
    (SETQ acumulador (CONS 1.0 acumulador))
    (SETQ indice (ADD1 indice))
    (GO INICIO)
  )
))))

;; listas globais para simplificar chamadas
(SETQ Pagamentos (criaPagamentos))
(SETQ Pesos (criaPesos))

;; função que calcula a somatória dos elementos de Pesos
(DEFINE ((getPesoTotal (LAMBDA NIL
  (PROG (acumulador tPesos)
    (SETQ acumulador 0.0)
    (SETQ tPesos Pesos)
  INICIO
    (COND ((NULL tPesos) (RETURN acumulador)))
    (SETQ acumulador (PLUS acumulador (CAR tPesos)))
    (SETQ tPesos (CDR tPesos))
    (GO INICIO)
  )
))))

;; função que calcula a somatória das amortizações dos juros compostos
(DEFINE ((jurosCompostos (LAMBDA (juros)
  (PROG (acumulador tPagamentos tPesos)
    (SETQ acumulador 0.0)
    (SETQ tPagamentos Pagamentos)
    (SETQ tPesos Pesos)
  INICIO
    (COND ((NULL tPesos) (RETURN acumulador)))
    (SETQ acumulador (PLUS acumulador (QUOTIENT (CAR tPesos) (EXPT (ADD1 (QUOTIENT juros 100.0)) (QUOTIENT (CAR tPagamentos) Periodo)))))
    (SETQ tPagamentos (CDR tPagamentos))
    (SETQ tPesos (CDR tPesos))
    (GO INICIO)
  )
))))

;; função que calcula a somatória das amortizações dos juros simples
(DEFINE ((jurosSimples (LAMBDA (juros)
  (PROG (acumulador tPagamentos tPesos)
    (SETQ acumulador 0.0)
    (SETQ tPagamentos Pagamentos)
    (SETQ tPesos Pesos)
  INICIO
    (COND ((NULL tPesos) (RETURN acumulador)))
    (SETQ acumulador (PLUS acumulador (QUOTIENT (CAR tPesos) (PLUS 1.0 (TIMES (QUOTIENT juros 100.0) (QUOTIENT (CAR tPagamentos) Periodo))))))
    (SETQ tPagamentos (CDR tPagamentos))
    (SETQ tPesos (CDR tPesos))
    (GO INICIO)
  )
))))

;; função que calcula o acréscimo a partir dos juros e parcelas
(DEFINE ((jurosParaAcrescimo (LAMBDA (juros)
  (PROG (pesoTotal acumulador)
    (SETQ pesoTotal (getPesoTotal))
    (COND
      ((OR (< Quantidade 1) (<= Periodo 0.0) (<= juros 0.0) (<= pesoTotal 0.0)) (RETURN 0.0))
      (T (SETQ acumulador (COND
          (Composto (jurosCompostos juros))
          (T (jurosSimples juros))
          ))
        (COND
          ((<= acumulador 0.0) (RETURN 0.0))
          (T (RETURN (TIMES (SUB1 (QUOTIENT pesoTotal acumulador)) 100.0)))
        )
      )
    )
  )
))))

;; função que calcula os juros a partir do acréscimo e parcelas
(DEFINE ((acrescimoParaJuros (LAMBDA (acrescimo precisao maxIteracoes maxJuros)
  (COND
    ((OR (< Quantidade 1) (<= Periodo 0.0) (<= acrescimo 0.0) (< precisao 1) (< maxIteracoes 1) (<= maxJuros 0.0) (<= (getPesoTotal) 0.0)) 0.0)
    (T (PROG (minDiferenca minJuros medJuros)
        (SETQ minDiferenca (EXPT 0.1 precisao))
        (SETQ minJuros 0.0)
        (SETQ medJuros (QUOTIENT maxJuros 2.0))
      INICIO
        (COND
          ((OR (< maxIteracoes 1) (<= (DIFFERENCE maxJuros minJuros) minDiferenca)) (RETURN medJuros))
          ((<= (jurosParaAcrescimo medJuros) acrescimo) (SETQ minJuros medJuros))
          (T (SETQ maxJuros medJuros))
        )
        (SETQ medJuros (QUOTIENT (PLUS minJuros maxJuros) 2.0))
        (SETQ maxIteracoes (SUB1 maxIteracoes))
        (GO INICIO)
      )
    )
  )
))))

;; calcula e guarda os resultados das funções
(SETQ pesoTotal (getPesoTotal))
(SETQ acrescimoCalculado (jurosParaAcrescimo 3.0))
(SETQ jurosCalculado (acrescimoParaJuros acrescimoCalculado 15 65 50.0))

;; imprime os resultados
(PRINT (LIST (QUOTE PESO) (QUOTE TOTAL) (QUOTE =) pesoTotal))
(PRINT (LIST (QUOTE ACRESCIMO) (QUOTE =) acrescimoCalculado))
(PRINT (LIST (QUOTE JUROS) (QUOTE =) jurosCalculado))
