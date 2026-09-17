== Auxiliary _scripts_ and _notebooks_ (Appendix IV) <elementos-auxiliares>

This appendix shows the code of all the auxiliary _scripts_ and _notebooks_ used to facilitate the execution and comparison-of-results tasks.

=== Notebook automation _script_ <autom-notebooks>

#show raw.where(block: true): set text(size: 7.5pt)

```python
"""
Runs several notebooks from start to finish (all the .ipynb files in a folder, or the
ones you specify) and records whether each one finished successfully or failed.

What it does for each notebook:
  1. Executes all cells in order (jupyter nbconvert --execute --inplace), with no
     time limit per cell.
  2. Saves the result over the notebook itself (with the tables/charts already
     generated inside).
  3. If a notebook fails (a cell raises an exception), it does not interrupt the rest:
     it continues with the next one and notes it in the final summary (output/report/resumen_ejecucion.txt).
  4. If it finished successfully, it automatically commits the notebook with git.
     Use --no-git to disable this.

Usage:
    python ejecutar_pruebas.py
        -> runs ALL the .ipynb files in the current directory (does not search subfolders)

    python ejecutar_pruebas.py --recursive
        -> runs ALL the .ipynb files in the current directory and its subfolders

    python ejecutar_pruebas.py prueba4_ensamblado_corregido.ipynb prueba5_ensamblado_stacking.ipynb
        -> runs only the notebooks you pass in (ignores --pattern/--recursive)

    python ejecutar_pruebas.py --pattern "prueba*.ipynb"
        -> reverts to the previous behavior: only the ones starting with "prueba"

Requirements: jupyter and nbconvert installed (pip install jupyter nbconvert ipykernel),
and the Python kernel used by the notebooks available (the one seen in
"kernelspec" -> "name" inside the .ipynb; "python3" by default).

WARNING: since it runs in-place, the original notebook is overwritten with the results
of the run. If you want to keep the unexecuted original, make a copy first.
"""

import argparse
import subprocess
import sys
import time
from pathlib import Path

def buscar_notebooks(directorio: Path, pattern: str, recursive: bool) -> list:
    """Searches for notebooks matching the pattern."""
    buscador = directorio.rglob(pattern) if recursive else directorio.glob(pattern)
    return sorted(buscador)


def ejecutar_notebook(nb_path: Path) -> dict:
    """Runs a notebook from start to finish, overwriting it with the result,
    and returns a summary. No timeout is applied: each cell can take as long as
    it needs."""
    inicio = time.time()
    cmd = [
        sys.executable, "-m", "jupyter", "nbconvert",
        "--to", "notebook",
        "--execute",
        "--inplace",
        "--ExecutePreprocessor.timeout=-1",
        str(nb_path),
    ]
    resultado = subprocess.run(cmd, capture_output=True, text=True)
    duracion = time.time() - inicio

    ok = resultado.returncode == 0

    return {
        "notebook": nb_path.name,
        "ok": ok,
        "duracion_s": round(duracion, 1),
        "error": None if ok else _extraer_error(resultado.stderr),
    }

def _extraer_error(stderr: str) -> str:
    """Keeps the last lines of stderr, which usually contain the useful traceback
    (the beginning of nbconvert's output is usually just progress, not the error)."""
    lineas = [l for l in stderr.strip().split("\n") if l.strip()]
    return "\n".join(lineas[-15:]) if lineas else "Unknown error (nbconvert produced no stderr)."

def git_commit(paths: list, mensaje: str) -> bool:
    """Runs 'git add' on the given paths and a commit with the given message.
    Returns True if the commit was created, False if it failed or there was nothing to commit
    (for example, if the notebook was already identical to the last commit)."""
    paths_str = [str(p) for p in paths if p is not None]
    if not paths_str:
        return False

    add = subprocess.run(["git", "add", *paths_str], capture_output=True, text=True)
    if add.returncode != 0:
        print(f"      [git] 'git add' failed: {add.stderr.strip()}")
        return False

    commit = subprocess.run(
        ["git", "commit", "-m", mensaje], capture_output=True, text=True
    )
    if commit.returncode != 0:
        # Usually because there is nothing to commit; not a serious error.
        if "nothing to commit" in commit.stdout.lower():
            return False
        print(f"      [git] 'git commit' failed: {commit.stdout.strip()} {commit.stderr.strip()}")
        return False

    return True

def main():
    parser = argparse.ArgumentParser(
        description="Runs Jupyter notebooks from start to finish, one after another."
    )
    parser.add_argument(
        "notebooks", nargs="*",
        help="Notebooks to run. If none is specified, they are searched via --pattern.",
    )
    parser.add_argument(
        "--pattern", default="*.ipynb",
        help="Pattern to search for notebooks if none are passed explicitly (default: *.ipynb, i.e. all of them)",
    )
    parser.add_argument(
        "--recursive", action="store_true",
        help="Also search in subfolders (by default only looks in the current directory)",
    )
    parser.add_argument(
        "--no-git", action="store_true",
        help="Do not automatically commit after each notebook (by default it DOES commit)",
    )
    args = parser.parse_args()

    if args.notebooks:
        notebooks = [Path(n) for n in args.notebooks]
        notebooks_existentes = [nb for nb in notebooks if nb.exists()]
        notebooks_faltantes = [nb for nb in notebooks if not nb.exists()]
        for nb in notebooks_faltantes:
            print(f"[WARNING] Does not exist: {nb} (skipped)")
    else:
        notebooks_existentes = buscar_notebooks(Path("."), args.pattern, args.recursive)

    if not notebooks_existentes:
        print(f"No notebook found (pattern: {args.pattern}, recursive={args.recursive}). "
              f"Nothing to run.")
        sys.exit(1)

    print(f"Running {len(notebooks_existentes)} notebook(s) in-place, with no timeout...\n")

    resultados = []
    for nb_path in notebooks_existentes:
        print(f"-> {nb_path.name} ...", end=" ", flush=True)
        r = ejecutar_notebook(nb_path)
        resultados.append(r)
        if r["ok"]:
            print(f"OK ({r['duracion_s']}s)")
            if not args.no_git:
                mensaje = f"[executor.py] Executed {nb_path.name} without issues. Elapsed time ({r['duracion_s']}s...)"
                if git_commit([nb_path], mensaje):
                    print(f"      [git] commit: {mensaje}")
                else:
                    print("      [git] nothing to commit")
        else:
            print(f"FAILED ({r['duracion_s']}s)")

    print("\n" + "=" * 70)
    print("SUMMARY")
    print("=" * 70)
    for r in resultados:
        estado = "OK   " if r["ok"] else "FAILED"
        print(f"{estado} | {r['notebook']:45s} | {r['duracion_s']:6.1f}s")
        if not r["ok"]:
            print("      " + r["error"].replace("\n", "\n      "))

    resumen_dir = Path("output") / "report"
    resumen_dir.mkdir(parents=True, exist_ok=True)
    resumen_path = resumen_dir / "resumen_ejecucion.txt"
    with open(resumen_path, "w", encoding="utf-8") as f:
        for r in resultados:
            estado = "OK" if r["ok"] else "FAILED"
            f.write(f"{estado} | {r['notebook']} | {r['duracion_s']}s\n")
            if not r["ok"]:
                f.write(r["error"] + "\n")
            f.write("-" * 70 + "\n")
    print(f"\nSummary saved to {resumen_path}")

    n_fallos = sum(1 for r in resultados if not r["ok"])
    if n_fallos:
        print(f"\n{n_fallos} of {len(resultados)} notebook(s) failed.")
    sys.exit(1 if n_fallos else 0)

if __name__ == "__main__":
    main()

```

