:- encoding(utf8).
:- consult('motor_triagem_interface.pl').

% Validação comparativa entre:
% - resultado esperado da base de dados
% - regras manuais da Parte A
% - regras aprendidas da Parte B
% - decisão integrada final

validar_comparacao_caso(ID) :-
    caso(ID, _, Esperada),
    carregar_caso(ID),
    recomendacao_manual(Manual),
    recomendacao_aprendida(Aprendida),
    recomendacao_integrada(Integrada, Fonte),
    confianca_recomendacao(Integrada, C),
    nivel_confianca(C, Nivel),
    write('Caso '), write(ID),
    write(' | Esperada: '), write(Esperada),
    write(' | Manual: '), write(Manual),
    write(' | Aprendida: '), write(Aprendida),
    write(' | Integrada: '), write(Integrada),
    write(' | Fonte: '), write(Fonte),
    write(' | Confiança: '), write(C),
    write(' ('), write(Nivel), write(')'),
    (Esperada = Integrada -> write(' | OK') ; write(' | VERIFICAR')),
    nl.

validar_comparacao_todos :-
    forall(caso(ID, _, _), validar_comparacao_caso(ID)).
