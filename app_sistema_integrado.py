#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import json
import subprocess
import tempfile
import sys
from pathlib import Path

import streamlit as st

# ============================================================
# CONFIGURAÇÃO DE PASTAS E IMPORTAÇÕES
# ============================================================

BASE_DIR = Path(__file__).resolve().parent
P1_DIR = BASE_DIR / "P1_Prolog"
P2_DIR = BASE_DIR / "P2_LLM"

PROLOG_RUNNER = P1_DIR / "motor_triagem_interface.pl"

if str(P2_DIR) not in sys.path:
    sys.path.insert(0, str(P2_DIR))

# Importação segura para evitar crashes totais da UI caso o RAG falhe
p2_disponivel = False
erro_importacao = None
try:
    from rag_sns24_final import inicializar_chatbot, gerar_resposta
    p2_disponivel = True
except Exception as e:
    erro_importacao = e

# ============================================================
# CONFIGURAÇÃO STREAMLIT
# ============================================================

st.set_page_config(
    page_title="Sistema Integrado SNS24",
    page_icon="🩺",
    layout="wide"
)

st.title("🩺 Sistema Inteligente Integrado de Triagem SNS24")
st.caption("Projeto 1 — Prolog | Projeto 2 — LLM + RAG")

# ============================================================
# AUXILIARES P1
# ============================================================

RECOMENDACOES = {
    "emergencia_112": {
        "titulo": "Ligar 112 agora",
        "descricao": "Os sinais indicam necessidade de ajuda urgente. O mais seguro é contactar imediatamente o 112.",
        "cor": "#b91c1c",
        "emoji": "🚨",
    },
    "urgencia_hospitalar": {
        "titulo": "Ir a uma urgência hospitalar",
        "descricao": "Há sinais que justificam observação rápida num serviço de urgência.",
        "cor": "#ea580c",
        "emoji": "🏥",
    },
    "consulta_medica": {
        "titulo": "Marcar observação médica",
        "descricao": "A situação não parece de emergência imediata, mas deve ser avaliada por um profissional de saúde.",
        "cor": "#2563eb",
        "emoji": "👨‍⚕️",
    },
    "autocuidado": {
        "titulo": "Cuidados em casa e vigilância",
        "descricao": "Neste cenário, pode começar por vigiar os sintomas e fazer medidas simples em casa.",
        "cor": "#15803d",
        "emoji": "🏠",
    },
    "sem_classificacao": {
        "titulo": "Informação insuficiente",
        "descricao": "Com as respostas dadas, o sistema não conseguiu classificar a situação com segurança.",
        "cor": "#6b7280",
        "emoji": "ℹ️",
    },
}

def bool_fact(cond: bool, fact: str):
    return [fact] if cond else []

def quoted_atom(text: str) -> str:
    return text.replace("\\", "/").replace("'", "\\'")

def run_prolog(facts: list[str]):
    with tempfile.NamedTemporaryFile("w", suffix=".pl", delete=False, encoding="utf-8") as f:
        for fact in facts:
            f.write(f"{fact}.\n")
        temp_path = quoted_atom(f.name)

    cmd = [
        "swipl",
        "-q",
        "-s",
        str(PROLOG_RUNNER),
        "-g",
        f"triagem_json('{temp_path}')",
        "-t",
        "halt",
    ]

    result = subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        cwd=str(P1_DIR)
    )

    if result.returncode != 0:
        raise RuntimeError(result.stderr.strip() or "Erro ao executar o Prolog.")

    return json.loads(result.stdout.strip())

# ============================================================
# AUXILIARES P2
# ============================================================

@st.cache_resource
def carregar_p2():
    if not p2_disponivel:
        raise RuntimeError(f"O módulo RAG falhou ao carregar. Detalhe: {erro_importacao}")
    return inicializar_chatbot()

# ============================================================
# MENU LATERAL
# ============================================================

modo = st.sidebar.radio(
    "Escolhe o modo de triagem:",
    [
        "Projeto 1 — Formulário Prolog",
        "Projeto 2 — Chatbot LLM + RAG",
        "Comparação dos Projetos",
    ],
)

st.sidebar.markdown("---")
st.sidebar.info("Este sistema é académico e não substitui avaliação médica real.")

# ============================================================
# PÁGINAS DE EXECUÇÃO
# ============================================================