The main objective of this _script_ is to automate the execution of all the _notebooks_ (or the ones specified) located within the same branch, thereby avoiding having to run them one by one.

#colbreak()

The _script_ also has the following capabilities:
+ Ability to make local _commits_ upon successfully finishing the execution of each _notebook_.
+ At the end of each _notebook_'s execution, generates a text file showing whether any error occurred in any of the _notebooks_.
+ In case an error occurs in one of the _notebooks_, it is logged to be added to the final report (text file) and continues with the next _notebook_, that is, the execution of the _notebooks_ does not stop if one of the _notebooks_ being run returns an error.
+ If there is a _notebook_ that does not exist within the branch it is running on, the _script_ skips it and runs the ones that were specified and found.

=== General automation _script_ <autom-general>

```bash
echo "AUTOMATED WORK STARTED DO NOT TOUCH"

# O nombre de la carpeta/repositorio (se ejecuta desde la carpeta anterior al repositorio)
cd TFG-SOB4ES

# Creamos un array con las ramas, aquí se ponen las ramas que se quieren ejecutar
ramas = ("model-prep" "model-prep-var" "model-prep-var-1" "model-prep-var-2" "model-prep-var-3" "model-prep-var-1-2" "model-prep-var-1-3" "model-prep-var-2-3" "model-prep-var-1-2-3" "model-prep-rs" "model-prep-rs-1" "model-prep-rs-group" "model-prep-rs-group-1" "model-prep-mixin" "model-prep-mixin-1")

# Recorrer el array
for rama in "${ramas[@]}"; do
    echo "In branch $rama ..."
    git stash
    git fetch
    git pull

    # Se ponen los nombres de los notebooks a ejecutar
    python executor.py reg_model.ipynb rf_model.ipynb #... y así sucesivamente
    
    # cuando se terminan de ejecutar los notebooks se les hace el commit y se suben a remoto
    git add *
    git commit -m "[exec.sh] Executed all models from $rama ..."
    # Esto solo funciona si se ejecuta dentro de una IDE con las credenciales de GitHub cargadas
    git push
done

git switch model-prep # o la rama en la que se quiera dejar post ejecución

echo "Trabajo terminado..."
```

