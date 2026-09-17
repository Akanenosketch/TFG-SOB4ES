= Background and context <antecedentes-y-contexto>

The European project SOB4ES, within whose framework this thesis is developed, arose in response to the European Union's need for reliable, low-cost indicators of soil biodiversity, in the context of the EU Soil Strategy #sub([@sob4es2023]). Traditionally, the assessment of soil biodiversity has been based on field sampling and laboratory analysis, which, while accurate, present the limitations already described in the Introduction: high cost, lack of methodological standardization between groups and species, and difficulty scaling everything up to a continental or international level.

Given these limitations, in recent years the use of supervised machine learning models has become widespread for estimating environmental and biodiversity indicators from predictor variables that are cheaper to obtain (climatic, satellite, and edaphological data), thereby reducing the reliance on exhaustive direct field measurements.

At a more general level, Wadoux's review#sub([@wadoux2025]) places this type of application within a broader disciplinary framework: it proposes a taxonomy of artificial intelligence in soil science, built from a prior classification by the European Commission and refined through a literature review and consultation with experts, distinguishing three major domains: perception and interaction, reasoning and decision-making, and learning and prediction. The supervised learning models used in this thesis fall within this last domain, identified by the review itself as the most consolidated among current AI applications in soil science, which places this work within a broader disciplinary trend rather than as an isolated case.

Several studies have directly addressed the modeling of soil biodiversity using machine learning, with results that can serve as a reference for comparison with the results obtained in this thesis (see Conclusions):

+ Salako _et al._#sub([@salakoEarthworms]) used *Random Forest* to model the spatial distribution of the richness and density (ind./m²) of three ecological groups of earthworms (epigeic, endogeic, and anecic) in Germany, using soil and climate variables across different land uses as predictors.

  They found that each ecological group responds to different predictors: epigeic species are mostly conditioned by climate in forested areas, while endogeic species, the most diverse group, depend mainly on soil texture (clay and silt content).

+ Phillips _et al._ #sub([@phillipsEarthwormDiversity]) compiled the largest-scale reviewed dataset on earthworms (6,928 sampling points in 57 countries) to predict species richness, abundance, and biomass using three generalized linear mixed models (GLMM), one for each metric, based on 12 environmental variables grouped into six themes (soil, precipitation, temperature, water retention, habitat cover, and others).

  - Unlike the rest of the studies in this list, they do not use machine learning in the strict sense, but rather a *classical statistical model* validated through _10-fold cross-validation_.

  - It is included in this background section for being, by far, the largest-scale study on earthworm biodiversity reviewed, and because it explicitly compares the error of a model that combines field-measured soil properties with SoilGrids variables against a model that uses only SoilGrids (a derived global layer, not measured _in situ_).

  - The comparison of _in situ_ + remote vs. remote-only is, within the reviewed literature, the one most directly comparable to what is proposed in this thesis (SOB4ES + Google Earth Engine/Copernicus).

  - They find that climatic variables turn out to be more determinant than edaphic ones or habitat cover, and that local richness and abundance tend to be greater at higher latitudes, which is a pattern opposite to that of aerial biodiversity.

+ A joint multi-species modeling study #sub([@diggingDeeperEarthworms]) trained a *multi-task deep neural network* to predict the distribution of 77 earthworm species in France based on climatic, edaphic, and land cover variables, using SHAP to identify the main environmental factors. The joint model achieved a TSS $>= 0.7$ and notably improved predictions for rare species compared to traditional species distribution models (based on a single species).

  #colbreak()

+ A study on multi-trophic soil biodiversity using environmental DNA metabarcoding #sub([@limitsPromisesEOFoundationModels]) systematically compared *_LightGBM_, _Random Forest_, and a neural network (ANN)* to predict the relative abundance of 51 trophic groups (bacteria, fungi, protists, oligochaetes, insects, springtails, and other metazoans), using four predictor variable configurations: low-resolution environmental data, high-quality _in situ_ data, satellite image _embeddings_, and a combination of both.

  _Random Forest_ consistently achieved the best performance, slightly above _LightGBM_, and high-quality _in situ_ data systematically outperformed both low-resolution data and data derived from satellite images. A directly relevant result for this thesis, which also combines _in situ_ variables (SOB4ES) with lower-resolution remote variables (Google Earth Engine, Copernicus).

