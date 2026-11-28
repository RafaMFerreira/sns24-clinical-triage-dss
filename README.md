# Sistema Inteligente Integrado de Triagem SNS24

Sistema de Suporte à Decisão para triagem clínica, inspirado nos protocolos da
linha SNS24, desenvolvido no âmbito da unidade curricular de **Sistemas
Inteligentes de Apoio à Decisão** (Licenciatura em Ciência de Dados,
Universidade do Minho).

O projeto combina duas abordagens de Inteligência Artificial num único
sistema:

- **Projeto 1 — Sistema Especialista em Prolog** (IA simbólica): motor de
  inferência com regras de produção, regras aprendidas por árvores de
  decisão, cálculo de confiança e explicação da decisão.
- **Projeto 2 — Chatbot LLM + RAG** (IA generativa): agente conversacional
  local (Llama 3.2 via Ollama) com Retrieval-Augmented Generation sobre os
  protocolos SNS24, com filtros de coerência e de conversa social.

Ambos são acedidos através de uma interface única em Streamlit
(`app_sistema_integrado.py`), que também compara as duas abordagens.

## Estrutura do repositório

```
├── app_sistema_integrado.py   # Interface Streamlit (ponto de entrada)
├── P1_Prolog/                 # Base de conhecimento e motor de inferência (Prolog)
│   ├── baseconhecimento.pl
│   ├── basededados.pl         # 48 casos de teste
│   ├── inferencia.pl
│   ├── motor_triagem_interface.pl
│   ├── regrasaprendidas.pl    # Regras extraídas da árvore de decisão (Tarefa B)
│   └── validar_sistemas.pl
├── P2_LLM/                    # Chatbot RAG
│   ├── rag_sns24_final.py
│   └── sns24_kb.txt           # Base de conhecimento textual (protocolos SNS24)
├── ml/                        # Tarefa B — geração de dados e aprendizagem automática
│   ├── sintetizarcsv.py       # Gera dataset_triagem.csv (2000 casos sintéticos)
│   ├── arvoresteste.py
│   ├── avaliar_modelos.py     # Treina e compara Gini/Entropy x profundidade 5/8/12
│   ├── dataset_triagem.csv
│   ├── resultados_modelos.csv
│   ├── relatorio_modelo_escolhido.txt
│   └── artifacts/
│       ├── trees/             # Imagens das árvores treinadas
│       ├── confusion_matrices/
│       └── rules/             # Regras extraídas em texto (export_text)
├── data/                      # Logs de auditoria das interações
│   ├── historico_chatbot.csv
│   └── historico_triagens_p2.csv
└── docs/                      # Relatórios académicos (P1 e P2)
```

## Como correr

### 1. Requisitos

- Python 3.11 (recomendado — versões mais recentes tiveram problemas de
  compatibilidade com o LangChain)
- [SWI-Prolog](https://www.swi-prolog.org/) instalado e acessível como `swipl`
- [Ollama](https://ollama.com/) instalado e a correr localmente

```bash
python -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Modelos do Ollama (para o Projeto 2)

```bash
ollama pull llama3.2
ollama pull nomic-embed-text
```

### 3. Correr a aplicação

```bash
streamlit run app_sistema_integrado.py
```

A base vetorial (ChromaDB) é criada automaticamente em `P2_LLM/chroma_sns24/`
na primeira execução do modo Chatbot.

### 4. (Opcional) Regenerar o dataset e as árvores de decisão

```bash
cd ml
python sintetizarcsv.py      # gera dataset_triagem.csv
python avaliar_modelos.py    # treina os modelos e gera os artefactos em artifacts/
```

### 5. (Opcional) Validar o sistema Prolog

```bash
cd P1_Prolog
swipl -q -s validar_sistemas.pl -g validar_comparacao_todos -t halt
```

## Aviso

Este é um projeto académico e **não substitui avaliação médica
profissional**. Em caso de emergência real, ligar 112.

## Autores

João Duarte

[Mª Eduarda Ferreira](https://github.com/Eduarda-Ferreiraa)

[Rafael Ferreira](https://github.com/RafaMFerreira)

Simão Costa

Licenciatura em Ciência de Dados, Escola de Ciências, Universidade do Minho