This _script_ allows the automation of running all the _notebooks_, or the specified _notebooks_, across different branches.

The _script_ has the following capabilities:
+ Ability to make local _commits_ and push them to remote once a full branch's execution completes. This only works if run inside an IDE with the GitHub _plugin_ installed; otherwise, pushing to remote will be impossible.
+ Ability to switch between branches of the same repository and update them if there are prior remote _commits_.

#rect[
  *Note:* If conflicts arise from pulling remote _commits_, the _script_ will not be able to do anything about it.\ The _script_ does not have the ability to resolve conflicts or perform _merges_ on the remote branches, since this is a task that should be carried out by a human, not a _script_.
]

=== Model comparison _notebooks_ <model-comp>

==== Regression comparator <reg-comp>

===== Fundamentals and configuration

This is the central _notebook_ of the #link(<capa-evaluacion>)[*Model evaluation layer*] from the numerical point of view. 

It loads the `.pkl` files of the eight already-trained models and produces, in addition to the `R²/RMSE/MAE` comparison already seen in #link(<modelos-empleados>)[*Appendix II*], a composite _score_ that combines regression performance with a discretization of the predictions into three ordinal levels.

===== Methodology

For each of the 21 _targets_, the 33rd and 66th percentile thresholds are calculated over the union of `train.csv + eval.csv`, and both the prediction and the real value are discretized into three levels (Low/Medium/High). Based on this discretization, _precision_, _recall_, and _f1-score_ are calculated for each model. Each model's composite _score_ is defined as:

$ "Score" = frac(max(0, R^2) + "Precision" + "Recall" + "Macro" "F1", 4) $

$R^2$ is clipped to 0 if it is negative (max(0, R²)) to prevent the worst-fitting _targets_ from distorting the 0-1 scale shared with the rest of the metrics, all of which are already bounded between 0 and 1 by construction.

===== Results

#ref(<tab-36>) shows the per-model results obtained after running the regression comparator. These results can be seen more graphically in #ref(<fig-18>).

#figure(
    align(center)[
        #table( 
            columns: (auto, auto, auto, auto, auto, auto, auto), 
            align: (center, center, center, center, center, center, center), 
            fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
            table.header([*Rank*], [*Model*], [*Composite _score_*], [*R²*], [*Precision*], [*_Recall_*], [*F1*]), 
                [*1*], [*Multi-output XGBoost*],  [0.3549], [0.0835],  [0.4664], [0.4598], [0.4101], 
                [*2*], [*RegressorChain*],       [0.3263], [0.0809],  [0.4433], [0.4246], [0.3564], 
                [*3*], [*MLP Custom*],           [0.3248], [-0.1316], [0.4911], [0.4292], [0.3789], 
                [*4*], [*RF Individual*],        [0.3169], [0.0904],  [0.4125], [0.4203], [0.3443], 
                [*5*], [*XGBoost*],              [0.3044], [0.0670],  [0.3894], [0.4198], [0.3413], 
                [*6*], [*MLP multi-output*],      [0.3017], [-0.0380], [0.4213], [0.4253], [0.3603], 
                [*7*], [*RF multi-output*],       [0.2968], [0.0964],  [0.3834], [0.4073], [0.3002], 
                [*8*], [*Ridge*],                [0.2706], [-0.0164], [0.3839], [0.3952], [0.3034], )
    ],
    caption: [Final ranking of the regression model comparator.],
    kind: table
)<tab-36>

#figure(
    align(center)[
        #image("../media/box-plot-1.png", height: 27.5%)
    ],
    caption: [Graphical results of the regression model comparator.],
    kind: image
)<fig-18>

#let file = "../media/anexos/comparador_modelos.pdf"
#let total_pages = 14 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

==== Classification comparator <clas-comp>

===== Fundamentals and configuration

Complements the previous _notebook_ from a purely ordinal point of view: instead of a composite _score_ that mixes regression and classification, here the standard classification metrics described in the #link(<capa-evaluacion>)[*Model evaluation layer*] and explained in #link(<metricas-clasificacion>)[*Classification metrics*] (_Accuracy_, Cohen's Kappa, and macro-F1) are reported directly on the same three-level discretization (Low/Medium/High) used by `comparador_modelos`.

===== Methodology