if modo == "Projeto 1 — Formulário Prolog":
    st.header("🧠 Projeto 1 — Sistema Especialista em Prolog")

    with st.form("triagem_form_p1"):
        st.subheader("1) Sobre a pessoa")
        idade = st.number_input("Idade", min_value=0, max_value=120, value=25, step=1)

        vulnerabilidade = st.multiselect(
            "Alguma destas situações se aplica?",
            [
                "Gravidez",
                "Defesas do corpo muito baixas",
                "Doença respiratória importante",
                "Insuficiência cardíaca",
                "Diabetes",
                "Tratamento oncológico",
                "Diálise",
            ],
        )

        st.subheader("2) Sinais muito preocupantes")
        inconsciente = st.checkbox("A pessoa está inconsciente ou não responde?")
        hemorragia = st.checkbox("Há uma hemorragia forte que não pára?")
        convulsao = st.checkbox("Teve convulsões?")
        cianose = st.checkbox("Os lábios ou a pele estão azulados/arroxeados?")
        incapaz_falar = st.checkbox("Está com tanta falta de ar que não consegue falar frases completas?")
        confusao = st.checkbox("Está muito confuso(a), desorientado(a) ou sonolento(a)?")

        st.subheader("3) Respiração")
        falta_ar = st.select_slider(
            "Como está a respiração?",
            options=["nenhuma", "leve", "moderada", "grave"],
            value="nenhuma",
        )

        tosse = st.selectbox(
            "Como descreveria a tosse?",
            ["nenhuma", "ligeira", "persistente", "produtiva"],
        )

        pieira = st.checkbox("Há pieira/chiadeira no peito?")
        estridor = st.checkbox("Há barulho forte ao respirar?")
        tiragem = st.checkbox("As costelas ou o pescoço afundam ao respirar?")

        st.subheader("4) Febre e sinais de infeção")
        temperatura = st.number_input(
            "Temperatura corporal (°C)",
            min_value=34.0,
            max_value=43.0,
            value=36.8,
            step=0.1,
        )

        dias_febre = st.number_input(
            "Há quantos dias está com febre?",
            min_value=0,
            max_value=30,
            value=0,
            step=1,
        )

        febre_nao_cede = st.checkbox("A febre não melhora mesmo com medicação habitual?")
        manchas = st.checkbox("Tem manchas na pele que não desaparecem ao carregar?")
        fotofobia = st.checkbox("A luz incomoda muito?")
        rigidez = st.checkbox("Tem o pescoço muito preso/duro?")

        st.subheader("5) Dor e outros sintomas")
        dor_peito = st.select_slider(
            "Há dor no peito?",
            options=["nenhuma", "leve", "moderada", "intensa"],
            value="nenhuma",
        )

        suor_frio = st.checkbox("A dor no peito vem com suor frio?")

        dor_abdominal = st.select_slider(
            "Há dor na barriga?",
            options=["nenhuma", "ligeira", "moderada", "intensa"],
            value="nenhuma",
        )

        vomitos = st.checkbox("Tem vómitos?")
        vomitos_persistentes = st.checkbox("Os vómitos são persistentes?")
        sinais_desidratacao = st.checkbox("Há sinais de desidratação?")
        diarreia_grave = st.checkbox("Há diarreia intensa?")
        dor_urinar = st.checkbox("Tem dor ou ardor ao urinar?")
        cefaleia_persistente = st.checkbox("Tem dor de cabeça forte/persistente?")
        cefaleia_ligeira = st.checkbox("Tem dor de cabeça ligeira?")
        mialgias = st.checkbox("Tem dores no corpo?")
        anosmia = st.checkbox("Perdeu o olfato?")
        paladar = st.checkbox("Perdeu ou alterou o paladar?")
        sintomas_leves = st.checkbox("No geral, sente apenas sintomas leves?")

        st.subheader("6) Situações específicas")
        trauma = st.checkbox("Houve queda, pancada ou outro trauma recente?")
        suspeita_fratura = st.checkbox("Parece haver fratura?")
        queimadura_grave = st.checkbox("Há uma queimadura grave?")
        intoxicacao = st.checkbox("Pode ter havido intoxicação?")
        ideacao_suicida = st.checkbox("Há risco de autoagressão ou ideias suicidas?")
        agitacao_grave = st.checkbox("A pessoa está muito agitada ou fora de controlo?")
        ansiedade_incapacitante = st.checkbox("A ansiedade é incapacitante?")
        ansiedade_leve = st.checkbox("É uma situação de ansiedade ligeira?")

        submitted = st.form_submit_button("Ver encaminhamento")

    if submitted:
        facts = [
            f"idade_em_anos({int(idade)})",
            f"temperatura({temperatura})",
            f"dias_com_febre({int(dias_febre)})",
        ]

        mapping_multi = {
            "Gravidez": "gravida",
            "Defesas do corpo muito baixas": "imunodeprimido",
            "Doença respiratória importante": "doenca_respiratoria",
            "Insuficiência cardíaca": "insuficiencia_cardiaca",
            "Diabetes": "diabetes",
            "Tratamento oncológico": "tratamento_oncologico",
            "Diálise": "dialise",
        }

        for item in vulnerabilidade:
            facts.append(mapping_multi[item])

        facts += bool_fact(inconsciente, "inconsciente")
        facts += bool_fact(hemorragia, "hemorragia_grave")
        facts += bool_fact(convulsao, "convulsao")
        facts += bool_fact(cianose, "cianose")
        facts += bool_fact(incapaz_falar, "incapaz_falar_frases")
        facts += bool_fact(confusao, "confusao_mental")
        facts += bool_fact(pieira, "pieira")
        facts += bool_fact(estridor, "estridor")
        facts += bool_fact(tiragem, "tiragem")
        facts += bool_fact(febre_nao_cede, "febre_nao_melhora_com_medicacao")
        facts += bool_fact(manchas, "manchas_nao_desaparecem")
        facts += bool_fact(fotofobia, "fotofobia")
        facts += bool_fact(rigidez, "rigidez_pescoco")
        facts += bool_fact(suor_frio, "sudorese")
        facts += bool_fact(vomitos, "vomitos")
        facts += bool_fact(vomitos_persistentes, "vomitos_persistentes")
        facts += bool_fact(sinais_desidratacao, "sinais_desidratacao")
        facts += bool_fact(diarreia_grave, "diarreia_grave")
        facts += bool_fact(dor_urinar, "dor_urinar")
        facts += bool_fact(cefaleia_persistente, "cefaleia_persistente")
        facts += bool_fact(cefaleia_ligeira, "cefaleia_ligeira")
        facts += bool_fact(mialgias, "mialgias")
        facts += bool_fact(anosmia, "anosmia")
        facts += bool_fact(paladar, "alteracao_paladar")
        facts += bool_fact(sintomas_leves, "sintomas_leves")
        facts += bool_fact(trauma, "trauma")
        facts += bool_fact(suspeita_fratura, "suspeita_fratura")
        facts += bool_fact(queimadura_grave, "queimadura_grave")
        facts += bool_fact(intoxicacao, "intoxicacao")
        facts += bool_fact(ideacao_suicida, "ideacao_suicida")
        facts += bool_fact(agitacao_grave, "agitacao_grave")
        facts += bool_fact(ansiedade_incapacitante, "ansiedade_incapacitante")
        facts += bool_fact(ansiedade_leve, "ansiedade_leve")

        if tosse != "nenhuma":
            facts.append(f"tosse_tipo({tosse})")
        if falta_ar != "nenhuma":
            facts.append(f"falta_de_ar_grau({falta_ar})")
        if dor_peito != "nenhuma":
            facts.append(f"dor_toracica_grau({dor_peito})")
        if dor_abdominal != "nenhuma":
            facts.append(f"dor_abdominal_grau({dor_abdominal})")

        try:
            resultado = run_prolog(facts)

            chave = resultado.get("recomendacao", "sem_classificacao")
            meta = RECOMENDACOES.get(chave, RECOMENDACOES["sem_classificacao"])

            st.markdown("---")
            st.markdown(
                f"""
                <div style='background:{meta['cor']}15;border-left:8px solid {meta['cor']};padding:18px;border-radius:12px;'>
                    <h2 style='margin:0 0 8px 0;'>{meta['emoji']} {meta['titulo']}</h2>
                    <p style='margin:0;font-size:16px;'>{meta['descricao']}</p>
                </div>
                """,
                unsafe_allow_html=True,
            )

            confianca = float(resultado.get("confianca", 0.0))
            nivel = resultado.get("nivel_confianca", "desconhecida")

            st.subheader("Grau de confiança")
            st.progress(min(max(confianca, 0.0), 1.0))
            st.write(f"**Confiança estimada:** {confianca:.0%} ({nivel})")

            with st.expander("Detalhes técnicos da decisão"):
                st.write(f"**Fonte da decisão final:** `{resultado.get('fonte')}`")
                st.write(f"**Resultado regras manuais:** `{resultado.get('recomendacao_manual')}`")
                st.write(f"**Resultado regras aprendidas:** `{resultado.get('recomendacao_aprendida')}`")

            st.write("**Porque apareceu este resultado?**")
            explicacoes = resultado.get("explicacao", [])

            if explicacoes:
                for motivo in explicacoes:
                    st.write(f"- {motivo}")
            else:
                st.write("- Não foram encontrados critérios fortes suficientes.")

            with st.expander("Factos enviados ao motor Prolog"):
                st.code(".\n".join(facts) + ".", language="prolog")

        except Exception as e:
            st.error(f"Erro ao executar Projeto 1: {e}")

