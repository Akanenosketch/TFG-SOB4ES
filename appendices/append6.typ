== Branch and _notebook_ distribution (Appendix VI) <dist-ramas-y-notebooks>

As indicated in #link(<lenguaje-de-programacion-control-de-versiones-y-librerias>
)[*Programming languages, version control, and libraries*], this thesis has used Git as its version control system, hosted in a GitHub repository#sub([@githubTFGRepo]).

Unlike a workflow with a single main branch, in which each model and each additional test would accumulate sequentially onto the same history, an independent-branch-per-test scheme was chosen. This responds to the exploratory nature of this thesis.

Throughout the work, multiple variants of the same model have been trained, specifically the multi-output variants (see #link(<xgb-multi-model>)[*Multi-output XGBoost model*] for the XGBoost variant and #link(<rf-multi-model>)[*Multi-output _Random Forest_ model*] for the _Random Forest_ variant) and the variants built for the #link(<prueba-1>)[*Variable elimination*], #link(<prueba-2>)[*Random_state sensitivity*], and #link(<prueba-3>)[*Random_state sweep*] tests. This has been necessary in order to compare the results of the different variants against each other, regardless of whether it was done manually or automatically, without the changes made overwriting the results of the others.

To provide greater visibility and interpretability of the work carried out, the following measures have been decided upon:
+ Hosting each test/modification carried out within independent branches, in order to have a better way of comparing results across several branches. 
+ Establishing a common naming convention for the branches that are part of the same test, so that the branch name itself is self-explanatory about the origins of its test or objective.
+ All model-related branches will be preceded by the `model-prep` prefix.
+ Auxiliary or purpose-specific branches must follow a similar naming convention, briefly describing their purpose (for example, `documentation` and `data-prep`).

#rect[
  *Note:*\
  The _notebooks_ related to data preparation and the automation _scripts_ are not included in this appendix, since this appendix is more focused on the #link(<pruebas-llevadas-a-cabo>)[*additional tests carried out*]. If you want to consult these _notebooks_ and _scripts_ in more detail, you can do so by reviewing the following appendices:
  - #link(<elementos-auxiliares>)[*Appendix IV*] for *Auxiliary _scripts_ and _notebooks_*.
  - #link(<preparacion-de-datos>)[*Appendix III*] for the *Data preparation _notebooks_*.
]

This hierarchical naming convention also allows identifying at a glance which branches are related to one another, that is, all the variants or iterations of a test share the same prefix (for example, `model-prep-var`) and are differentiated using a numeric suffix indicating the iteration or variant number of each test.

#colbreak()

Based on these measures, and once all the tests have been carried out (which can be seen within the #link(<pruebas-llevadas-a-cabo>)[*Appendix V*]), the repository in its final state presents the following distribution of branches according to their objective or functionality, which can be seen in #ref(<tab-44>).

  #figure(
    align(center)[
      #table(
        columns: (33%,33%,33%), 
        align: (horizon),      
        fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Objective/Test*], [*Number of branches*], [*Branch names*]),  
      table.cell(align: center)[*Documentation*], 
        table.cell(align: center)[1],
        table.cell(align: left)[documentation], 
      table.cell(align: center)[*Data preparation*], 
        table.cell(align: center)[1],
        table.cell(align: left)[data-prep], 
      table.cell(align: center, rowspan: 8)[*Variable \ elimination*], 
        table.cell(align: center, rowspan: 8)[8],
        table.cell(align: left)[model-prep-var], 
        table.cell(align: left)[model-prep-var-1],
        table.cell(align: left)[model-prep-var-2], 
        table.cell(align: left)[model-prep-var-3],
        table.cell(align: left)[model-prep-var-1-2], 
        table.cell(align: left)[model-prep-var-1-3],
        table.cell(align: left)[model-prep-var-2-3], 
        table.cell(align: left)[model-prep-var-1-2-3],
      table.cell(align: center, rowspan: 2)[*Random_state sensitivity*], 
        table.cell(align: center, rowspan: 2)[2],
        table.cell(align: left)[model-prep-rs],
        table.cell(align: left)[model-prep-rs-1],
      table.cell(align: center, rowspan: 2)[*Random_state sweep*], 
        table.cell(align: center, rowspan: 2)[2],
        table.cell(align: left)[model-prep-rs-group], 
        table.cell(align: left)[model-prep-rs-group-1], 
      table.cell(align: center, rowspan: 2)[*Prediction ensembling*], 
        table.cell(align: center, rowspan: 2)[2],
        table.cell(align: left)[model-prep-mixin], 
        table.cell(align: left)[model-prep-mixin-1], 
      )],
      caption: [Branch distribution by objective/test],
      kind: table,
  )<tab-44>