+ A soil microbiome prediction study #sub([@soilMicrobiomePrediction]) compared six classical machine learning models (including _Random Forest_ and _Gradient Boosting_) against a deep learning model to predict the relative frequency of bacterial and fungal communities based on environmental factors.

  _Gradient Boosting_ obtained the best result at the phylum level ($R^2 = 0.57$), and _Random Forest_ and _Gradient Boosting_ tied as the best models at the functional group level ($R^2 = 0.45$); the more sophisticated deep learning architectures (CNN, _transformers_) obtained worse results, explicitly attributed to the small size of the available training data. This is a particularly relevant conclusion for this thesis, whose dataset (400 samples) is of a similar order of magnitude.

Taken together, this background consistently points to the fact that tree-based models, such as _Random Forest_, _Gradient Boosting_, and _XGBoost_, can match or even outperform neural network-based models when the dataset is small (as is often the case with biodiversity-related data). Likewise, they point to the fact that high-quality _in situ_ data remains, for now, more informative than data derived exclusively from low-resolution remote sources, a conclusion also pointed to, from a different statistical model and at a much larger scale, by Phillips _et al._ #sub([@phillipsEarthwormDiversity]). These two hypotheses can be empirically tested against the results of this thesis.

This indirect approach is not exclusive to soil biodiversity. The use of climatic, satellite, and edaphic variables as predictors of ecosystem properties is already well established in related fields, of which the following are highlighted:

- *Estimation of soil organic carbon:* Tian _et al._ #sub([@tianSpatiotemporalSOC]) use _Random Forest_ and _quantile regression forests_ on 45,616 soil observations and remote sensing variables to map organic carbon density across the entire European Union at 30-meter resolution and four depth intervals, obtaining an $R^2$ of 0.63 in independent validation.

- *Land use classification:* Rodríguez-Galiano _et al._ #sub([@rodriguezRandomForest]) show that _Random Forest_, applied to Landsat images and a digital terrain model in southern Spain, classifies 14 categories of land cover with 92% accuracy and significantly outperforms a single decision tree. This produces a result that anticipates, in another domain, the advantage of _bagging_ over an individual model, an element that is also discussed within this thesis.

- *Prediction of crop yield from NDVI time series:* The review by Shawon _et al._ #sub([@shawonCropYield]) of 97 studies published between 2017 and 2024 finds that _Random Forest_ and _Gradient Boosting Trees_ are among the most commonly used algorithms to predict crop yield by combining temperature, soil type, and vegetation indices such as NDVI. This is the same combination of data and the same family of algorithms used in this thesis, but applied to solve a different prediction problem.

The recent availability of open, high-resolution satellite catalogs and global climate reanalyses has significantly lowered the barrier to entry for applying these techniques to new ecological problems, among which is the one addressed by this thesis.

#colbreak()

Against this background, the differential contribution that this thesis can provide is twofold:

+ On one hand, the integration of multiple heterogeneous-origin sources within a single reproducible and versioned _pipeline_.
+ On the other hand, the comparison of multiple supervised learning algorithms under the same validation framework, rather than being limited to a single model, which allows discussing, with empirical evidence, which one generalizes better given a comparatively small dataset.

To this is added the fact that neither the work of Phillips et al. #sub([@phillipsEarthwormDiversity]) nor the multi-trophic study #sub([@limitsPromisesEOFoundationModels]) use widely-used access sources such as Google Earth Engine or Copernicus, nor do they combine multiple biological soil groups simultaneously, as is done in this thesis, by using data from the *SOB4ES project* #sub([@sob4es2023]).

This thesis is situated within the following context: it starts from data previously collected by the SOB4ES project at more than 400 European geographic points, and complements it with open-access remote data sources, with the aim of evaluating to what extent supervised machine learning models can approximate soil biodiversity based on indirect variables that are relatively cheaper and more scalable than those obtained through direct sampling.
