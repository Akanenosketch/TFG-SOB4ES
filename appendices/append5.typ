== Tests carried out (Appendix V) <pruebas-llevadas-a-cabo>

This appendix indicates the additional tests carried out and the results they have shown.
All these tests, together with their iterations or phases, have been carried out on independent branches, so the results can be compared independently within the GitHub repository. The branch distribution can be seen in #link(<dist-ramas-y-notebooks>)[*Appendix VI*]. 

It should be noted that hyperparameter tuning for each model is not counted as an independent test, since the combination with the highest validation $R²$ is always chosen; it is not an experiment with an open-ended result that could lead to a discussion, but rather a routine optimization step.

=== Variable elimination test <prueba-1>

The objective of this first test is to evaluate whether all the selected variables, a total of 34 within `FEATURES_AUTORIZADAS`, provide real predictive capacity, or whether there are redundant or low-weight variables whose removal simplifies the model without harming, or even improving, its performance.

This is done by evaluating the 21 target variables, not only on the reference _targets_ (`earthworm_shannon` and `earthworm_richness`).

To decide which variables are candidates for removal, the importance criteria already calculated in the modeling _notebooks_ themselves are used: the _Ridge_ coefficient (`|coef_|`, per _target_ and aggregated as a global average) and, for _Random Forest_/RegressorChain, the MDI importance and SHAP (`TreeExplainer`) on the first model in the chain. Variables that consistently appear in the _bottom-10_ of both criteria are discarded.

On the base set of 34 variables, several steps are tested, retraining the 8 _pipeline_ models at each step (same `random_state=42` and hyperparameters already optimized for the base configuration, without re-tuning, in order to isolate the effect of the variables) and evaluating on the 21 _targets_. The three low-importance candidates identified as _bottom-10_ at the intersection of criteria (`cu_z`, `ni_z`, and `mo_z`) are removed both individually and in combination (`cu_z`+`ni_z`, `cu_z`+`mo_z`, `mo_z`+`ni_z`, and all three at once).

As can be seen in #ref(<tab-59>) and in #ref(<fig-23>), the results of the variable elimination are shown across all its iterations.

#figure(
  table(
    columns: 9,
    align: (left+horizon, center+horizon, center+horizon, center+horizon, center+horizon, center+horizon, center+horizon, center+horizon, center+horizon),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
    table.header(
      [*Model*], [*_Baseline_*], [*w/o cu_z*], [*w/o ni_z*], [*w/o cu_z\ +ni_z*], [*w/o mo_z*], [*w/o cu_z\ +mo_z*], [*w/o mo_z\ +ni_z*], [*w/o cu_z\ +mo_z\ +ni_z*],
    ),
    [*_Ridge_*],               [-0.016], [-0.016], [-0.013], [-0.013], [-0.024], [-0.027], [-0.021], [-0.026],
    [*_Random Forest_*],     [0.090],  [0.089],  [0.094],  [0.087],  [0.096],  [0.087],  [0.092],  [0.091],
    [*RF multi-output*],      [0.096],  [0.090],  [0.091],  [0.097],  [0.091],  [0.098],  [0.096],  [0.098],
    [*XGBoost*],             [0.067],  [0.069],  [0.068],  [0.067],  [0.072],  [0.068],  [0.067],  [0.068],
    [*Multi-output XGBoost*], [0.084],  [0.078],  [0.083],  [0.080],  [0.088],  [0.081],  [0.079],  [0.080],
    [*RegressorChain*],      [0.081],  [0.078],  [0.080],  [0.076],  [0.081],  [0.078],  [0.079],  [0.083],
    [*MLP multi-output*],     [0.002],  [-0.009], [-0.080], [-0.010], [-0.029], [0.047],  [-0.063], [0.055],
    [*MLP _custom loss_*],     [-0.098], [-0.021], [-0.080], [-0.020], [-0.036], [-0.081], [-0.105], [-0.043],
  ),
  caption: [Aggregated $R²$ results (average across the 21 _targets_) by model and variable-elimination variant.],
  kind: table
)<tab-59>

#figure(
  image("../media/heatmap_var_elimination.png"),
  caption: [$R²$ heatmap by model and variable-elimination variant, with the Δ relative to the _baseline_ for each cell.],
  kind: image
)<fig-23>

For the two priority _targets_, the results barely change compared to the _baseline_; these results can be seen in #ref(<tab-60>):

