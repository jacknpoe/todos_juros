; Calculo do juros, sendo que precisa de listas pra isso
; Versao 0.1: 13/02/2025: versao sem muito conhecimento de AutoLISP
;        0.2: 07/03/2025: na linha 48 verificado se iteracaoAtual = 0
;        0.3: 09/12/2026: adaptado de EusLisp; validações de variáveis, parâmetros e cálculos; car e cdr no lugar de nth;
;                         geradoras de listas dinâmicas; melhorias dos comentários; Composto T; máximo de 19991 parcelas

; inicializa as variáveis escalares globais
(setq Quantidade 3)
(setq Composto T)  ; T = true; nil=  false
(setq Periodo 30.0)

; função recursiva que gera a lista de pagamentos (não TCO)
(defun _criaPagamentos (indice)
  (if (> indice Quantidade)
    '()
    (cons (* indice Periodo) (_criaPagamentos (+ indice 1)))
  )
)

; função açúcar que gera a lista de pagamentos
(defun criaPagamentos ()
  (_criaPagamentos 1)
)

; função recursiva que gera a lista de pesos (não TCO)
(defun _criaPesos (indice)
  (if (> indice Quantidade)
    '()
    (cons 1.0 (_criaPesos (+ indice 1)))
  )
)

; função açúcar que gera a lista de pesos
(defun criaPesos ()
  (_criaPesos 1)
)

; inicializa as variáveis listas globais
(setq Pagamentos (criaPagamentos))
(setq Pesos (criaPesos))

; função recursiva que calcula a somatória de Pesos (não TCO)
(defun _getPesoTotal (pesos)
  (if (null pesos)
    0.0
    (+ (car pesos) (_getPesoTotal (cdr pesos)))
  )
)

; função açúcar que calcula a somatória de Pesos
(defun getPesoTotal ()
  (_getPesoTotal Pesos)
)

; função que calcula a soma da amortização de todas as parcelas para juros compostos (não TCO)
(defun _jurosCompostos (juros pagamentos pesos)
  (if (null pesos)
    0.0
    (+ (/ (car pesos) (expt (+ 1.0 (/ juros 100.0)) (/ (car pagamentos) Periodo)))
       (_jurosCompostos juros (cdr pagamentos) (cdr pesos))
    )
  )
)

; função que calcula a soma da amortização de todas as parcelas para juros simples (não TCO)
(defun _jurosSimples (juros pagamentos pesos)
  (if (null pesos)
    0.0
    (+ (/ (car pesos) (+ 1.0 (* (/ juros 100.0) (/ (car pagamentos) Periodo))))
       (_jurosSimples juros (cdr pagamentos) (cdr pesos))
    )
  )
)

; função que calcula o acréscimo a partir dos juros e dados comuns
(defun jurosParaAcrescimo (juros / pesoTotal acumulador)
  (setq pesoTotal (getPesoTotal))
  (if (or (< Quantidade 1) (<= Periodo 0.0) (<= juros 0.0) (<= pesoTotal 0.0))
    0.0
    (progn
      (setq acumulador
        (if Composto
          (_jurosCompostos juros Pagamentos Pesos)
          (_jurosSimples juros Pagamentos Pesos)
        )
      )
      (if (<= acumulador 0.0)
        0.0
        (* (- (/ pesoTotal acumulador) 1.0) 100.0)
      )
    )
  )
)

; função recursiva que calcula os juros a partir do acréscimo e dados comuns (como parcelas)
(defun _acrescimoParaJuros (acrescimo minDiferenca iteracaoAtual minJuros maxJuros medJuros)
  (if (or (<= (- maxJuros minJuros) minDiferenca) (= iteracaoAtual 0))
    medJuros
    (if (< (jurosParaAcrescimo medJuros) acrescimo)
      (_acrescimoParaJuros acrescimo minDiferenca (- iteracaoAtual 1) medJuros maxJuros (/ (+ medJuros maxJuros) 2.0))
      (_acrescimoParaJuros acrescimo minDiferenca (- iteracaoAtual 1) minJuros medJuros (/ (+ minJuros medJuros) 2.0))
    )
  )
)

; função açúcar que calcula os juros a partir do acréscimo e dados comuns (como parcelas)
(defun acrescimoParaJuros (acrescimo precisao maxIteracoes maxJuros)
  (if (or (< Quantidade 1) (<= Periodo 0.0) (<= acrescimo 0.0) (< precisao 1) (< maxIteracoes 1) (<= maxJuros 0.0) (<= (getPesoTotal) 0.0))
    0.0
    (_acrescimoParaJuros acrescimo (expt 0.1 precisao) maxIteracoes 0.0 maxJuros (/ maxJuros 2.0))
  )
)

; testes
(defun c:TestaJuros (/ pesoCalculado acrescimoCalculado jurosCalculado)
  ; calcula e guarda os resultados das funções
  (setq pesoCalculado (getPesoTotal))
  (setq acrescimoCalculado (jurosParaAcrescimo 3.0))
  (setq jurosCalculado (acrescimoParaJuros acrescimoCalculado 15 65 50.0))

  ; imprime os resultados
  (princ (strcat "\nPeso total = " (rtos pesoCalculado 2 15)))
  (princ (strcat ", Acrescimo = " (rtos acrescimoCalculado 2 15)))
  (princ (strcat ", Juros = " (rtos jurosCalculado 2 15) "\n"))
  (princ)
)