#colbreak()

  In addition to #ref(<tab-44>), #ref(<fig-22>) shows the distribution of branches for the entire repository in a more graphical way.

  #figure(
    align(center)[
      #image("../media/diagrama ramas.drawio.png", height: 30%)
    ],
    caption: [Branch distribution diagram],
    kind: image
  )<fig-22>

In addition to the branch distribution, the following table shows all the branches with their corresponding objective, explained more concisely. As can be observed, the `master` branch does not appear in the table because it has no functional objective; its only purpose is to show, at a glance, the main elements of this thesis.

This branch distribution, throughout the execution of all the tests, has allowed the following:

- Iterating over specific experimental configurations in isolation without this affecting, combined with the strategy used in developing the models, the rest of the models or the results of the base models or the models from the rest of the tests carried out.

- Facilitating comparison, at any time, of the code and results of two or more different branches, regardless of whether that review is manual or automated.

- Preserving a complete, traceable history of each experimental decision: if a particular test produces unexpected results, it is possible to go back to the corresponding branch and check exactly which parameters or variables were used in it, without depending on the researcher's memory or on notes external to the repository itself.

- Facilitating the reproducibility of any specific result in the report: each figure, each table or metric reported can be traced back to the exact branch and _notebook_ that generated it.

#colbreak()

  #figure(
    align(center)[
      #table(
        columns: (30%, 70%), 
        align: (center + horizon, left + horizon),      
        fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Branch*], 
        table.cell(align: center)[*Description*]),  
      table.cell(align: center)[*documentation*], 
        table.cell(align: center)[Branch containing all the documentation produced for this thesis, in Typst format.],
      table.cell(align: center)[*data-prep*], 
        table.cell(align: center)[Branch containing everything related to the first two layers of the architecture (data ingestion and processing).],
      table.cell()[*model-prep*], 
        table.cell()[Branch containing the first versions of the developed models; over the iterations, changes have been made, some of which have been carried over to the models in this branch.],
      table.cell()[*model-prep-var*], 
        table.cell()[Branch where the initial tests for the variable elimination test are carried out.],
      table.cell()[*model-prep-var-1*], 
        table.cell()[Branch where the `cu_z` variable is removed to check how the trained models behave.],
      table.cell()[*model-prep-var-2*], 
        table.cell()[Branch where the `ni_z` variable is removed to check how the trained models behave.],
      table.cell()[*model-prep-var-3*], 
        table.cell()[Branch where the `mo_z` variable is removed to check how the trained models behave.],
      table.cell()[*model-prep-var-1-2*], 
        table.cell()[Branch where the `cu_z` and `ni_z` variables are removed to check how the trained models behave.],
      table.cell()[*model-prep-var-1-3*], 
        table.cell()[Branch where the `cu_z` and `mo_z` variables are removed to check how the trained models behave.],
      table.cell()[*model-prep-var-2-3*], 
        table.cell()[Branch where the `ni_z` and `mo_z` variables are removed to check how the trained models behave.],
      table.cell()[*model-prep-var-1-2-3*], 
        table.cell()[Branch where the `cu_z`, `ni_z`, and `mo_z` variables are removed to check how the trained models behave.],
      table.cell()[*model-prep-rs*], 
        table.cell()[Branch for the first iteration of the random_state sensitivity test. The random_state value for this iteration is 27.],
      table.cell()[*model-prep-rs-1*], 
        table.cell()[Branch for the second iteration of the random_state sensitivity test. The random_state value for this iteration is 128.],
      table.cell()[*model-prep-rs-group*], 
        table.cell()[Branch for the first iteration of the random_state sweep test. The value range for this iteration is 0 to 100 (inclusive). ],
      table.cell()[*model-prep-rs-group-1*], 
        table.cell()[Branch for the second iteration of the random_state sweep test. The value range for this iteration is 0 to 490 (inclusive), i.e. 491 seeds.],
      table.cell()[*model-prep-mixin*], 
        table.cell()[Branch for the first iteration of the prediction ensembling test, testing 8 of the 21 _targets_.],
      table.cell()[*model-prep-mixin-1*], 
        table.cell()[Branch for the second iteration of the prediction ensembling test, testing all _targets_.],
      )],
      caption: [Summary of the branches created.],
      kind: table,
  )<tab-ramas-detalle>

#colbreak()

=== _Notebooks_ used <notebooks-empleados>

