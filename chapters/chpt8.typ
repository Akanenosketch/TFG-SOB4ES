= Conclusions <conclusiones>

From carrying out the following thesis, the following conclusions were obtained:

- The combination of _in situ_ data from the SOB4ES project with lower-resolution remote sources has proven viable and useful within the developed _pipeline_, in line with what was noted in the #link(<antecedentes-y-contexto>)[*Background and context*] regarding the advantage of high-quality _in situ_ data compared to data derived exclusively from remote sources.

- After carrying out the comparisons between the different models, both from the base models and the models resulting from Tests 2 and 3 (see #link(<pruebas-llevadas-a-cabo>)[*Tests carried out*]), after running the _notebooks_ responsible for the comparisons (`comparador_modelos` and `comparador_clasificacion`), *multi-output XGBoost* obtained the best overall result of all of them, with _*Random Forest*_ in its multi-output variant being the second-best global option, both at the regression and classification levels. 
  
  This once again proves the *advantage of decision-tree-based models over neural-network-based models* when it comes to training and working on a small dataset.

- Test 3 (see #link(<prueba-3>)[*random_state sweep test, Appendix V*]), consisting of a sweep of 101 different seeds (`random_state` from 0 to 100) across the 8 models and a second iteration of 491 seeds, ruled out that the superiority of *multi-output XGBoost* observed with `random_state=42` was an artifact of a single run: for the project's two priority _targets_ (`earthworm_shannon_z`, `earthworm_richness_z`), this model held first place in 100% of the 101 seeds evaluated, with a very low standard deviation in $R^2$. 
  
  When breaking down the sweep by the 21 _targets_, however, no "universal winner" model was found: the most prominent model varies according to taxonomic group, so it was concluded that the most appropriate strategy is to recommend a different model depending on the _target_ group instead of imposing a single model for all 21; although for the two priority _targets_, the choice of *multi-output XGBoost* is robustly supported by this sweep.

- Regarding *variable elimination* (see #link(<prueba-1>)[*Variable elimination test, Appendix V*]), the tests carried out by removing between 1 and 3 predictors from the original set of 34 authorized variables showed very small variations in global $R^2$ for all models, generally within a margin of $plus.minus$0.01-0.02, with no specific combination of removed variables causing a sharp drop in performance. 

  This indicates that the set of predictors used (edaphic, remote sensing, and topographic) does not critically depend on any single isolated variable, and that the _pipeline_ is reasonably robust to a moderate reduction of the variable space. 
  
  As a result, no empirical justification was found for permanently reducing the set of 34 variables, since no combination of eliminations tested resulted in a consistent improvement over the base configuration, and small occasional worsenings were in fact detected in several models and _targets_.

- Test 4.1 (see #link(<prueba-4>)[*Prediction ensembling test, Appendix V*]), in which five ways of combining the predictions of the 8 base models were evaluated (`simple average`, `R²-weighted average`, `top-k`, `median`, and `convex stacking`), found no combination capable of consistently outperforming the best individual model per _target_: of the 21 _targets_, some combination only "won" in 4 (19%), and in all four cases these were _targets_ with no real predictive signal, so rather than an improvement it amounted to a tie between models that were equally unhelpful. 

  For the two priority _targets_, the best individual model (*RegressorChain* and *multi-output XGBoost*, respectively) outperformed the best available combination in both cases. It was also observed that `convex stacking` tended to concentrate almost all of its weight on a single base model (almost always *multi-output XGBoost*), so in practice it was selecting a model rather than combining them.

#colbreak()

- Test 4.2 (see #link(<prueba-4>)[*Prediction ensembling test, Appendix V*]) repeated the previous experiment, replacing the simple combination with `meta-model` stacking (`Ridge`, `Lasso`, `ElasticNet`, `linear regression`, and `_*Random Forest*_`, trained on the predictions of the 8 base models). 
  
  This variant improved the win rate against the best individual model (9 of 21 _targets_, 43%), but of the two priority _targets_, only `earthworm_richness_z` benefited, with a modest improvement (+0.014 in $R^2$ with a Ridge `meta-model`). 
  
  Additionally, several of the most striking improvements, obtained with _*Random Forest*_ as the `meta-model` on _targets_ with no prior predictive signal, showed a pattern consistent with overfitting, given the small size of the calibration split used. For this reason, it is concluded that neither simple ensembling nor `meta-model` stacking provide a sufficiently robust and validated improvement to replace the best individual model per _target_ in the current version of the _pipeline_.

- The factor that most limits overall performance is not the choice of model, of variables, or of combination method, but rather the intrinsic heterogeneity of the 21 _targets_ (a _negative transfer_ phenomenon): the $R^2$ aggregated over the 21 _targets_ is substantially lower than that obtained on the two priority _targets_ across all models. The detailed discussion linking the results of the four tests to this conclusion can be found in the #link(<discusion-general>)[*General discussion, Appendix V*], and the evidence on the low correlation between indices supporting it, in the #link(<conclusiones-EDA>)[*EDA conclusions, Appendix I*].

On a personal level, carrying out this thesis has provided me with a lot of knowledge I did not have after finishing my degree, and has also reinforced knowledge that was indeed taught during it. Likewise, this work sparked in me a notable interest in delving deeper into the inner workings of artificial intelligence, as well as in continuing to learn and research in this field.

In particular, having been "familiar" until now almost exclusively with generative AI, toward which I still hold a neutral opinion regarding its general use, this thesis has allowed me to discover and understand a different perspective within the field, centered on machine learning applied to different types of problems on structured data. 

This new point of view has considerably broadened my understanding of the discipline and has reinforced my motivation to continue training in it.
