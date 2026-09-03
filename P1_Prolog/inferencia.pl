
% SISTEMA DE INFERENCIA

:- consult('baseconhecimento.pl').
:- consult('basededados.pl').

% factos de entrada

facto_entrada(idade_em_anos(_)).
facto_entrada(gravida).
facto_entrada(imunodeprimido).
facto_entrada(doenca_respiratoria).
facto_entrada(insuficiencia_cardiaca).
facto_entrada(diabetes).
facto_entrada(tratamento_oncologico).
facto_entrada(dialise).

facto_entrada(temperatura(_)).
facto_entrada(dias_com_febre(_)).
facto_entrada(febre_nao_melhora_com_medicacao).

facto_entrada(tosse_tipo(_)).
facto_entrada(falta_de_ar_grau(_)).
facto_entrada(dor_toracica_grau(_)).
facto_entrada(dor_abdominal_grau(_)).

facto_entrada(vomitos).
facto_entrada(vomitos_persistentes).
facto_entrada(diarreia_grave).
facto_entrada(sinais_desidratacao).

facto_entrada(confusao_mental).
facto_entrada(desmaiou).
facto_entrada(inconsciente).
facto_entrada(convulsao).
facto_entrada(sonolencia_importante).

facto_entrada(dificuldade_fala).
facto_entrada(fraqueza_unilateral).
facto_entrada(inicio_subito).

facto_entrada(incapaz_falar_frases).
facto_entrada(cianose).
facto_entrada(pieira).
facto_entrada(estridor).
facto_entrada(respiracao_ruidosa).
facto_entrada(tiragem).

facto_entrada(hemorragia_grave).
facto_entrada(manchas_nao_desaparecem).
facto_entrada(encerramento_garganta).
facto_entrada(tumefacao_lingua).
facto_entrada(engasgamento).

facto_entrada(trauma).
facto_entrada(dor_intensa).
facto_entrada(suspeita_fratura).
facto_entrada(trauma_craniano).
facto_entrada(ferimento_profundo).

facto_entrada(queimadura_grave).
facto_entrada(queimadura_extensa).
facto_entrada(queimadura_face).

facto_entrada(intoxicacao).
facto_entrada(exposicao_fumos).
facto_entrada(exposicao_quimica).
facto_entrada(tonturas).

facto_entrada(ideacao_suicida).
facto_entrada(agitacao_grave).
facto_entrada(ansiedade_incapacitante).
facto_entrada(ansiedade_leve).
facto_entrada(agravamento_48h).

facto_entrada(cefaleia_persistente).
facto_entrada(cefaleia_ligeira).
facto_entrada(dor_urinar).
facto_entrada(manchas_pele).
facto_entrada(anosmia).
facto_entrada(alteracao_paladar).
facto_entrada(sintomas_leves).
facto_entrada(mialgias).
facto_entrada(fotofobia).
facto_entrada(rigidez_pescoco).


% LIMPEZA DOS FACTOS ATUAIS


limpar_factos :-
    retractall(idade_em_anos(_)),
    retractall(gravida),
    retractall(imunodeprimido),
    retractall(doenca_respiratoria),
    retractall(insuficiencia_cardiaca),
    retractall(diabetes),
    retractall(tratamento_oncologico),
    retractall(dialise),

    retractall(temperatura(_)),
    retractall(dias_com_febre(_)),
    retractall(febre_nao_melhora_com_medicacao),

    retractall(tosse_tipo(_)),
    retractall(falta_de_ar_grau(_)),
    retractall(dor_toracica_grau(_)),
    retractall(dor_abdominal_grau(_)),

    retractall(vomitos),
    retractall(vomitos_persistentes),
    retractall(diarreia_grave),
    retractall(sinais_desidratacao),

    retractall(confusao_mental),
    retractall(desmaiou),
    retractall(inconsciente),
    retractall(convulsao),
    retractall(sonolencia_importante),

    retractall(dificuldade_fala),
    retractall(fraqueza_unilateral),
    retractall(inicio_subito),

    retractall(incapaz_falar_frases),
    retractall(cianose),
    retractall(pieira),
    retractall(estridor),
    retractall(respiracao_ruidosa),
    retractall(tiragem),

    retractall(hemorragia_grave),
    retractall(manchas_nao_desaparecem),
    retractall(encerramento_garganta),
    retractall(tumefacao_lingua),
    retractall(engasgamento),

    retractall(trauma),
    retractall(dor_intensa),
    retractall(suspeita_fratura),
    retractall(trauma_craniano),
    retractall(ferimento_profundo),

    retractall(queimadura_grave),
    retractall(queimadura_extensa),
    retractall(queimadura_face),

    retractall(intoxicacao),
    retractall(exposicao_fumos),
    retractall(exposicao_quimica),
    retractall(tonturas),

    retractall(ideacao_suicida),
    retractall(agitacao_grave),
    retractall(ansiedade_incapacitante),
    retractall(ansiedade_leve),
    retractall(agravamento_48h),

    retractall(cefaleia_persistente),
    retractall(cefaleia_ligeira),
    retractall(dor_urinar),
    retractall(manchas_pele),
    retractall(anosmia),
    retractall(alteracao_paladar),
    retractall(sintomas_leves),
    retractall(mialgias),
    retractall(fotofobia),
    retractall(rigidez_pescoco).



inserir_facto(F) :-
    facto_entrada(F),
    assertz(F).



inserir_factos([]).
inserir_factos([H|T]) :-
    inserir_facto(H),
    inserir_factos(T).



carregar_caso(ID) :-
    caso(ID, ListaFactos, _),
    limpar_factos,
    inserir_factos(ListaFactos).


inferir_caso(ID, Recomendacao) :-
    carregar_caso(ID),
    recomendacao_final(Recomendacao).


mostrar_caso(ID) :-
    caso(ID, ListaFactos, Esperada),
    write('Caso: '), write(ID), nl,
    write('Factos de entrada: '), write(ListaFactos), nl,
    write('Recomendacao esperada: '), write(Esperada), nl.



validar_caso(ID) :-
    caso(ID, _, Esperada),
    inferir_caso(ID, Obtida),
    write('Caso '), write(ID),
    write(' | Esperada: '), write(Esperada),
    write(' | Obtida: '), write(Obtida),
    (Esperada = Obtida ->
        write(' | OK')
    ;
        write(' | ERRO')
    ),
    nl.



validar_todos :-
    forall(caso(ID, _, _), validar_caso(ID)).



numero_casos(N) :-
    findall(ID, caso(ID, _, _), Lista),
    length(Lista, N).

listar_casos :-
    forall(caso(ID, _, _),
           (write('Caso '), write(ID), nl)).