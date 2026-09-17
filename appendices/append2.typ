== Models used (Appendix II) <modelos-empleados>

This appendix section details, for each of the eight models developed in this thesis, its specific configuration and the numerical results obtained on `eval.csv`, the final evaluation subset that no model has seen during _tuning_ nor during cross-validation (see #link(<capa-modelado>)[*Predictive modeling layer*]).

The 21 predicted _targets_ correspond to the biodiversity (Shannon) and species richness indices of 11 different taxonomic groups, which are mentioned in #link(<informe-eda>)[*Appendix I*] and in #link(<variables>)[*Variables used*], all of them normalized to the *z scale* prior to training. Therefore, an $R²$ of 0 does not mean it predicts nothing, but rather that its performance is equivalent to always predicting the mean of the training set, while a negative value indicates that the model predicts worse than that mean.

Throughout all the models, `earthworm_shannon_z` and `earthworm_richness_z` are treated as the two priority _targets_, so the following subsections will make explicit reference to the performance obtained when predicting these _targets_.

Also throughout the following subsections, an explanation of the models and the results obtained will be given, as well as the exported base _notebook_ for that model.

=== Ridge Regression Model <ridge-model>

==== Fundamentals and configuration <ridge-model-fundamentos>

Ridge (see #link(<regresion-ridge>)[*Ridge Regression Model*]) is used as the thesis's _baseline_ model: being a linear model, it allows establishing a minimum performance floor against which to compare the rest of the models, which are more complex and have a greater capacity to capture non-linear relationships.

Being a deterministic model (it does not depend on a random training seed), a single model is trained per _target_, with no need to resort to an ensemble of several seeds to reduce variance.

Hyperparameter search is carried out via `GridSearchCV (5-fold cross-validation, scoring='r2')` on `X_train`, for each of the 21 _targets_ independently, exploring:
- *`alpha`:* 120 values on a logarithmic scale between $10^(-1)$ and $10^8$, in order to cover from almost no regularization to extreme regularization (necessary for the _targets_ with less predictive signal, where the model tends to overfit if `alpha` is low).
- *`fit_intercept`:* True / False.
- *`solver`:* auto, cholesky, lsqr.

To avoid selecting a combination that overfits, a stability filter is also applied: among all the combinations evaluated, only those whose difference between the training $R^2$ and the cross-validation $R^2$ (_gap_) is equal to or less than 0.10 are considered valid; if no combination meets that criterion for a specific _target_, the one with the smallest _gap_ is selected as a safety measure. The optimal alpha found varies considerably between _targets_ (from 105.98 to 719.69), which confirms that the available predictive signal is different for each taxonomic group and that a single global regularization value would not be adequate.

==== Training <ridge-model-entrenamiento>

Being a deterministic model, no seed ensembling is used: a single model is trained per _target_ with the hyperparameters selected during tuning.

Repeated cross-validation `(RepeatedKFold, 5 folds × 3 repetitions = 15 evaluations)` on `X_train` did not show relevant signs of overfitting: of the 21 _targets_, only `bac_shannon_z` exceeded the warning threshold (`Train-CV` difference > 0.15, specifically 0.161). 

The rest remained within a reasonable difference range (between 0.054 and 0.161), consistent with the low capacity of a linear model to memorize the training set.

#colbreak()

==== Explainability and most relevant variables <ridge-model-explicabilidad>

Based on the absolute value of the model's coefficients (directly interpretable since the variables are normalized), the most relevant variables at the global level were, in this order: `soil_ph_z`, `gee_temp_media_C_z`, `eu_p_z`, `dem_elevacion_m_z`, `zn_z`, `gee_humedad_rel_pct_z`, `clay_content_z`, `eu_ph_z`, `pb_z`, and `soil_moisture_z`. 

Soil pH and mean temperature (a remote climatic variable from GEE) stand out consistently as the most influential predictors in the set.

The chart showing the most important variables can be seen further on in the exported _notebook_, in the "5.- Variable importance" section.

==== Results on eval.csv <ridge-model-resultados>

The mean $R^2$ across the 21 _targets_ is *-0.016*, that is, on average _Ridge_ performs slightly worse than predicting the mean of the training set.

On the two priority _targets_ it obtains *R²=0.2395* (`earthworm_shannon_z`) and *R²=0.2789* (`earthworm_richness_z`), its two best results together with `macro_shannon_z` (0.1257). 

At the opposite extreme, `coll_species_richness_z` (-0.7341) and `meso_shannon_z` (-0.2499) show the worst fit, indicating that the simple linear relationship does not capture the variability of these groups. The results across all _targets_ can be seen in #ref(<tab-20>).

#figure( 
  align(center)[ 
    #table( 
      columns: (auto, auto, auto, auto, auto), 
      align: (left, left, center, center, center), 
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Variable*], 
        table.cell(align: center)[*_Target_*], 
        [*$R^2$*], 
        [*RMSE*], 
        [*MAE*]), 
      [*Nematode Shannon*],       [nematode_shannon_z],      [0.0112],  [0.9821], [0.7929], 
      [*Macrofauna Shannon*],      [macro_shannon_z],         [0.1257],  [0.9391], [0.8177], 
      [*Earthworm Shannon*],       [earthworm_shannon_z],     [0.2395],  [0.8704], [0.7094], 
      [*Oribatid mite Shannon*],      [orib_shannon_z],          [0.1137],  [1.0766], [0.9075], 
      [*Mesostigmata Shannon*], [meso_shannon_z],          [-0.2499], [1.0918], [0.9023], 
      [*Springtail Shannon*],      [coll_shannon_z],          [-0.4998], [0.7758], [0.6426], 
      [*Bacteria Shannon*],       [bac_shannon_z],           [-0.0812], [1.0413], [0.7158], 
      [*Fungi Shannon*],          [fun_shannon_z],           [-0.0161], [1.1533], [0.9503], 
      [*Eukaryote Shannon*],      [euk_shannon_z],           [0.0407],  [0.9499], [0.7011], 
      [*Oomycete Shannon*],       [oomy_shannon_z],          [0.0857],  [0.9996], [0.7418], 
      [*Cercozoan Shannon*],      [cerc_shannon_z],          [0.0155],  [0.8886], [0.6332], 
      [*Macrofauna richness*],      [macro_order_richness_z],  [0.1521],  [0.8433], [0.7105], 
      [*Earthworm richness*],       [earthworm_richness_z],    [0.2789],  [0.7754], [0.6143], 
      [*Oribatid mite richness*],      [orib_species_richness_z], [0.0921],  [1.1400], [0.7670], 
      [*Mesostigmata richness*], [meso_species_richness_z], [-0.0959], [1.0097], [0.7693], 
      [*Springtail richness*],      [coll_species_richness_z], [-0.7341], [0.6780], [0.5409], 
      [*Bacteria richness (ASV)*], [bac_asv_richness_z],      [-0.0761], [1.1398], [0.8335], 
      [*Fungi richness (ASV)*],    [fun_asv_richness_z],      [0.0087],  [1.0731], [0.8114], 
      [*Eukaryote richness (ASV)*],[euk_asv_richness_z],      [0.0400],  [0.7955], [0.5775], 
      [*Oomycete richness (ASV)*], [oomy_asv_richness_z],     [0.1035],  [0.9510], [0.7711], 
      [*Cercozoan richness (ASV)*], [cerc_asv_richness_z],     [0.1019],  [0.9350], [0.7211], 
      )
    ], 
      caption: [_Ridge_ results on eval.csv, per _target_.], 
      kind: table, 
    )<tab-20>