Identical tercile discretization (33rd/66th percentiles over train+eval) as in `comparador_modelos`, but here the metrics are calculated and reported independently, without combining them into a single _score_, and are also broken down for each of the 21 _targets_ (not just at the global level), which allows identifying in which specific taxonomic groups each model stands out or falls short.

===== Results

#ref(<tab-37>) shows the results obtained after running the classification comparator.

#figure(
    align(center)[
        #table( 
            columns: (auto, auto, auto, auto, auto, auto), 
            align: (center, center, center, center, center, center), 
            fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
            table.header([*Rank (by R²)*], [*Model*], [*R²*], [*_Accuracy_*], [*Kappa*], [*F1*]), 
                [*1*], [*RF Multi-output*],      [0.0964],  [0.3824], [0.1331], [0.3002], 
                [*2*], [*RF Individual*],       [0.0904],  [0.3971], [0.1644], [0.3443], 
                [*3*], [*XGBoost Multi-output*], [0.0835],  [0.4403], [0.2341], [0.4101], 
                [*4*], [*RegressorChain*],      [0.0809],  [0.4022], [0.1827], [0.3564], 
                [*5*], [*XGBoost Individual*],  [0.0670],  [0.3978], [0.1576], [0.3413], 
                [*6*], [*Ridge*],               [-0.0164], [0.3744], [0.1124], [0.3034], 
                [*7*], [*MLP Standard*],        [-0.0380], [0.4037], [0.1726], [0.3603], 
                [*8*], [*MLP Custom*],          [-0.1316], [0.4103], [0.1864], [0.3789] 
        )
    ],
    caption: [Final ranking of the classification model comparator.],
    kind: table
)<tab-37>

The _notebook_ itself explicitly summarizes the result: 
- *Best model by R²:* RF Multi-output. 
- *Best model by Kappa:* Multi-output XGBoost.
- *Best model by macro-F1:* Multi-output XGBoost. 

Multi-output XGBoost does not have the best mean R², but it does have the best Kappa (0.234, the only one above 0.2, the rest range between 0.11 and 0.19, a "slight" level of agreement according to the usual Kappa interpretation scale) and the best macro-F1 by a notable margin over the rest (0.410 versus 0.36 for the second best).

#colbreak()

Regarding the breakdown by _target_, it stands out that, even for the most problematic _target_ of the entire thesis (`coll_species_richness_z`, with negative R² across all eight models), several models achieve a small positive Kappa, which indicates that, although no model predicts the exact continuous value of this _target_ well, some do manage to distinguish, with above-chance agreement, between its Low/Medium/High levels.

#ref(<fig-19>) shows the confusion matrices of the trained models, allowing us to see at a glance that the multi-output XGBoost model performs best on classification problems.

#figure(
    align(center)[
        #image("../media/box-conf-1.png")
    ],
    caption: [Confusion matrices.],
    kind: image
)<fig-19>

#let file = "../media/anexos/comparador_clasificacion.pdf"
#let total_pages = 10 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

==== Comparator between branches <branch-comp>

==== Fundamentals and configuration

Unlike the rest of the _notebooks_ in this appendix, `extractor_resultados` is not an analysis in itself but a reusable tool that automates the extraction of metrics (`R²`, `RMSE`, `MAE`, `random_state`, `number of active variables`) directly from the content of the _notebooks_ as they are stored on a specific git branch, with no need to check out that branch nor rerun any _notebook_. It relies on git show <branch>:<file> to read the JSON of each `.ipynb` in isolation.

==== Methodology

Given a `GIT_REPO_PATH` and a list of branches to compare (`BRANCHES` for the variable elimination test, `BRANCHES_BARRIDO` for the `random_state` sweep test), the _notebook_, for each branch/model-_notebook_ combination:

+ Locates the block of text following the "Evaluacion final sobre eval.csv" marker within the output cells, and extracts, via regular expressions, the `R²`, `RMSE`, and `MAE` for each of the 21 _targets_.
+ Extracts the list of active variables from `FEATURES_AUTORIZADAS` (distinguishing commented-out, i.e. excluded, variables from active ones), in order to verify that the number of columns in `X_train` is consistent with what is expected in each test.
+ Extracts the `random_state` used, first looking for a `RANDOM_STATE = N` constant and, if it does not exist, the first occurrence of `random_state=N` in the code.
+ Runs the following set of automatic validations: 
    + The number of variables does not change between branches when the test in question should not remove any. 
    + Cells were executed in order (increasing `execution_count`, to detect stale results from a partial re-run). 
    + All the _notebooks_ in the same branch share the same `random_state`. 
    + The `random_state` matches what the branch's own name suggests (for example, that model-prep-rs-group-1 does not accidentally use the same `random_state` as model-prep-rs-group). This does give a _warning_ when comparing the variable-elimination branches, but the comparisons are still carried out correctly. 
    + The R² of the priority _targets_ is not identical between two branches that should be different (a sign that a branch was not actually rerun).