#figure(
  table(
    columns: 5,
    align: (left+horizon, center+horizon, center+horizon, center+horizon, center+horizon),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
    table.header(
      [*Model*], [*Shannon R²\ (_Baseline_)*], [*Shannon R²\ (w/o cu_z + mo_z + ni_z)*], [*Richness R²\ (_Baseline_)*], [*Richness R²\ (w/o cu_z + mo_z + ni_z)*],
    ),
    [*_Ridge_*],               [0.2395], [0.2430], [0.2789], [0.2775],
    [*_Random Forest_*],     [0.5041], [0.5081], [0.5722], [0.5620],
    [*RF multi-output*],      [0.4160], [0.4178], [0.4509], [0.4581],
    [*XGBoost*],             [0.4946], [0.5012], [0.5171], [0.5124],
    [*Multi-output\ XGBoost*], [0.5375], [0.5482], [0.5893], [0.5960],
    [*RegressorChain*],      [0.4876], [0.4742], [0.5359], [0.5242],
    [*MLP multi-output*],     [0.3583], [0.4029], [0.4539], [0.4809],
    [*MLP _custom loss_*],     [0.3438], [0.3776], [0.4543], [0.4551],
  ),
  caption: [$R²$ on the two priority _targets_ (`earthworm_shannon_z`, `earthworm_richness_z`) for the _baseline_ and the variant without `cu_z+mo_z+ni_z`.],
  kind: table
)<tab-60>

The *tree-based models* (_Random Forest_, XGBoost, RegressorChain, in both variants) maintain a stable aggregated $R²$ between 0.07 and 0.10 regardless of which low-importance variables are removed, so the choice between `cu_z`, `ni_z`, and `mo_z` (or their combinations) barely affects them. 

_Ridge_ always remains at low or negative values, consistent with its inability to capture non-linear relationships across most of the 21 _targets_. The two MLPs are the most sensitive, fluctuating between -0.10 and +0.06 with no clear pattern, which points more toward training instability than a real effect from the removed variables.

#colbreak()

The most relevant finding of this test, however, is not about the variables but about the _targets_: the mean $R²$ across the 21 _targets_ is substantially lower than the $R²$ on the two priority earthworm _targets_ (e.g. RF multi-output: ~0.09-0.10 aggregated versus ~0.42-0.46 on Shannon/Richness), and this does not change with any of the variable variants tested. 

This is an empirical confirmation of the _negative transfer_ risk raised theoretically in section 1.2: by forcing a shared representation across 21 very heterogeneous indicators, the model optimizes well for the dominant _targets_ at the cost of performing poorly on the rest. This leads to the nuance that XGBoost (in both variants) is the model that generalizes best on the two priority _targets_, while RF multi-output is the model that generalizes best to the complete set of 21 _targets_.

As a conclusion, the original 34 variables are kept as the thesis's definitive configuration: no variant tested clearly and generally improves all the models at once, and the gain in ingestion _pipeline_ simplicity would be minimal.

#colbreak()

=== Random state sensitivity test <prueba-2>

The objective of this test is to evaluate how much each model's performance varies when changing only the random seed (`random_state`), keeping the rest of the configuration fixed (hyperparameters, variables, data split), in order to estimate how much of the observed performance is due to the model/variables and how much to the random initialization. 

This is a directly relevant question given that, except for _Ridge_, all the models in this thesis are delivered in production as an ensemble of several seeds.

The 8 models are retrained with three specific seeds (`random_state` = 27, 42, and 128), keeping hyperparameters, variables, and data split fixed, and the $R²$ is evaluated on the 21 _targets_. The results of this test can be seen in #ref(<tab-61>) and graphically in #ref(<fig-24>).

#figure(
  table(
    columns: 6,
    align: (left, center, center, center, center, center),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
    table.header(
      [*Model*], [*rs=27*], [*rs=42*], [*rs=128*], [*Mean*], [*Std. deviation*],
    ),
    [*_Ridge_*], [-0.0164], [-0.0164], [-0.0164], [-0.0164], [0.0000],
    [*_Random Forest_*], [0.0890], [0.0904], [0.0933], [0.0909], [0.0022],
    [*RF multi-output*], [0.1205], [0.0964], [0.1175], [0.1115], [0.0132],
    [*XGBoost*], [0.0591], [0.0670], [0.0680], [0.0647], [0.0049],
    [*Multi-output XGBoost*], [0.0872], [0.0835], [0.0874], [0.0861], [0.0022],
    [*RegressorChain*], [0.0549], [0.0809], [0.0769], [0.0709], [0.0140],
    [*MLP multi-output*], [-0.0235], [-0.0380], [-0.0400], [-0.0339], [0.0090],
    [*MLP _custom loss_*], [-0.0978], [-0.1316], [-0.0023], [-0.0773], [0.0670],
  ),
  caption: [Aggregated $R²$ (mean over the 21 _targets_) by model and seed (`random_state` = 27, 42, 128).],
  kind: table
)<tab-61>

