#heading(outlined: false, bookmarked: false)[Glossary of Terms]

This glossary includes definitions that may be useful, and clarifications about the various abbreviations used throughout this report.

#figure(
  align(center)[
#table(
    columns: (auto, 1fr),
    align: (center + horizon, left + horizon),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") },   
  table.header([*Acronym*], [*Meaning*]),
    [*API*],         [Application Programming Interface.],
    [*ASV*],         [Amplicon Sequence Variant. Taxonomic unit used in the microbial/molecular biodiversity _targets_ (bacteria, fungi, eukaryotes, oomycetes, cercozoans) obtained via metabarcoding.],
    [*CDS*],         [Copernicus Climate Data Store.],
    [*CRISP-ML(Q)*], [_Cross-Industry Standard Process for Machine Learning with Quality Assurance_.],
    [*DEM*],         [Digital Elevation Model.],
    [*ECC*],         [_Ensemble of Chains_, a RegressorChain variant used in this thesis.],
    [*GEE*],         [Google Earth Engine.],
    [*MAE*],         [Mean Absolute Error.],
    [*MDI*],         [_Mean Decrease Impurity_, a native variable importance measure in tree-based models.],
    [*MDP*],         [Markov Decision Process.],
    [*ML*],          [_Machine Learning_.],
    [*MSE*],         [Mean Squared Error.],
    [*NetCDF*],      [Format used by files with the .nc extension, generally associated with data downloaded from the CDS.],
    [*QA*],          [_Quality Assurance_.],
    [*$R^2$*],       [Coefficient of determination.],
    [*RFE*],         [_Recursive Feature Elimination_.],
    [*RMSE*],        [Root Mean Squared Error.],
    [*SHAP*],        [_SHapley Additive exPlanations_.],
    [*SOB4ES*],      [_Integrating SOil Biodiversity to Ecosystem Services_, the European project within whose framework this thesis is developed.],
    [*TSS*],         [_True Skill Statistic_, a performance metric common in species distribution models.],
    [*VC*],          [Vapnik-Chervonenkis dimension, a measure of the capacity of a hypothesis space.],
    [*VIF*],         [Variance Inflation Factor.],
  )],
    caption: [Glossary of abbreviations.],
    kind: table,
    numbering: none,
    outlined: false,
)

#colbreak()

#figure(
  align(center)[
  #table(
    columns: (auto, 1fr),
    align: (center + horizon, left + horizon),
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
    table.header([*Term*], [*Definition*]),
    [*_Accuracy_*], [Proportion of correct predictions out of the total, calculated after discretizing the numerical prediction into ordinal biodiversity levels.],
    [*_Bagging_*], [_Bootstrap aggregating_. An ensembling technique that trains each base model on a random sample with replacement from the original training set, reducing the variance of the set without much increase in bias.],
    [*_Cross-Validation_*], [Evaluation technique that splits the dataset into several folds, repeatedly training and evaluating the model on different partitions, in order to obtain a more robust estimate of real performance than with a single split.],
    [*_F1-score_*], [Harmonic mean between Precision and Recall, which penalizes more heavily than an arithmetic mean when one of the two is low even if the other is high.],
    [*pickle format (`.pkl`)*], [Python's native binary serialization format. Used in this thesis, via the `joblib` library, to save already-trained models so that they can be loaded later without needing to retrain them.],
    [*_Gradient Boosting_*], [An ensembling technique that builds models sequentially, where each new model corrects the errors made by the previous ones. XGBoost is an implementation of this technique.],
    [*Richness index*],[Indicates how many different species there are in a sample. It only counts; it doesn't matter if there are many individuals of one and few of another.],
    [*Shannon index*],[Measures the real diversity of a sample, combining two things: how many species there are and how evenly the individuals are distributed among them. If one species dominates almost everything and the rest barely appear, the index is low even though there technically are several species. If individuals are evenly distributed among many species, the index is high. ],
    [*Jupyter Notebook*],[Interactive development environment, organized into independently executable code and text cells, in which practically all the _notebooks_ of this thesis have been developed (see #link(<dist-ramas-y-notebooks>)[*Appendix VI*]).],
    [*Cohen's Kappa*], [A measure of agreement between the prediction and the real value that corrects for the level of agreement expected by chance. More robust and reliable than _Accuracy_, especially when classes are imbalanced.],
    [*Confusion matrix*], [A table contrasting predicted classes against real classes, allowing identification of at which specific biodiversity levels the model errs the most.],
    [*Empirical risk minimization* \ (ERM)], [Principle that approximates a model's theoretical, unknown risk by means of the average error calculated on the available training set.],
    [*_Overfitting_*], [Phenomenon by which a model learns specific patterns of the training set, including its noise, instead of the underlying relationship, harming its ability to generalize to new data.],
    [*_Target_*],[Target variable that a supervised learning model attempts to predict from the input variables.],
    [*Precision*], [Proportion of samples labeled by the model as belonging to a class that actually belong to it.],
    [*_Raster_*],[Geospatial data format that represents space as a regular grid of cells (pixels), each with an associated value (e.g. elevation, temperature, NDVI), as opposed to the vector format (points, lines, polygons). Variables downloaded from remote sources such as GEE or Copernicus DEM are originally distributed in this format.],
    [*_Recall_*], [Proportion of cases actually belonging to a class that the model manages to correctly detect. Especially informative when classes are imbalanced.],
    [*Regularization*], [Statistical method used to reduce errors caused by overfitting of the training data, by penalizing model complexity (e.g. L2 in Ridge, L1 in Lasso).],
    [*_Underfitting_*], [The opposite phenomenon to overfitting: the model lacks sufficient capacity to capture the real relationships present in the data, showing poor performance even on the training set itself.],
  )],
    caption: [Glossary of terms.],
    kind: table,
    numbering: none,
    outlined: false,
)
