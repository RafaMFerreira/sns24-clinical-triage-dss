%BASE DE CONHECIMENTO
%entrada para o utilizador introduzir os dados
:- dynamic
    idade_em_anos/1,
    gravida/0,
    imunodeprimido/0,
    doenca_respiratoria/0,
    insuficiencia_cardiaca/0,
    diabetes/0,
    tratamento_oncologico/0,
    dialise/0,

    temperatura/1,
    dias_com_febre/1,
    febre_nao_melhora_com_medicacao/0,

    tosse_tipo/1,                  % ligeira, persistente, produtiva
    falta_de_ar_grau/1,            % nenhuma, leve, moderada, grave
    dor_toracica_grau/1,           % nenhuma, leve, moderada, intensa
    dor_abdominal_grau/1,          % nenhuma, ligeira, moderada, intensa

    vomitos/0,
    vomitos_persistentes/0,
    diarreia_grave/0,
    sinais_desidratacao/0,

    confusao_mental/0,
    desmaiou/0,
    inconsciente/0,
    convulsao/0,
    sonolencia_importante/0,

    dificuldade_fala/0,
    fraqueza_unilateral/0,
    inicio_subito/0,

    incapaz_falar_frases/0,
    cianose/0,
    pieira/0,
    estridor/0,
    respiracao_ruidosa/0,
    tiragem/0,

    hemorragia_grave/0,
    manchas_nao_desaparecem/0,
    encerramento_garganta/0,
    tumefacao_lingua/0,
    engasgamento/0,

    trauma/0,
    dor_intensa/0,
    suspeita_fratura/0,
    trauma_craniano/0,
    ferimento_profundo/0,

    queimadura_grave/0,
    queimadura_extensa/0,
    queimadura_face/0,

    intoxicacao/0,
    exposicao_fumos/0,
    exposicao_quimica/0,
    tonturas/0,

    ideacao_suicida/0,
    agitacao_grave/0,
    ansiedade_incapacitante/0,
    ansiedade_leve/0,
    agravamento_48h/0,

    cefaleia_persistente/0,
    cefaleia_ligeira/0,
    dor_urinar/0,
    manchas_pele/0,
    anosmia/0,
    alteracao_paladar/0,
    sintomas_leves/0,
    mialgias/0,
    fotofobia/0,
    rigidez_pescoco/0.

%interpretação clínica

idade_bebe :-
    idade_em_anos(Idade),
    Idade < 1.

idade_idoso :-
    idade_em_anos(Idade),
    Idade >= 65.

% temperatura/1
% - abaixo de 37.5 -> sem febre
% - 37.5 a 37.9 -> febre baixa
% - 38.0 a 38.9 -> febre alta
% - 39.0 ou mais -> febre muito alta

febre :-
    temperatura(T),
    T >= 38.0.

febre_baixa :-
    temperatura(T),
    T >= 37.5,
    T < 38.0.

febre_alta :-
    temperatura(T),
    T >= 38.0,
    T < 39.0.

febre_muito_alta :-
    temperatura(T),
    T >= 39.0.

duracao_mais_48h :-
    dias_com_febre(D),
    D >= 2.

duracao_menos_48h :-
    dias_com_febre(D),
    D < 2.

nao_cede_antipiretico :-
    febre_nao_melhora_com_medicacao.

dificuldade_respiratoria_moderada :-
    falta_de_ar_grau(moderada).

dificuldade_respiratoria_grave :-
    falta_de_ar_grau(grave).

% falta_de_ar_grau/1
% - nenhuma
% - leve
% - moderada
% - grave
%
% Esta resposta é depois convertida em sintomas internos
% usados pelo sistema de triagem.

falta_de_ar :-
    falta_de_ar_grau(leve).
falta_de_ar :-
    falta_de_ar_grau(moderada).
falta_de_ar :-
    falta_de_ar_grau(grave).

dor_toracica :-
    dor_toracica_grau(leve).
dor_toracica :-
    dor_toracica_grau(moderada).
dor_toracica :-
    dor_toracica_grau(intensa).

dor_toracica_intensa :-
    dor_toracica_grau(intensa).

dor_abdominal_ligeira :-
    dor_abdominal_grau(ligeira).

dor_abdominal_moderada :-
    dor_abdominal_grau(moderada).

dor_abdominal_intensa :-
    dor_abdominal_grau(intensa).

alteracao_consciencia :-
    confusao_mental.

sonolencia :-
    sonolencia_importante.