#figure(
  image("../media/heatmap_sensibilidad_rs.png", height: 45% ),
  caption: [$R²$ heatmap by model and random_state.],
  kind:image
)<fig-24>

#colbreak()

#ref(<tab-62>) shows the ranking calculated in aggregate with `comparador_sensibilidad_rs.py` across the 21 _targets_ × 3 seeds (63 evaluations per model, _rank_ 1 = best $R²$ for that _target_/seed combination):

#figure(
  table(
    columns: 4,
    align: (left, center, center, center),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
    table.header(
      [*Model*], [*Mean _rank_*], [*Std. deviation of the _rank_*], [*% of times 1st*],
    ),
    [*RF multi-output*],      [2.86], [1.71], [30.2%],
    [*_Random Forest_*],     [3.33], [1.51], [9.5%],
    [*RegressorChain*],      [3.48], [1.57], [6.3%],
    [*Multi-output XGBoost*], [3.90], [2.47], [30.2%],
    [*XGBoost*],             [4.52], [1.66], [3.2%],
    [*MLP multi-output*],     [5.48], [2.33], [11.1%],
    [*_Ridge_*],               [6.14], [2.27], [7.9%],
    [*MLP _custom loss_*],   [6.27], [1.76], [1.6%],
  ),
  caption: [Aggregated ranking by model over the 21 _targets_ × 3 seeds (63 evaluations per model).],
  kind:table
)<tab-62>

#ref(<tab-63>) shows the results, but focused on the two priority _targets_:

#figure(
  table(
    columns: 7,
    align: (left+horizon, center+horizon, center+horizon, center+horizon, center+horizon, center+horizon, center+horizon),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},    
    table.header(
      [*Model*], [*Shannon (rs=27)*], [*Shannon (rs=42)*], [*Shannon (rs=128)*], [*Richness (rs=27)*], [*Richness (rs=42)*], [*Richness (rs=128)*],
    ),
    [*_Ridge_*],               [0.2395], [0.2395], [0.2395], [0.2789], [0.2789], [0.2789],
    [*_Random Forest_*],     [0.5068], [0.5041], [0.5067], [0.5636], [0.5722], [0.5672],
    [*RF\ multi-output*],      [0.4709], [0.4160], [0.4900], [0.5195], [0.4509], [0.5318],
    [*XGBoost*],             [0.4722], [0.4946], [0.4992], [0.4923], [0.5171], [0.5219],
    [*Multi-output XGBoost*], [0.5433], [0.5375], [0.5395], [0.5947], [0.5893], [0.5977],
    [*RegressorChain*],      [0.4940], [0.4876], [0.4988], [0.5440], [0.5359], [0.5401],
    [*MLP\ multi-output*],     [0.3039], [0.4264], [0.3852], [0.4111], [0.5176], [0.4910],
    [*MLP\ _custom loss_*],   [0.3438], [0.3750], [0.3804], [0.4543], [0.4671], [0.4899],
  ),
  caption: [$R²$ on the two priority _targets_, by seed (`random_state` = 27, 42, 128).],
  kind: table
)<tab-63>

_Ridge_ gives exactly the same $R²$ across the three seeds, which makes sense: `GridSearchCV` with a fixed `alpha` and a closed-form solution does not introduce any real randomness into the fit, making it the only model perfectly reproducible across seeds. Custom Loss MLP is, by far, the most sensitive, with an aggregated $R²$ that varies between -0.132 and -0.002 (more than 5 times the standard deviation of _Random Forest_ or multi-output XGBoost). This empirically confirms that the MLP, depending on a random weight initialization and a random batch order, is structurally more sensitive to the seed than the tree-based models, and justifies ensembling 5 networks in production instead of relying on a single one.

Regarding the ranking, RF multi-output and multi-output XGBoost tie as the models that come 1st most often (30.2% each), but RF multi-output has a better mean _rank_ (2.86 vs. 3.90) and a lower rank standard deviation, that is, it is more consistently good without being as extreme in either direction. _Ridge_ and Custom Loss MLP consistently occupy the last two positions.

As a conclusion, `random_state=42` is neither the best nor the worst seed for any model systematically; it falls within the normal range of variation observed.

#colbreak()

=== Random state sweep test <prueba-3>

This test automates the previous one over a wide range of seeds in order to characterize the complete performance distribution, not just a handful of point values, with the aim of justifying with data the ensemble size chosen for each model in production (5 seeds for _Random Forest_, XGBoost, and MLP; 10 chains for RegressorChain).

The 8 models are retrained over two independent `random_state` sweeps: one of 101 seeds (branch `model-prep-rs-group`) and another of 491 seeds (branch `model-prep-rs-group-1`), evaluating in each case the $R²$ on the 21 _targets_ (aggregated as "GLOBAL") and, separately, on the two priority _targets_. 

