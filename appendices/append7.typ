== Configuration and reproducibility guide \ (Appendix VII) <reproducibilidad-y-configuracion>

This appendix works as a *user manual* for reproducing the _pipeline_ described in the #link(<arquitectura>)[*General architecture*] from start to finish: from setting up the environment and the credentials of the external services, to running the ingestion, processing, modeling, and evaluation _notebooks_.

The goal is that anyone with access to the original data can replicate the results of this thesis by following the steps indicated below, without having to reconstruct the process from the report or carry out processing similar to what has already been done.

#rect[
  *Important note about the data:* \  The field data from the European SOB4ES project (measurements from more than 400 plots, folders such as `EARTHWORMS_RAW/`, and the rest of the base files described in section 4) *are not distributed together with the repository* nor are they publicly accessible, as they belong to a research group within the framework of the SOB4ES project. \ \ To be able to run this _pipeline_, it is essential to *request said data directly from the supervisor or co-supervisor of this thesis*, who will indicate the access procedure and the applicable terms of use.\ \ Without this data, only the phases that depend on public sources (GEE, Copernicus, ESDAC, CORINE) can be reproduced, but not the complete _pipeline_.
]

=== Before starting: prerequisites <requisitos-previos>

Before cloning the repository, check that you have the following:

- *Python* `3.14.x`, with `pip` available.
- *Git*, to clone the repository and be able to switch between the branches described in #link(<dist-ramas-y-notebooks>)[*Appendix VI*].
- *Jupyter* and *nbconvert*, necessary to run and automate the _notebooks_ (see #link(<elementos-auxiliares>)[*Appendix IV*]).
- A *Google Earth Engine* account enabled for non-commercial/research use, necessary to use `earthengine-api`.
- An account on the *Copernicus Climate Data Store* with a personal access token, necessary to use `cdsapi`.
- Optionally, a *GPU* compatible with PyTorch/CUDA if you want to reproduce training with CUDA for the compatible models (see #link(<hardware-recomendado>)[*Recommended hardware*]).

=== Cloning the repository <clonar-repo>

```bash
git clone https://github.com/Akanenosketch/TFG-SOB4ES.git
cd TFG-SOB4ES
```

The repository follows the branch distribution documented in #link(<dist-ramas-y-notebooks>)[*Appendix VI*]. By default, after cloning, you will be on the main branch (`master`), intended only to provide a general overview of the project.

To reproduce a specific experiment, switch to the corresponding branch, for example:

```bash
# Base models
git switch model-prep

# Variable elimination test (cu_z, ni_z, and mo_z at once)
git switch model-prep-var-1-2-3

# random_state sweep test (first iteration)
git switch model-prep-rs-group
```

=== Python environment setup <configuracion-entorno>

There are two equivalent ways to create the environment; the two most common ones are described below.

*Option A: `venv` + `pip`*

```bash
python -m venv .venv
source .venv/bin/activate   # On Windows: .venv\Scripts\activate

pip install --upgrade pip
pip install -r requirements.txt
```

*Option B: `uv`*

*uv*#sub([@uv-docs]) is a Python package and environment manager, compatible with `pip`/`requirements.txt`, but significantly faster thanks to its dependency resolver written in Rust and its global package cache.

It is especially useful here because this thesis installs heavy libraries (PyTorch, XGBoost, rasterio) that can take quite a while to resolve with `pip`.

To install `uv` on the device:

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh   # Linux/macOS

# On Windows (PowerShell):

powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

Create the environment and install the dependencies:

```bash
uv venv --python 3.14
source .venv/bin/activate   # On Windows: .venv\Scripts\activate

uv pip install -r requirements.txt
```

For a stricter reproduction (installs exactly what is in `requirements.txt`, removing any additional package that was in the environment), the following can be used instead:

```bash
uv pip sync requirements.txt
```

It is also possible to run one-off commands without manually activating the environment, by prefixing them with `uv run`, for example:

```bash
uv run jupyter nbconvert --to notebook --execute --inplace notebook.ipynb
```

#rect[
  *Note:* \   If you are going to reproduce the training of the MLP models (`torch`), install the PyTorch variant suited to your hardware (CPU or CUDA) following the official instructions at *pytorch.org#sub([@pytorchDocs])* before installing the rest of `requirements.txt` (with `pip install` or with `uv pip install`, depending on the option chosen), since the generic version installed by default may not take advantage of the available GPU.
]

#colbreak()

=== Configuring external service credentials <credenciales-externas>

==== Google Earth Engine (GEE)

The recommended way to authenticate is the same one used within the ingestion _notebooks_ themselves, by running these two lines in a Python cell:

```python
import ee

# opens the browser to link the Google account (only needed the first time)
ee.Authenticate()

ee.Initialize(project="<GCloud-project-id>")
```

*`ee.Authenticate()`* saves a credentials _token_ locally (at `~/.config/earthengine/credentials` on Linux/macOS), so that on future runs, including those of the _pipeline_'s own _notebooks_, it is enough to call *`ee.Initialize(project=...)`*, without repeating *`ee.Authenticate()`*.

It is *necessary to have an associated Google Cloud project* (free for non-commercial research) whose identifier is what needs to be specified in *`project=`*.

#rect[
  *Known issue: GEE authentication blocking* \ \
  When the _pipeline_ is launched, the call to `ee.Authenticate()` opens a browser and starts a local server to receive the OAuth response. 
  
  Once authenticated successfully, the process is directly blocked by Google's own security systems, which interpret the automated request as suspicious (in practice, Google's infrastructure ends up blocking the authentication against Google itself). \ \
  *Solution:* authenticate the account manually *only once*, before launching any automated run, using the notebook-oriented CLI authentication mode:

  ```bash
  earthengine authenticate --auth_mode=notebook
  ```

  This mode generates a URL that is opened manually in any browser, after which the verification code is pasted into the terminal. The resulting _token_ is saved to `~/.config/earthengine/credentials`, just like with `ee.Authenticate()`, so subsequent runs only need to call `ee.Initialize(project=...)` and no longer trigger the browser flow that causes the block.
]