elif modo == "Projeto 2 — Chatbot LLM + RAG":
    st.header("🤖 Projeto 2 — Chatbot com LLM + RAG")

    if not p2_disponivel:
        st.error(f"Não foi possível inicializar as dependências do Projeto 2: {erro_importacao}")
        st.info("Verifica se instalou as bibliotecas atualizadas do langchain no seu ambiente.")
    else:
        try:
            chatbot = carregar_p2()

            sintomas = st.text_area(
                "Descreve os sintomas:",
                placeholder="Ex.: Tenho dor no peito intensa e suor frio",
                height=150,
            )

            exemplos = st.selectbox(
                "Ou escolhe um exemplo:",
                [
                    "",
                    "Tenho dor no peito intensa e suor frio",
                    "Tenho febre alta e rigidez da nuca",
                    "Tenho tosse seca ligeira e nariz entupido",
                    "Tenho falta de ar e não consigo falar frases completas",
                    "Tenho dor abdominal ligeira depois de comer",
                    "Olá, como estás?",
                ],
            )

            if exemplos and not sintomas:
                sintomas = exemplos

            if st.button("Analisar com Chatbot RAG", type="primary"):
                if not sintomas.strip():
                    st.warning("Escreve sintomas ou escolhe um exemplo.")
                else:
                    with st.spinner("A recuperar protocolos e gerar resposta..."):
                        resposta, docs = gerar_resposta(chatbot, sintomas.strip())

                    st.subheader("Resposta do Chatbot")
                    st.markdown(resposta)

                    st.subheader("Fontes recuperadas pelo RAG")

                    if docs:
                        for i, doc in enumerate(docs, start=1):
                            with st.expander(f"Chunk recuperado {i}"):
                                st.write(doc.page_content)
                    else:
                        st.info("Não foram recuperadas fontes (conversa social ou ausência de sintomas clínicos).")

        except Exception as e:
            st.error(f"Erro ao executar o pipeline do Projeto 2: {e}")
            st.info(
                "Confirma se o Ollama está ligado em segundo plano e com os modelos instalados:\n\n"
                "`ollama pull llama3.2`\n\n"
                "`ollama pull nomic-embed-text`"
            )

elif modo == "Comparação dos Projetos":
    st.header("📊 Comparação entre Projeto 1 e Projeto 2")

    st.markdown(
        """
        | Característica | Projeto 1 | Projeto 2 |
        |---|---|---|
        | Abordagem | IA simbólica | IA generativa |
        | Tecnologia | Prolog | LLM + RAG |
        | Entrada | Formulário estruturado | Texto livre |
        | Conhecimento | Regras de produção | Base textual SNS24 |
        | Inferência | Lógica simbólica | Retrieval + geração |
        | Explicabilidade | Regras e confiança | Chunks recuperados |
        | Principal vantagem | Controlo e previsibilidade | Linguagem natural |
        | Principal limitação | Menos flexível | Pode alucinar |
        """
    )

    st.success(
        "A integração dos dois projetos demonstra uma abordagem híbrida: "
        "o Projeto 1 fornece controlo simbólico e explicabilidade, enquanto "
        "o Projeto 2 acrescenta interação em linguagem natural com RAG."
    )