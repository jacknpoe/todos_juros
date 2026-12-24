;; Cálculo dos juros, sendo que precisa de listas para isso
;; Versão 0.1: 22/12/2026: versão sem muito conhecimento de Lamedh Lisp 1.5
;;        0.2: 23/12/2026: funções recursivas com recursões em posição de cauda para permitir Tail Call Optimization (TCO) com ajuda do ChatGPT
;; a versão para MacLisp dessa solução roda em Lamedh, mas usa DEFUN que não é padrão Lisp 1.5

;; variáveis escalares globais para simplificar chamadas
(SETQ Quantidade 3)
(SETQ Composto T)  ;; T = true, NIL = false (em Lamedh Lisp, pode ter que ser alterado para F em outras implementações)
(SETQ Periodo 30.0)

;; função recursiva que cria a lista Pagamentos
(DEFINE ((rCriaPagamentos (LAMBDA (indice acumulador)
  (COND
    ((> indice Quantidade) acumulador)
    (T (rCriaPagamentos (ADD1 indice) (CONS (TIMES indice Periodo) acumulador)))
  )
))))

;; função açúcar que cria a lista Pagamentos
(DEFINE ((criaPagamentos (LAMBDA NIL (rCriaPagamentos 1 NIL) ) )) )

;; função recursiva que cria a lista Pesos
(DEFINE ((rCriaPesos (LAMBDA (indice acumulador)
  (COND
    ((> indice Quantidade) acumulador)
    (T (rCriaPesos (ADD1 indice) (CONS 1.0 acumulador)))
  )
))))

;; função açúcar que cria a lista Pesos
(DEFINE ((criaPesos (LAMBDA NIL (rCriaPesos 1 NIL) ) )) )

;; listas globais para simplificar chamadas
(SETQ Pagamentos (criaPagamentos))
(SETQ Pesos (criaPesos))

;; função recursiva que calcula a somatória dos elementos de Pesos
(DEFINE ((rGetPesoTotal (LAMBDA (pesos acumulador)
  (COND
    ((NULL pesos) acumulador)
    (T (rGetPesoTotal (CDR pesos) (PLUS acumulador (CAR pesos))))
  )
))))

;; função açúcar que calcula a somatória dos elementos de Pesos
(DEFINE ((getPesoTotal (LAMBDA NIL (rGetPesoTotal Pesos 0.0) ) )) )

;; função recursiva que calcula a somatória das amortizações dos juros compostos
(DEFINE ((rJurosCompostos (LAMBDA (juros pagamentos pesos acumulador)
  (COND
    ((NULL pesos) acumulador)
    (T (rJurosCompostos juros (CDR pagamentos) (CDR pesos) (PLUS acumulador (QUOTIENT (CAR pesos) (EXPT (ADD1 (QUOTIENT juros 100.0)) (QUOTIENT (CAR pagamentos) Periodo)))))
    )
  )
))))

;; função recursiva que calcula a somatória das amortizações dos juros simples
(DEFINE ((rJurosSimples (LAMBDA (juros pagamentos pesos acumulador)
  (COND
    ((NULL pesos) acumulador)
    (T (rJurosSimples juros (CDR pagamentos) (CDR pesos) (PLUS acumulador (QUOTIENT (CAR pesos) (ADD1 (TIMES (QUOTIENT juros 100.0) (QUOTIENT (CAR pagamentos) Periodo))))))
    )
  )
))))

;; função que calcula o acréscimo a partir dos juros e parcelas
(DEFINE ((jurosParaAcrescimo (LAMBDA (juros)
  (PROG (pesoTotal acumulador)
    (SETQ pesoTotal (getPesoTotal))
    (COND
      ((OR (< Quantidade 1) (<= Periodo 0.0) (<= juros 0.0) (<= pesoTotal 0.0)) (RETURN 0.0))
      (T (SETQ acumulador (COND
          (Composto (rJurosCompostos juros Pagamentos Pesos 0.0))
          (T (rJurosSimples juros Pagamentos Pesos 0.0))
          ))
        (COND
          ((<= acumulador 0.0) (RETURN 0.0))
          (T (RETURN (TIMES (SUB1 (QUOTIENT pesoTotal acumulador)) 100.0)))
        )
      )
    )
  )
))))

;; função recursiva que calcula os juros a partir do acréscimo e parcelas
(DEFINE ((rAcrescimoParaJuros (LAMBDA (acrescimo minDiferenca iteracao minJuros maxJuros medJuros)
  (COND
    ((OR (<= iteracao 0) (<= (DIFFERENCE maxJuros minJuros) minDiferenca)) medJuros)
    ((<= (jurosParaAcrescimo medJuros) acrescimo) (rAcrescimoParaJuros acrescimo minDiferenca (SUB1 iteracao) medJuros maxJuros (QUOTIENT (PLUS medJuros maxJuros) 2.0)))
    (T (rAcrescimoParaJuros acrescimo minDiferenca (SUB1 iteracao) minJuros medJuros (QUOTIENT (PLUS minJuros medJuros) 2.0)))
  )
))))

;; função açúcar que calcula os juros a partir do acréscimo e parcelas
(DEFINE ((acrescimoParaJuros (LAMBDA (acrescimo precisao maxIteracoes maxJuros)
  (COND
    ((OR (< Quantidade 1) (<= Periodo 0.0) (<= acrescimo 0.0) (< precisao 1) (< maxIteracoes 1) (<= maxJuros 0.0) (<= (getPesoTotal) 0.0)) 0.0)
    (T (rAcrescimoParaJuros acrescimo (EXPT 0.1 precisao) maxIteracoes 0.0 maxJuros (QUOTIENT maxJuros 2.0)))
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