tosse_ligeira :-
    tosse_tipo(ligeira).

tosse_persistente :-
    tosse_tipo(persistente).

tosse_produtiva :-
    tosse_tipo(produtiva).

tosse :-
    tosse_tipo(ligeira).
tosse :-
    tosse_tipo(persistente).
tosse :-
    tosse_tipo(produtiva).


%regras auxiliares

sem_fatores_risco :-
    \+ utente_vulneravel.

sem_sinal_alarme :-
    \+ sinal_alarme.

sem_febre :-
    \+ febre,
    \+ febre_baixa,
    \+ febre_alta,
    \+ febre_muito_alta.

sem_falta_de_ar :-
    \+ falta_de_ar,
    \+ dificuldade_respiratoria_moderada,
    \+ dificuldade_respiratoria_grave.

sem_vomitos :-
    \+ vomitos,
    \+ vomitos_persistentes.

sem_suspeita_fratura :-
    \+ suspeita_fratura.

dificuldade_respiratoria :-
    dificuldade_respiratoria_moderada.
dificuldade_respiratoria :-
    dificuldade_respiratoria_grave.

not_grave :-
    \+ sinal_alarme,
    \+ sinais_desidratacao,
    \+ dor_abdominal_intensa.

%vulnerabilidade

utente_vulneravel :- idade_bebe.
utente_vulneravel :- idade_idoso.
utente_vulneravel :- gravida.
utente_vulneravel :- imunodeprimido.
utente_vulneravel :- doenca_respiratoria.
utente_vulneravel :- insuficiencia_cardiaca.
utente_vulneravel :- diabetes.
utente_vulneravel :- tratamento_oncologico.
utente_vulneravel :- dialise.

%sinais de alarme

sinal_alarme :- inconsciente.
sinal_alarme :- hemorragia_grave.
sinal_alarme :- dificuldade_respiratoria_grave.
sinal_alarme :- manchas_nao_desaparecem.
sinal_alarme :- sinais_desidratacao.
sinal_alarme :- encerramento_garganta.
sinal_alarme :- tumefacao_lingua.
sinal_alarme :- convulsao.
sinal_alarme :- fraqueza_unilateral, inicio_subito.
sinal_alarme :- dificuldade_fala, inicio_subito.
sinal_alarme :- incapaz_falar_frases.
sinal_alarme :- cianose.


% RISCO RESPIRATORIO

risco_respiratorio :- dificuldade_respiratoria_moderada.
risco_respiratorio :- dificuldade_respiratoria_grave.
risco_respiratorio :- pieira.
risco_respiratorio :- estridor.
risco_respiratorio :- respiracao_ruidosa.
risco_respiratorio :- tiragem.
risco_respiratorio :- incapaz_falar_frases.
risco_respiratorio :- cianose.
risco_respiratorio :- tosse_persistente, falta_de_ar.

% RISCO INFECCIOSO

risco_infeccioso :- febre_alta.
risco_infeccioso :- febre_muito_alta.
risco_infeccioso :- febre_alta, duracao_mais_48h.
risco_infeccioso :- febre_alta, nao_cede_antipiretico.
risco_infeccioso :- febre_alta, rigidez_pescoco.
risco_infeccioso :- febre_alta, fotofobia.
risco_infeccioso :- febre_alta, manchas_nao_desaparecem.
risco_infeccioso :- febre, idade_bebe.
risco_infeccioso :- vomitos_persistentes, sinais_desidratacao.
risco_infeccioso :- diarreia_grave, sinais_desidratacao.

% RISCO NEUROLOGICO

risco_neurologico :- convulsao.
risco_neurologico :- dificuldade_fala, inicio_subito.
risco_neurologico :- fraqueza_unilateral, inicio_subito.
risco_neurologico :- inconsciente.
risco_neurologico :- febre_alta, rigidez_pescoco.
risco_neurologico :- febre_alta, fotofobia.
risco_neurologico :- febre_alta, sonolencia.

% RISCO CARDIACO

risco_cardiaco :- dor_toracica_intensa, falta_de_ar.
risco_cardiaco :- dor_toracica_intensa, sudorese.
risco_cardiaco :- dor_toracica_intensa, nauseas.
risco_cardiaco :- dor_toracica_intensa, irradiacao_braco.
risco_cardiaco :- dor_toracica_intensa, irradiacao_mandibula.
risco_cardiaco :- dor_toracica, falta_de_ar.
risco_cardiaco :- dor_toracica, utente_vulneravel.