In addition to the branch distribution, each developed model, as well as each additional test carried out, corresponds to one or several independent Jupyter _notebooks_. This separation allows each model or test to be run, debugged, and retrained in isolation without affecting the rest, and further facilitates automated execution via the auxiliary _scripts_ described in #link(<elementos-auxiliares>)[*Appendix IV*].

All the modeling _notebooks_ share the same internal structure, divided into the following cells or blocks, with the aim of maintaining a consistent development experience across models and thereby facilitating both comparison between them and the incorporation of new models in the future:

- *Data loading and configuration:* reading `train.csv`, `test.csv`, and `eval.csv`, along with loading the corresponding `scaler.pkl` and defining the seeds (`random_state`) and other configuration parameters for the _notebook_.
- *Hyperparameter search:* running `RandomizedSearchCV` on the training set with cross-validation, using the model-specific parameter grid.
- *Cross-validation of the final model:* running `cross_validate` with `RepeatedKFold` on the best hyperparameter set found, to check the model's stability before its final training.
- *Final training:* fitting the model on the entire training set with the selected hyperparameters.
- *Preliminary evaluation:* calculation of the regression metrics (R², RMSE, MAE) on the evaluation set, together with a first approximation of variable importance.
- *Persistence:* saving the trained model to a `.pkl` file via `joblib`, for later use in the Model evaluation layer.

On top of this common structure, each _notebook_ incorporates the particularities of its own model (for example, the GPU detection cells in the XGBoost _notebooks_, or the definition of the layer architecture in the MLP _notebooks_).

#ref(<tab-45>) summarizes all the main _notebooks_ used throughout this thesis; these _notebooks_ can be seen in more detail within #link(<modelos-empleados>)[*Appendix II*]:

#figure( 
  align(center)[ 
    #table( 
      columns: (30%, 70%), 
      align: (center + horizon, left + horizon), 
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
    table.header( 
      table.cell(align: center)[*_Notebook_*], 
      table.cell(align: center)[*Responsibility*]), 
    table.cell()[*reg_model*], 
      table.cell()[Training of the Ridge Regression model. \ Being the base model with the lowest computational cost in the project, it is also used as the minimum performance reference (_baseline_) against which the rest of the models are compared.], 
    table.cell()[*rf_model*], 
      table.cell()[Training of the base _Random Forest_ model (single output): an independent model per _target_. \ Includes the calculation of variable importance by mean decrease impurity (MDI) and by permutation, both later used as a complement to SHAP.], 
    table.cell()[*rf_multisalida*], 
      table.cell()[Training of the multi-output _Random Forest_ model: a single set of trees simultaneously predicts the 21 _targets_. \ Reuses most of the structure of rf_model, adapting the data preparation so that y is a matrix instead of a vector.], 
    table.cell()[*regressorchain*], 
      table.cell()[Training of the _Random Forest_ model but wrapped in `RegressorChain` so that it returns prediction chains. \ Implements the _Ensemble of Chains_ (ECC) strategy, training several chains with a random _target_ order and a different seed per iteration, and averaging their final predictions.], 
    table.cell()[*xgboost_model*], 
      table.cell()[Training of the base XGBoost model (single output). \ Incorporates a GPU/CUDA detection cell to automatically configure the device parameters according to the machine on which the _notebook_ is run.], 
    table.cell()[*xgb_multisalida*], 
      table.cell()[Training of the XGBoost model with multiple outputs and multi-target prediction support, using the `multi_strategy="multi_output_tree"` parameter so that the tree splits capture shared relationships between _targets_. \ Shares the same GPU detection logic as xgboost_model.], 
    table.cell()[*mlp_multisalida*], 
      table.cell()[Training of a multi-output neural network, with the standard MSE loss function calculated jointly over the 21 _targets_. \ Implemented on PyTorch, includes the definition of the layer architecture, the training loop with the Adam optimizer, and the cells for tracking the loss curve per epoch.], 
    table.cell()[*mlp_custom_loss*], 
     table.cell()[Training of a neural network with a customizable loss, combining the standard MSE with a configurable term that penalizes the divergence between the correlation matrix of the predictions and the real correlation matrix of the batch's _targets_. \ Reuses the architecture defined in mlp_multisalida, only replacing the loss function used during training.], )], 
    caption: [Model training _notebooks_.], 
    kind: table, 
    )<tab-45>

All these _notebooks_ share the same internal structure (data loading and configuration, hyperparameter search, cross-validation of the final model, final training, preliminary evaluation, and persistence of the model to `.pkl` via `joblib`), with the aim of maintaining a consistent development experience across models and thereby facilitating both comparison between them and the incorporation of new models in the future. On top of this common structure, each _notebook_ incorporates the particularities of its own model, as already mentioned in the previous table.

==== Results comparison

Once all the previous models have been trained, the _notebooks_ shown in #ref(<tab-46>) are responsible for loading them (or the data exported by them) and comparing them with one another, each from one of the two points of view described in the #link(<capa-evaluacion>)[*Model evaluation layer*]. These _notebooks_ can be seen in more detail within #link(<elementos-auxiliares>)[*Appendix IV*].

#figure( align(center)[ 
  #table( 
    columns: (30%, 70%), 
    align: (center + horizon, left + horizon), 
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
  table.header( 
    table.cell(align: center)[*_Notebook_*], 
    table.cell(align: center)[*Responsibility*]), 
  table.cell()[*comparador_modelos*], 
    table.cell()[Loading of all the trained models (`.pkl`) and generation of comparative metrics from the numerical point of view, already described in the #link(<capa-evaluacion>)[*Model evaluation layer*].], 
  table.cell()[*comparador_clasificación*], 
    table.cell()[Loading of all the trained models (`.pkl`) and generation of comparative metrics from the ordinal (classification) point of view, already described in the #link(<capa-evaluacion>)[*Model evaluation layer*].], 
  table.cell()[*comparador_variables*], 
    table.cell()[Loads all the least-relevant-variable files (.csv) and generates, from the data, the ranking of variables to remove for the #link(<prueba-1>)[*Variable elimination test*]],
  table.cell()[*comparador_barrido_rs*], 
    table.cell()[Loading of all the trained models (`.pkl`) and generation of comparative metrics from the ordinal (classification) and numerical point of view, already described in the #link(<capa-evaluacion>)[*Model evaluation layer*]. Part of the #link(<prueba-3>)[*random_state sweep test*]],
  )], 
  caption: [Results comparison _notebooks_.], 
  kind: table 
)<tab-46>

#colbreak()

==== Ensembling tests

Linked to the branches *`model-prep-mixin`* and *`model-prep-mixin-1`* (see #ref(<tab-44>)), the two _notebooks_ shown in #ref(<tab-47>) explore whether combining the predictions of several base models improves the result obtained by any of them individually. These _notebooks_ can be seen in more detail in #link(<elementos-auxiliares>)[*Appendix IV*].

#figure( 
  align(center)[ 
    #table( 
      columns: (30%, 70%), 
      align: (center + horizon, left + horizon), 
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
    table.header( 
      table.cell(align: center)[*_Notebook_*], 
      table.cell(align: center)[*Responsibility*]), 
    table.cell()[*prueba_ensamblado\_ \ con_modelos*], 
      table.cell()[Loading of all the previously trained models and training of a set of additional `meta-models` with the following characteristics: the `meta-model`'s inputs are the outputs of the base models, the `meta-model` is trained with part of the `eval.csv` values, and it checks whether the difference between the `meta-models`' predictions and the real value is smaller than the difference obtained with the independent models.], 
    table.cell()[*prueba_ensamblado*], 
      table.cell()[Loading of all the trained models and performing comparisons based on the following conditions: it checks whether the difference between the combined prediction and the real value is smaller than the difference between the individual predictions and the real value. These checks are performed independently for each of the combination methods used.], 
    )], 
      caption: [Ensembling test _notebooks_.], 
      kind: table, 
    )<tab-47>

The difference between the two approaches is as follows: 

- *prueba_ensamblado_con_modelos* learns a combination via a meta-model trained on part of the evaluation set (_stacking_), 

- *prueba_ensamblado* tests different fixed, predefined combination methods (for example, a simple or weighted average of the predictions), without training any additional model on them.

The details of this test and its results can be seen in #link(<prueba-4>)[*Appendix V*].

The _notebooks_ corresponding to the rest of the additional tests (variable elimination, `random_state` sensitivity and sweep) reuse the same structure and the same base code as the model training _notebooks_ described above, only varying the parameters or input variables specific to each test (for example, removing `cu_z`, `ni_z`, and/or `mo_z` from the set of predictor variables, or changing the value of `random_state`). 

This deliberate reuse of the same code, rather than creating new, unrelated _notebooks_ for each test, is what allows the differences observed between branches to be attributed solely to the change introduced in each test, and not to accidental differences in implementation.

Each _notebook_, once executed, leaves a record of its results in two complementary ways: on one hand, the _notebook_'s own output cells remain saved together with the code after execution (see the automation _script_ in #link(<elementos-auxiliares>)[*Appendix IV*], which performs this execution by modifying the _notebooks_ themselves). 

On the other hand, the `.pkl` files of the trained models and the result files exported by the comparison _notebooks_ remain available for later analysis without needing to rerun any _notebook_.