The two sweeps are kept as independent branches rather than being merged, which also allows using the second as a stability check for the first.

#ref(<tab-64>) shows the results of both iterations at the global level, while #ref(<tab-65>) shows the results at the priority-_target_ level. These results can be seen more graphically in #ref(<fig-25>).

#figure(
  table(
    columns: 5,
    align: (left, center, center, center, center),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
    table.header(
      [*Model*], [*Mean (101 seeds)*], [*Std. dev.*], [*Mean (491 seeds)*], [*Std. dev.*],
    ),
    [*RF multi-output*],      [0.0953],  [0.0030], [0.0953],  [0.0033],
    [*_Random Forest_*],     [0.0890],  [0.0040], [0.0892],  [0.0042],
    [*Multi-output XGBoost*], [0.0780],  [0.0055], [0.0786],  [0.0049],
    [*XGBoost*],             [0.0650],  [0.0043], [0.0655],  [0.0044],
    [*RegressorChain*],      [0.0635],  [0.0104], [0.0643],  [0.0116],
    [*_Ridge_*],             [-0.0164], [0.0000], [-0.0164], [0.0000],
    [*MLP multi-output*],     [-0.0271], [0.0342], [-0.0678], [0.0516],
    [*MLP _custom loss_*],   [-0.0495], [0.0312], [-0.0588], [0.0348],
  ),
  caption: [Mean and standard deviation of GLOBAL $R²$ (21 _targets_) in the 101- and 491-seed sweeps.],
)<tab-64>

#figure(
  table(
    columns: 5,
    align: (left+horizon, center+horizon, center+horizon, center+horizon, center+horizon),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
    table.header(
      [*Model*], [*Shannon (101 s.)*], [*Shannon (491 s.)*], [*Richness (101 s.)*], [*Richness (491 s.)*],
    ),
    [*Multi-output\ XGBoost*], [0.5343], [0.5330], [0.5866], [0.5867],
    [*_Random Forest_*],      [0.4990], [0.5018], [0.5643], [0.5635],
    [*XGBoost*],              [0.4921], [0.4914], [0.5140], [0.5135],
    [*RegressorChain*],       [0.4789], [0.4792], [0.5270], [0.5279],
    [*RF multi-output*],       [0.4140], [0.4142], [0.4493], [0.4494],
    [*MLP multi-output*],      [0.3452], [0.3653], [0.4354], [0.4592],
    [*MLP _custom loss_*],    [0.3169], [0.3464], [0.4185], [0.4491],
    [*_Ridge_*],              [0.2395], [0.2395], [0.2789], [0.2789],
  ),
  caption: [Mean $R²$ on the two priority _targets_ across the 101- and 491-seed sweeps.],
)<tab-65>


#figure(
  image("../media/heatmap_barrido_rs.png"),
  caption: [Boxplot of $R²$ over the random_state sweep (3 panels: GLOBAL and the two priority _targets_, comparing the two sweep branches).],
  kind: image
)<fig-25>


#figure(
  table(
    columns: 5,
    align: (left, center, center, center, center),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
    table.header(
      [*Model*], [*Mean _rank_ (101 s.)*], [*Std. dev.*], [*Mean _rank_ (491 s.)*], [*Std. dev.*],
    ),
    [*RF multi-output*],      [1.11], [0.34], [1.12], [0.34],
    [*_Random Forest_*],     [1.96], [0.37], [1.95], [0.42],
    [*Multi-output XGBoost*], [3.09], [0.45], [3.10], [0.45],
    [*XGBoost*],             [4.38], [0.56], [4.44], [0.55],
    [*RegressorChain*],      [4.48], [0.74], [4.38], [0.76],
    [*_Ridge_*],             [6.48], [0.63], [6.25], [0.51],
    [*MLP multi-output*],     [6.90], [0.79], [7.42], [0.72],
    [*MLP _custom loss_*],   [7.61], [0.60], [7.33], [0.61],
  ),
  caption: [Mean ranking by model across the seeds, in each of the two sweeps.],
  kind: table
)<tab-66>

_Ridge_ is the only model with exactly 0.0000 standard deviation in both sweeps, i.e. completely deterministic with respect to `random_state`, a behavior already confirmed in @prueba-2 and expected since it is a closed-form solution. In a first run of this sweep, XGBoost (single-target variant) showed the same pattern (0.0000 deviation), which was anomalous given that its `subsample` and `colsample_bytree` configuration should indeed introduce variability between seeds. After repeating the experiment, the deviation observed for single-target XGBoost is 0.0043-0.0044, in line with the rest of the tree-based models (see the previous tables); it was not possible to conclusively isolate what caused the determinism in the first run, so the values considered valid for this thesis are those from the second run.

