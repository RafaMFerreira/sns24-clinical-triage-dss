
% BASE DE DADOS


caso(1, [inconsciente], emergencia_112).

caso(2, [hemorragia_grave], emergencia_112).

caso(3, [temperatura(38.7), manchas_nao_desaparecem], emergencia_112).

caso(4, [fraqueza_unilateral, inicio_subito], emergencia_112).

caso(5, [dificuldade_fala, inicio_subito], emergencia_112).

caso(6, [dor_toracica_grau(intensa), falta_de_ar_grau(grave), sudorese], emergencia_112).

caso(7, [convulsao], emergencia_112).

caso(8, [cianose], emergencia_112).

caso(9, [falta_de_ar_grau(moderada)], urgencia_hospitalar).

caso(10, [pieira], urgencia_hospitalar).

caso(11, [estridor], urgencia_hospitalar).

caso(12, [tiragem], urgencia_hospitalar).

caso(13, [temperatura(38.2), idade_em_anos(0)], urgencia_hospitalar).

caso(14, [temperatura(39.4), dias_com_febre(1)], urgencia_hospitalar).

caso(15, [temperatura(38.6), dias_com_febre(3)], urgencia_hospitalar).

caso(16, [sinais_desidratacao], urgencia_hospitalar).

caso(17, [dor_abdominal_grau(intensa), vomitos_persistentes], urgencia_hospitalar).

caso(18, [trauma, suspeita_fratura], urgencia_hospitalar).

caso(19, [queimadura_grave], urgencia_hospitalar).

caso(20, [intoxicacao], urgencia_hospitalar).

caso(21, [ideacao_suicida], urgencia_hospitalar).

caso(22, [agitacao_grave], urgencia_hospitalar).

caso(23, [tosse_tipo(persistente)], consulta_medica).

caso(24, [tosse_tipo(produtiva)], consulta_medica).

caso(25, [dor_abdominal_grau(moderada)], consulta_medica).

caso(26, [cefaleia_persistente], consulta_medica).

caso(27, [dor_urinar], consulta_medica).

caso(28, [manchas_pele], consulta_medica).

caso(29, [anosmia], consulta_medica).

caso(30, [alteracao_paladar], consulta_medica).

caso(31, [ansiedade_incapacitante], consulta_medica).

caso(32, [temperatura(37.7), dias_com_febre(3)], consulta_medica).

caso(33, [trauma], consulta_medica).

caso(34, [tosse_tipo(ligeira)], autocuidado).

caso(35, [temperatura(37.8), dias_com_febre(1)], autocuidado).

caso(36, [cefaleia_ligeira], autocuidado).

caso(37, [sintomas_leves], autocuidado).

caso(38, [dor_abdominal_grau(ligeira)], autocuidado).

caso(39, [mialgias, temperatura(37.6), idade_em_anos(25)], autocuidado).

caso(40, [tosse_tipo(ligeira), temperatura(37.7), dias_com_febre(1)], autocuidado).

caso(41, [confusao_mental], urgencia_hospitalar).

caso(42, [ansiedade_leve], autocuidado).

caso(43, [temperatura(36.8), idade_em_anos(30)], sem_classificacao).

caso(44, [temperatura(38.4), fotofobia], consulta_medica).

caso(45, [doenca_respiratoria, falta_de_ar_grau(leve)], urgencia_hospitalar).

caso(46, [idade_em_anos(70)], sem_classificacao).

caso(47, [gravida], sem_classificacao).

caso(48, [temperatura(37.2), tosse_tipo(ligeira)], autocuidado).