As an alternative via terminal (equivalent, but outside the _notebook_), there is also the `earthengine authenticate` command with no arguments, although for this _pipeline_ the previous flow (`--auth_mode=notebook`) is recommended precisely to avoid the problem described above, especially if the automation _scripts_ from #link(<elementos-auxiliares>)[*Appendix IV*] are going to be used.

*Official documentation:*
- *Authentication:* https://developers.google.com/earth-engine/guides/auth
- *Installation and first steps with the Python API:* https://developers.google.com/earth-engine/guides/python_install

#colbreak()

==== Copernicus Climate Data Store (CDS)

After registering on the #link("https://cds.climate.copernicus.eu/")[*CDS*] and obtaining the *Personal Access Token* from the created profile (https://cds.climate.copernicus.eu/profile), you must create the `~/.cdsapirc` file (on Windows, `C:\Users\<user>\.cdsapirc`) with the following content:

```
url: https://cds.climate.copernicus.eu/api
key: <Personal-Access-Token>
```

The `cdsapi` library automatically reads this file when executing any download request, regardless of whether it is run from a _notebook_ or from a _script_.

*Official documentation:* https://cds.climate.copernicus.eu/how-to-api

==== Copernicus DEM (via AWS S3)

*Requires no authentication or registration:* the public AWS S3 _bucket_ hosting the DEM (GLO-30) is directly accessible via `rasterio` by pointing to the corresponding URL, as described in the #link(<capa-ingesta>)[*Data ingestion layer*].

*Official _dataset_ documentation:* https://registry.opendata.aws/copernicus-dem/


=== Obtaining and placing the base data <datos-base>

Once the SOB4ES project data has been received from the supervisor (see the notice at the beginning of this appendix), place it in the folder structure expected by the ingestion _notebooks_:

```
TFG-SOB4ES/
├── data/
│   ├── raw/
│   │   ├── EARTHWORMS_RAW/
│   │   └── other base folders/files of the SOB4ES project
│   └── external/
│       └── ESDAC/CORINE layers if distributed separately
├── notebooks/
└── ...
```

#rect[
  *Note:* the exact folder structure should be verified against the repository's `.gitignore` and against the first _notebook_ of the #link(<capa-ingesta>)[*Data ingestion layer*], since the read paths may have been fixed as specific relative paths during development.
]

#colbreak()

=== Running the _pipeline_ <orden-ejecucion>

The _notebooks_ must be run following the same order as the layers described in the #link(<arquitectura>)[*General architecture*]. #ref(<tab-48>) indicates the order of execution.

