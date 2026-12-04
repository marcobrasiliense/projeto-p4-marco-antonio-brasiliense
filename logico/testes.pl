:- use_module(library(plunit)).

:- begin_tests(planejador_rotas).

test(rota_direta_valida) :-
    rota_otima(a, b, 10.0, Status, Trajeto, Dist, Custo),
    Status == rota_encontrada,
    Trajeto == [a, b],
    Dist =:= 10.0,
    Custo =:= 5.0.

test(menor_distancia_multiplas_rotas) :-
    rota_otima(a, d, 15.0, Status, Trajeto, Dist, Custo),
    Status == rota_encontrada,
    Trajeto == [a, b, d],
    Dist =:= 20.0,
    Custo =:= 10.0.

test(desvio_por_orcamento) :-
    rota_otima(a, d, 2.0, Status, Trajeto, Dist, Custo),
    Status == rota_encontrada,
    Trajeto == [a, c, d],
    Dist =:= 27.0,
    Custo =:= 2.0.

test(orcamento_zero) :-
    rota_otima(a, c, 0.0, Status, Trajeto, Dist, Custo),
    Status == rota_encontrada,
    Trajeto == [a, c],
    Dist =:= 15.0,
    Custo =:= 0.0.

test(orcamento_insuficiente) :-
    rota_otima(a, e, 0.5, Status, Trajeto, Dist, Custo),
    Status == orcamento_insuficiente,
    Trajeto == [],
    Dist =:= 0.0,
    Custo =:= 0.0.

test(rota_inexistente) :-
    rota_otima(a, w, 100.0, Status, Trajeto, Dist, Custo),
    Status == rota_inexistente,
    Trajeto == [],
    Dist =:= 0.0,
    Custo =:= 0.0.

test(origem_igual_destino) :-
    rota_otima(a, a, 0.0, Status, Trajeto, Dist, Custo),
    Status == rota_encontrada,
    Trajeto == [a],
    Dist =:= 0.0,
    Custo =:= 0.0.

test(vertice_inexistente) :-
    rota_otima(a, z, 20.0, Status, Trajeto, Dist, Custo),
    Status == entrada_invalida,
    Trajeto == [],
    Dist =:= 0.0,
    Custo =:= 0.0.

test(orcamento_negativo) :-
    rota_otima(a, d, -5.0, Status, Trajeto, Dist, Custo),
    Status == entrada_invalida,
    Trajeto == [],
    Dist =:= 0.0,
    Custo =:= 0.0.

test(backtracking_todas_rotas) :-
    findall([Traj, Dist, Custo], caminho(a, e, 10.0, Traj, Dist, Custo), Rotas),
    Rotas == [
        [[a, b, c, e], 37.0, 7.0],
        [[a, c, d, e], 35.0, 5.0],
        [[a, c, e],    40.0, 1.0]
    ].

:- end_tests(planejador_rotas).