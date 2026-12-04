# [P4-ETAPA-07] Consultas em SWI-Prolog

Para iniciar o interpretador com a base carregada:

```bash
swipl -s logico/planejador.pl
```

---


## É possível executar os testes diretamente em testes.pl
```bash
swipl -s logico/planejador.pl -s logico/testes.pl -g run_tests -t halt
```

### Consulta 1: Rota direta dentro do orçamento
* **Consulta:** `rota_otima(a, b, 10.0, Status, Trajeto, Dist, Custo).`
* **Resultado esperado:** `Status = rota_encontrada, Trajeto = [a, b], Dist = 10.0, Custo = 5.0.`
* **Explicação:** A aresta de `a` para `b` unifica e atende ao teto de `10.0`.

### Consulta 2: Menor distância entre múltiplas rotas válidas
* **Consulta:** `rota_otima(a, d, 15.0, Status, Trajeto, Dist, Custo).`
* **Resultado esperado:** `Status = rota_encontrada, Trajeto = [a, b, d], Dist = 20.0, Custo = 10.0.`
* **Explicação:** Todas as rotas de `a` até `d` cabem no orçamento de `15.0`, e `sort/2` seleciona `[a, b, d]` por ter menor distância (`20.0`).

### Consulta 3: Desvio por restrição rígida de pedágio
* **Consulta:** `rota_otima(a, d, 2.0, Status, Trajeto, Dist, Custo).`
* **Resultado esperado:** `Status = rota_encontrada, Trajeto = [a, c, d], Dist = 27.0, Custo = 2.0.`
* **Explicação:** `[a, b, d]` (custo `10.0`) e `[a, b, c, d]` (custo `8.0`) falham em `NovoCusto =< 2.0`; o backtracking retorna `[a, c, d]`.

### Consulta 4: Orçamento zero
* **Consulta:** `rota_otima(a, c, 0.0, Status, Trajeto, Dist, Custo).`
* **Resultado esperado:** `Status = rota_encontrada, Trajeto = [a, c], Dist = 15.0, Custo = 0.0.`
* **Explicação:** `[a, b, c]` custa `6.0` de pedágio e é descartado; sobra apenas `[a, c]` com custo `0.0`.

### Consulta 5: Orçamento insuficiente
* **Consulta:** `rota_otima(a, e, 1.0, Status, Trajeto, Dist, Custo).`
* **Resultado esperado:** `Status = orcamento_insuficiente, Trajeto = [], Dist = 0.0, Custo = 0.0.`
* **Explicação:** A rota mais barata até `e` custa `3.0` (`[a, c, e]`). Sem soluções válidas, o corte fixa o status `orcamento_insuficiente`.

### Consulta 6: Rota inexistente em subgrafo desconexo
* **Consulta:** `rota_otima(a, w, 100.0, Status, Trajeto, Dist, Custo).`
* **Resultado esperado:** `Status = rota_inexistente, Trajeto = [], Dist = 0.0, Custo = 0.0.`
* **Explicação:** Não existe caminho de `a` até `w`; a negação por falha `\+ caminho(...)` aciona o corte e retorna `rota_inexistente`.

### Consulta 7: Origem igual ao destino
* **Consulta:** `rota_otima(a, a, 0.0, Status, Trajeto, Dist, Custo).`
* **Resultado esperado:** `Status = rota_encontrada, Trajeto = [a], Dist = 0.0, Custo = 0.0.`
* **Explicação:** Satisfaz o caso base `buscar(Destino, Destino, ...)` sem percorrer arestas.

### Consulta 8: Vértice inexistente
* **Consulta:** `rota_otima(a, z, 20.0, Status, Trajeto, Dist, Custo).`
* **Resultado esperado:** `Status = entrada_invalida, Trajeto = [], Dist = 0.0, Custo = 0.0.`
* **Explicação:** `z` não é um `vertice/1` válido na base, caindo na cláusula de validação com corte.

### Consulta 9: Orçamento negativo
* **Consulta:** `rota_otima(a, d, -5.0, Status, Trajeto, Dist, Custo).`
* **Resultado esperado:** `Status = entrada_invalida, Trajeto = [], Dist = 0.0, Custo = 0.0.`
* **Explicação:** A guarda `Orcamento < 0` bloqueia a busca e retorna `entrada_invalida`.

### Consulta 10: Enumeração de rotas válidas via backtracking
* **Consulta:** `caminho(a, e, 10.0, Trajeto, Dist, Custo).`
* **Resultado esperado:** Ao pressionar `;` para forçar backtracking, retorna as rotas com custo `<= 10.0`: `[a, b, c, e]` (`Dist = 37.0, Custo = 7.0`), `[a, c, d, e]` (`Dist = 35.0, Custo = 5.0`) e `[a, c, e]` (`Dist = 40.0, Custo = 1.0`). Rotas acima de `10.0` falham na restrição de orçamento.
* **Explicação:** Mostra o mecanismo de busca e backtracking do Prolog gerando cada solução válida sob demanda.