#figure(
  align(center)[
    #table(
      columns: (auto, 1fr),
      align: (center + horizon, left),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header([*Order*], 
        table.cell(align: center)[*Phase*]),
      [*1*], [Ingestion of local and remote data (GEE, CDS, DEM).\ Generates the intermediate _datasets_ of the #link(<capa-ingesta>)[*Ingestion layer*] (see #link(<preparacion-de-datos>)[*Appendix III*]).],
      [*2*], [Data processing and harmonization.\ Generates `clean.csv`, `imputation_flags.csv`, `scaler.pkl`, `label_encoders.pkl`.],
      [*3*], [Data partitioning.\ Generates `train.csv`, `test.csv`, `eval.csv` #link(<capa-modelado>)[*Predictive modeling layer*].],
      [*4*], [Development and training of the models (see #link(<modelos-empleados>)[*Appendix II*]).\ Generates the `.pkl` files with each trained model.],
      [*5*], [Model evaluation, `comparador_modelos` and `comparador_clasificacion` _notebooks_ (see #link(<elementos-auxiliares>)[*Appendix IV*]).],
    )
  ],
  caption: [Order of execution of the main _pipeline_.]
)<tab-48>


To automate running several _notebooks_ from the same branch without having to launch them one by one, the #link(<autom-notebooks>)[*Notebook automation script*] located in #link(<elementos-auxiliares>)[*Appendix IV*] or in the code files provided with this report can be used.

```bash
# Runs all notebooks in the current directory, in alphabetical order
python ejecutar_pruebas.py

# Runs only the specified notebooks, in the given order
python ejecutar_pruebas.py 01_ingesta.ipynb 02_procesamiento.ipynb 03_particion.ipynb
```

#rect[
  *Reminder:* before launching `ejecutar_pruebas.py` (or any automation that runs the Ingestion layer's _notebooks_), authenticate GEE manually with `earthengine authenticate --auth_mode=notebook` following what is indicated in #link(<credenciales-externas>)[*Google Earth Engine (GEE)*]. Otherwise, the automated run may get stuck or fail when trying to open the browser.
]

To reproduce several branches in a chained manner (for example, all the variable-elimination tests from #link(<pruebas-llevadas-a-cabo>)[*Appendix V*]), the #link(<autom-general>)[*General automation script*] can be adapted, replacing the contents of the `ramas` array with the branches to be reproduced.

=== Verifying the installation <verificacion-instalacion>

Before launching the complete _pipeline_, it is worth checking that the environment is correctly configured:

```bash
python -c "import pandas, numpy, sklearn, xgboost, torch, shap; print('Libraries OK')"
python -c "import cdsapi; cdsapi.Client(); print('CDS OK')"
```

For GEE, the check must be done from a _notebook_ cell (or from an interactive Python session), not with `python -c` on a single line, since `ee.Authenticate()` needs to open the browser interactively the first time:

```python
import ee

ee.Authenticate()  # only the first time. If already authenticated before, this line can be omitted
ee.Initialize(project="<GCloud-project-id>")
print(ee.String("GEE OK").getInfo())
```

=== Troubleshooting <solucion-problemas>

If any of the previous steps fails, first review the corresponding section of this appendix before continuing with running the _notebooks_. 

#ref(<tab-49>) shows the most common errors and where to check to resolve them.

#figure(
  align(center)[
    #table(
      columns: (auto, 1fr),
      align: (left + horizon, left+horizon),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header([*Symptom*], [*Where to check*]),
      [*Failure importing libraries \ (`pandas`, `torch`, `xgboost`...)*], [#link(<configuracion-entorno>)[*Python environment setup*]],
      [*Failure of `cdsapi.Client()` or\ CDS credential error.*], [#link(<credenciales-externas>)[*Copernicus CDS*]],
      [*`ee.Authenticate()` does not open the\ browser or hangs when\ executed.*], [#link(<credenciales-externas>)[*Google Earth Engine*], "Known issue: GEE authentication blocking" section.  Quick fix: `earthengine authenticate --auth_mode=notebook` once, before automating.],
      [*Data paths not found when\ running the ingestion notebooks*], [#link(<datos-base>)[*Obtaining and placing the base data*]],
    )
  ],
  caption: [Common errors and where to look them up.],
  kind: table 
)<tab-49>



=== Recommended hardware <hardware-recomendado>

#ref(<tab-50>) shows the hardware recommendations to take into account depending on which models are going to be run.

#figure(
  align(center)[
    #table(
      columns: (auto, 1fr),
      align: (center + horizon, left+horizon),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Model*],
        table.cell(align: center)[*Requirement*]),
        [*Ridge \ Random Forest\ RegressorChain*], [Standard CPU, no GPU required, since `scikit-learn` does not support CUDA.],
        [*XGBoost \ MLP (multi-output and custom loss)*], [A GPU with CUDA support is recommended to speed up training. \ In the absence of a dedicated GPU, they can be run on standard CPU, taking longer.],
    )
  ],
  caption:[Recommended hardware.],
  kind: table
)<tab-50>

=== Reproducibility limitations <limitaciones-reproducibilidad>

- *The SOB4ES data has restricted access* (see the note at the beginning of this appendix). Without it, only the part of the _pipeline_ that depends on public sources can be reproduced.
  - If you wish to check full reproducibility with the data, it must be requested from the *supervisor of this thesis* (`Javier Rodeiro Iglesias`).
- The remote GEE and Copernicus layers may be updated or reprocessed over time (new versions of Sentinel-2 products, revisions of the ERA5 reanalysis, etc.), so a new extraction on a different date from the original one might not return exactly the same values, even using the same coordinates and the same time range.