The ranking, as can be seen in #ref(<tab-66>), is practically identical between the two sweeps despite one having almost 5 times more seeds than the other, which is strong evidence that 101 seeds is already enough to estimate the ranking stably. RF multi-output is, by far, the most stable model and the one with the best mean _rank_ in both sweeps, never dropping below 2nd place. This contrasts with the #link(<prueba-1>)[*Variable elimination test*], where XGBoost stood out on the priority _targets_: for global $R²$ over the 21 _targets_, RF multi-output wins; for $R²$ on the two priority _targets_, multi-output XGBoost wins; these are different conclusions depending on which metric is prioritized, not contradictory ones.

As a conclusion, the sweep confirms that 5 seeds is a reasonable ensemble size for _Random Forest_, XGBoost (both variants), and RegressorChain, but probably insufficient for MLP given its several-times-larger standard deviation compared to the rest. It is recommended to consider a larger ensemble (e.g. 10-15 networks) for both MLP variants, or at least to report this limitation in the final conclusions.

=== Prediction ensembling test <prueba-4>

The objective of this test is to evaluate whether combining the predictions of several base models improves the error compared to the best individual model for the same _target_, testing two different approaches: unsupervised combination (average and variants) and learned combination (_stacking_ `meta-model`).

The 8 production models are loaded (each as an internal ensemble of its members: _Ridge_ with no ensembling, the rest with 5 members except RegressorChain with 10) and the usual _smoke test_ is run on the entirety of `eval.csv` (65 rows), evaluating on the complete set of 21 _targets_ to have a picture comparable to the previous tests. To prevent the variants that calibrate something with data (weights, ranking, coefficients) from benefiting from having seen the answer beforehand, `eval.csv` is split into `meta-train` (70%, 45 rows) and _holdout_ (30%, 20 rows, `random_state=42`); all variants are evaluated on the same _holdout_.

==== Unsupervised combination of base models

Five ways of combining the 8 base models are tested: simple average, R²-weighted average (weight proportional to max($R²$, 0) on `meta-train`), `top-k` (k=4, the best on `meta-train`), `median`, and `convex _stacking_` (weights $w gt.eq 0$, $sum_i w_i = 1$, optimized via SLSQP on `meta-train`).

Only in 4 of 21 _targets_ (19%) does some combination beat the best individual model, and 15 of 21 (71%) show real predictive signal. When the best combination does not beat the individual model, the median is the variant that most often ends up being the best combination (8/21), followed by convex _stacking_ (7/21), top-4 (4/21), weighted average (1/21), and simple average (1/21). These results are reflected in #ref(<tab-67>).

#figure(
  table(
    columns:(auto, auto, auto, auto, auto, auto),
    align: (left+horizon, left+horizon, center+horizon, left+horizon, center+horizon, center+horizon),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
    table.header(
      table.cell(align:center)[*_Target_*], 
      table.cell(align: center)[*Best\ individual*], 
      [*R²\ individual*], [*Best\ combination*], [*R² \ combination*], [*Wins?*],
    ),
    [*macro_order_richness_z*],  [Multi-output\ XGBoost], [0.5090],  [Top-4],                 [0.4580],  [No],
    [*earthworm_richness_z*],    [Multi-output\ XGBoost], [0.5087],  [Convex\ stacking],     [0.4970],  [No],
    [*cerc_asv_richness_z*],     [Multi-output\ XGBoost], [0.4049],  [Median],               [0.3275],  [No],
    [*macro_shannon_z*],         [RegressorChain],       [0.4041],  [Top-4],                 [0.3749],  [No],
    [*earthworm_shannon_z*],     [RegressorChain],       [0.3750],  [Top-4],                 [0.3537],  [No],
    [*oomy_asv_richness_z*],     [RegressorChain],       [0.3043],  [Convex\ stacking],     [0.3026],  [No],
    [*nematode_shannon_z*],      [Multi-output\ XGBoost], [0.2808],  [Convex\ stacking],     [0.2382],  [No],
    [*euk_asv_richness_z*],      [_Random\ Forest_],     [0.2195],  [Median],               [0.2165],  [No],
    [*cerc_shannon_z*],          [RF\ multi-output],      [0.1216],  [Median],               [0.0720],  [No],
    [*oomy_shannon_z*],          [MLP\ multi-output],     [0.1099],  [Convex\ stacking],     [0.0850],  [No],
    [*euk_shannon_z*],           [RF\ multi-output],      [0.1038],  [Median],               [0.0569],  [No],
    [*meso_species_richness_z*], [_Random Forest_],      [0.0531],  [Median],               [0.0439],  [No],
    [*coll_shannon_z*],          [RF\ multi-output],      [-0.0590], [Median],               [0.0325],  [*Yes*],
    [*orib_shannon_z*],          [MLP\ _custom loss_],   [-0.0014], [Weighted\ average (R²)], [0.0107],  [*Yes*],
    [*meso_shannon_z*],          [RegressorChain],       [0.0069],  [Median],               [-0.0618], [No],
    [*coll_species_richness_z*], [RF\ multi-output],      [-0.0691], [Convex\ stacking],     [-0.0148], [*Yes*],
    [*fun_shannon_z*],           [_Ridge_],                [-0.0454], [Simple\ average],          [-0.0976], [No],
    [*orib_species_richness_z*], [RegressorChain],       [-0.0544], [Median],               [-0.0677], [No],
    [*fun_asv_richness_z*],      [_Ridge_],                [-0.0873], [Convex\ stacking],     [-0.0863], [*Yes*],
    [*bac_asv_richness_z*],      [Multi-output\ XGBoost], [-0.0890], [Convex\ stacking],     [-0.1089], [No],
    [*bac_shannon_z*],           [RegressorChain],       [-0.1355], [Top-4],                 [-0.2458], [No],
  ),
  caption: [Comparison between the best individual model and the best unsupervised combination, per _target_.],
  kind: table
)<tab-67>