#let file = "../media/anexos/reg_model.pdf"
#let total_pages = 10 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== _Random Forest_ Model <rf-model>

==== Fundamentals and configuration <rf-model-fundamentos>

_Random Forest_ (see #link(<random-forest>)[*_Random Forest_ Model*]) is trained, in this first variant, in its single-output form: an independent set of trees for each of the 21 _targets_, each with its own hyperparameter search.

The search is carried out via `RandomizedSearchCV (50 combinations, 5-fold cross-validation)` on `X_train`, exploring:
- *n_estimators:* 100, 150, 200.
- *max_depth:* 3, 4, 5, 10, 15, 20.
- *min_samples_leaf:* 2, 4, 8, 12, 16.
- *min_samples_split:* 15, 20, 25.
- *max_features:* sqrt, 0.2, 0.3.
- *ccp_alpha:* 0.005, 0.01, 0.02.
- *bootstrap:* True.

Some of these parameters have been capped to a specific minimum or maximum for the following reasons:
+ *max_depth:* Limited to a maximum of 20 to reduce the risk of overfitting due to the small size of the data.
+ *min_samples_leaf:* Limited to a minimum of 2 leaves to prevent the creation of trivial leaves.

==== Training <rf-model-entrenamiento>

Repeated cross-validation on `X_train` shows signs of overfitting (`Train-CV > 0.15` difference) in practically all 21 _targets_, something to be expected given the combination of a high-capacity model (`max_depth` up to 20) and a small training set (~300 samples).

This behavior is very different from what was observed in _Ridge_, and is consistent with the greater capacity of a tree ensemble to memorize the training set compared to a linear model.

In addition, unlike _Ridge_, _Random Forest_ does depend on the random seed (both in the _bootstrap_ sampling and in the random variable selection at each split). 
To reduce the variance of the final predictions, an ensemble of 5 models per _target_ is trained (seeds `RANDOM_STATE, RANDOM_STATE+1, ..., RANDOM_STATE+4`), whose predictions are averaged at inference time. 

In total, *$21 times 5 = 105$ `.pkl` models* are generated and stored.

==== Explainability and most relevant variables <rf-model-explicabilidad>

*SHAP* values are calculated on `X_train` for all _targets_ jointly.

The top-10 most relevant variables at the global level by mean SHAP importance is: `soil_ph_z`, `gee_temp_media_C_z`, `eu_ph_z`, `eu_as_z`, `eu_cn_ratio_z`, `gee_humedad_rel_pct_z`, `eu_p_z`, `eu_clay_content_z`, `silt_content_z`, and `eu_silt_content_z`. 

This result is consistent with the one obtained from _Ridge_'s coefficients (soil_ph_z and gee_temp_media_C_z in first and second place in both cases), which reinforces the reliability of both variables as robust predictors, regardless of the type of model used.

The chart showing the most important variables can be seen further on in the exported _notebook_, in the "5.- Model explainability (SHAP)" section.

#colbreak()

==== Results on eval.csv <rf-model-resultados>

The mean $R^2$ across the 21 _targets_ is *0.090*, a substantial improvement over _Ridge_'s -0.016. 

_Random Forest_ is, in fact, the single-output model with the best overall performance in the entire thesis. 

On the priority _targets_: *R²=0.5041* (`earthworm_shannon_z`) and *R²=0.5722* (`earthworm_richness_z`), the best results obtained for both _targets_ among all single-output models evaluated. 

On the other hand, `coll_species_richness_z` (-0.5484) is once again, as with _Ridge_, the _target_ with the worst fit.

#ref(<tab-21>) shows the results per _target_ in more detail.

#figure( 
  align(center)[ 
    #table( 
      columns: (auto, auto, auto, auto, auto), 
      align: (left, left, center) , 
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Variable*], 
        table.cell(align: center)[*_Target_*], 
        [*$R^2$*], [*RSME*], [*MAE*]), 
      [*Nematode Shannon*],        [nematode_shannon_z],      [0.1693],  [0.9001], [0.7070], 
      [*Macrofauna Shannon*],       [macro_shannon_z],         [0.3199],  [0.8283], [0.6935], 
      [*Earthworm Shannon*],        [earthworm_shannon_z],     [0.5041],  [0.7029], [0.5055], 
      [*Oribatid mite Shannon*],       [orib_shannon_z],          [0.1794],  [1.0359], [0.8803], 
      [*Mesostigmata Shannon*],  [meso_shannon_z],          [-0.1731], [1.0577], [0.8816], 
      [*Springtail Shannon*],       [coll_shannon_z],          [-0.3489], [0.7358], [0.6129], 
      [*Bacteria Shannon*],        [bac_shannon_z],           [0.0077],  [0.9975], [0.6701], 
      [*Fungi Shannon*],           [fun_shannon_z],           [-0.0455], [1.1698], [0.9399], 
      [*Eukaryote Shannon*],       [euk_shannon_z],           [0.1683],  [0.8844], [0.6227], 
      [*Oomycete Shannon*],        [oomy_shannon_z],          [0.0832],  [1.0010], [0.7279], 
      [*Cercozoan Shannon*],        [cerc_shannon_z],          [-0.0318], [0.9096], [0.6274], 
      [*Macrofauna richness*],       [macro_order_richness_z],  [0.3417],  [0.7431], [0.6316], 
      [*Earthworm richness*],        [earthworm_richness_z],    [0.5722],  [0.5973], [0.4324], 
      [*Oribatid mite richness*],       [orib_species_richness_z], [0.2034],  [1.0679], [0.7166], 
      [*Mesostigmata richness*],  [meso_species_richness_z], [-0.0438], [0.9854], [0.7472], 
      [*Springtail richness*],       [coll_species_richness_z], [-0.5484], [0.6407], [0.5033], 
      [*Bacteria richness (ASV)*],  [bac_asv_richness_z],      [0.0042],  [1.0965], [0.8126], 
      [*Fungi richness (ASV)*],     [fun_asv_richness_z],      [-0.0256], [1.0915], [0.8189], 
      [*Eukaryote richness (ASV)*], [euk_asv_richness_z],      [0.2520],  [0.7022], [0.5142], 
      [*Oomycete richness (ASV)*],  [oomy_asv_richness_z],     [0.1843],  [0.9071], [0.7446], 
      [*Cercozoan richness (ASV)*],  [cerc_asv_richness_z],     [0.1250],  [0.9229], [0.7550], 
      )], 
      caption: [_Random Forest_ (single-output) results on eval.csv, per _target_.], 
      kind: table 
    )<tab-21>

