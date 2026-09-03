
import pandas as pd
import numpy as np
from sklearn.tree import DecisionTreeClassifier, export_text, plot_tree
from sklearn.model_selection import train_test_split
from sklearn.metrics import f1_score, accuracy_score, confusion_matrix
from sklearn.preprocessing import LabelEncoder
import matplotlib.pyplot as plt


# 1. Preparação
df = pd.read_csv("dataset_triagem.csv")
if 'id_caso' in df.columns: df = df.drop('id_caso', axis=1)

le_dict = {}
df_encoded = df.copy()
for col in df.columns:
    le = LabelEncoder()
    df_encoded[col] = le.fit_transform(df[col].astype(str))
    le_dict[col] = le

X = df_encoded.drop("Recomendacao", axis=1)
y = df_encoded["Recomendacao"]
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

# 2. Configurações pretendidas
profundidades_alvo = [5, 8, 12]
criterios = ['gini', 'entropy']
class_names_str = [str(c) for c in le_dict["Recomendacao"].classes_]

print(f"{'Critério':<10} | {'Profund.':<8} | {'Accuracy':<10} | {'F1-Macro':<10}")
print("-" * 50)

for crit in criterios:
    for prof in profundidades_alvo:
        clf = DecisionTreeClassifier(
            criterion=crit, 
            max_depth=prof, 
            class_weight="balanced", 
            random_state=42
        )
        clf.fit(X_train, y_train)
        y_pred = clf.predict(X_test)
        
        f1 = f1_score(y_test, y_pred, average='macro')
        acc = accuracy_score(y_test, y_pred)
        
        print(f"{crit:<10} | {prof:<8} | {acc:<10.2%} | {f1:<10.4f}")
        
        # --- GERAR ARTEFACTOS PARA ESTA COMBINAÇÃO ---
        print(f"\n>>> A GERAR DADOS PARA: {crit} - Profundidade {prof}")
        
        # Matriz de Confusão no Terminal
        print(f"MATRIZ DE CONFUSÃO ({crit} - P{prof}):")
        print(pd.crosstab(y_test, y_pred, rownames=['Real'], colnames=['Previsto']))
        
        # Regras no Terminal
        print(f"REGRAS ({crit} - P{prof}):")
        print(export_text(clf, feature_names=list(X.columns)))
        
        # Guardar Imagem específica
        plt.figure(figsize=(25,12))
        plot_tree(clf, feature_names=list(X.columns), class_names=class_names_str, filled=True, rounded=True)
        nome_imagem = f"arvore_{crit}_p{prof}.png"
        plt.savefig(nome_imagem)
        plt.close() # Fecha a imagem para não sobrecarregar a memória
        print(f"Imagem guardada como: {nome_imagem}")
        print("-" * 30)

print("\nProcesso concluído! Verifica os ficheiros .png na tua pasta.")

from sklearn.tree import export_text

# 1. Gerar as regras em formato de texto para a árvore de profundidade 8
regras_texto = export_text(clf, feature_names=list(X.columns))

# 2. Imprimir no terminal para poderes copiar para o Prolog
print(regras_texto)