The 4 cases where the combination "wins" are, without exception, _targets_ where the best individual model already had a negative or near-zero $R²$, that is, the combination does not improve a strong signal, but rather smooths out the noise when there is no real signal to exploit. 

For the _targets_ with a strong signal ($R²$ > 0.2), the best individual model always wins, and by margins that are not small, which is consistent with the intuition that averaging a strong model with weaker ones dilutes the signal rather than reinforcing it.

#colbreak()

==== _Stacking_ with `meta-model`

Instead of combining by hand, a `meta-model` is trained per _target_ that learns, from the predictions of the 8 base models on the meta-train, how to combine them to hit the real value. 

5 candidates are tested in parallel, on the same 20-row _holdout_: 
- _Ridge_.
- Lasso ($alpha = 0.1$).
- ElasticNet ($alpha = 0.1$, `l1_ratio=0.5`)
- Unregularized linear regression. 
- _Random Forest_ (`n_estimators=200`, `max_depth=3`).

As can be seen in #ref(<tab-68>), 9 of 21 _targets_ (43%), more than double compared to the unsupervised combinations, have a `meta-model` (or the simple average ensemble) that beats the best individual model, and 18 of 21 (86%) show real predictive signal versus the previous 71%: the _stacking_ process itself adds signal in _targets_ where there previously was none. 

The distribution of wins among the "non-individual" options is spread out with no clearly dominant winner: `average ensembling` (5/21), `_Random Forest_ meta-model` (4/21), `_Ridge_` (3/21), `Linear` (3/21), `ElasticNet` (3/21), `Lasso` (3/21).