#let file = "../media/anexos/rf_model.pdf"
#let total_pages = 10 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== Multi-output _Random Forest_ Model <rf-multi-model>

==== Fundamentals and configuration <rf-multi-model-fundamentos>

This variant trains a single `RandomForestRegressor` that predicts the 21 _targets_ simultaneously, taking advantage of `scikit-learn`'s native support for a multivariate `y`: each split of each tree is decided by jointly considering the 21 _targets_, which allows correlations between biological groups to be captured directly in the tree structure, without needing an explicit chaining mechanism.

Since it cannot have different hyperparameters per _target_ (a single forest serves all 21 at once), hyperparameter search is likewise carried out per _target_ via `RandomizedSearchCV`, but the final result is resolved through an R²-weighted consensus: each _target_ "votes" for its optimal combination with a weight proportional to its own cross-validation $R^2$, meaning that _targets_ with higher $R^2$ will have more influence than those with a smaller value.  

The resulting consensus can be seen in #ref(<tab-22>):

#figure(
  align(center)[
    #table( 
      columns: (auto, auto), 
      align: (left, center), 
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
      table.header( [*Hyperparameter*], [*Consensus value*]), 
      [*n_estimators*],      [292], 
      [*max_depth*],         [6], 
      [*min_samples_split*], [14], 
      [*min_samples_leaf*],  [5], 
      [*max_features*],      [log2], 
      [*ccp_alpha*],         [≈ 0.00125], )
  ],
  caption: [Hyperparameter consensus in multi-output _Random Forest_.],
  kind: table
)<tab-22>

It is interesting that the consensus limits depth to only 6 levels (versus the maximum of 20 allowed in the search), which suggests that, having to serve all 21 _targets_ simultaneously, the model prioritizes a shallower, more generalist tree structure, instead of overfitting to the particularities of a specific _target_.

It should be noted that the parameter grid used for the hyperparameter search is identical to the one used in #link(<rf-model>)[*_Random Forest_*].

==== Training <rf-multi-model-entrenamiento>

Like the single-output _Random Forest_, this variant depends on the random seed of the bootstrap and of the variable selection at each split. An ensemble of 5 models is trained with seeds `RANDOM_STATE` to `RANDOM_STATE+4`, whose predictions are averaged at inference. Since it is a single multi-output forest per seed (not one per _target_), the full ensemble requires only 5 `.pkl` models, compared to the 105 of the single-output variant.

Repeated cross-validation on `X_train`, evaluated globally across the 21 _targets_ jointly, shows a `Train-CV` difference of 0.166 (training $R^2$ 0.307 versus CV $R^2$ 0.142), above the 0.15 warning threshold. 

Unlike the single-output _Random Forest_, where practically all _targets_ showed an individual warning, here the hyperparameter consensus (with a more conservative depth) somewhat moderates overfitting, although it does not eliminate it entirely.

#colbreak()

==== Explainability and most relevant variables <rf-multi-model-explicabilidad>

*SHAP* values are calculated on `X_train`, averaging the absolute value across the 21 _targets_. The top-10 most relevant variables is: `soil_ph_z`, `gee_temp_media_C_z`, `eu_as_z`, `eu_ph_z`, `p_z`, `gee_humedad_rel_pct_z`, `eu_cn_ratio_z`, `eu_p_z`, `eu_clay_content_z`, and `dem_elevacion_m_z`. 

This ranking is practically identical to the one obtained by the single-output _Random Forest_, with the same two variables in first and second place, which confirms that the relevance of `soil_ph_z` and `gee_temp_media_C_z` is a property of the dataset itself and not an artifact of a specific model configuration.

The chart showing the most important variables can be seen further on in the exported _notebook_, in the "5.- Model explainability (SHAP)" section.

==== Results on eval.csv <rf-multi-model-resultados>

With a mean $R^2$ of *0.0964*, multi-output _Random Forest_ is, of the eight models evaluated in this thesis, the one that obtains the *best overall average* $R^2$ on `eval.csv`, slightly above even its own single-output variant (0.090). On the priority _targets_ it obtains *R²=0.4160* (`earthworm_shannon_z`) and *R²=0.4509* (`earthworm_richness_z`), somewhat below what was achieved by the single-output _Random Forest_ for these two specific _targets_. 

This suggests that, while sharing the tree structure among the 21 _targets_ improves the overall average, probably because it helps _targets_ with less individual signal, it may do so at the cost of a slight loss of specific accuracy on the two _targets_ with the most inherent predictive signal in the dataset.

#ref(<tab-23>) shows the results per _target_ after training the model.

#figure( 
  align(center)[ 
    #table( 
      columns: (auto, auto, auto), 
      align: (left, left, center) , 
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Variable*], 
        table.cell(align: center)[*_Target_*], 
        [*$R^2$*]), 
      [*Nematode Shannon*],        [nematode_shannon_z],      [0.1545], 
      [*Macrofauna Shannon*],       [macro_shannon_z],         [0.2000], 
      [*Earthworm Shannon*],        [earthworm_shannon_z],     [0.4160], 
      [*Oribatid mite Shannon*],       [orib_shannon_z],          [0.1693], 
      [*Mesostigmata Shannon*],  [meso_shannon_z],          [-0.1178], 
      [*Springtail Shannon*],       [coll_shannon_z],          [-0.1953], 
      [*Bacteria Shannon*],        [bac_shannon_z],           [0.0290], 
      [*Fungi Shannon*],           [fun_shannon_z],           [-0.0127], 
      [*Eukaryote Shannon*],       [euk_shannon_z],           [0.1378], 
      [*Oomycete Shannon*],        [oomy_shannon_z],          [0.1252], 
      [*Cercozoan Shannon*],        [cerc_shannon_z],          [-0.0041], 
      [*Macrofauna richness*],       [macro_order_richness_z],  [0.2532], 
      [*Earthworm richness*],        [earthworm_richness_z],    [0.4509], 
      [*Oribatid mite richness*],       [orib_species_richness_z], [0.2386], 
      [*Mesostigmata richness*],  [meso_species_richness_z], [-0.0255], 
      [*Springtail richness*],       [coll_species_richness_z], [-0.2920], 
      [*Bacteria richness (ASV)*],  [bac_asv_richness_z],      [0.0044], 
      [*Fungi richness (ASV)*],     [fun_asv_richness_z],      [-0.0068], 
      [*Eukaryote richness (ASV)*], [euk_asv_richness_z],      [0.1903], 
      [*Oomycete richness (ASV)*],  [oomy_asv_richness_z],     [0.1917], 
      [*Cercozoan richness (ASV)*],  [cerc_asv_richness_z],     [0.1171], 
      )], 
      caption: [$R^2$ of multi-output _Random Forest_ on eval.csv, per _target_.], 
      kind: table 
  )<tab-23>