==== Results

*Automatic validations:* The only caveat is that the warning about "the branch name suggests `random_state = N`" produces *systematic false positives* on the 7 variable-elimination branches ending in a digit (`model-prep-var-1`, `-2`, `-1-2`...): the regular expression that extracts that digit from the branch name was designed with the sweep branches in mind (`model-prep-rs-group-1`), and when applied to the variable-elimination branches too, it interprets the suffix as if it were an expected `random_state`, when it actually identifies which variable is being removed. 

The rest of the validations do not flag any real warnings: all 8 _notebooks_ were read correctly across the 8 branches, and the `random_state` is consistent (42) across all 8 branches and 8 _notebooks_.

*Variable consistency:* The criterion automatically detected for the 8 variable-elimination branches is `n_vars`, with the expected cascade: 34 variables in the base branch, 33 when removing a single variable (`var-1`, `var-2`, `var-3`), 32 when removing two (`var-1-2`, `var-1-3`, `var-2-3`), and 31 when removing all three (`var-1-2-3`), confirming that the variable-elimination test was executed correctly across the 8 branches.

#colbreak()

*Global ranking (8 variable-elimination branches):*

#figure(
    align(center)[
        #table(
          columns: (auto, auto, auto),
          align: (left, center, center),
          fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") },
          table.header(
            table.cell(align:center)[*Model*], 
            [*Mean rank (8 branches)*], [*Std. deviation*]),
          [*RF multi-output*],      [*1.25*], [0.46],
          [*RF individual*],       [1.75], [0.46],
          [*Multi-output XGBoost*], [3.31], [0.46],
          [*RegressorChain*],      [3.69], [0.46],
          [*XGBoost*],             [5.00], [0.00],
          [*MLP multi-output*],     [6.38], [0.52],
          [*Ridge*],               [6.62], [0.52],
          [*MLP _custom loss_*],   [8.00], [0.00],
        )
    ], 
    caption: [Results of the results extractor on the branches of the #link(<prueba-1>)[*variable elimination test*].],
    kind: table
)<tab-38>

As can be seen in #ref(<tab-38>), the ranking by mean global R² (21 _targets_) is *stable across the 8 variable-elimination branches*: multi-output _Random Forest_ and _Random Forest_ always remain in 1st/2nd place (deviation 0.46, i.e. they only swap places with each other from one branch to another) and Custom Loss MLP always comes last (deviation 0.00, no exception across the 8 branches). 

No model changes half of the table (`top-4` versus `bottom-4`) when removing `cu_z`, `ni_z`, and/or `mo_z`, which indicates that the variable-elimination test does not alter the model ranking, only its absolute performance.

*`random_state` sweep (global ranking, 21 _targets_):* 

Unlike `comparador_barrido_rs`, which only considered the mean R² of the two priority _targets_, here the mean rank is also calculated over the *mean R² of the 21 _targets_*, and over an expanded sweep: the `model-prep-rs-group-1` branch went from 101 to *491 seeds* evaluated.

#figure(
    align(center)[
        #table(
          columns: (auto, auto, auto, auto, auto),
          align: (left, center, center, center, center),
          fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") },
          table.header(
            table.cell(align: center)[*Model*], 
            [*Mean rank \ (101 seeds)*], 
            [*Mean rank \ (491 seeds)*], 
            [*Global mean R² \ (491 seeds)*], 
            [*R² global std. dev.*]
            ),
          [*RF multi-output*],      [*1.11*], [*1.12*], [0.0953],  [0.0033],
          [*RF individual*],       [1.96],   [1.95],   [0.0892],  [0.0042],
          [*Multi-output XGBoost*], [3.04],   [3.08],   [0.0786],  [0.0049],
          [*RegressorChain*],      [3.90],   [3.85],   [0.0643],  [0.0116],
          [*Ridge*],               [5.48],   [5.25],   [-0.0164], [0.0000],
          [*MLP _custom loss_*],   [6.87],   [6.77],   [-0.0588], [0.0348],
          [*MLP multi-output*],     [6.02],   [6.92],   [-0.0678], [0.0516],
          [*XGBoost*],             [7.62],   [7.06],   [-0.0636], [0.0000],
        )
    ],
    caption: [Results of the results extractor on the branches of the #link(<prueba-3>)[*`random_state` sweep test*].],
    kind: table
)<tab-43>

As can be seen in #ref(<tab-43>), expanding the sweep from 101 to 491 seeds *does not noticeably change the mean ranking*. 

The biggest change is for XGBoost, which goes from rank 7.62 to 7.06, without overtaking any other model, which confirms that 101 seeds was already enough for a stable estimate. 

