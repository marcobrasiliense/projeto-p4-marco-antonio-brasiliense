# [P4-ETAPA-08] Comparação entre Funcional (Haskell) e Lógico (SWI-Prolog)

## 1. Representação
Em Haskell (`funcional/main.hs`), o domínio é modelado por tipos algébricos e de dados imutáveis (`Aresta`, `Trajeto`, `Status` e `Resultado`), com o grafo representado como uma lista de tuplas `(Origem, Destino, Distancia, Pedagio)` e o resultado encapsulado num registo com estado explícito (`ROTA_ENCONTRADA`, `ROTA_INEXISTENTE`, `ORCAMENTO_INSUFICIENTE`, `ENTRADA_INVALIDA`).

Em SWI-Prolog (`logico/planejador.pl`), o domínio é representado diretamente por fatos (`aresta/4`), regras (`vertice/1`, `caminho/6`, `rota_otima/7`) e variáveis lógicas, sem tipos estáticos nem estruturas mutáveis. A base de conhecimento descreve relações entre nós, custos e restrições.

## 2. Controle
Na implementação funcional, o programador define a sequência de transformações sobre os dados: `buscarCaminhos` gera os caminhos, `planejarRota` valida entradas, filtra por orçamento com `filter` e seleciona o menor percurso com `minimumBy` e `comparing`.

Na implementação lógica, o programador define relações e faz consultas (`rota_otima/7` ou `caminho/6`). O motor de inferência do Prolog gere a execução por unificação, falha e backtracking, usando corte (`!`) e negação por falha (`\+`) para delimitar casos de erro e ausência de solução.

## 3. Busca
Em Haskell, a busca é implementada explicitamente em `buscarCaminhos`, percorrendo as arestas adjacentes de forma recursiva e acumulando `distAcc` e `custoAcc`, com controlo de ciclos feito por `v notElem trajetoAtual`.

Em Prolog, a busca decorre da resolução de cláusulas em `buscar/9` e `aresta/4`: quando uma ramificação falha (por ciclo em `\+ member(Prox, Visitados)` ou por exceder o orçamento em `NovoCusto =< Orcamento`), o backtracking retrocede automaticamente e tenta a próxima alternativa.

## 4. Recursão
Em Haskell, a recursão aparece em `buscarCaminhos` usando guardas e compreensão de listas para ramificar em cada vizinho válido até atingir `atual == destino`.

Em Prolog, a recursão ocorre em `buscar/9`, com cláusula base quando o nó atual unifica com `Destino` e cláusula recursiva que avança para `Prox` acumulando distância e custo.

## 5. Determinismo
Em Haskell, as funções puras são determinísticas: para os mesmos argumentos, retornam sempre o mesmo `Resultado`. A não-determinação do espaço de busca é recolhida numa única lista de caminhos dentro da função pura.

Em Prolog, `rota_otima/7` comporta-se de forma determinística na resposta final (apoiada em `findall/3`, `sort/2` e cortes `!`), enquanto `caminho/6` e `buscar/9` são não-determinísticos e podem produzir múltiplas soluções sucessivas via backtracking (`;`).

## 6. Legibilidade
Haskell expressa melhor o pipeline de transformação e o critério de ordenação/desempate (`minimumBy` com a tupla `(d, c, t)` e tipos `Status`/`Resultado` bem definidos).

Prolog expressa melhor as regras do domínio e os casos de consulta relacional, deixando explícitas as condições que tornam um caminho válido ou inválido sem precisar construir listas intermediárias manualmente em cada passo.

## 7. Manutenção
Em Haskell, alterar o formato de saída, adicionar campos ao resultado ou mudar a regra de desempate é direto graças ao sistema de tipos e às funções puras isoladas, reduzindo efeitos colaterais.

Em Prolog, adicionar novos fatos ou novas condições lógicas costuma ser simples, mas alterações na ordem das cláusulas ou no uso de cortes (`!`) e negação por falha exigem atenção para não alterar o comportamento do backtracking.

## 8. Expressividade
A programação funcional foi mais expressiva na composição de transformações sobre coleções (`filter`, `minimumBy`, `comparing`) e na modelagem fechada dos estados de retorno com tipos algébricos.

A programação lógica foi mais expressiva na consulta direta das relações do grafo e na enumeração natural de soluções candidatas por backtracking em `caminho/6`.

## 9. Conclusão
Não existe um paradigma superior em todos os cenários. Haskell destaca-se quando o problema se traduz bem em pipelines de transformação de dados, tipagem forte e garantias estáticas de retorno estruturado, mas exige codificar explicitamente a geração de candidatos e a seleção do ótimo.

SWI-Prolog destaca-se quando o foco está em declarar relações, regras e restrições e consultar o espaço de soluções com unificação e backtracking, embora exija cuidado com ordem de cláusulas, cortes e coleta de soluções (`findall`/`sort`) para evitar ambiguidade ou laços indesejados.