#let file = "../media/anexos/rf_multisalida.pdf"
#let total_pages = 9
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== RegressorChain Model with _Random Forest_ <reg-chain-model>

==== Fundamentals and configuration <reg-chain-model-fundamentos>

RegressorChain (see #link(<regressorchain>)[*RegressorChain*]) chains the predictions of the 21 _targets_: the model first predicts one _target_, and uses that prediction, together with the original variables, as additional input to predict the next one, and so on. 

Unlike multi-output _Random Forest_, where the relationship between _targets_ is learned implicitly within the tree structure, here the correlation between _targets_ is introduced explicitly, as an additional input variable for the later _targets_ in the chain.

The base model at each link of the chain is a `RandomForestRegressor`. Its hyperparameters are tuned only once via RandomizedSearchCV, using the average $R^2$ of the 21 _targets_ simultaneously as the metric. 

The best mean cross-validation $R^2$ obtained in this search was 0.1521, with the following hyperparameters shown in #ref(<tab-24>).

#figure(
  align(center)[
    #table( 
      columns: (auto, auto), 
      align: (left, center), 
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
      table.header([*Hyperparameter*], [*Value*]), 
      [*n_estimators*],      [200], 
      [*min_samples_split*], [15], 
      [*min_samples_leaf*],  [4], 
      [*max_samples*],       [0.7], 
      [*max_features*],      [0.2], )
  ],
  caption: [Hyperparameter consensus in RegressorChain.],
  kind: table
)<tab-24>

==== _Ensemble of Chains_ (ECC) <reg-chain-model-ecc>

The main problem with simple chaining is that the _targets_ at the beginning of the chain have less information available (only the original variables) than those at the end, which further benefit from the predictions of all previous _targets_, so the chosen order conditions the performance of each specific _target_. 

To compensate for this effect, an ensemble of 10 chains is trained `(N_CHAINS=10)`, each with a different random order of the 21 _targets_ (permutation generated with seed `RANDOM_STATE + chain_id`) and its own base model with a different seed as well. The final predictions are obtained by averaging the 10 chains, so that favorable and unfavorable order effects for each _target_ tend to cancel each other out.

==== Training <reg-chain-model-entrenamiento>

Cross-validation of the base model shows overfitting warnings (`Train-CV > 0.15` difference) in several of the _targets_ located in the second half of the default chain order, for example, `coll_species_richness_z` (0.416), `cerc_asv_richness_z` (0.433), or `oomy_asv_richness_z` (0.421), a pattern different from that of the single-output _Random Forest_, where warnings appeared more homogeneously across almost all _targets_.

In a reference chain with the default order, the training $R^2$ of the first _target_ in the chain (nematode_shannon_z, 0.5475) is notably lower than that of a _target_ in a more advanced position such as earthworm_richness_z at position 13 (0.7338).

#colbreak()

==== Explainability and most relevant variables <reg-chain-model-explicabilidad>

The variable importance (SHAP and MDI) of the base model is calculated only for the first _target_ in the chain, being the position of greatest difficulty. The top-10 by MDI for this position is: `sand_content_z`, `silt_content_z`, `soil_ph_z`, `gee_humedad_rel_pct_z`, `gee_temp_media_C_z`, `aggregate_stability_z`, `pb_z`, `eu_water_holding_capacity_z`, `k_z`, and `ni_z`. 

Unlike the rest of the models, here `sand_content_z` (sand content) displaces `soil_ph_z` to third place, which is consistent with the absence of any information from related _targets_ at this position in the chain: the model relies more on the most basic edaphic variables.

The chart showing the most important variables can be seen further on in the exported _notebook_, in the "5.- Chain analysis" section.

==== Results on eval.csv <reg-chain-model-resultados>

With a mean $R^2$ of *0.0809*, RegressorChain falls below multi-output _Random Forest_ (0.0964) but, instead, obtains the best results in the entire thesis on the two priority _targets_: *R²=0.4876* (`earthworm_shannon_z`) and *R²=0.5359* (`earthworm_richness_z`), even outperforming the single-output _Random Forest_. 

This is consistent with the model's underlying hypothesis: by explicitly chaining predictions, _targets_ with more individual signal (such as those for earthworms) can benefit from information provided by related _targets_ positioned earlier in the chain, something multi-output _Random Forest_ only captures indirectly. This is reflected in the #link(<conclusiones>)[*Conclusions*]. #ref(<tab-25>) shows the results per _target_ obtained after training the model.

#figure( 
  align(center)[ 
    #table( 
      columns: (auto, auto, auto), 
      align: (left, left, center), 
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Variable*], 
        table.cell(align: center)[*_Target_*], 
        [*$R^2$*]), 
      [*Nematode Shannon*],        [nematode_shannon_z],      [0.1467], 
      [*Macrofauna Shannon*],       [macro_shannon_z],         [0.2804], 
      [*Earthworm Shannon*],        [earthworm_shannon_z],     [0.4876], 
      [*Oribatid mite Shannon*],       [orib_shannon_z],          [0.2069], 
      [*Mesostigmata Shannon*],  [meso_shannon_z],          [-0.1640], 
      [*Springtail Shannon*],       [coll_shannon_z],          [-0.6087], 
      [*Bacteria Shannon*],        [bac_shannon_z],           [0.0288], 
      [*Fungi Shannon*],           [fun_shannon_z],           [-0.0219], 
      [*Eukaryote Shannon*],       [euk_shannon_z],           [0.1624], 
      [*Oomycete Shannon*],        [oomy_shannon_z],          [0.0913], 
      [*Cercozoan Shannon*],        [cerc_shannon_z],          [-0.0006], 
      [*Macrofauna richness*],       [macro_order_richness_z],  [0.4069], 
      [*Earthworm richness*],        [earthworm_richness_z],    [0.5359], 
      [*Oribatid mite richness*],       [orib_species_richness_z], [0.2026], 
      [*Mesostigmata richness*],  [meso_species_richness_z], [-0.0400], 
      [*Springtail richness*],       [coll_species_richness_z], [-0.5799], 
      [*Bacteria richness (ASV)*],  [bac_asv_richness_z],      [-0.0052], 
      [*Fungi richness (ASV)*],     [fun_asv_richness_z],      [-0.0186], 
      [*Eukaryote richness (ASV)*], [euk_asv_richness_z],      [0.2690], 
      [*Oomycete richness (ASV)*],  [oomy_asv_richness_z],     [0.2019], 
      [*Cercozoan richness (ASV)*],  [cerc_asv_richness_z],     [0.1171], 
    )], 
    caption: [$R^2$ of RegressorChain (10-chain ensemble) on eval.csv, per _target_.], 
    kind: table, 
  )<tab-25>

