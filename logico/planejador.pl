% [P4-ETAPA-07] Implementacao Logica em SWI-Prolog

% Fatos: aresta(Origem, Destino, Distancia, Pedagio)
aresta(a, b, 10.0, 5.0).
aresta(a, c, 15.0, 0.0).
aresta(b, d, 10.0, 5.0).
aresta(b, c, 2.0, 1.0).
aresta(c, d, 12.0, 2.0).
aresta(c, e, 25.0, 1.0).
aresta(d, e, 8.0, 3.0).

% Subgrafo desconexo
aresta(x, y, 10.0, 2.0).
aresta(y, w, 5.0, 1.0).

% Vertices presentes na base
vertice(V) :- aresta(V, _, _, _).
vertice(V) :- aresta(_, V, _, _).

% Caminhos simples respeitando orcamento e evitando ciclos
caminho(Origem, Destino, Orcamento, Trajeto, DistTotal, CustoTotal) :-
    number(Orcamento),
    Orcamento >= 0,
    buscar(Origem, Destino, Orcamento, [Origem], 0.0, 0.0, TrajetoRev, DistTotal, CustoTotal),
    reverse(TrajetoRev, Trajeto).

buscar(Destino, Destino, _, Visitados, Dist, Custo, Visitados, Dist, Custo).

buscar(Atual, Destino, Orcamento, Visitados, DistAcc, CustoAcc, Trajeto, DistTotal, CustoTotal) :-
    aresta(Atual, Prox, D, P),
    \+ member(Prox, Visitados),
    NovoCusto is CustoAcc + P,
    NovoCusto =< Orcamento,
    NovaDist is DistAcc + D,
    buscar(Prox, Destino, Orcamento, [Prox|Visitados], NovaDist, NovoCusto, Trajeto, DistTotal, CustoTotal).

% Regra principal com validacao via corte (!)
rota_otima(Origem, Destino, Orcamento, Status, Trajeto, DistTotal, CustoTotal) :-
    ( \+ number(Orcamento) ; Orcamento < 0 ; \+ vertice(Origem) ; \+ vertice(Destino) ),
    !,
    Status = entrada_invalida,
    Trajeto = [],
    DistTotal = 0.0,
    CustoTotal = 0.0.

rota_otima(Origem, Destino, _, Status, Trajeto, DistTotal, CustoTotal) :-
    \+ caminho(Origem, Destino, 1.0e308, _, _, _),
    !,
    Status = rota_inexistente,
    Trajeto = [],
    DistTotal = 0.0,
    CustoTotal = 0.0.

rota_otima(Origem, Destino, Orcamento, Status, Trajeto, DistTotal, CustoTotal) :-
    findall([Dist, Custo, Traj], caminho(Origem, Destino, Orcamento, Traj, Dist, Custo), Solucoes),
    Solucoes == [],
    !,
    Status = orcamento_insuficiente,
    Trajeto = [],
    DistTotal = 0.0,
    CustoTotal = 0.0.

rota_otima(Origem, Destino, Orcamento, rota_encontrada, Trajeto, DistTotal, CustoTotal) :-
    findall([Dist, Custo, Traj], caminho(Origem, Destino, Orcamento, Traj, Dist, Custo), Solucoes),
    sort(Solucoes, [[DistTotal, CustoTotal, Trajeto]|_]).