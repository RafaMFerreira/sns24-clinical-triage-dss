import pandas as pd
import random
import os

N = 2000

def sim_nao(p_sim):
    return random.choices(["Sim", "Não"], weights=[p_sim, 1 - p_sim])[0]

def classificar_triagem(caso):
    # 1) Emergência 112
    if (
        caso["A pessoa está inconsciente ou não responde?"] == "Sim"
        or caso["Há uma hemorragia forte que não pára?"] == "Sim"
        or caso["Teve convulsões?"] == "Sim"
        or caso["Os lábios ou a pele estão azulados/arroxeados?"] == "Sim"
        or caso["Está com tanta falta de ar que não consegue falar frases completas?"] == "Sim"
        or caso["Como está a respiração?"] == "grave"
        or caso["Tem manchas na pele que não desaparecem ao carregar?"] == "Sim"
    ):
        return "emergencia_112"

    # 2) Urgência hospitalar
    elif (
        caso["Como está a respiração?"] == "moderada"
        or caso["Há pieira/chiadeira no peito?"] == "Sim"
        or caso["Há barulho forte ao respirar?"] == "Sim"
        or caso["As costelas ou o pescoço afundam ao respirar?"] == "Sim"
        or caso["Temperatura corporal (°C)"] >= 39.0
        or caso["Há sinais de desidratação (boca muito seca, tonturas, urina muito reduzida)?"] == "Sim"
        or caso["Há diarreia intensa?"] == "Sim"
        or caso["Há dor na barriga?"] == "intensa"
        or caso["Parece haver fratura?"] == "Sim"
        or caso["Há uma queimadura grave?"] == "Sim"
        or caso["Pode ter havido intoxicação?"] == "Sim"
        or caso["Há risco de autoagressão ou ideias suicidas?"] == "Sim"
        or caso["A pessoa está muito agitada ou fora de controlo?"] == "Sim"
    ):
        return "urgencia_hospitalar"

    # 3) Consulta médica
    elif (
        caso["Como descreveria a tosse?"] in ["persistente", "produtiva"]
        or caso["Há dor na barriga?"] == "moderada"
        or caso["Tem dor de cabeça forte/persistente?"] == "Sim"
        or caso["Tem dor ou ardor ao urinar?"] == "Sim"
        or caso["Perdeu o olfato?"] == "Sim"
        or caso["Perdeu ou alterou o paladar?"] == "Sim"
        or caso["A ansiedade é tão forte que impede a pessoa de funcionar normalmente?"] == "Sim"
        or caso["Houve queda, pancada ou outro trauma recente?"] == "Sim"
        or (
            caso["Temperatura corporal (°C)"] >= 37.5
            and caso["Temperatura corporal (°C)"] < 38.0
            and caso["Há quantos dias está com febre?"] >= 2
        )
    ):
        return "consulta_medica"

    # 4) Autocuidado
    else:
        return "autocuidado"


vulnerabilidades = [
    "Nenhuma", "Gravidez", "Defesas do corpo muito baixas", 
    "Doença respiratória importante", "Insuficiência cardíaca", 
    "Diabetes", "Tratamento oncológico", "Diálise"
]

dados = []