#let file = "../media/anexos/regressorchain.pdf"
#let total_pages = 10 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== XGBoost Model <xgboost-model>

==== Fundamentals and configuration <xgboost-model-fundamentos>

XGBoost (see #link(<xgboost>)[*XGBoost Model*]) is trained, as with _Random Forest_, in its single-output variant: an independent model per _target_, each with its own hyperparameter search via `RandomizedSearchCV` on `X_train`.

The _notebook_ incorporates an automatic *GPU/CUDA* detection cell: if the system has an NVIDIA GPU with CUDA drivers, XGBoost is configured to use *`tree_method='hist'`* together with *`device='cuda'`*. Otherwise, *`tree_method='hist'`* is used on *CPU*. 

The exported version of the _notebook_ shows that CUDA was detected without issues.

The hyperparameter search space is deliberately restricted toward conservative models, given the small size of the _dataset_:

- *n_estimators:* 50, 100, 150.
- *max_depth:* 2, 3.
- *learning_rate:* 0.01, 0.05.
- *subsample / colsample_bytree:* 0.4-0.6 / 0.3-0.5.
- *gamma:* 1.0, 5.0, 10.0.
- *min_child_weight:* 10, 20, 30.
- *reg_alpha / reg_lambda:* L1 and L2 regularization, with values 5-20 and 10-50 respectively.
- *grow_policy:* depthwise.

This combination of shallow trees, aggressive subsampling, and strong regularization directly responds to the limitation of having only 300 training samples: without these restrictions, XGBoost tends to overfit quickly.

==== Training <xgboost-model-entrenamiento>

Like _Random Forest_, XGBoost depends on the random seed, so an ensemble of 5 models per _target_ is trained `(NUM_EXPERTOS=5)`, varying only the seed, and averaging their predictions at inference.

Repeated cross-validation on `X_train` shows overfitting warnings in 19 of the 21 _targets_, a pattern similar to that of the single-output _Random Forest_, although with somewhat smaller `Train-CV` differences in several _targets_, suggesting that the strong regularization applied in the search space slightly moderates overfitting without fully eliminating it.

==== Explainability and most relevant variables <xgboost-model-explicabilidad>

Unlike _Random Forest_, in this _notebook_ SHAP is calculated only on the two priority _targets_ (`earthworm_shannon_z` and `earthworm_richness_z`), instead of on the complete set of 21 _targets_, so a global variable ranking comparable to that of the rest of the models is not available.

The chart showing the most important variables can be seen further on in the exported _notebook_, in the "5.- Model explainability (SHAP)" section.

#colbreak()

==== Results on eval.csv <xgboost-model-resultados>

The mean $R^2$ across the 21 _targets_ is *0.067*, slightly below the single-output _Random Forest_ (0.090) but well above _Ridge_. 

On the priority _targets_: *R²=0.4946* (`earthworm_shannon_z`) and *R²=0.5171* (`earthworm_richness_z`).

#ref(<tab-26>) shows the results per _target_ obtained after training the model.

#figure( 
  align(center)[ 
    #table( 
      columns: (auto, auto, auto, auto, auto), 
      align: (left, left, center, center, center), 
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Variable*], 
        table.cell(align: center)[*_Target_*], 
        [*$R^2$*], [*RMSE*], [*MAE*]), 
      [*Nematode Shannon*],        [nematode_shannon_z],      [0.1637],  [0.9032], [0.7152], 
      [*Macrofauna Shannon*],       [macro_shannon_z],         [0.2601],  [0.8639], [0.7383], 
      [*Earthworm Shannon*],        [earthworm_shannon_z],     [0.4946],  [0.7096], [0.5336], 
      [*Oribatid mite Shannon*],       [orib_shannon_z],          [0.1147],  [1.0760], [0.9105], 
      [*Mesostigmata Shannon*],  [meso_shannon_z],          [-0.1868], [1.0639], [0.8782], 
      [*Springtail Shannon*],       [coll_shannon_z],          [-0.3312], [0.7309], [0.5941], 
      [*Bacteria Shannon*],        [bac_shannon_z],           [0.0092],  [0.9968], [0.6707], 
      [*Fungi Shannon*],           [fun_shannon_z],           [-0.0206], [1.1559], [0.9385], 
      [*Eukaryote Shannon*],       [euk_shannon_z],           [0.0912],  [0.9245], [0.6622], 
      [*Oomycete Shannon*],        [oomy_shannon_z],          [0.0965],  [0.9937], [0.7411], 
      [*Cercozoan Shannon*],        [cerc_shannon_z],          [-0.0414], [0.9138], [0.6353], 
      [*Macrofauna richness*],       [macro_order_richness_z],  [0.3082],  [0.7617], [0.6447], 
      [*Earthworm richness*],        [earthworm_richness_z],    [0.5171],  [0.6346], [0.4842], 
      [*Oribatid mite richness*],       [orib_species_richness_z], [0.1259],  [1.1186], [0.7501], 
      [*Mesostigmata richness*],  [meso_species_richness_z], [-0.0592], [0.9927], [0.7503], 
      [*Springtail richness*],       [coll_species_richness_z], [-0.5803], [0.6472], [0.5071], 
      [*Bacteria richness (ASV)*],  [bac_asv_richness_z],      [0.0014],  [1.0980], [0.8196], 
      [*Fungi richness (ASV)*],     [fun_asv_richness_z],      [-0.0242], [1.0907], [0.8221], 
      [*Eukaryote richness (ASV)*], [euk_asv_richness_z],      [0.1671],  [0.7409], [0.5285], 
      [*Oomycete richness (ASV)*],  [oomy_asv_richness_z],     [0.1776],  [0.9108], [0.7459], 
      [*Cercozoan richness (ASV)*],  [cerc_asv_richness_z],     [0.1227],  [0.9241], [0.7506], 
      )], 
      caption: [XGBoost (single-output, 5-model ensemble) results on eval.csv, per _target_.], 
      kind: table     
  )<tab-26>