This result, focused on the mean R² of the *21 _targets_*, is consistent with that of `comparador_barrido_rs`: *multi-output _Random Forest_* robustly dominates the global ranking (all 21 _targets_ at once), while *multi-output XGBoost* equally robustly dominates the ranking restricted to the two priority _targets_, a fact already seen multiple times.


#let file = "../media/anexos/extractor_resultados.pdf"
#let total_pages = 21
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== Variable comparison _notebook_ (Test I) <notebook-p1>

===== Fundamentals and configuration

Each modeling _notebook_ within the first test (see #link(<prueba-1>)[*Variable elimination*]) exports, as part of its explainability analysis, a `variables_menos_relevantes_<modelo>.csv` file with the 10 variables that specific model considers least influential (the "bottom-10"). 

This _notebook_ loads the eight files, one per model, and calculates a consensus on which variables recurrently appear as low-relevance regardless of the model used, with the aim of grounding the variable selection to be removed in the #link(<prueba-1>)[*Variable elimination*] test.

===== Methodology

For each variable that appears in at least one `bottom-10`, its frequency (in how many of the 8 models it appears) and its mean position within the `bottom-10` are calculated (1 = the variable considered least relevant of all, 10 = the tenth least relevant). 

The final ranking is sorted first by frequency (descending) and, in case of a tie, by mean position (ascending, prioritizing those consistently among the worst). Any variable appearing in at least half of the usable models ($"threshold" = max(2, ("n_models"+1)div 2)$, i.e. 4 of 8 in this case) is set as a "strong candidate for removal."

===== Results

#ref(<tab-39>) shows the resulting consensus ranking after carrying out the comparison across the 8 base models.

#figure(
    align(center)[
        #table( 
            columns: (auto, auto, auto, auto), 
            align: (left+horizon, center+horizon, center+horizon, left), 
            fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") }, 
            table.header(
                table.cell(align: center)[*Variable*], 
                [*Frequency*], [*Mean position*], 
                table.cell(align: center)[*Models*]), 
                [*cu_z*],                   [8/8], [4.9], [All], 
                [*ni_z*],                   [7/8], [4.4], [All except RegressorChain], 
                [*dem_orientacion_deg_z*],  [6/8], [6.8], [MLP Custom, RF Multi, RF, RegressorChain, Ridge, XGBoost], 
                [*mo_z*],                   [5/8], [5.0], [MLP Multi, RF Multi, RF, RegressorChain, Ridge], 
                [*eu_sand_content_z*],      [5/8], [5.6], [MLP Multi, MLP Custom, Ridge, XGB Multi, XGBoost], 
                [*plot_total_organic_c_z*], [5/8], [5.6], [MLP Multi, MLP Custom, RF Multi, Ridge, XGBoost], 
                [*total_plant_cover_z*],    [4/8], [3.0], [RF Multi, RF, RegressorChain, XGB Multi], 
                [*as_z*],                   [4/8], [5.0], [MLP Multi, MLP Custom, RF, Ridge], 
                [*dem_pendiente_deg_z*],    [4/8], [6.0], [RF Multi, RF, RegressorChain, XGBoost], )
    ],
    caption: [Ranking of least relevant variables.],
    kind: table
)<tab-39>

*`cu_z`* (copper) appears in the bottom-10 of all 8/8 models, and `ni_z` (nickel) in 7/8, making them the two most consistent candidates in the entire ranking. Both, moreover, coincide with two of the three variables actually tested in the #link(<prueba-1>)[*Variable elimination*] test (`cu_z`, `ni_z`, `mo_z`). 

The third variable in that test, `mo_z`, also appears among the strong candidates (5/8, mean position 5.0), although behind `dem_orientacion_deg_z` (6/8), which was not tested despite having greater consensus; this was in order to check how removing a somewhat more relevant variable would affect the models. 

#colbreak()

#ref(<fig-20>) shows several charts displaying, in different ways, the appearance frequency of the different variables within the `bottom-10`.

#figure(
  grid(
    columns: 2,
    column-gutter: 1em,
    row-gutter: 1em,
    image("../media/barras-frec.png"), image("../media/heat-frec.png"),
  ),
  caption: [Bar chart and _heatmap_ of the relevant models' frequency.],
  kind: image,
) <fig-20>


#let file = "../media/anexos/comparador_variables.pdf"
#let total_pages = 8 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== `random_state` sweep comparison _notebook_ (Test III) <notebook-p3>

==== Fundamentals and configuration

All the previous comparisons are based on a single training seed (`random_state=42`). This _notebook_ answers the question of whether the model ranking remains stable when the seed changes, loading the results of the #link(<prueba-3>)[*random_state sweep*]: a sweep of 101 seeds (`random_state` from 0 to 100) for each of the 8 models, calculated on the two priority _targets_.