#figure(
  table(
    columns: 6,
    align: (left+horizon, left+horizon, center+horizon, left+horizon, center+horizon, center+horizon),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},    
    table.header(
      table.cell(align: center)[*_Target_*], 
      table.cell(align: center)[*Best\ individual*], [*R²\ individual*], 
      table.cell(align: center)[*Best\ non-individual*], [*R²\ non-individual*], [*Wins?*],
    ),
    [*earthworm_richness_z*],    [Multi-output\ XGBoost],  [0.5087],  [Meta-model\  (_Ridge_)],           [0.5299],  [*Yes*],
    [*coll_species_richness_z*], [RF\ multi-output],       [-0.0691], [Meta-model\  (_Random Forest_)], [0.5264],  [*Yes*],
    [*macro_order_richness_z*],  [Multi-output\ XGBoost],  [0.5090],  [Ensemble \ (average)],            [0.4026],  [No],
    [*cerc_asv_richness_z*],     [Multi-output\ XGBoost],  [0.4049],  [Meta-model\  (_Random Forest_)], [0.4742],  [*Yes*],
    [*macro_shannon_z*],         [Regressor\ Chain],      [0.4041],  [Ensemble \ (average)],            [0.3036],  [No],
    [*coll_shannon_z*],          [RF\ multi-output],       [-0.0590], [Meta-model\  (Linear)],          [0.3928],  [*Yes*],
    [*earthworm_shannon_z*],     [Regressor\ Chain],      [0.3750],  [Meta-model\  (_Random Forest_)], [0.3411],  [No],
    [*oomy_asv_richness_z*],     [Regressor\ Chain],      [0.3043],  [Meta-model\  (_Ridge_)],           [0.2664],  [No],
    [*nematode_shannon_z*],      [Multi-output\ XGBoost],  [0.2808],  [Meta-model\  (_Ridge_)],           [0.2550],  [No],
    [*euk_asv_richness_z*],      [_Random\ Forest_],      [0.2195],  [Meta-model\  (ElasticNet)],      [0.2099],  [No],
    [*cerc_shannon_z*],          [RF\ multi-output],       [0.1216],  [Ensemble \ (average)],            [0.0665],  [No],
    [*oomy_shannon_z*],          [MLP\ multi-output],      [0.1099],  [Meta-model\  (_Random Forest_)], [0.0507],  [No],
    [*euk_shannon_z*],           [RF\ multi-output],       [0.1038],  [Meta-model\  (Lasso)],           [0.0788],  [No],
    [*meso_species_richness_z*], [_Random\ Forest_],      [0.0531],  [Ensemble \ (average)],            [-0.0027], [No],
    [*fun_shannon_z*],           [_Ridge_],                 [-0.0454], [Meta-model\  (Linear)],          [0.0301],  [*Yes*],
    [*bac_asv_richness_z*],      [Multi-output\ XGBoost],  [-0.0890], [Meta-model\  (ElasticNet)],      [0.0269],  [*Yes*],
    [*orib_shannon_z*],          [MLP\ _custom loss_],    [-0.0014], [Meta-model\  (Lasso)],           [0.0146],  [*Yes*],
    [*meso_shannon_z*],          [Regressor\ Chain],      [0.0069],  [Meta-model\  (Linear)],          [-0.0665], [No],
    [*fun_asv_richness_z*],      [_Ridge_],                 [-0.0873], [Meta-model\  (Lasso)],           [-0.0189], [*Yes*],
    [*bac_shannon_z*],           [Regressor\ Chain],      [-0.1355], [Meta-model\  (ElasticNet)],      [-0.0500], [*Yes*],
    [*orib_species_richness_z*], [Regressor\ Chain],      [-0.0544], [Ensemble \ (average)],            [-0.0775], [No],
  ),
  caption: [Comparison between the best individual model and the best meta-model or ensemble, per _target_ (20-row _holdout_).],
  kind: table
)<tab-68>

#ref(<tab-69>) shows the results, but centered on the two priority _targets_:

#figure(
  table(
    columns: 3,
    align: (left+horizon, center+horizon, center+horizon),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},    
    table.header(
      table.cell(align: center)[*Model*], [*Shannon*], [*Richness*],
    ),
    [*_Ridge_*],                           [-0.1160],  [-0.1531],
    [*_Random Forest_*],                 [0.3653],   [0.5028],
    [*XGBoost*],                         [0.3157],   [0.4989],
    [*RF multi-output*],                  [0.3560],   [0.4353],
    [*Multi-output XGBoost*],             [0.3227],   [0.5087],
    [*RegressorChain*],                  [*0.3750*], [0.4934],
    [*MLP multi-output*],                 [-0.0194],  [0.1671],
    [*MLP _custom loss_*],               [0.0703],   [0.2336],
    [*`Meta-model` (_Ridge_)*],           [0.2975],   [*0.5299*],
    [*`Meta-model` (Lasso)*],           [0.3263],   [0.5175],
    [*`Meta-model` (ElasticNet)*],      [0.3281],   [0.4762],
    [*`Meta-model` (Linear)*],          [0.0092],   [0.5087],
    [*`Meta-model` (_Random Forest_)*], [0.3411],   [0.1920],
  ),
  caption: [$R²$ of all the candidates (base models and `meta-models`) on the two priority _targets_ (_holdout_).],
  kind: table
)<tab-69>

Learned _stacking_ clearly beats the unsupervised combinations (43% vs. 19% of _targets_ where it beats the best individual model), which makes sense: a `meta-model` can learn to ignore weak models instead of giving them a fixed weight based on their $R²$. 

The most striking case is `coll_species_richness_z`, where no individual model had a useful signal (best $R² = -0.069$) and the _Random Forest_ `meta-model` reaches 0.526. However, on the two priority _targets_, results are mixed: on Richness the _Ridge_ `meta-model` wins by a modest margin (0.530 vs. 0.509), but on Shannon no `meta-model` beats RegressorChain (0.375), and the unregularized linear regression collapses to $R² approx 0.01$, a sign of overfitting to the `meta-train` with only 45 rows of training data.

#colbreak()

As a conclusion, neither of the two ensembling families justifies replacing the pipeline of 8 independent models with a single combiner in production: the gain is real but concentrated in _targets_ that initially had no predictive signal, and on the _targets_ with a strong signal, including the two priority ones, the best individual model remains, in general, more reliable. 

`Meta-model` _stacking_ is the most promising variant if this avenue were to be explored further in the future, but with a `meta-train` of only 45 rows the risk of overfitting recommends treating it as future work rather than a production-ready alternative.