#let file = "../media/anexos/xgboost_model.pdf"
#let total_pages = 9
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== Multi-output XGBoost Models <xgb-multi-model>

==== Fundamentals and configuration <xgb-multi-model-fundamentos>

Available since XGBoost version 1.7 via the `multi_strategy='multi_output_tree'` parameter, this variant builds, at each boosting iteration, a single tree that predicts all 21 _targets_ at once, instead of XGBoost's default behavior. As with multi-output _Random Forest_, this allows the tree splits to capture shared relationships between _targets_ directly in their structure.

It shares the same GPU/CUDA detection cell as the single-output variant, and since it cannot have a different hyperparameter space per _target_, it follows the same consensus strategy described for multi-output _Random Forest_: per-_target_ search followed by an R²-weighted combination.

As in the single-output variants, an ensemble of several models (5 experts) is trained to reduce prediction variance.

==== Training <xgb-multi-model-entrenamiento>

Global cross-validation on `X_train` shows a `Train-CV` difference of 0.5423, well above the 0.15 warning threshold and notably higher than the 0.166 obtained by multi-output _Random Forest_ for the same type of global evaluation. 

This indicates that, despite the regularization applied in the search space, XGBoost's boosting mechanism combined with the `multi_output_tree` strategy tends to memorize the training set more easily when it must serve all 21 _targets_ at once, compared to an equivalent _Random Forest_ forest.

==== Explainability and most relevant variables <xgb-multi-model-explicabilidad>

Unlike the single-output variant, where SHAP was only calculated on the two priority _targets_, here a global importance ranking is available. 

The top-10 by permutation importance is: `soil_ph_z`, `p_z`, `gee_temp_media_C_z`, `dem_elevacion_m_z`, `soil_moisture_z`, `eu_as_z`, `eu_p_z`, `k_z`, `gee_humedad_rel_pct_z`, and `dem_orientacion_deg_z`. 

The ranking by XGBoost's intrinsic gain (XGBoost gain) largely matches the permutation-based one for the top positions, also placing `soil_ph_z` first, which, together with the rest of the models in this appendix, reinforces the robustness of this variable as the most influential individual predictor of the entire thesis.

The chart showing the most important variables can be seen further on in the exported _notebook_, in the "5.- Variable importance (SHAP)" section.

#colbreak()

==== Results on eval.csv <xgb-multi-model-resultados>

With a mean $R^2$ of *0.0835*, multi-output XGBoost ranks second in this thesis's global $R^2$ ranking, behind multi-output _Random Forest_ (0.0964) but ahead of RegressorChain (0.0809) and single-output XGBoost (0.067).

On the priority _targets_, it obtains its best results within the XGBoost family: *R²=0.5375* (`earthworm_shannon_z`) and *R²=0.5893* (`earthworm_richness_z`), the latter being the second-best result in the entire thesis for `earthworm_richness_z`, only behind RegressorChain (0.5359).

#ref(<tab-27>) shows the results per _target_ of the trained model.

#figure( 
  align(center)[ 
    #table( 
      columns: (auto, auto, auto, auto, auto), 
      align: (left, left, center, center, center), 
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Variable*], 
        table.cell(align: center)[*_Target_*], 
        [*$R^2$*], [*RMSE*], [*MAE*]), 
        [*Nematode Shannon*],        [nematode_shannon_z],      [0.2228],  [0.8707], [0.6737], 
        [*Macrofauna Shannon*],       [macro_shannon_z],         [0.3771],  [0.7927], [0.6529], 
        [*Earthworm Shannon*],        [earthworm_shannon_z],     [0.5375],  [0.6788], [0.4725], 
        [*Oribatid mite Shannon*],       [orib_shannon_z],          [0.2275],  [1.0051], [0.8385], 
        [*Mesostigmata Shannon*],  [meso_shannon_z],          [-0.2861], [1.1075], [0.8883], 
        [*Springtail Shannon*],       [coll_shannon_z],          [-0.3229], [0.7286], [0.5647], 
        [*Bacteria Shannon*],        [bac_shannon_z],           [-0.0151], [1.0089], [0.6857], 
        [*Fungi Shannon*],           [fun_shannon_z],           [-0.0502], [1.1725], [0.9306], 
        [*Eukaryote Shannon*],       [euk_shannon_z],           [0.0886],  [0.9259], [0.6549], 
        [*Oomycete Shannon*],        [oomy_shannon_z],          [0.0620],  [1.0124], [0.7385], 
        [*Cercozoan Shannon*],        [cerc_shannon_z],          [-0.0330], [0.9101], [0.6371], 
        [*Macrofauna richness*],       [macro_order_richness_z],  [0.4013],  [0.7086], [0.5880], 
        [*Earthworm richness*],        [earthworm_richness_z],    [0.5893],  [0.5852], [0.4240], 
        [*Oribatid mite richness*],       [orib_species_richness_z], [0.2800],  [1.0152], [0.6813], 
        [*Mesostigmata richness*],  [meso_species_richness_z], [-0.1146], [1.0183], [0.7689], 
        [*Springtail richness*],       [coll_species_richness_z], [-0.6465], [0.6606], [0.4997], 
        [*Bacteria richness (ASV)*],  [bac_asv_richness_z],      [0.0155],  [1.0902], [0.8042], 
        [*Fungi richness (ASV)*],     [fun_asv_richness_z],      [-0.0662], [1.1129], [0.8448], 
        [*Eukaryote richness (ASV)*], [euk_asv_richness_z],      [0.2233],  [0.7155], [0.5091], 
        [*Oomycete richness (ASV)*],  [oomy_asv_richness_z],     [0.1650],  [0.9178], [0.7293], 
        [*Cercozoan richness (ASV)*],  [cerc_asv_richness_z],     [0.0983],  [0.9369], [0.7733], )], 
    caption: [Multi-output XGBoost (ensemble) results on eval.csv, per _target_.], 
    kind: table 
  )<tab-27>

#let file = "../media/anexos/xgb_multisalida.pdf"
#let total_pages = 11 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== Multi-output MLP Models <mlp-multi>

==== Fundamentals and configuration <mlp-multi-fundamentos>