#rect[
    *Note:*\
    The exported _notebook_ is part of the first iteration of the #link(<prueba-3>)[*random_state sweep test*]; the second iteration generates more models.
]

==== Methodology

For each seed and model, `r2_medio_prioritarios` is calculated, the average R² over `earthworm_shannon_z` and `earthworm_richness_z`. With the resulting $101 times 8 = 808$ combinations, a ranking of the 8 models is built for each seed (position 1 = best mean R² for that seed), and stability statistics are aggregated: mean, standard deviation, minimum, maximum, and the percentage of seeds in which each model falls within `top-1`, `top-2`, `top-3`, and `top-5`.

==== Results

#ref(<tab-40>) shows, for each model, the mean R² and the two most representative stability statistics (`top-1` and `top-3`) obtained after running the comparator _notebook_ created for the random_state sweep test (see #link(<prueba-3>)[*random_state sweep test*]); the four complete statistics (`top-1`, `top-2`, `top-3`, and `top-5`) are shown graphically in #ref(<fig-21>).

#figure(
    align(center)[
        #table( 
            columns: (auto, auto, auto, auto, auto), 
            align: (left, center, center, center, center), 
            fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
            table.header(
                table.cell(align: center)[*Model*], 
                [*Mean R² (101 seeds)*], [*Std. dev.*], [*% in top-1*], [*% in top-3*]), 
                [*Multi-output XGBoost*],      [0.5605], [0.0076], [100.0%], [100.0%], 
                [*RF Individual*],            [0.5316], [0.0074], [0.0%],   [100.0%], 
                [*RegressorChain*],           [0.5030], [0.0111], [0.0%],   [100.0%], 
                [*RandomForest Multi-output*], [0.4317], [0.0086], [0.0%],   [0.0%], 
                [*XGBoost Individual*],       [0.4397], [0.0000], [0.0%],   [0.0%], 
                [*MLP Standard*],             [0.3903], [0.0330], [0.0%],   [0.0%], 
                [*MLP Custom Loss*],       [0.3677], [0.0422], [0.0%],   [0.0%], 
                [*Individual Regression*],     [0.2592], [0.0000], [0.0%],   [0.0%]
            )
    ],
    caption: [Results of running the sweep test comparator.],
    kind: table,
)<tab-40>

This is, of all the analyses in this appendix, the one that offers the most compelling evidence: *multi-output XGBoost* remains in first place in 101 of the 101 seeds evaluated (100%), on the mean R² of the two priority _targets_. 

It is followed, always within the top-3 (although never top-1), by individual _Random Forest_ and RegressorChain. 

Multi-output XGBoost's standard deviation (0.0076) is also one of the lowest in the set, indicating that its advantage is not only consistent in ranking but also stable in magnitude, without depending on having had "luck" with the seed 42 used in the rest of the appendices.

Note that Ridge and Individual XGBoost show a standard deviation of 0.0000: being deterministic models with respect to the data-partition seed in this particular test (hyperparameter search is not repeated per seed in the sweep), their R² does not vary between iterations.

#colbreak()

#ref(<fig-21>) shows the charts of the percentage of times the models have been within tops 1, 2, 3, and 5 respectively.

#figure(
  grid(
    columns: 2,
    rows: 2,
    column-gutter: 1em,
    row-gutter: 1em,
    image("../media/top1.png"), image("../media/top2.png"),
    image("../media/top3.png"), image("../media/top5.png"),
  ),
  caption: [Charts of top 1, 2, 3, and 5 based on the percentage of times a model is within that top.],
  kind: image,
) <fig-21>


#let file = "../media/anexos/comparador_barrido_rs.pdf"
#let total_pages = 8 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== Ensembling test _notebooks_ (Test IV) <notebooks-p4>

==== Prediction ensembling _notebook_ without meta-models (Test IV.I) <notebook-p4-1>

===== Fundamentals and configuration