=== General discussion <discusion-general>

This section links the findings of the four previous tests to the thesis's original hypothesis stated in the main contributions: that, with a small dataset, tree-based models match or outperform the MLP.

The hypothesis is confirmed, although with nuances about which is "the" winning model. In the tests in this appendix, the tree-based models (_Random Forest_, XGBoost, RegressorChain, and their multi-output variants) consistently occupy the top positions, both in aggregated $R²$ over the 21 _targets_ (#link(<prueba-1>)[*Variable elimination test*], #link(<prueba-3>)[*random_state sweep test*]) and in the per-seed ranking (#link(<prueba-2>)[*random_state sensitivity test*], #link(<prueba-3>)[*random_state sweep test*]). 

The two MLPs and _Ridge_ systematically remain in the last positions. However, "winner" is not a single label: RF multi-output is the model with the best aggregated $R^2$ over the 21 _targets_, confirmed in the #link(<prueba-1>)[*Variable elimination test*] (0.096 _baseline_) and in the #link(<prueba-3>)[*random_state sweep test*] (mean _rank_ 1.11--1.12 over 101 and 491 seeds), while multi-output XGBoost is the model with the best $R^2$ on the two priority earthworm _targets_, also confirmed in both tests (#link(<prueba-1>)[*Variable elimination test*]: 0.5375/0.5893; #link(<prueba-3>)[*random_state sweep test*]: 0.5330,0.5343/0.5866,0.5867). 

It is not a contradiction between tests, but a real difference in behavior depending on which metric is prioritized.

The most important finding is not about the model, but about the _target_: it is about _negative transfer_. The #link(<prueba-1>)[*Variable elimination test*] shows that the aggregated $R^2$ over the 21 _targets_ is substantially lower, across all models, than the $R^2$ on the two priority _targets_, not only in the multi-output ones, but also in the single-target models evaluated on the same set of 21 _targets_. 

This confirms that the problem is not exclusive to sharing a representation between outputs, but rather reflects the real heterogeneity of the 21 _targets_ as a prediction problem. The multi-output variant additionally adds the theoretical risk of _negative transfer_ (optimizing the dominant _targets_ well at the cost of the rest), but the underlying pattern is independent of the architecture.

Neither ensembling variables nor ensembling models substantially changes the picture. The #link(<prueba-1>)[*Variable elimination test*] confirms that no variable-elimination variant clearly and generally improves the set of 8 models. The #link(<prueba-4>)[*prediction ensembling test*] independently confirms that combining the predictions of the 8 models, whether by `average`/`median`/`top-k`/`convex stacking` or by a learned `meta-model`, only beats the best individual model on _targets_ that initially had no real predictive signal. 

On the _targets_ with a strong signal, including the two priority ones, the best individual model still wins in the vast majority of cases. Combining both findings suggests that the current performance ceiling (~0.50/0.59 on the priority _targets_, ~0.08/0.10 on the aggregate) is limited more by the actual relationship between the 34 authorized variables and the 21 _targets_ than by the choice of model, architecture, or combiner.

MLP instability is the second most relevant cross-cutting finding. Tests 2 and 3 show that the two MLPs have a standard deviation between seeds several times greater than that of the tree-based models (up to 0.052 in global $R^2$ for multi-output MLP in the 491-seed sweep, versus 0.003/0.005 in _Random Forest_/multi-output XGBoost). This reinforces the recommendation already put forward in the #link(<prueba-3>)[*random_state sweep test*] to expand the production ensemble for the MLPs beyond the current 5 networks, or to explicitly report a performance range instead of a single point value for these two models in the final conclusions.

#colbreak()

Finally, it is worth highlighting Ridge's determinism with respect to `random_state`, confirmed in tests 2 and 3 and expected since it is a closed-form solution. XGBoost (single-target variant) showed this same behavior in a first run of the #link(<prueba-3>)[*random_state sweep test*], an unexpected finding given that its hyperparameter configuration does include `subsample` and `colsample_bytree` below 1. Upon repeating the experiment, the standard deviation of single-target XGBoost turned out to be 0.0043-0.0044, consistent with the rest of the tree-based models, so the 5-seed ensemble in production does provide the expected diversity; however, it was not possible to determine with certainty the cause of the determinism observed in the first run, so it is documented as a resolved but unexplained incident. 

In summary, the results support the original hypothesis: tree-based models match or outperform the MLP on this small dataset, but they qualify what "the best model" means: it depends on whether the aggregated performance over the 21 _targets_ is prioritized (RF multi-output) or the performance on the two priority earthworm _targets_ (multi-output XGBoost). The factor that most limits overall performance is not the choice of model, variables, or combination method, but the intrinsic heterogeneity of the 21 _targets_.
