/ Calcula o acréscimo a partir dos juros e os juros a partir do acréscimo
/ Versão: 0.1: 04/03/2026: feita sem muito conhecimento de K
/         0.2: 28/11/2026: validações de variáveis, parâmetros e cálculos; colocados maos `;`; definidores de elementos de arrays; melhorada impressão; melhorada precisão
/        VERSÃO ITERATIVA: substituídas as funções recursivas por laços
/ há um limite de 500 parcelas, após dá erro de pilha
/ alterar rGetPesoTotal, rJurosCompostos e rJurosSimples para permitir Tail Call Optimization (TCO) leva ~81% mais tempo

/ a precisão máxima
\p 14

/ variáveis globais para simplificar as chamadas de função e inicialização
Quantidade: 300000;
Composto: 1;  / 1 = true, 0 = false
Periodo: 30.0;
Pagamentos: Quantidade # 0.0;
Pesos: Quantidade # 0.0;

/ função recursiva que inicializa os elementos do array Pagamentos
definePagamentos: { 
    indice: 0;
    while[ indice < Quantidade;
        Pagamentos[indice]:: (indice + 1) * Periodo;
        indice: indice + 1; 
    ]
}

/ função recursiva que inicializa os elementos do array Pagamentos
definePesos: { 
    indice: 0;
    while[ indice < Quantidade;
        Pesos[indice]:: 1.0;
        indice: indice + 1; 
    ]
}

/ função recursiva que calcula a somatória dos elementos do array Pesos
getPesoTotal: { [indice]
    indice: 0;
    acumulador: 0.0;
    while[ indice < Quantidade;
        acumulador: acumulador + (Pesos@indice);
        indice: indice + 1; 
    ]
    :acumulador
}

/ função que calcula o acréscimo a partir dos juros e parcelas
jurosParaAcrescimo: { [juros]
    pesoTotal: getPesoTotal[];
    if[ (Quantidade < 1) | ~(Periodo > 0.0) | ~(juros > 0.0) | ~(pesoTotal > 0.0); :0.0];
    indice: 0;
    acumulador: 0.0;
    while[ indice < Quantidade;
        if[ Composto; acumulador: acumulador + ((Pesos@indice) % ((1 + (juros % 100)) ^ ((Pagamentos@indice) % Periodo)));];
        if[ ~Composto; acumulador: acumulador + ((Pesos@indice) % ((1 + ((juros % 100) * ((Pagamentos@indice) % Periodo)))));];
        indice: indice + 1; 
    ]
    if[ ~(acumulador > 0.0); :0.0];
    :((pesoTotal % acumulador) - 1.0) * 100.0
}

/ função açúcar que calcula os juros a partir do acréscimo e parcelas
acrescimoParaJuros: { [acrescimo; precisao; maxIteracoes; maxJuros]
    if[ (Quantidade < 1) | ~(Periodo > 0.0) | ~(acrescimo > 0.0) | (precisao < 1) | (maxIteracoes < 1) | ~(maxJuros > 0.0) | ~(getPesoTotal[] > 0.0); :0.0];
    iteracao: 0
    minJuros: 0.0;
    medJuros: maxJuros % 2.0;
    minDiferenca: 0.1 ^ precisao;
    while[ (iteracao < maxIteracoes) & ((maxJuros - minJuros) > minDiferenca);
        menor: jurosParaAcrescimo[medJuros] < acrescimo;
        if[ menor; minJuros: medJuros;];
        if[ ~menor; maxJuros: medJuros;];
        medJuros: (minJuros + maxJuros) % 2;
        iteracao: iteracao + 1;
    ]
    :medJuros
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