The multilayer perceptron (see #link(<redes-neuronales>)[*Neural networks*]), implemented on PyTorch, represents the only deep learning approach in this thesis. 

The architecture (*MLPMultiSalida*) is a fully connected dense network: each hidden layer combines a linear transformation, a non-linear activation, and a Dropout layer for regularization. The output layer is linear and has 21 neurons, one per _target_, all of them sharing the same hidden layers. 

It is trained with the *Adam optimizer* and the *standard MSE loss function*, calculated jointly over the 21 _targets_.

Unlike tree-based models, here _tuning_ does not search only for training hyperparameters but also for the network architecture itself.

6 different configurations were evaluated, varying the size of the hidden layers (from [32, 16] to [64, 16, 8]), the dropout rate (0.2-0.4), the learning rate, the number of epochs, and the weight_decay (L2 regularization of the Adam optimizer itself). 

The best configuration obtained can be seen in #ref(<tab-28>).

#figure(
  align(center)[
    #table( 
      columns: (20%, 20%), 
      align: (left, center), 
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Hyperparameter*], 
        [*Value*]), 
          [*Hidden layers*], [[128, 32]], 
          [*dropout*],       [0.3], 
          [*lr*],            [0.0005], 
          [*epochs*],        [250], 
          [*batch_size*],    [16], 
          [*weight_decay*],  [0.001], 
    )
  ],
  caption: [Hyperparameter consensus in Multi-output MLP.],
  kind: table
)<tab-28>

==== Training <mlp-multi-entrenamiento>

Unlike tree-based models, this _notebook_ does not apply explicit `RepeatedKFold`-type cross-validation: given the computational cost of retraining a neural network for each fold and each of the 6 configurations evaluated, architecture selection relies on the fixed `train.csv/test.csv` split, monitoring the loss curve (training vs. validation) per epoch to detect overfitting. 

Being a deterministic model once the weight initialization seed is fixed, no ensemble of several seeds is trained as in _Random Forest_ or XGBoost, but rather a single model with the winning configuration.

==== Explainability and most relevant variables <mlp-multi-explicabilidad>

Since neural networks lack an intrinsic importance measure like trees do, permutation importance is used on a reference model trained on the entirety of `X_train`. 

The resulting top-10 is the following: `soil_ph_z`, `gee_temp_media_C_z`, `dem_elevacion_m_z`, `eu_p_z`, `eu_ph_z`, `gee_humedad_rel_pct_z`, `gee_ndvi_verano_z`, `silt_content_z`, `bulk_density_z`, `clay_content_z`. 

It again places `soil_ph_z` and `gee_temp_media_C_z` in first and second place, exactly as with _Ridge_ and with _Random Forest_, which further reinforces the robustness of both variables as predictors of the problem, regardless of the type of model used.

The chart showing the most important variables can be seen further on in the exported _notebook_, in the "5.- Variable importance" section.

==== Results on eval.csv <mlp-multi-resultados>

With a mean $R^2$ of *-0.038*, the multi-output MLP falls below the three tree-based models and also below the _Ridge_ model. 

On the priority _targets_ it obtains *R²=0.4264* (`earthworm_shannon_z`) and *R²=0.5176* (`earthworm_richness_z`), reasonable results even though overall performance is penalized by very negative performance on several minority _targets_, in particular `coll_species_richness_z` (R²=-1.4628), by far the worst individual result obtained by any model on any _target_ in this entire thesis. 

This behavior is consistent with the limitation noted in the _notebook_'s own introduction: neural networks generally need more training data to generalize well, especially on the _targets_ with less predictive signal.

#ref(<tab-29>) shows the results per _target_ obtained after training the model.

#figure( 
  align(center)[ 
    #table( 
      columns: (auto, auto, auto), 
      align: (left, left, center) , 
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Variable*], 
        table.cell(align: center)[*_Target_*], 
        [*$R^2$*]),  
        [*Nematode Shannon*],        [nematode_shannon_z],      [0.1180], 
        [*Macrofauna Shannon*],       [macro_shannon_z],         [0.2571], 
        [*Earthworm Shannon*],        [earthworm_shannon_z],     [0.4264], 
        [*Oribatid mite Shannon*],       [orib_shannon_z],          [0.2356], 
        [*Mesostigmata Shannon*],  [meso_shannon_z],          [-0.4898], 
        [*Springtail Shannon*],       [coll_shannon_z],          [-0.8227], 
        [*Bacteria Shannon*],        [bac_shannon_z],           [-0.0854], 
        [*Fungi Shannon*],           [fun_shannon_z],           [-0.0757], 
        [*Eukaryote Shannon*],       [euk_shannon_z],           [0.1453],  
        [*Oomycete Shannon*],        [oomy_shannon_z],          [0.1534], 
        [*Cercozoan Shannon*],        [cerc_shannon_z],          [-0.1361], 
        [*Macrofauna richness*],       [macro_order_richness_z],  [0.3525], 
        [*Earthworm richness*],        [earthworm_richness_z],    [0.5176], 
        [*Oribatid mite richness*],       [orib_species_richness_z], [0.2596], 
        [*Mesostigmata richness*],  [meso_species_richness_z], [-0.2753], 
        [*Springtail richness*],       [coll_species_richness_z], [-1.4628], 
        [*Bacteria richness (ASV)*],  [bac_asv_richness_z],      [-0.1464], 
        [*Fungi richness (ASV)*],     [fun_asv_richness_z],      [0.0145], 
        [*Eukaryote richness (ASV)*], [euk_asv_richness_z],      [0.2164], 
        [*Oomycete richness (ASV)*],  [oomy_asv_richness_z],     [0.0113], 
        [*Cercozoan richness (ASV)*],  [cerc_asv_richness_z],     [-0.0120], 
        )], 
    caption: [$R^2$ of the multi-output MLP on eval.csv, per _target_.], 
    kind: table 
  )<tab-29>

#let file = "../media/anexos/mlp_multisalida.pdf"
#let total_pages = 8 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== MLP Models with custom loss function <mlp-custom-loss>

==== Fundamentals and configuration <mlp-custom-loss-fundamentos>

This variant extends the previous multi-output MLP with a custom loss function (`CorrelationAwareLoss`) that combines two components:

$ L(y,hat(y)) = "MSE"(y,hat(y)) + lambda_"corr" parallel "Corr"(y) - "Corr"(hat(y)) parallel_F $

The first term is the *standard MSE*, which minimizes the prediction error of each _target_ separately. The second penalizes the difference (*Frobenius norm*) between the correlation matrix of the current batch's predictions and the correlation matrix of the real values of the same batch: if the model predicts, for example, high earthworm diversity together with very low springtail diversity when both normally co-vary in the real data, this term penalizes that inconsistency, even if the individual error (MSE) of each _target_ separately is low. 

The `lambda_corr` parameter controls the relative weight of this penalty against the MSE (`lambda_corr=0` is equivalent to pure MSE).

