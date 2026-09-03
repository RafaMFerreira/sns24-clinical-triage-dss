:- encoding(utf8).
:- consult('baseconhecimento.pl').
:- consult('inferencia.pl').
:- consult('regrasaprendidas.pl').

:- dynamic sudorese/0.
:- dynamic nauseas/0.
:- dynamic irradiacao_braco/0.
:- dynamic irradiacao_mandibula/0.

facto_extra(sudorese).
facto_extra(nauseas).
facto_extra(irradiacao_braco).
facto_extra(irradiacao_mandibula).

limpar_factos_interface :-
    limpar_factos,
    retractall(sudorese),
    retractall(nauseas),
    retractall(irradiacao_braco),
    retractall(irradiacao_mandibula).

inserir_facto_interface(F) :-
    (facto_entrada(F) -> assertz(F)
    ; facto_extra(F) -> assertz(F)
    ; true).

carregar_factos_ficheiro(Ficheiro) :-
    limpar_factos_interface,
    open(Ficheiro, read, Stream),
    repeat,
        read(Stream, Termo),
        ( Termo == end_of_file -> !, close(Stream)
        ; inserir_facto_interface(Termo), fail).

% PARTE A - REGRAS MANUAIS
recomendacao_manual(emergencia_112) :- sinal_alarme, !.
recomendacao_manual(emergencia_112) :- risco_cardiaco, !.
recomendacao_manual(urgencia_hospitalar) :- risco_respiratorio, !.
recomendacao_manual(urgencia_hospitalar) :- risco_infeccioso, !.
recomendacao_manual(urgencia_hospitalar) :- risco_neurologico, !.
recomendacao_manual(urgencia_hospitalar) :- trauma, suspeita_fratura, !.
recomendacao_manual(urgencia_hospitalar) :- queimadura_grave, !.
recomendacao_manual(urgencia_hospitalar) :- intoxicacao, !.
recomendacao_manual(urgencia_hospitalar) :- ideacao_suicida, !.
recomendacao_manual(urgencia_hospitalar) :- agitacao_grave, !.
recomendacao_manual(urgencia_hospitalar) :- utente_vulneravel, falta_de_ar, !.
recomendacao_manual(consulta_medica) :- tosse_persistente, !.
recomendacao_manual(consulta_medica) :- tosse_produtiva, !.
recomendacao_manual(consulta_medica) :- dor_abdominal_moderada, !.
recomendacao_manual(consulta_medica) :- cefaleia_persistente, !.
recomendacao_manual(consulta_medica) :- dor_urinar, !.
recomendacao_manual(consulta_medica) :- manchas_pele, !.
recomendacao_manual(consulta_medica) :- anosmia, !.
recomendacao_manual(consulta_medica) :- alteracao_paladar, !.
recomendacao_manual(consulta_medica) :- ansiedade_incapacitante, !.
recomendacao_manual(consulta_medica) :- febre_baixa, duracao_mais_48h, !.
recomendacao_manual(consulta_medica) :- trauma, !.
recomendacao_manual(autocuidado) :- tosse_ligeira, sem_sinal_alarme, sem_falta_de_ar, !.
recomendacao_manual(autocuidado) :- febre_baixa, duracao_menos_48h, sem_sinal_alarme, !.
recomendacao_manual(autocuidado) :- cefaleia_ligeira, !.
recomendacao_manual(autocuidado) :- sintomas_leves, !.
recomendacao_manual(autocuidado) :- dor_abdominal_ligeira, !.
recomendacao_manual(autocuidado) :- ansiedade_leve, !.
recomendacao_manual(autocuidado) :- mialgias, febre_baixa, sem_fatores_risco, !.
recomendacao_manual(sem_classificacao).

% PARTE B - REGRAS APRENDIDAS
recomendacao_final_b(Recomendacao) :-
    recomendacao_aprendida(Recomendacao).

% INTEGRAÇÃO PARTE A + PARTE B
prioridade(emergencia_112, 4).
prioridade(urgencia_hospitalar, 3).
prioridade(consulta_medica, 2).
prioridade(autocuidado, 1).
prioridade(sem_classificacao, 0).

maior_prioridade(R1, R2, R1) :-
    prioridade(R1, P1),
    prioridade(R2, P2),
    P1 >= P2, !.
maior_prioridade(_, R2, R2).

recomendacao_integrada(R, concordancia_manual_e_automatica) :-
    recomendacao_manual(R),
    recomendacao_aprendida(R),
    R \= sem_classificacao, !.

recomendacao_integrada(R, regras_manuais_por_segurança) :-
    recomendacao_manual(RManual),
    recomendacao_aprendida(RAprendida),
    RManual \= RAprendida,
    maior_prioridade(RManual, RAprendida, R),
    R = RManual,
    R \= sem_classificacao, !.

recomendacao_integrada(R, regras_aprendidas_automaticamente) :-
    recomendacao_manual(RManual),
    recomendacao_aprendida(RAprendida),
    RManual \= RAprendida,
    maior_prioridade(RManual, RAprendida, R),
    R = RAprendida,
    R \= sem_classificacao, !.

recomendacao_integrada(sem_classificacao, sem_classificacao).

% mantém compatibilidade com inferencia.pl
recomendacao_final(R) :-
    recomendacao_integrada(R, _).

