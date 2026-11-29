/ Calcula o acréscimo a partir dos juros e os juros a partir do acréscimo
/ Versão: 0.1: 04/03/2026: feita sem muito conhecimento de K
/         0.2: 28/11/2026: validações de variáveis, parâmetros e cálculos; colocados maos `;`; definidores de elementos de arrays; melhorada impressão; melhorada precisão
/ há um limite de 500 parcelas, após dá erro de pilha
/ alterar rGetPesoTotal, rJurosCompostos e rJurosSimples para permitir Tail Call Optimization (TCO) leva ~81% mais tempo

/ a precisão máxima
\p 14

/ variáveis globais para simplificar as chamadas de função e inicialização
Quantidade: 3;
Composto: 1;  / 1 = true, 0 = false
Periodo: 30.0;
Pagamentos: Quantidade # 0.0;
Pesos: Quantidade # 0.0;

/ função recursiva que inicializa os elementos do array Pagamentos
rDefinePagamentos: { [indice]
    Pagamentos[indice]:: (indice + 1) * Periodo;
    if[ indice > 0; rDefinePagamentos[indice - 1]];
}

/ função açúcar que inicializa os elementos do array Pagamentos
definePagamentos: {
    rDefinePagamentos[Quantidade - 1];
}

/ função recursiva que inicializa os elementos do array Pesos
rDefinePesos: { [indice]
    Pesos[indice]:: 1.0
    if[ indice > 0; rDefinePesos[indice - 1]];
}

/ função açúcar que inicializa os elementos do array Pesos
definePesos: {
    rDefinePesos[Quantidade - 1];
}

/ função recursiva que calcula a somatória dos elementos do array Pesos
rGetPesoTotal: { [indice]
    if[ indice < 0; :0.0];
    :(Pesos@indice) + rGetPesoTotal[indice - 1];
}

/ função açúcar que calcula a somatória dos elementos do array Pesos
getPesoTotal: {
    :rGetPesoTotal[Quantidade - 1];
}

/ função que acumula o total de amortizações para juros compostos (parte recursiva interna)
rJurosCompostos: { [indice; juros]
    if[ indice < 0; :0.0];
    :((Pesos@indice) % ((1 + (juros % 100)) ^ ((Pagamentos@indice) % Periodo))) + rJurosCompostos[indice - 1; juros];
}

/ função que acumula o total de amortizações para juros simples (parte recursiva interna)
rJurosSimples: { [indice; juros]
    if[ indice < 0; :0.0];
    :((Pesos@indice) % ((1 + ((juros % 100) * ((Pagamentos@indice) % Periodo))))) + rJurosSimples[indice - 1; juros];
}

/ função que calcula o acréscimo a partir dos juros e parcelas
jurosParaAcrescimo: { [juros]
    pesoTotal: getPesoTotal[];
    if[ (Quantidade < 1) | ~(Periodo > 0.0) | ~(juros > 0.0) | ~(pesoTotal > 0.0); :0.0];
    if[ Composto; acumulador: rJurosCompostos[Quantidade - 1; juros]];
    if[ ~Composto; acumulador: rJurosSimples[Quantidade - 1; juros]];
    if[ ~(acumulador > 0.0); :0.0];
    :((pesoTotal % acumulador) - 1.0) * 100.0
}

/ função recursiva que calcula os juros a partir do acréscimo e parcelas
rAcrescimoParaJuros: { [acrescimo; iteracao; minDiferenca; minJuros; maxJuros; medJuros]
    if[ (iteracao = 0) | ~((maxJuros - minJuros) > minDiferenca); :medJuros];
    if[ jurosParaAcrescimo[medJuros] < acrescimo; :rAcrescimoParaJuros[acrescimo; iteracao - 1; minDiferenca; medJuros; maxJuros; (medJuros + maxJuros) % 2]];
    :rAcrescimoParaJuros[acrescimo; iteracao - 1; minDiferenca; minJuros; medJuros; (minJuros + medJuros) % 2];
}

/ função açúcar que calcula os juros a partir do acréscimo e parcelas
acrescimoParaJuros: { [acrescimo; precisao; maxIteracoes; maxJuros]
    if[ (Quantidade < 1) | ~(Periodo > 0.0) | ~(acrescimo > 0.0) | (precisao < 1) | (maxIteracoes < 1) | ~(maxJuros > 0.0) | ~(getPesoTotal[] > 0.0); :0.0];
    :rAcrescimoParaJuros[acrescimo; maxIteracoes; 0.1 ^ precisao; 0.0; maxJuros; (maxJuros % 2.0)];
}

/ define os elementos dos arrays Pagamentos e Pesos
definePagamentos[];
definePesos[];

/ calcula e guarda os resultados das funções
pesoTotal: getPesoTotal[];
acrescimoCalculado: jurosParaAcrescimo[3.0];
jurosCalculado: acrescimoParaJuros[acrescimoCalculado; 15; 65; 50.0];

/ imprime os resultados
`0:("Peso total = ", $pesoTotal), "\n"
`0:("Acrescimo = ", $acrescimoCalculado), "\n"
`0:("Juros = ", $jurosCalculado), "\n"

\\
