% REGRAS APRENDIDAS AUTOMATICAMENTE - PARTE B
% Baseadas na árvore de decisão escolhida: Gini, profundidade 8

recomendacao_aprendida(emergencia_112) :-
    incapaz_falar_frases, !.

recomendacao_aprendida(emergencia_112) :-
    cianose, !.

recomendacao_aprendida(emergencia_112) :-
    hemorragia_grave, !.

recomendacao_aprendida(emergencia_112) :-
    convulsao, !.

recomendacao_aprendida(emergencia_112) :-
    inconsciente, !.

recomendacao_aprendida(emergencia_112) :-
    manchas_nao_desaparecem, !.


recomendacao_aprendida(urgencia_hospitalar) :-
    pieira, !.

recomendacao_aprendida(urgencia_hospitalar) :-
    falta_de_ar_grau(moderada), !.

recomendacao_aprendida(urgencia_hospitalar) :-
    falta_de_ar_grau(grave), !.

recomendacao_aprendida(urgencia_hospitalar) :-
    dor_urinar,
    \+ convulsao, !.


recomendacao_aprendida(consulta_medica) :-
    tosse_tipo(persistente), !.

recomendacao_aprendida(consulta_medica) :-
    tosse_tipo(produtiva), !.

recomendacao_aprendida(consulta_medica) :-
    dor_abdominal_grau(moderada), !.

recomendacao_aprendida(consulta_medica) :-
    dor_urinar, !.

recomendacao_aprendida(consulta_medica) :-
    mialgias,
    dias_com_febre(D),
    D > 0, !.


recomendacao_aprendida(autocuidado) :-
    tosse_tipo(ligeira), !.

recomendacao_aprendida(autocuidado) :-
    sintomas_leves, !.

recomendacao_aprendida(autocuidado) :-
    cefaleia_ligeira, !.

recomendacao_aprendida(autocuidado) :-
    dor_abdominal_grau(ligeira), !.

recomendacao_aprendida(sem_classificacao).