% PARTE OPCIONAL - INCERTEZA
evidencia_peso(emergencia_112, 0.95) :- sinal_alarme.
evidencia_peso(emergencia_112, 0.90) :- risco_cardiaco.
evidencia_peso(urgencia_hospitalar, 0.80) :- risco_respiratorio.
evidencia_peso(urgencia_hospitalar, 0.75) :- risco_infeccioso.
evidencia_peso(urgencia_hospitalar, 0.80) :- risco_neurologico.
evidencia_peso(urgencia_hospitalar, 0.75) :- trauma, suspeita_fratura.
evidencia_peso(urgencia_hospitalar, 0.75) :- queimadura_grave.
evidencia_peso(urgencia_hospitalar, 0.75) :- intoxicacao.
evidencia_peso(urgencia_hospitalar, 0.85) :- ideacao_suicida.
evidencia_peso(urgencia_hospitalar, 0.70) :- agitacao_grave.
evidencia_peso(urgencia_hospitalar, 0.65) :- utente_vulneravel, falta_de_ar.
evidencia_peso(consulta_medica, 0.60) :- tosse_persistente.
evidencia_peso(consulta_medica, 0.60) :- tosse_produtiva.
evidencia_peso(consulta_medica, 0.60) :- dor_abdominal_moderada.
evidencia_peso(consulta_medica, 0.60) :- cefaleia_persistente.
evidencia_peso(consulta_medica, 0.55) :- dor_urinar.
evidencia_peso(consulta_medica, 0.50) :- manchas_pele.
evidencia_peso(consulta_medica, 0.50) :- anosmia.
evidencia_peso(consulta_medica, 0.50) :- alteracao_paladar.
evidencia_peso(consulta_medica, 0.65) :- ansiedade_incapacitante.
evidencia_peso(consulta_medica, 0.50) :- febre_baixa, duracao_mais_48h.
evidencia_peso(consulta_medica, 0.50) :- trauma.
evidencia_peso(autocuidado, 0.45) :- tosse_ligeira, sem_sinal_alarme, sem_falta_de_ar.
evidencia_peso(autocuidado, 0.45) :- febre_baixa, duracao_menos_48h, sem_sinal_alarme.
evidencia_peso(autocuidado, 0.40) :- cefaleia_ligeira.
evidencia_peso(autocuidado, 0.45) :- sintomas_leves.
evidencia_peso(autocuidado, 0.40) :- dor_abdominal_ligeira.
evidencia_peso(autocuidado, 0.40) :- ansiedade_leve.
evidencia_peso(autocuidado, 0.40) :- mialgias, febre_baixa, sem_fatores_risco.
evidencia_peso(sem_classificacao, 0.20).

score_recomendacao(R, Score) :-
    findall(P, evidencia_peso(R, P), Pesos),
    sum_list(Pesos, Soma),
    (Soma > 0 -> Score is Soma ; Score is 0.20).

bonus_concordancia(0.15) :-
    recomendacao_manual(R),
    recomendacao_aprendida(R),
    R \= sem_classificacao, !.
bonus_concordancia(0.00).

confianca_recomendacao(R, Confianca) :-
    score_recomendacao(R, Score),
    bonus_concordancia(Bonus),
    Valor is Score + Bonus,
    (Valor > 0.99 -> Confianca is 0.99 ; Confianca is Valor).

nivel_confianca(C, alta) :- C >= 0.80, !.
nivel_confianca(C, media) :- C >= 0.50, !.
nivel_confianca(_, baixa).

% PARTE OPCIONAL - EXPLICAÇÃO
explicacao_item("Foi identificado pelo menos um sinal de alarme.") :- sinal_alarme.
explicacao_item("Foram detetados sinais compatíveis com risco respiratório.") :- risco_respiratorio.
explicacao_item("Foram detetados sinais compatíveis com risco infeccioso.") :- risco_infeccioso.
explicacao_item("Foram detetados sinais compatíveis com risco neurológico.") :- risco_neurologico.
explicacao_item("Foram detetados sinais compatíveis com risco cardíaco.") :- risco_cardiaco.
explicacao_item("A pessoa pertence a um grupo mais vulnerável.") :- utente_vulneravel.
explicacao_item("Há febre alta ou febre com critérios de maior preocupação.") :- febre_alta.
explicacao_item("Há dificuldade respiratória relevante.") :- dificuldade_respiratoria.
explicacao_item("Os sintomas parecem ligeiros e sem sinais de alarme.") :- not_grave.

explicacao_lista(Lista) :-
    findall(E, explicacao_item(E), L),
    sort(L, Lista).

escrever_lista_json([]).
escrever_lista_json([H]) :- format('"~w"', [H]).
escrever_lista_json([H|T]) :- format('"~w",', [H]), escrever_lista_json(T).

triagem_json(Ficheiro) :-
    carregar_factos_ficheiro(Ficheiro),
    recomendacao_integrada(R, Fonte),
    recomendacao_manual(RManual),
    recomendacao_aprendida(RAprendida),
    confianca_recomendacao(R, C),
    nivel_confianca(C, Nivel),
    explicacao_lista(Exp),
    format('{"recomendacao":"~w","fonte":"~w","recomendacao_manual":"~w","recomendacao_aprendida":"~w","confianca":~2f,"nivel_confianca":"~w","explicacao":[', [R, Fonte, RManual, RAprendida, C, Nivel]),
    escrever_lista_json(Exp),
    write(']}').