This _notebook_ explores whether combining the predictions of the eight base models, using fixed, predefined combination methods (without training any additional model on them), improves upon the result obtained by the best individual model. It corresponds to the `model-prep-mixin` branch (see #link(<dist-ramas-y-notebooks>)[*Appendix VI*]).

===== Methodology

Over the 65 rows of `eval.csv`, a calibration subset is reserved (`meta-train`, 45 rows) to calculate the weights of the combinations that need them, and a _holdout_ subset (20 rows) on which the final result is evaluated, thereby avoiding the combination itself benefiting from having "seen" the data used for evaluation. 

Five combination methods are tested, for each of the 21 _targets_:

+ *Simple average:* Arithmetic mean of the predictions of the 8 models.
+ *R²-weighted average:* Each model's weight is proportional to its R² on `meta-train` (clipped to 0 if negative).
+ *_Top-k_:* Simple average of only the k models with the best R² on `meta-train`.
+ *Median:* Median of the 8 predictions, more robust against a model with a very skewed prediction.
+ *Convex _stacking_:* Weights $ w_i >= 0 "with" sum_i w_i = 1 $ that minimize the MSE on `meta-train`, obtained through numerical optimization (`scipy.optimize.minimize`, SLSQP method).

===== Results

#ref(<tab-41>) shows a summary of the results obtained after running the first part of the #link(<prueba-4>)[*Prediction ensembling test*].

#figure(
    align(center)[
        #table( 
            columns: (auto, auto), 
            align: (left, center), 
            fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
            table.header(
                table.cell(align: center)[*Metric*], [*Value*]), 
                [*_Targets_ evaluated*],                                                  [21], 
                [*_Targets_ where some combination beats the best individual model*], [4/21 (19%)], 
                [*_Targets_ with real predictive signal (best R² > 0)*],                   [15/21 (71%)], 
                [*_Targets_ with no predictive signal in any method*],                      [6/21] 
        )
    ],
    caption: [Results of the prediction ensembling test without meta-models.],
    kind: table
)<tab-41>

The result is mostly negative for this approach: in 4 out of every 5 _targets_, none of the five fixed combination methods improve upon the best available individual model for that specific _target_. 

This suggests that, with the available _holdout_ size (20 rows), the weights calculated on `meta-train` do not generalize well enough to consistently outperform simply choosing the best individual model, a result that directly motivates the variant explored in the following _notebook_, which replaces these fixed methods with trained `meta-models`.

#let file = "../media/anexos/prueba_ensamblado.pdf"
#let total_pages = 19 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

==== Prediction ensembling _notebook_ with meta-models (Test IV.II) <notebook-p4-2>

===== Fundamentals and configuration

Extends the idea of the previous _notebook_ by replacing the fixed combination methods with trained `meta-models`: instead of calculating weights via a closed-form formula, an additional regression model is trained whose input is the predictions of the 8 base models, and whose output is the final combined prediction. 

Corresponds to the `model-prep-mixin-1` branch (see #link(<dist-ramas-y-notebooks>)[*Appendix VI*]), in which, unlike `model-prep-mixin`, all 21 _targets_ are tested.

===== Methodology

The same `meta-train` (45 rows) / _holdout_ (20 rows) split as in the previous _notebook_ is used. On `meta-train`, five candidate `meta-models` are trained per _target_: *Ridge, Lasso, ElasticNet, Linear Regression, and _Random Forest_*, all from `scikit-learn` with their default configuration except for regularization. 

Before evaluating each `meta-model` on the _holdout_, an automatic check (_smoke test_) is run to discard any prediction with _NaN_ or infinite values.

===== Results

#ref(<tab-42>) shows a summary of the results obtained after running the second part of the #link(<prueba-4>)[*Prediction ensembling test*].

#figure(
    align(center)[
        #table( 
            columns: (auto, auto), 
            align: (left, center), 
            fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") }, 
            table.header(
                table.cell(align: center)[*Metric*], 
                [*Value*]
                ), 
                [*_Targets_ evaluated*], [21], 
                [*_Targets_ where some `meta-model`/ensemble beats the best individual model*], [9/21 (43%)], 
                [*_Targets_ with real predictive signal (best R² > 0)*], [18/21 (86%)], 
                [*_Targets_ with no predictive signal in any method*], [3/21] 
        )
    ],
    caption: [Results of the prediction ensembling test with meta-models.],
    kind: table
)<tab-42>

Unlike the fixed combination methods from the previous _notebook_ (19% improvement rate), training a `meta-model` improves upon the best individual model in more than double the _targets_ (43%), which suggests that, even though the _holdout_ is small, a simple `meta-model` (Ridge, Lasso...) manages to capture complementarity patterns between the base models that a fixed combination method cannot exploit. 

The most striking case is `coll_species_richness_z`, the _target_ with no real predictive signal from any individual model on this _holdout_ (-0.069 even for its best individual model, multi-output _Random Forest_; note that this figure corresponds to this test's 20-row _holdout_, not to the complete `eval.csv` from #link(<modelos-empleados>)[*Appendix II*], where the same _target_ reaches considerably lower values), where a _Random Forest_ `meta-model` achieves an *R²=0.523*, the most drastic improvement in the entire analysis. 

Also notable is `earthworm_richness_z`, one of the priority _targets_, where a Ridge `meta-model` (R²=0.523) slightly beats the best individual model, multi-output XGBoost (R²=0.509).

#let file = "../media/anexos/prueba_ensamblado_con_modelos.pdf"
#let total_pages = 19 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}