for i in range(1, N + 1):
    # Ajuste de Pesos: Tornar os sintomas graves RAREFAITOS
    caso = {
        "id_caso": i,
        "Idade": random.randint(0, 100),
        "Alguma destas situações se aplica?": random.choices(vulnerabilidades, weights=[0.85, 0.02, 0.02, 0.03, 0.02, 0.03, 0.005, 0.005])[0],

        # Sintomas Críticos (Baixíssima probabilidade para não dominar o dataset)
        "A pessoa está inconsciente ou não responde?": sim_nao(0.005),
        "Há uma hemorragia forte que não pára?": sim_nao(0.005),
        "Teve convulsões?": sim_nao(0.005),
        "Os lábios ou a pele estão azulados/arroxeados?": sim_nao(0.005),
        "Está com tanta falta de ar que não consegue falar frases completas?": sim_nao(0.01),
        "Está muito confuso(a), desorientado(a) ou sonolento(a)?": sim_nao(0.02),

        # Respiração e Tosse (Mais leve)
        "Como está a respiração?": random.choices(["nenhuma", "leve", "moderada", "grave"], weights=[0.88, 0.08, 0.03, 0.01])[0],
        "Como descreveria a tosse?": random.choices(["nenhuma", "ligeira", "persistente", "produtiva"], weights=[0.70, 0.20, 0.07, 0.03])[0],
        
        "Há pieira/chiadeira no peito?": sim_nao(0.03),
        "Há barulho forte ao respirar?": sim_nao(0.01),
        "As costelas ou o pescoço afundam ao respirar?": sim_nao(0.01),

        # Temperatura (Distribuição normal em torno de 36.6)
        "Temperatura corporal (°C)": round(random.gauss(36.8, 0.8), 1), # gauss cria distribuição normal
        "Há quantos dias está com febre?": random.choices([0, 1, 2, 3, 5, 10], weights=[0.70, 0.15, 0.08, 0.04, 0.02, 0.01])[0],
        "A febre não melhora mesmo com medicação habitual?": sim_nao(0.05),
        "Tem manchas na pele que não desaparecem ao carregar?": sim_nao(0.005),
        "A luz incomoda muito?": sim_nao(0.02),
        "Tem o pescoço muito preso/duro?": sim_nao(0.01),

        "Há dor no peito?": random.choices(["nenhuma", "leve", "moderada", "intensa"], weights=[0.90, 0.06, 0.03, 0.01])[0],
        "A dor no peito vem com suor frio?": sim_nao(0.01),

        "Há dor na barriga?": random.choices(["nenhuma", "ligeira", "moderada", "intensa"], weights=[0.85, 0.10, 0.04, 0.01])[0],
        "Tem vómitos?": sim_nao(0.05),
        "Os vómitos são persistentes?": sim_nao(0.02),
        "Há sinais de desidratação (boca muito seca, tonturas, urina muito reduzida)?": sim_nao(0.02),
        "Há diarreia intensa?": sim_nao(0.02),
        "Tem dor ou ardor ao urinar?": sim_nao(0.05),
        "Tem dor de cabeça forte/persistente?": sim_nao(0.04),
        "Tem dor de cabeça ligeira?": sim_nao(0.15),
        "Tem dores no corpo?": sim_nao(0.10),
        "Perdeu o olfato?": sim_nao(0.02),
        "Perdeu ou alterou o paladar?": sim_nao(0.02),
        "No geral, sente apenas sintomas leves?": sim_nao(0.40),

        "Houve queda, pancada ou outro trauma recente?": sim_nao(0.05),
        "Parece haver fratura?": sim_nao(0.01),
        "Há uma queimadura grave?": sim_nao(0.005),
        "Pode ter havido intoxicação?": sim_nao(0.005),
        "Há risco de autoagressão ou ideias suicidas?": sim_nao(0.005),
        "A pessoa está muito agitada ou fora de controlo?": sim_nao(0.01),
        "A ansiedade é tão forte que impede a pessoa de funcionar normalmente?": sim_nao(0.02),
        "É uma situação de ansiedade ligeira?": sim_nao(0.10),
    }

    # Garante que a temperatura não sai de valores biológicos absurdos
    caso["Temperatura corporal (°C)"] = max(35.0, min(42.0, caso["Temperatura corporal (°C)"]))
    
    caso["Recomendacao"] = classificar_triagem(caso)
    dados.append(caso)

df = pd.DataFrame(dados)
df.to_csv("dataset_triagem.csv", index=False, encoding="utf-8-sig")

print("CSV criado com sucesso!")
print(df["Recomendacao"].value_counts())