_Tuning_ explores 10 configurations combining architecture, training hyperparameters, and different values of `lambda_corr` (from 0.0 to 0.5). The result of the _tuning_ is, in itself, one of the most relevant findings of this _notebook_.

#ref(<tab-30>) shows the different sets of hyperparameters tested and the results of each, with the best $R²$ value shown in bold.

#figure(
  align(center)[
    #table( 
      columns: (auto, auto, auto, auto), 
      align: (center, center, center, center), 
      fill: (col, row) => if row == 0 { rgb("d6e3da") }, 
      table.header([*Hidden layers*], [*lambda_corr*], [*weight_decay*], [*Validation $R²$*]), 
        [[32, 16]],      [0.0],  [0.01],  [0.1151], 
        [[64, 32]],      [0.0],  [0.01],  [*0.1495*], 
        [[64, 32]],      [0.05], [0.005], [0.1202], 
        [[64, 32]],      [0.1],  [0.005], [0.1321], 
        [[128, 64]],     [0.05], [0.002], [0.1375], 
        [[128, 64]],     [0.2],  [0.002], [0.1185], 
        [[128, 32]],     [0.1],  [0.001], [0.1419], 
        [[128, 32]],     [0.3],  [0.002], [0.1092], 
        [[64, 16, 8]],   [0.1],  [0.001], [0.1186], 
        [[64, 16, 8]],   [0.5],  [0.005], [0.0071], 
        [[128, 64, 32]], [0.2],  [0.005], [0.0304], )
  ],
  caption: [Architecture combinations for Custom Loss MLP.],
  kind: table
)<tab-30>

The _tuning_'s winning configuration was `hidden=[64, 32]` with `lambda_corr=0.0`, that is: of all the combinations tested, the one that obtained the best validation $R^2$ was the one equivalent to pure MSE, with no correlation penalty active. 

This indicates that, with the dataset size available in this thesis, the additional correlation-coherence term did not provide a measurable improvement over standard MSE and even worsened the result in most configurations where it was activated.

#colbreak()

==== Training <mlp-custom-loss-entrenamiento>

As with the standard multi-output MLP, no explicit cross-validation is applied: the architecture is selected by directly comparing the 10 _tuning_ configurations on the fixed training/validation split, and a single final model is trained with the winning configuration (no seed ensembling).

In addition to the usual error metrics, this _notebook_ calculates the mean difference between the real correlation matrix and the predicted correlation matrix as a direct indicator of whether the custom loss function is achieving its objective. On `X_train`, this mean difference is *0.1131*.

==== Explainability and most relevant variables <mlp-custom-loss-explicabilidad>

As with the standard multi-output MLP, permutation importance is used on `X_train`, this time calculated globally across the 21 _targets_. 

The resulting top-10 is: `soil_ph_z`, `gee_humedad_rel_pct_z`, `eu_ph_z`, `dem_elevacion_m_z`, `eu_p_z`, `gee_ndvi_verano_z`, `gee_temp_media_C_z`, `eu_cn_ratio_z`, `eu_zn_z`, and `silt_content_z`. 

`soil_ph_z` retains its first place compared to the standard multi-output MLP, although with considerably higher relative importance (0.165 versus 0.135), which suggests that, by reinforcing coherence between _targets_, the model ends up relying even more on the individual variable with the greatest predictive power in the set.

The chart showing the most important variables can be seen further on in the exported _notebook_, in the "5.- Variable importance" section.

==== Results on eval.csv <mlp-custom-loss-resultados>

With a mean $R^2$ of *-0.1316*, this is the model with the *worst overall performance* of the eight evaluated in this thesis, below even the standard multi-output MLP (-0.038) from which it derives. 

This is consistent with the result of the _tuning_ itself: having selected `lambda_corr=0.0` as the optimal configuration, the final model is, in practice, equivalent to a multi-output MLP with a slightly different architecture ([64,32] instead of [128,32]) and fewer training epochs (150 instead of 250), without the correlation penalty ever being applied effectively. 

On the priority _targets_ it obtains *R²=0.3750* (`earthworm_shannon_z`) and *R²=0.4671* (`earthworm_richness_z`), both below what was achieved by the standard multi-output MLP. The `coll_species_richness_z` _target_ is once again the most problematic, with an *R²=-2.2411*, the worst individual result in this entire thesis.

#colbreak()

#ref(<tab-31>) shows the results obtained per _target_ after training the model.

#figure( 
  align(center)[ 
    #table( 
      columns: (auto, auto, auto), 
      align: (left, left, center) , 
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Variable*], 
        table.cell(align: center)[*_Target_*], 
        [*$R^2$*]), 
        [*Nematode Shannon*],        [nematode_shannon_z],      [0.0903], 
        [*Macrofauna Shannon*],       [macro_shannon_z],         [0.2676], 
        [*Earthworm Shannon*],        [earthworm_shannon_z],     [0.3750], 
        [*Oribatid mite Shannon*],       [orib_shannon_z],          [0.2216], 
        [*Mesostigmata Shannon*],  [meso_shannon_z],          [-0.6189], 
        [*Springtail Shannon*],       [coll_shannon_z],          [-1.3439], 
        [*Bacteria Shannon*],        [bac_shannon_z],           [-0.1004], 
        [*Fungi Shannon*],           [fun_shannon_z],           [-0.0842], 
        [*Eukaryote Shannon*],       [euk_shannon_z],           [0.0868], 
        [*Oomycete Shannon*],        [oomy_shannon_z],          [0.0588], 
        [*Cercozoan Shannon*],        [cerc_shannon_z],          [-0.1194], 
        [*Macrofauna richness*],       [macro_order_richness_z],  [0.3759], 
        [*Earthworm richness*],        [earthworm_richness_z],    [0.4671], 
        [*Oribatid mite richness*],       [orib_species_richness_z], [0.2542], 
        [*Mesostigmata richness*],  [meso_species_richness_z], [-0.3462], 
        [*Springtail richness*],       [coll_species_richness_z], [-2.2411], 
        [*Bacteria richness (ASV)*],  [bac_asv_richness_z],      [-0.1680], 
        [*Fungi richness (ASV)*],     [fun_asv_richness_z],      [0.0027], 
        [*Eukaryote richness (ASV)*], [euk_asv_richness_z],      [0.1902], 
        [*Oomycete richness (ASV)*],  [oomy_asv_richness_z],     [-0.0546], 
        [*Cercozoan richness (ASV)*],  [cerc_asv_richness_z],     [-0.0770], 
      )], 
    caption: [$R^2$ of the MLP with custom loss on eval.csv, per _target_.], 
    kind: table 
  )<tab-31>

#let file = "../media/anexos/mlp_custom_loss.pdf"
#let total_pages = 9
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}
