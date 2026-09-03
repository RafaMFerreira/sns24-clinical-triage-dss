import pandas as pd
from pathlib import Path
from sklearn.tree import DecisionTreeClassifier, export_text, plot_tree
from sklearn.model_selection import train_test_split
from sklearn.metrics import f1_score, accuracy_score, confusion_matrix, classification_report
from sklearn.preprocessing import LabelEncoder
import matplotlib.pyplot as plt

BASE_DIR = Path(__file__).resolve().parent
DATASET = BASE_DIR / "dataset_triagem.csv"
RESULTADOS = BASE_DIR / "resultados_modelos.csv"
RELATORIO = BASE_DIR / "relatorio_modelo_escolhido.txt"

if not DATASET.exists():
    raise FileNotFoundError(
        "Não encontrei dataset_triagem.csv. "
        "Executa primeiro o ficheiro sintetizarcsv.py."
    )

df = pd.read_csv(DATASET)
if "id_caso" in df.columns:
    df = df.drop("id_caso", axis=1)

le_dict = {}
df_encoded = df.copy()

for col in df.columns:
    le = LabelEncoder()
    df_encoded[col] = le.fit_transform(df[col].astype(str))
    le_dict[col] = le

X = df_encoded.drop("Recomendacao", axis=1)
y = df_encoded["Recomendacao"]

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)

profundidades = [5, 8, 12]
criterios = ["gini", "entropy"]
class_names = list(le_dict["Recomendacao"].classes_)

resultados = []
melhor_modelo = None
melhor_score = -1

for criterio in criterios:
    for profundidade in profundidades:
        clf = DecisionTreeClassifier(
            criterion=criterio,
            max_depth=profundidade,
            class_weight="balanced",
            random_state=42
        )
        clf.fit(X_train, y_train)
        y_pred = clf.predict(X_test)

        acc = accuracy_score(y_test, y_pred)
        f1 = f1_score(y_test, y_pred, average="macro")

        resultados.append({
            "criterio": criterio,
            "profundidade": profundidade,
            "accuracy": round(acc, 4),
            "f1_macro": round(f1, 4),
            "n_folhas": clf.get_n_leaves(),
            "profundidade_real": clf.get_depth()
        })

        # Guarda matriz de confusão
        matriz = pd.DataFrame(
            confusion_matrix(y_test, y_pred),
            index=[f"real_{c}" for c in class_names],
            columns=[f"previsto_{c}" for c in class_names]
        )
        matriz.to_csv(BASE_DIR / f"matriz_confusao_{criterio}_p{profundidade}.csv", encoding="utf-8-sig")

        # Guarda árvore
        plt.figure(figsize=(25, 12))
        plot_tree(
            clf,
            feature_names=list(X.columns),
            class_names=class_names,
            filled=True,
            rounded=True
        )
        plt.savefig(BASE_DIR / f"arvore_{criterio}_p{profundidade}.png", bbox_inches="tight")
        plt.close()

        # Guarda regras em texto
        regras = export_text(clf, feature_names=list(X.columns))
        (BASE_DIR / f"regras_{criterio}_p{profundidade}.txt").write_text(regras, encoding="utf-8")

        if f1 > melhor_score:
            melhor_score = f1
            melhor_modelo = (criterio, profundidade, clf, y_pred)

df_resultados = pd.DataFrame(resultados).sort_values(
    by=["f1_macro", "accuracy"], ascending=False
)
df_resultados.to_csv(RESULTADOS, index=False, encoding="utf-8-sig")

criterio, profundidade, clf, y_pred = melhor_modelo
relatorio = []
relatorio.append("MODELO ESCOLHIDO")
relatorio.append("=" * 60)
relatorio.append(f"Critério: {criterio}")
relatorio.append(f"Profundidade máxima: {profundidade}")
relatorio.append(f"F1-macro: {melhor_score:.4f}")
relatorio.append("")
relatorio.append("CLASSIFICATION REPORT")
relatorio.append("=" * 60)
relatorio.append(classification_report(y_test, y_pred, target_names=class_names))
relatorio.append("")
relatorio.append("REGRAS EXTRAÍDAS")
relatorio.append("=" * 60)
relatorio.append(export_text(clf, feature_names=list(X.columns)))

RELATORIO.write_text("\n".join(relatorio), encoding="utf-8")

print("Avaliação concluída.")
print(f"Resultados guardados em: {RESULTADOS}")
print(f"Relatório do melhor modelo guardado em: {RELATORIO}")
print(df_resultados)
