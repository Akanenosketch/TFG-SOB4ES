//Config

#set rect(
  inset: 8pt,
  fill: rgb("#d6e3da"),
  width: 100%,
)

= Theoretical and practical framework <marco-teorico-o-practico>

This section describes the theoretical and practical framework on which our conclusions are based and grounded: the architecture of the data and modeling _pipeline_, the third-party technologies and tools used, as well as the theoretical foundations that allow us to create, develop, understand, and interpret the results provided by the different selected models.

== Machine learning fundamentals <fundamentos-del-aprendizaje-automatico>

The term machine learning, also known as *_Machine Learning_* (ML), was first coined by computer scientist *Arthur Samuel*#sub([@arthurSamuelWikipedia,@geronHandsOnML]) in 1959, known for his work implementing a checkers game that learned autonomously and for supporting and collaborating on what is known today as LaTeX#sub([@latexProject]).

He first coined the term ML in the article "_Some Studies in _Machine Learning_ Using the Game of Checkers_" published in the IBM Journal of Research and Development#sub([@samuelCheckers]), defining it as follows:

#rect[ "_Machine Learning_ is the field of study that gives computers the ability to learn without being explicitly programmed."]

Another relevant figure within the field of artificial intelligence is *Tom Mitchell*#sub([@geronHandsOnML, @tomMitchellWikipedia]), creator of the computer capable of "reading the human mind" from images of the human brain#sub([@reutersMindImages]). He defines it in a more technical way, the following being one of the most cited definitions in academic literature#sub([@mitchellMachineLearning]):

#rect["A computer program is said to learn from experience E with respect to some task T and some performance measure P, if its performance on T, as measured by P, improves with experience E"]

This definition is the one adopted as a reference in this thesis, as it clearly breaks down the three elements present within the project:

- *Task (T):* Predict soil biodiversity indicators from the different environmental variables.
- *Experience (E):* The SOB4ES project's field dataset, combined with climatic and geospatial variables from remote sources.
- *Performance measure (P):* The metrics described in @metricas-de-evaluacion-y-validacion, which appears a bit further on in this document.

These two definitions of _Machine Learning_ can be summarized as follows #sub([@bergmannMachineLearningIBM]):

#rect[ "_Machine Learning_ is a branch or subset of Artificial Intelligence that focuses on providing algorithms with the ability to "learn." This learning uses pattern detection in training data as a basis in order to subsequently make predictions or inferences on new data."]

This ability to learn allows ML models to make predictions, take decisions, and perform varied actions without these being strictly specified within their code. It also allows them to differ from traditional expert systems, in which knowledge is explicitly encoded, and brings them closer to statistics, from which they take a good part of their mathematical foundation.

#colbreak()

=== Types of machine learning <tipos-de-aprendizaje-automatico>

Within machine learning, there are many algorithms and multiple forms of learning based on the type of data or experiences from which they learn.

These forms of learning are classified into four general types, which are explained below.

==== Supervised learning <aprendizaje-supervisado>

In *supervised learning*, the algorithm learns from a dataset in which each input observation (the predictor variables) has an associated known output (the variable to be predicted, or _target_). This type of model is trained using a labeled dataset#sub([@mitchellMachineLearning, @geronHandsOnML]), that is, a set of input-output pairs $(x_i, y_i)$ where $y_i$ is the actual value that is to be predicted.

The goal of the learning algorithm is to find a function $f$ such that $f(x_i) approx y_i$, for the training samples, and that generalizes reasonably well to new samples not seen during training:

$ hat(f) = "arg min"_(f in cal(H)) 1/n sum_(i=1)^n L(y_i, f(x_i)) + Omega(f) $

where:

- *$cal(H)$* is the space of functions that the algorithm can represent (Hypothesis).
- *$L$* is the loss function that measures the prediction error.
- *$Omega(f)$* is an optional regularization term that penalizes the complexity of $f$ to avoid overfitting.

Within supervised learning, two subtypes are distinguished according to the nature of the output ($y$):

- *Regression*: The output is a continuous numerical variable, such as, for example, a biodiversity index expressed as a real number.
- *Classification*: The output is a discrete category, such as biodiversity indices could be but, instead of using the real value, using a classification criterion such as "low/medium/high."

As mentioned previously, supervised learning needs, almost by definition, an already-labeled dataset, which usually implies a considerable collection cost. In this case, the field sampling and laboratory analysis described in the #link(<introducción>)[*Introduction*] of this thesis.

In return, it is the paradigm that allows for a more objective evaluation of the model, since the prediction can be directly compared to a known real value, something that is not possible, or not as directly, in the other three ML paradigms to be presented later.

Some representative models of this paradigm are linear regression, decision trees, ensemble methods (_Random Forest_#sub([@breimanRandomForests]), XGBoost#sub([@xgboostIBM])), and neural networks trained with labeled examples, several of which are used in this very thesis (see #link(<modelos-de-aprendizaje-automatico-empleados>)[*Models used*]).

===== Empirical risk minimization and model capacity <riesgo-y-capacidad>

The above expression is a particular case of the *empirical risk minimization principle* (_Empirical Risk Minimization_, ERM)#sub([@mitchellMachineLearning]): since the true distribution generating the data is not known, the empirical risk is approximated instead.

This approximation introduces a central problem within machine learning: minimizing the empirical risk without any control over the complexity of $cal(H)$ can produce a function that memorizes the specific noise of the training set instead of learning the underlying pattern; this is the phenomenon of *overfitting*.

The term *$Omega(f)$* exists precisely to mitigate the risk of overfitting, and is the theoretical reason that justifies, for example, the $alpha norm(w)^2$ penalty of _Ridge_ or the term

$ Omega(h_m) = gamma T + 1/2 lambda sum_(j=1)^T w_j^2 $

of XGBoost (see #link(<regresion-ridge>)[*_Ridge_ Regression*] and #link(<xgboost>)[*XGBoost*]).

*Bias-variance tradeoff:* The generalization error of a model can be broken down, for any point $x$, into three terms:

$ EE[(y-hat(f)(x))^2] = (EE[hat(f)(x)] - f(x))^2 + "Var"[hat(f)(x)] + sigma^2_epsilon $

being:

- *$(EE[hat(f)(x)] - f(x))^2$* the squared bias.
- *$"Var"[hat(f)(x)]$* the variance.
- *$sigma_epsilon^2$* the irreducible noise of the error/point.

This implies the following deductions/statements:

- A model with *low capacity* generally tends to present a *high bias and low variance*, making it unable to capture real relationships between the data despite being stable across different training samples. This phenomenon is called *_underfitting_*.
- A model with *high capacity* tends to exactly the opposite: *low bias, high variance*; this is because any small change in the training data causes very different models to be generated from one another, causing *_overfitting_*.

*Capacity and Vapnik-Chervonenkis (VC) dimension*: More formally, statistical learning theory bounds the theoretical risk as a function of the empirical risk and the capacity of the hypothesis space $cal(H)$: the greater the capacity, the greater the potential difference between the training error and the real error, and therefore the greater the number of samples needed for the empirical error to be a reliable estimator of the real error.

Part of the decisions made within this thesis regarding capacity control and bias-variance control are rooted in the theoretical notions laid out in this section.

===== Particular case: multi-output regression <caso-particular-salida-multiple>

An important element used in this thesis is using a $y$ that does not contain a single value, but rather a *vector* of several biodiversity indicators simultaneously:

$ y = (y_1, y_2, ..., y_K) $

This places the problem within the subfield of *multi-output regression*, within which, broadly speaking, three main strategies fit:

+ *Model per _target_*: Consists of training $K$ single-output regression models, one for each $y_k$, ignoring any relationship between the different _targets_.
+ *Symmetric or native multi-output*: Consists of training a single model that predicts the entire vector $y$ at once, sharing parameters or internal structure across all _targets_.
+ *Chained or directional multi-output*: Consists of training a sequence of models where each one uses the predictions of the previous models as additional predictor variables or _features_ alongside the already existing ones.

From the perspective of the bias-variance tradeoff discussed in the previous section, sharing parameters between _targets_ (strategies 2 and 3) can be seen as an additional form of regularization: if the $K$ _targets_ are correlated with one another, forcing the model to explain them with a shared representation reduces the effective variance of the model set, at the cost of introducing a bias if any specific _target_ behaves differently from the rest.

These three strategies, together with the empirical comparison among them, are precisely the object of study of the #link(<comparativa-modelos>)[*Comparison of the models used*] and the results obtained in the different additional tests, which can be found in #link(<pruebas-llevadas-a-cabo>)[*Appendix V*].

#colbreak()

==== Unsupervised learning <aprendizaje-no-supervisado>

In *unsupervised learning*, the algorithm receives only input data, with no associated output, and its objective is to find structure or patterns in the data itself.

The data provided in this type of learning are unlabeled data #sub([@geronHandsOnML, @bergmannMachineLearningIBM]). Only the inputs $x_i$ are available, without any associated value $y_i$.

Since there is no target variable, there is no direct notion or idea of what can be considered a "prediction error" to minimize; therefore, instead, each family of methods defines its own criterion for what constitutes a good discovered structure.

Within this paradigm, the following families of methods stand out:

+ *_Clustering_ or grouping*: Group observations that are determined to be similar to one another, even though there is no predefined category. This is common in algorithms such as _k-means_ or hierarchical clustering.
+ *Dimensionality reduction*: Seeks to represent the original data with the smallest possible number of variables, preserving as much of the original information or variance as possible. This is common in Principal Component Analysis or PCA.
+ *Density estimation and anomaly detection*: Models the underlying probability distribution $p(x)$ of the data, such that samples with low probability can be flagged by the learned model as atypical or anomalous.
+ *Generative modeling*: Learns to generate new synthetic samples that follow the same distribution as the training data. It is a base element, among other things, of foundation models, which are mentioned in the following section. Common in _autoencoders_ and diffusion models.

Unsupervised learning has not been used in this thesis as the main modeling technique, since real biodiversity measurements are available at all times, acting as a known output; however, some of its ideas, such as *reducing correlated variables (dimensionality reduction)*, are related to the variable selection described in #link(<seleccion-de-variables>)[*Variable selection*].

===== Formalization through an internal objective function <formalizado-no-supervisado>

Unlike supervised learning, where the objective $L(y_i, f(x_i))$ is defined by direct comparison with an external label $y_i$, in unsupervised learning the signal produced by $y_i$ is replaced by an internal criterion, defined solely as a function of the $x_i$ data themselves, which each family of methods formalizes in different ways:

*_Clustering_ (_K-Means_)*: given a number of groups $k$, centroids $mu_1, ..., mu_k$ are sought that minimize the sum of squared distances within each group (inertia):

$ hat(mu) = "arg min"_(mu_1,...,mu_k) sum_(j=1)^k sum_(x_i in C_j) norm(x_i - mu_j)^2 $

*Dimensionality reduction (PCA)*: the directions $w_1, ..., w_d$ are sought, with $d$ smaller than the original dimension, that maximize the variance of the projected data, which is equivalent to solving an eigenvalue problem on the covariance matrix $Sigma$ of the data:

$ hat(w) = "arg max"_(norm(w)=1) w^T Sigma w  arrow Sigma w = lambda w $  

*Density estimation*: the probability distribution $p_theta (x)$ is sought, within a parametric family, that maximizes the likelihood of the observed data, for which samples with a very low $p_theta (x)$ are flagged as anomalous.

$ hat(theta) = "arg max"_theta Sigma_i log p_theta (x_i) $

In all three cases, the absence of an external $y$ variable forces the replacement of the notion of "prediction error" with a notion of "quality of the discovered structure," which implies that there is no way as direct as in supervised learning to validate the result against an independent test set.

==== Semi-supervised learning <aprendizaje-semi-supervisado>

*Semi-supervised learning*#sub([@geronHandsOnML]) is a middle ground between the two previous types: a small amount of labeled data (with known output) and a much larger amount of unlabeled data are available, and the algorithm takes advantage of both to improve the model, for example through *_self-training_* techniques, in which the model itself provisionally labels the unlabeled data and incorporates it into training if its confidence is sufficiently high.

It is common in domains where labeling data is costly, but collecting unlabeled data is cheap, as occurs for example in computer vision.

Semi-supervised models do not work automatically simply by adding unlabeled data: their validity depends on one of the following assumptions about the structure of the data being met#sub([@geronHandsOnML]):

- *Smoothness assumption*: Two points close together in the input space tend to have the same label, or a similar value, in regression.
- *Clustering assumption*: Points tend to form natural groupings, and points within the same cluster share a label.
- *Manifold assumption*: High-dimensional data actually concentrates on a manifold of much lower dimension, and it is on that manifold where it makes sense to measure similarity between points.

Within this paradigm, the following families of methods stand out:

- *_Self-training_*: A model is trained with labeled data, labels the unlabeled data with its own most confident predictions, and is retrained including them.
- *_Co-training_*: Two models trained on different views of the data mutually label the other model's unlabeled examples.
- *Graph-based methods*: Propagate known labels through a similarity graph built over all points, regardless of whether they are labeled or unlabeled.

It has not been used in this thesis, given that the SOB4ES project dataset is fully labeled: there is no surplus of observations without a biodiversity measurement that could be leveraged in this way.

===== Formalization of the combined objective <semi-supervisado-formalizacion>

In general, semi-supervised learning optimizes an objective function that combines a supervised term, calculated only over the $n_l$ labeled samples, with an unsupervised or regularization term, calculated over the $n_u$ unlabeled samples:

$ hat(f) = "arg min"_f 1/n_l sum_(i=1)^(n_l) L(y_i, f(x_i)) + lambda 1/n_u sum_(j=1)^(n_u) R(f, x_j) $

where:

- *$1/n_l sum_(i=1)^(n_l) L(y_i, f(x_i))$* is the supervised term.
- *$1/n_u sum_(j=1)^(n_u) R(f, x_j)$* is the unsupervised term.
- *$lambda$* controls the relative weight of the unsupervised term.
- *$R$* is the instantiation of one of the following assumptions:
  - *Consistency regularization*: penalizes when the model changes its predictions in response to small perturbations of an unlabeled input, thereby formalizing the smoothness principle.
  - *Entropy minimization*: pushes the model to make more confident predictions on unlabeled data, when working with classification models, formalizing the clustering principle.

==== Reinforcement learning <aprendizaje-por-refuerzo>

In reinforcement learning#sub([@suttonReinforcementLearning, @russellNorvigAIMA]), the algorithm/agent learns by interacting with an environment, receiving a reward or penalty depending on the actions it takes, with the goal of maximizing the accumulated reward over time.

It is usually formally modeled as a Markov Decision Process (MDP), and among its best-known algorithms are Q-learning and its variants based on deep neural networks (_Deep Reinforcement Learning_), popularized by systems such as AlphaGo#sub([@googleDeepMindAlphaGo]).

The MDP is defined as a tuple of the following form:

$ (S, A, P, R, gamma) $

Where:

- *$S$* is a set of states.
- *$A$* is a set of actions.
- *$P(s'|s,a)$* is a transition function giving the probability of moving to state $s'$ after executing action $a$ in state $s$.
- *$R(s,a)$* is a reward function.
- *$gamma in [0,1)$* is a discount factor that weighs future rewards against immediate ones.

The agent seeks a policy $pi(a|s)$ that maximizes the expected return:

$ pi^* = "arg max"_pi EE[sum_(t=0)^infinity gamma^t R(s_t, a_t)] $

Unlike supervised learning, there is no fixed set of fully correct input-output pairs provided in advance; that is, the agent itself generates its training experience through interaction with the environment, and must resolve the so-called *exploration-exploitation dilemma*.

This dilemma consists of deciding, at each step, between exploiting the action that, based on what has been learned so far, seems best, or exploring different actions that could result in better long-term rewards but whose value is not yet known with certainty.

Algorithms such as Q-learning directly learn a value function *$Q(s,a)$* that estimates the expected return of taking action $a$ in state $s$ and thereafter following the optimal policy, without needing to explicitly know $P$ or $R$.

It is the paradigm closest to Samuel's original 1959 program that gave the field its name#sub([@russellNorvigAIMA]). It has not been used in this thesis, since there is no environment with which the model interacts sequentially, nor any notion of reward: this is a prediction problem over already-collected data, not a sequence of decisions.

#colbreak()

===== Formalization through an internal objective function <aprendizaje-refuerzo-formalizacion>

Instead of optimizing the policy directly, many reinforcement learning algorithms first learn a *value function*, which estimates the expected return from a state (or a state-action pair) following a given policy.

The value function of a state under policy $pi$ is defined as:

$ V^pi (s) = EE[ sum_(t=0)^infinity gamma^t R(s_t, a_t) | s_0 = s ] $

and satisfies the *Bellman equation*, which recursively expresses the value of a state in terms of the value of its possible following states:

$ V^pi (s) = sum_a pi(a|s) sum_(s') P(s'|s,a) [ R(s,a) + gamma V^pi (s') ] $

This recursiveness is the basis of _value-based_ algorithms such as Q-learning, which iteratively learn $Q(s,a)$ without needing to know $P$ or $R$ in advance, updating estimates from observed experience.

There is an alternative family of algorithms, _policy-based_ methods, which instead of learning a value function and deriving the policy from it, parameterize and optimize the policy $pi(a|s)$ directly through gradient ascent on the expected return (policy gradient theorem).

The _value-based_ versus _policy-based_ distinction, within reinforcement learning, is a distant parallel to the distinction between discriminative models and models with a directly optimized objective function.

// 5.2.- Variable selection

#colbreak()

== Variable selection <seleccion-de-variables>

Before training the models described in the previous section, it is common to reduce the set of candidate predictor variables to a more manageable and less redundant subset. This not only simplifies the model, but in models such as _Ridge_, it becomes practically necessary when severe collinearity exists (see #link(<regresion-ridge>)[*_Ridge_ Regression*]).

In the machine learning literature, variable selection methods are traditionally grouped into three families, according to their relationship with the final predictive model.

=== Filter methods <metodos-de-filtrado>

*Filter methods* evaluate the relevance of each variable, or of each pair of them, independently of the model that will be trained afterward, based solely on the statistical properties of the data. They are computationally cheap and are usually applied as a first step, before any type of training.

Filter methods include, among others, the following:
- *Correlation between pairs of predictor variables:* Allows direct redundancy between two variables to be detected, discarding one from each highly correlated pair. Pearson is used for linear correlations and Spearman for monotonic (linear or non-linear) relationships.
- *Variance Inflation Factor (VIF):* unlike pairwise correlation, it detects multivariate collinearity, that is, a variable may not be highly correlated with any single other variable individually, but it may itself be an approximate linear combination of several of them at the same time.
- *Correlation between each predictor variable and the _target_:* allows variables with practically no relationship to what is being predicted to be discarded, regardless of their relationship with the rest of the predictor variables.
- *Minimum variance:* allows near-constant variables to be discarded, as they contribute little or no discriminative information.

The main limitation of these filter methods is that, by ignoring the final model, they can discard a variable that is individually uninformative but turns out to be useful in combination with others, or keep variables that are redundant from the point of view of a specific model even though they are not statistically redundant in general.

=== Wrapper methods <metodos-de-envoltura>

Unlike filter methods, *wrapper methods* evaluate subsets of variables by training and validating the actual model with each candidate subset, and using the resulting performance as the selection criterion.

They are computationally more expensive than filter methods, but they take into account interactions between variables and are specific to the model employed.

Some wrapper methods are the following:
- *Recursive feature elimination (RFE):* trains the model with all the variables, removes the least important one according to some criterion, and repeats the process until reaching the desired number of variables.
- *Forward/backward sequential selection:* starts from an empty or complete set of variables and adds/removes one variable at each step depending on which one most improves or least worsens the model's performance.

#colbreak()

=== Embedded methods <metodos-de-embebido>

In *embedded methods*, variable selection occurs as part of the training process itself, without needing a separate phase before or after. They are the most computationally efficient of the three types of methods mentioned, because they do not require repeatedly training the model with different subsets of variables.

The most relevant types of embedded models are the following:

- *L1 regularization (Lasso):* unlike the L2 penalty of _Ridge_ (see #link(<regresion-ridge>)[*_Ridge_ Regression*]), the L1 penalty can drive coefficients exactly to zero, thereby performing implicit variable selection during the linear model's own fitting process.

  This type of regularization is used in one of the tests carried out with the models, which can be seen in Appendix V.

- *Variable importance from tree-based models:* _Random Forest_ and XGBoost natively provide a measure of importance (mean decrease impurity/MDI, or permutation importance) which, although typically calculated after training the complete model, can be used iteratively as an embedded selection criterion. See #link(<random-forest>)[*_Random Forest_*] and #link(<xgboost>)[*XGBoost*].

=== Variables used <variables>

Throughout the development of the different models, which can be seen in the project's GitHub repository#sub([@githubTFGRepo]) and also in #link(<modelos-empleados>)[*Appendix II*], the same set of predictor and target variables, common to all of them, has been used.

Among all the possible variables within the final _dataset_, the variables selected as predictors have been the following, which can be seen in #ref(<tab-1>); the rest of the variables existing within the dataset used in the #link(<capa-modelado>)[*Modeling layer*] are indicated in #link(<informe-eda>)[*Appendix I*].

#figure(
  align(center)[
    #table(
        columns: (25%, 75%), 
        align: (center + horizon),
        fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") },  
    table.header(
      table.cell(align: center)[*Category*],
      table.cell(align: center)[*Variables*],
    ),  
    table.cell(align: center)[*Soil cover and \ structure*], 
      grid(
        columns: (1fr, 1fr),
        align: left,
        [
          total_plant_cover_z\
          clay_content_z\
          silt_content_z\
          sand_content_z\
        ],
        [        
          aggregate_stability_z\
          bulk_density_z\
          soil_moisture_z\
        ]
      ),
    table.cell(align: center)[*Soil chemistry and metals*], 
      grid(
        columns: (1fr, 1fr),
        align: left,
        [
          as_z\
          cu_z\
          k_z\
          mo_z\
          ni_z\ 
        ],
        [        
          p_z\
          pb_z\
          zn_z\
          soil_ph_z\
          plot_total_organic_c_z\
          plot_total_n_z\ 
        ]
      ),
    table.cell(align: center)[*Climate and remote sensing (from Google Earth Engine)*], 
      grid(
        columns: (1fr, 1fr),
        align: left,
        [
          gee_temp_media_C_z\
          gee_humedad_rel_pct_z\
        ],
        [        
          gee_ndvi_verano_z\ 
        ]
      ),
    table.cell(align: center)[*Topography (from DEM)*], 
      grid(
        columns: (1fr, 1fr),
        align: left,
        [
          dem_elevacion_m_z\
          dem_pendiente_deg_z\
        ],
        [        
          dem_orientacion_deg_z\
        ]
      ),
    table.cell(align: center)[*European reference variables (EU layers)*], 
      grid(
        columns: (1fr, 1fr),
        align: left,
        [
          eu_clay_content_z\
          eu_sand_content_z\
          eu_silt_content_z\
          eu_water_holding_capacity_z\
          eu_cn_ratio_z\
        ],
        [        
          eu_p_z\
          eu_ph_z\
          eu_as_z\
          eu_organic_carbon_octop_z\
          eu_zn_z\
        ]
      ),
    )],
     caption: [Predictor variables used.],
     kind: table,
)<tab-1>

In addition to the table of predictor variables whose definitions can be found in #link(<informe-eda>)[*Appendix I*], #ref(<tab-2>) shows the variables selected as target variables (_targets_) to be predicted by the developed models.

#colbreak()

#figure(
  align(center)[
    #table(
      columns: (30%, 70%), 
      align: (center + horizon),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
    table.header(
      table.cell(align: center)[*Category*],
      table.cell(align: center)[*Variables*],
    ),  
    table.cell(align: center)[*nematode_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of soil nematodes.], 
    table.cell(align: center)[*macro_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of soil macrofauna.], 
    table.cell(align: center)[*earthworm_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of earthworms.], 
    table.cell(align: center)[*orib_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of oribatid mites.],
    table.cell(align: center)[*meso_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of soil mesofauna.], 
    table.cell(align: center)[*coll_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of springtails.], 
    table.cell(align: center)[*bac_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of the bacterial community.], 
    table.cell(align: center)[*fun_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of the fungal community.], 
    table.cell(align: center)[*euk_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of the eukaryotic community.],
    table.cell(align: center)[*oomy_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of oomycetes (Oomycota).], 
    table.cell(align: center)[*cerc_shannon_z*], 
      table.cell(align: left)[Shannon biodiversity index of cercozoans (Cercozoa, protists).],
    table.cell(align: center)[*macro_order_richness_z*], 
      table.cell(align: left)[Richness of soil macrofauna orders.], 
    table.cell(align: center)[*earthworm_richness_z*], 
      table.cell(align: left)[Species richness of earthworms.], 
    table.cell(align: center)[*orib_species_richness_z*], 
      table.cell(align: left)[Species richness of oribatid mites.],
    table.cell(align: center)[*meso_species_richness_z*], 
      table.cell(align: left)[Species richness of soil mesofauna.], 
    table.cell(align: center)[*coll_species_richness_z*], 
      table.cell(align: left)[Species richness of springtails.], 
    table.cell(align: center)[*bac_asv_richness_z*], 
      table.cell(align: left)[Bacterial ASV richness.], 
    table.cell(align: center)[*fun_asv_richness_z*], 
      table.cell(align: left)[Fungal ASV richness.], 
    table.cell(align: center)[*euk_asv_richness_z*], 
      table.cell(align: left)[Eukaryotic soil ASV richness.],
    table.cell(align: center)[*oomy_asv_richness_z*], 
      table.cell(align: left)[Oomycete ASV richness.], 
    table.cell(align: center)[*cerc_asv_richness_z*], 
      table.cell(align: left)[Cercozoan ASV richness.],   
    )],
     caption: [Target variables used.],
     kind: table,
) <tab-2>

#colbreak()

== Machine learning models used <modelos-de-aprendizaje-automatico-empleados>

In the #link(<herramientas>)[*Tools used*] and #link(<arquitectura>)[*General architecture*] sections, a bit further on in this document, the technologies and tools used throughout this entire thesis will be described, both at a theoretical and practical level, for the development of the models, as well as for their evaluation and the carrying out of tests and activities, which can be found in #link(<modelos-empleados>)[*Appendix II*], #link(<elementos-auxiliares>)[*Appendix IV*], and #link(<pruebas-llevadas-a-cabo>)[*Appendix V*] respectively.

In this section, the information already provided by the previously mentioned sections will be complemented with the theoretical foundations of each trained model: its basic operation and the corresponding justification for why these models, and not others, have been considered for this particular thesis.

In the event that variants of the base models have been used, these will also be explained below.

Additionally, in #link(<modelos-empleados>)[*Appendix II*], the base code for all the models used can be found.

=== _Ridge_ Regression <regresion-ridge>

_Ridge_ regression models are a variant of base regression models, but which include regularization to correct overfitting of the training data when developing machine learning models.

This model variant was originally proposed by Hoerl and Kennard in 1970#sub([@hoerlRidgeRegression]) in response to the instability problems that appeared when predictor variables presented high levels of collinearity#sub([@ridgeRegressionIBM]).

While ordinary linear regression seeks the coefficients $w$ that minimize only the squared error:

$ hat(w) = op("arg min")_w quad parallel y - X w parallel^2 $

_Ridge_ adds a penalty proportional to the square of the magnitude of the coefficients, controlled by the hyperparameter $alpha$:

$ hat(w)_"ridge" = op("arg min")_w quad parallel y - X w parallel^2 + alpha parallel w parallel^2 $

When $alpha = 0$, _Ridge_ reduces to ordinary linear regression, but as $alpha$ increases, the coefficients "shrink" toward zero without ever reaching zero entirely, unlike Lasso, reducing the model's variance at the cost of introducing a small bias.

Unlike ordinary linear regression, which does not have a stable solution when there is perfect or near-perfect collinearity between variables, _Ridge_ always has a unique closed-form solution, which is the following:

$ hat(w) = (X^T X + alpha I)^(-1) X^T y $

#rect[*Note:* Collinearity between variables in _Ridge_ causes the matrix $X^T X$ to become non-invertible or ill-conditioned.]

This means that by adding $alpha I$ to $X^T X$, the matrix is guaranteed to be invertible regardless of the degree of collinearity between the different predictor variables, a property relevant to this thesis, where several of the edaphic and climatic variables are correlated with one another because they come from related sources (see #link(<informe-eda>)[*Appendix I*]).

#colbreak()

*Effective degrees of freedom and choice of $alpha$:* A useful way to understand the effect of regularization is through the so-called effective degrees of freedom of the model:

$ "df"(alpha) = sum_(j=1)^p d_j^2 / (d_j^2 + alpha) $

where *$d_j$* are the singular values of $X$.

When $alpha = 0$, df($alpha$) = p. This means that all the degrees of freedom of the linear model are used. As $alpha$ increases, df($alpha$) decreases, reflecting that the model effectively uses fewer free parameters.

*Standardization requirement:*

The interpretation of _Ridge_'s coefficients in terms of relative importance is only valid if the predictor variables are on the same scale, since the penalty $parallel w parallel^2$ treats all coefficients equally regardless of the original scale of the variable they multiply.

For this reason, all predictor variables in this thesis have been normalized (mean 0, variance 1) before training.

The reasons for its use in this thesis as one of the 8 models to be trained and tested are the following:

+ The coefficients are directly interpretable in terms of the direction and magnitude of the effect or relevance that each predictor variable has on the Shannon biodiversity index H' or the richness of the different biological groups, provided that these variables are normalized, which is the case in this thesis.
+ Being a simple and computationally cheap model, it serves as a baseline for comparing models that require more computational resources and are more complex, allowing us to test in this way whether the data is well predicted by simple models rather than resorting to more complex models.

=== _Random Forest_ <random-forest>

_Random Forest_, proposed by Breiman in 2001#sub([@breimanRandomForests]), is a decision-tree-based ensemble method that combines the predictions of multiple independently trained trees to obtain a more robust prediction than that of a single tree. It relies on two sources of randomness, from which it takes its name _Random Forest_:

- _*Bagging (bootstrap aggregating):*_ each tree is trained on a random sample with replacement from the original training set, so that each tree sees a slightly different version of the data.
- *Random variable selection:* At each split of each tree, only a random subset of the available predictor variables is considered, rather than all of them.

For a regression task such as this thesis's, the final prediction is the average of the individual predictions of the N trees in the forest:

$ hat(y) = 1/N sum_(i=1)^N hat(y)_i $

By averaging trees that make different errors from one another, thanks to the dual randomness introduced, the variance of the set is reduced without hardly increasing the bias, which makes _Random Forest_ especially robust against overfitting compared to a single decision tree.

#colbreak()

*Variance reduction and correlation between trees:* If each individual tree has variance $sigma^2$ and the trees in the forest are correlated with one another with a mean coefficient $rho$, the variance of the average of N trees is:

$ "Var"(hat(y)) = rho sigma^2 + frac(1 - rho, N) sigma^2 $

This expression is key to understanding why _Random Forest_ introduces random variable selection in addition to *_bagging_*: _bagging_ alone already reduces the second term (the one that decreases with $N$), but the resulting trees tend to be highly correlated with one another (they share the most predictive variables at the first _splits_); by forcing each split to consider only a random subset of variables, $rho$ is reduced, and therefore so is the first term, which is the one that does not disappear no matter how much $N$ is increased.

*Variable importance:* _Random Forest_, in its scikit-learn#sub([@scikitLearn]) implementation, natively provides two ways of estimating the importance of each predictor variable: *mean decrease impurity (MDI) importance*, calculated as the mean variance reduction (in regression) contributed by each variable at the nodes where it was used to split, weighted by the proportion of samples reaching each node; and *permutation importance*, which measures the drop in model performance when the values of a variable are randomly shuffled in the validation set, keeping the rest intact. The second is more robust against variables with many levels or high cardinality, though computationally more expensive.

Both measures have been used in this thesis as a complement to SHAP#sub([@shapDocs]) (see #link(<capa-evaluacion>)[*Model evaluation layer*]).

This model has been considered, together with its multi-output variant, for its good behavior with small datasets such as this thesis's, its tolerance to correlated predictor variables, and for natively providing a variable importance measure, complementing SHAP (see the #link(<capa-evaluacion>)[*Model evaluation layer*]).

==== _Random Forest_ multi-output <random-forest-multisalida>

scikit-learn's `RandomForestRegressor` module natively supports a multi-output $y$ matrix, allowing all trees to be trained to be able to predict multiple indicators at once, and from which each node's splitting criterion is calculated jointly across all outputs.

This means that, unlike training a single independent model per indicator/_target_, the multi-output variant allows the same tree to capture splitting patterns that are simultaneously informative for several correlated _targets_ without needing an explicit chaining mechanism like RegressorChain, which is explained in more detail in the following sections.

The prediction for the k-th _target_ in the multi-output variant is still the average of the predictions of the N trees in the forest for that specific _target_:

$ hat(y)_k = 1/N sum_(i=1)^N hat(y)_(i,k) $

but, unlike training $K$ independent forests (one per _target_), here the $N$ trees are shared among all _targets_, which reduces the total computational cost and allows for a direct comparison of whether joint learning provides an advantage over the independent variant (see #link(<pruebas-llevadas-a-cabo>)[*Appendix V*]).

#colbreak()

=== XGBoost <xgboost>

In *XGBoost*, also known as _*Gradient Boosting*_, trees are created and built sequentially (unlike _Random Forest_, which trains and builds them independently and in parallel) so that each new tree is trained to correct the errors or residuals made by its already-trained set of predecessor trees.

The prediction after adding the m-th tree is defined additively:

$ F_m (x) = F_(m-1)(x) + eta h_m (x) $

where:

- *$F_(m-1)(x)$* is the accumulated prediction of the previous trees.
- *$h_m(x)$* is the new tree trained to approximate the negative gradient of the loss function.
- *$η$* is the learning rate, which controls how much each new tree contributes to the final prediction.

This sequential approach usually allows for achieving superior performance to _Random Forest_ with fewer trees, but it also makes it more sensitive to overfitting if the number of trees or the learning rate are not adjusted correctly.

*Regularized objective:* Unlike classic _gradient boosting_, XGBoost optimizes, at each iteration, a second-order approximation (Taylor expansion) of the loss function, and includes an explicit regularization term on the complexity of the added tree#sub([@chenXGBoost]):

$ L^((m)) approx sum_(i=1)^n [ g_i h_m (x_i) + 1/2 l_i h_m (x_i)^2 ] + Omega(h_m), quad Omega(h_m) = gamma T + 1/2 lambda sum_(j=1)^T w_j^2 $

where:
- *$g_i$* is the first derivative of the loss function with respect to the current prediction.
- *$l_i$* is the second derivative of the loss function with respect to the current prediction.
- *$T$* is the number of leaves of tree hm.
- *$w_j$* is the prediction value of leaf j.
- *$lambda, gamma$* are hyperparameters that penalize trees with too many leaves or with weights that are too large.

This explicit regularization, together with row and column subsampling (the `subsample` and `colsample_bytree` parameters), is what makes XGBoost more resistant to overfitting than a basic _gradient boosting_ implementation, while still being more sensitive than _Random Forest_ to the number of trees and the learning rate if they are not tuned via cross-validation.

This model has been considered, together with its multi-output variant, for being one of the models that shows the best overall performance based on the results reported in the literature reviewed in the context of soil biodiversity problems with small datasets (see #link(<antecedentes-y-contexto>)[*Background and context*]).

This fact is confirmed once again with the multi-output variant, as will be seen later in #link(<conclusiones>)[*Conclusions*].

#colbreak()

==== XGBoost multi-output <xgboost-multisalida>

XGBoost does not natively support multiple output in all versions of its library. For this, it is necessary to explicitly use the `multi_strategy` parameter of the XGBRegressor module, which supports the following strategies:

+ *`one_output_per_tree`:* Default option, an independent set of trees is trained for each _target_, equivalent to training K separate XGBoost models, although sharing the same training call.
+ *`multi_output_tree`:* Each tree is trained to predict all _targets_ at once, similarly to how _Random Forest_ does it natively in its multi-output variant, allowing the tree splits to capture shared relationships between correlated _targets_.

In this thesis, the *`multi_output_tree`* strategy has been used, precisely to be able to compare, under the same conditions as _Random Forest_'s multi-output variant, whether the joint learning of the different biodiversity indicators provides a real advantage over independent modeling, a comparison that in the #link(<conclusiones>)[*Conclusions*] of this thesis turns out to be favorable to multi-output XGBoost over the rest of the models.

#colbreak()

=== RegressorChain <regressorchain>

The previous models, in their multi-output form, treat all _targets_ symmetrically within the same tree or coefficients. *RegressorChain*#sub([@scikitLearn]), based on the classifier chains concept proposed by Read _et al._#sub([@readClassifierChains]), approaches multi-output regression differently: by chaining one base model per _target_, so that each model in the chain receives as input the original predictor variables together with the predictions already generated by the previous models in the chain:

$ hat(y)_k = f_k (X, hat(y)_1, hat(y)2, dots, hat(y)_(k-1)) $

In this way, if the biodiversity indicators are related to one another, the model can explicitly and directionally take advantage of that relationship to improve the prediction of the later _targets_ in the chain.

Within this thesis, *_Random Forest_* is used as the base model of the *RegressorChain*, and the hyperparameters are adjusted only once within the base model; they are not calculated per _target_ nor per position, but over the entire training set.

The order in which the _targets_ and previous chains are traversed is a detail that determines the model's final output, that is, the order of the chains has a direct impact on the final result. This is because a _target_ placed at the beginning of the chain never receives the predictions of the others as input, while one placed at the end benefits from all the previous ones.

To decide the order of the chains, there are different ways to do it:

- *Manual:* Consists of choosing a criterion, such as the variance of each _target_, and ordering based on that criterion. It is the most interpretable option, since the order has a defensible meaning established in advance, but it depends on the reasoning and prior knowledge being correct.
- *Based on the data itself:* Consists of calculating some association statistic between _targets_ and chaining the most related _targets_ first. Within the reviewed literature (see #link(<referencias>)[*References*]), this strategy is considered a second-order strategy, for modeling relationships between _targets_, as opposed to first-order strategies and higher-level ones, which attempt to capture joint relationships between two or more _targets_ at once#sub([@readPfahringerReview2021]).
- *As a search problem:* Consists of using techniques such as _beam search_, Monte Carlo methods#sub([@readMartino2020]), or genetic algorithms#sub([@readPfahringerReview2021]) given that evaluating all possible combinations of a set of _targets_ can become intractable. These methods usually improve on a manual order or a purely random one, but require training and evaluating the entire chain many times before reaching the final order, with the consequent computational cost.
- *From a probabilistic dependency model:* Consists of using some probabilistic model, such as, for example, Bayesian networks#sub([@sucarBayesianChains]), learned over the _targets_ themselves. The _targets_ that do not depend on others go first in the chain, and those that depend on more _targets_ go later.

It should be noted that none of these strategies guarantees finding a truly optimal order, and all share the same common risk: that the chosen order considerably harms the _targets_ that end up worst positioned in the chain.

#colbreak()

=== Neural networks <redes-neuronales>

As a deep learning alternative to the previous models, a *multilayer perceptron* (_Multi-Layer Perceptron_, MLP) has also been trained, implemented with PyTorch#sub([@pytorchDocs]). An MLP is made up of an input layer, one or more hidden layers, and an output layer, where each layer transforms the output of the previous one:

$ a^((l)) = f(W^((l)) a^((l-1)) + b^((l))) $

with $a^(l)$ being the output of layer $l$, $W^(l)$ and $b^(l)$ the learned weights and biases of that layer, and f a non-linear activation function, which allows the model to learn non-linear relationships between the environmental variables and soil biodiversity.

Within the MLP models, two variants have been developed, which will be explained below in the following subsections, but at a common level, both models, within the hidden layer, stack a block with the following structure, which ends in a linear output layer with as many neurons as _targets_ are selected, with no activation function:

$ a^((l)) = "Dropout"("ReLU"(W^((l)) a^((l-1)) + b^((l)))), quad hat(y) = W^((L)) a^((L-1)) + b^((L)) $

Training, using the *ReLU* function, which introduces non-linearity, adjusts the network's weights by minimizing a loss function through gradient backpropagation (_backpropagation_)#sub([@rumelhartBackprop]) and the Adam optimization algorithm#sub([@kingmaAdam]), which combines momentum and a per-parameter adaptive learning rate to accelerate and stabilize convergence compared to standard stochastic gradient descent.

Despite the fact that the literature reviewed in #link(<antecedentes-y-contexto>)[*Background and context*] indicates and suggests that neural-network-based models generally do not outperform tree-based models when training with small datasets, this model has been included to empirically test and contrast that hypothesis.

==== Multi-output MLP <mlp-multisalida>

In this variant, the network's output layer has as many neurons as _targets_ to predict, and the network is trained by minimizing the *standard mean squared error (MSE)*, calculated and averaged jointly over all the _targets_ at once:

$ L(y, hat(y)) = 1/K sum_(k=1)^K (y_k - hat(y)_k)^2 $

By sharing the hidden layers among all _targets_, this architecture forces the network to learn a common internal representation of the environmental variables that is useful for predicting all the biodiversity indicators simultaneously, a _multi-task learning_ approach that can improve generalization, if the _targets_ share structure, but that can also harm a specific _target_ if its patterns differ greatly from those of the rest (an effect known as _negative transfer_).

#colbreak()

==== MLP with custom loss function <mlp-con-funcion-de-perdida-personalizada>

In this second variant, instead of establishing the relationships implicitly, they are established explicitly, incorporating within that same relationship a loss function that is minimized during training.

The loss function implemented for this case combines standard MSE with a term that penalizes when the correlation matrix between the 21 predicted _targets_ deviates from the correlation matrix between the real _targets_ of the training data batch:

$ L(y, hat(y)) = "MSE"(y, hat(y)) + lambda_"corr" parallel "Corr"(y) - "Corr"(hat(y)) parallel_F $

where:
- *$"Corr"(x)$* is the Pearson correlation matrix between the 21 _targets_ calculated over the batch.
- *$parallel x parallel_F$* is the Frobenius norm.
- *$lambda_"corr"$* controls the weight of the penalty; if it equals 0, the model will behave like the multi-output variant.

The goal of this loss function is to force the network to preserve, in addition to point-by-point accuracy, the covariation structure between the different biodiversity indicators, that is, that if two indices tend to rise or fall together in real data, the model does not break that relationship in its predictions, even though it predicts each individual value with some margin of error.

=== Comparison of the models used <comparativa-modelos>

#ref(<tab-3>) shows a quick comparison of the models described in the previous sections.

#figure(
  table( 
    columns: (20%, auto, auto, auto, auto, 20%),
    align: horizon, 
    fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
    table.header([*Criterion*], [*_Ridge_*], [*_Random Forest_*], [*XGBoost*], [*Regressor Chain*], [*MLP*]), 
      [*Non-linear \ relationships*], [No], [Yes], [Yes], [Yes (depends\  on base model)], [Yes], 
      [*Native interpretability*], [High], [Medium], [Medium], [Medium \ (inherited from base model)], [Low], 
      [*Robustness to \ collinearity*], [Requires \ regularization], [High], [High], [High (depends on \ base model)], [Medium], 
      [*Relates the \ _targets_ to each other*], [No], [Yes (symmetric)], [Yes (symmetric)], [Yes \ (directional)], [Yes (shared representation)], 
      [*Sensitivity to \ hyperparameters*], [Low], [Low-medium], [Medium-high], [Medium (depends on \ base model)], [High], 
      [*Overfitting \ risk*], [Low], [Low], [Medium], [Medium (depends on \ base model)], [High], 
    ),
    caption: [Comparison of base models.],
    kind: table
) <tab-3>

#colbreak()

== Evaluation and validation metrics <metricas-de-evaluacion-y-validacion>

Evaluating a machine learning model consists of summarizing, using one or several numerical indices, the extent to which its predictions approximate the actual values on data the model has not seen during training.

This section organizes the relevant metrics according to the type of problem to which they respond. These can be classified into two general categories, which are explained below in the following sections:
+ Regression metrics.
+ Classification metrics.

=== Regression metrics <metricas-regresion>

*Regression metrics* evaluate the distance between a real value and a predicted value, both continuous, without needing to translate them into categories beforehand, as is done in classification metrics.

They are the natural type of metric when the goal of the models is to approximate a numerical magnitude with the greatest possible fidelity.

==== Coefficient of determination <coeficiente-determinacion>

The coefficient of determination measures what proportion of the variance of the target variable is explained by the model, relative to a trivial baseline model that always predicts the mean:

$ R^2 = 1 - frac(sum_(i=1)^n (y_i - hat(y)i)^2, sum(i=1)^n (y_i - overline(y))^2) = 1 - frac("SS""res", "SS""tot") $

where:
- *$"SS"_"res"$* is the residual sum of squares, i.e., the model's error.
- *$"SS"_"tot"$* is the total sum of squares, i.e., the variance of the data with respect to its own mean.

The value of $R^2$ ranges between 1 and 0, but can reach negative numbers, indicating that it predicts worse than the trivial reference model of simply predicting the mean. If the value is 0, it means it predicts the mean, while if the value of $R^2$ is one or very close to it, that implies the model predicts much better than simply using means.

Its main limitation is the fact that it cannot distinguish whether its model improves performance within the central range or in extreme cases, and it can be misleading in cases trained with a small _dataset_; despite that, it is very useful, since being a relative metric, it allows us to see general-level performance of models and facilitates comparison between the different models developed for this thesis.

==== Root mean squared error <raiz-error-cuadratico>

$ "RMSE" = sqrt(1/n sum_(i=1)^n (y_i - hat(y)_i)^2) $

Unlike $R^2$, RMSE is expressed in the same units in which the target variables used are represented, which facilitates its direct interpretation as "typical error magnitude." By squaring each residual before averaging, RMSE tends to end up disproportionately penalizing large errors compared to small ones.

This means that a single very poorly predicted point can cause the RMSE value to be much larger compared to the result of other, more relative metrics, making it harder to justify the metric's result. This makes RMSE very sensitive to outliers, which may be relevant for biodiversity values.

==== Mean absolute error <error-absoluto-medio>

$ "MAE" = 1/n sum_(i=1)^n abs(y_i - hat(y)_i) $

MAE is also expressed in the original units of the target variable, but, by not squaring the errors, it treats all errors proportionally to their magnitude, without the extra penalty that RMSE applies to large errors.

This makes it more robust against outliers, but it also makes it less sensitive to large errors that may be relevant for the model's practical reliability.

Generally, comparing MAE with RMSE can provide an informative view of how frequently there are large occasional errors, based on the difference between the two values. If they remain roughly equal, this means errors tend to be small and homogeneous, while the opposite case implies there are many large errors within the predictions. Therefore, reporting both metrics together usually gives more information than reporting them separately.

=== Classification metrics <metricas-clasificacion>

*Classification metrics* evaluate the correspondence between a real label and a predicted label, both categorical and belonging to a finite set of classes.

When the original problem is a regression one, an _a posteriori_ discretization can be chosen in order to apply this type of metric, thereby also having a categorical point of view in addition to the numerical one.

==== Accuracy <accuracy>

Accuracy measures the proportion of samples whose predicted class matches the real class:

$ "Acc" = 1/n sum_(i=1)^n bb(1)(hat(y)_i^"cls" = y_i^"cls") $

where:
- *$bb(1)( · )$* is the indicator function#sub([@scikitLearn]).

Its main limitation is that it becomes misleading when the classes are highly imbalanced, since a trivial model that always predicts the majority class can obtain high accuracy without having learned anything. This limitation, however, is largely mitigated by the design of the discretization used in each case.

Even so, accuracy does not distinguish the type of error made, and therefore one usually resorts to the #link(<kappa-de-cohen>)[*Cohen's Kappa Coefficient*], explained later in this document.

==== Precision, _recall_, and F1 <F1>

Within a multiclass problem, *precision* and _*recall*_ are first defined per class, treating each class c as a binary problem:

$ "Precision"_c = frac("TP"_c, "TP"_c + "FP"_c) quad quad "_Recall_"_c = frac("TP"_c, "TP"_c + "FN"_c) $

where TPc, FPc, and FNc are, respectively, the true positives, false positives, and false negatives of class c#sub([@scikitLearn]). Precision indicates "of the samples the model labeled as c, how many actually were," while recall indicates "of the samples that were actually c, how many did the model detect."

#colbreak()

*F1* combines both into their harmonic mean, which penalizes more heavily than an arithmetic mean when one of the two is very low, even if the other is high.

$ "F1"_c = 2 dot frac("Precisión"_c dot "_Recall_"_c, "Precisión"_c + "_Recall_"_c) $

==== Cohen's Kappa Coefficient <kappa-de-cohen>

Cohen's Kappa Coefficient#sub([@cohenKappa]) corrects the limitation presented by #link(<accuracy>)[*_Accuracy_*] by comparing the observed agreement with the agreement expected by chance:

$ kappa = frac(p_0 - p_e, 1 - p_e) $

A $k = 1$ indicates perfect agreement, while a $k = 0$ indicates that the agreement is worse than one chosen at random. In this thesis, since classes have a natural order (Low, Medium, and High) and are not mere nominal labels with no apparent relationship to one another, it turns out to be more useful and informative to use the weighted variant of the Kappa Coefficient, proposed by Cohen#sub([@cohenWeightedKappa]), which penalizes the discount proportionally to the distance between the classes involved, that is, confusing Low with High, for example, will be penalized more heavily than confusing Low with Medium, thus qualitatively indicating that the first error is much more serious than the second.

$ kappa_w = 1 - frac(sum_(i,j) w_(i,j) O_(i,j), sum_(i,j) w_(i,j) E_(i,j)) $

where:
- *$O_("ij")$* is the observed agreement matrix between the real class $i$ and the predicted class $j$.
- *$E_("ij")$* is the chance-expected agreement matrix between the real class $i$ and the predicted class $j$.
- *$w_("ij")$* are the penalty weights, in their linear variant, such that the main diagonal $(i = j)$ does not penalize and the penalty grows linearly with the ordinal distance between classes.
Weighted Kappa offers a reading more suited to the ordinal nature of the discretization than simple accuracy, that is, two models may present the same accuracy but present different weighted Kappa coefficients, depending on how the errors are concentrated.

==== Confusion matrices <matrices-de-confusion>

The confusion matrix#sub([@scikitLearn]) is not, in itself, a scalar metric, but rather a contingency table that breaks down, for each combination of real class and predicted class, the corresponding number of samples. Unlike accuracy, F1, or Kappa, which summarize the classifier's performance derived into a single number, the confusion matrix allows the pattern of errors to be identified, that is, it allows a graphic view of the confusion trends a model may present.

Normalized by rows, the confusion matrix can be read directly as a rate of hits and types of error per class, which facilitates comparison between _targets_ with different numbers of samples and between models with different overall accuracy.

// 5.5.- Architecture used

  #colbreak()

== General architecture <arquitectura>
To provide an answer to the stated objectives and enable the prediction of soil biodiversity from environmental variables, a software architecture has been designed based on a modular and decoupled data flow, thereby allowing any change in one of the layers to not require making changes to the rest of the layers.

The use of this approach guarantees the system's reproducibility in the face of the possibility of including new data sources or new machine learning algorithms.

The architecture explained previously is made up of four layers, which transform the raw data into one or several predictive models for their future evaluation and verification. This layer structure can be seen in the diagram in #ref(<fig-2>).

#figure(
  image("../diagramas/arquitectura.png"), 
  caption:[Software architecture of the project.],
  kind: auto
)<fig-2>

  #colbreak()

=== Data ingestion layer <capa-ingesta>

This layer is responsible for acquiring data through the different APIs to be used, as well as loading the different _dataset_ files stored on the device itself.

Data acquisition is carried out in two phases, based on the origin of the data to be collected:
+ *Local data ingestion:*

  Local data collected by the European SOB4ES group are read, as are other European data sources stored locally, which contain the raster layers from ESDAC, CORINE Land Cover, among other data sources that provide us with physicochemical information about the areas where the different tests were carried out.

+ *Remote data ingestion (APIs):*
  - It is implemented through the use of APIs to obtain other data not collected within the local data, such as, for example, climate data and other data of interest such as terrain slope.
  - For this, the following services are used:
    + *Google Earth Engine (GEE)#sub([@googleEarthEngine]):* Through Python's earthengine-api module, for the automated extraction of data such as Sentinel-2 satellite images used to calculate vegetation indices and temperature and humidity averages.
    + *Copernicus Climate Data Store (CDS)#sub([@copernicusHomepage, @soilMicrobiomePrediction]):* Through Python's cdsapi module for downloading climate reanalysis data, which includes accumulated monthly precipitation data.
    + *Copernicus DEM (via AWS)#sub([@copernicusDEM]):* Download of the DEM (_Digital Elevation Model_), used to obtain elevations, slopes, and terrain orientations.
In addition to the phases of data acquisition, we highlight the following libraries used for it:
- *pandas#sub([@pandas]):* Library used for the manipulation and engineering of tabular data. Allows the reading and writing of .csv and .xlsx (Excel) files. It can also handle joins, filtering, and vectorized operations over multiple rows without much complexity, and efficiently.
- *earthengine-api#sub([@googleEarthEngine]):* Google's official development library that enables the remote connection, authentication, and orchestration of geospatial processing _scripts_ on the Google Earth Engine API.
- *cdsapi#sub([@copernicusHomepage]):* Library that enables direct and official access to the CDS API, for sending parameterized data extraction requests and for automatic downloading of requested meteorological data.

At the end of all the processing of this layer, a requirements.txt file is created whose purpose is to store all Python dependencies so that what has been done can be reproduced in new environments.

#rect[
  *Note:* When carrying out remote data ingestion, we take as a reference the coordinates obtained through local data ingestion. This allows for the efficient retrieval of the necessary data and avoids obtaining unnecessary data or creating many more missing data points.
]
  
#colbreak()

=== Data processing layer <capa-procesamiento>

This layer aims to unify the different data sources under a common coordinate framework and resolve the different discrepancies between the data, standardizing and harmonizing them so they can be used in future layers.

This process is done by dividing it into three subprocesses or phases:
+ *File data processing:* In this subprocess we focus on the data already available both from the SOB4ES project and from other already-existing _datasets_, both at the UVIGO level and at the European level.

  This data processing results in several elements, which will be used in the third subprocess. These elements are the following:
  + *Datasets:*
      - *model_ready.csv:* Optimized _dataset_ already ready for use and input into the different models to be developed in the future.
      - *clean.csv:* Intermediate _dataset_ with all the clean data, used in the following phases of data processing as a reference and for harmonizing its data with the data obtained from remote queries to online databases.
      - *imputation_flags.csv:* _Dataset_ that contains only flags indicating in which cells data is missing for each type of data entered in clean.csv.
  + *scaler.pkl:* Pickle file that stores the mean and standard deviation calculated during data preparation and used for normalizing any other new data identically to how the original data was normalized.
  + *label_encoders.pkl:* Pickle file that stores the category-to-number mapping learned during data preparation, in order to encode any other new data in the same way.
+ *Processing of data from remote database queries:* In this subprocess we focus on the data obtained from making remote requests in order to obtain _datasets_ or data from the different web services used within this thesis.\ 
  As a result, this data processing produces a second intermediate _dataset_ and an intermediate scaler.pkl with all the relevant data obtained from online _datasets_, which will be used in the third subprocess.
+ *Combination and harmonization of both sources:* In this final subprocess, we use the intermediate _datasets_ previously discussed to combine them and harmonize their data.\
  As a result of this last subprocess, we will obtain a final _dataset_ with all the data prepared for use in the different models to be developed in the next layer.
In addition to the subprocesses, throughout the processing of this data, the following libraries are used:
- *pandas#sub([@pandas]):* #link(<capa-ingesta>)[See the previous point].
- *numpy#sub([@numpy]):* Library specialized in numerical computation, generally used for handling complex numerical data, as well as providing mathematical support to other libraries such as pandas.
- *rasterio#sub([@rasterio]):* Geospatial tool aimed at reading matrix files in GeoTIFF format, coming from the different European data sources. Also used for making direct queries against the URLs corresponding to the Copernicus DEM.
- *xarray#sub([@xarrayDocs]):* Library designed for handling multidimensional datasets, which are distributed across multiple .nc (NetCDF) files.
- *dbfread#sub([@dbfread]):* Lightweight, low-level library capable of natively and efficiently reading files in `.dbf` format, facilitating the extraction of tabular information contained in certain vector datasets from the European catalog.
- *netCDF4#sub([@netcdf4]):* Library that allows reading, writing, and manipulating files in netCDF and HDF5 formats.

#colbreak()

=== Predictive modeling layer <capa-modelado>

The main objective of this layer is the development of the different predictive models as well as the preparation of the training and test sets and their corresponding training.

Before starting to work on this layer, it is advisable to have the final, prepared, and harmonized _dataset_ ready so that the process can, in this way, be much more linear and easier to follow.

This layer and the next one will be connected to each other because the _feedback_ received from the *Model evaluation layer* will be used to improve the models developed in this layer. In this way, multiple higher-quality predictive models can be obtained, which is the fifth sub-objective of this thesis.

Like the previous layers, this layer will be divided into several phases or subprocesses:
+ *Data partitioning phase:* This phase consists of taking the final _dataset_ with the already normalized data and harmonizing and dividing them into three smaller sets, each to be used for one of the following functions#sub([@setsEntrenamiento1, @setsEntrenamiento2]).
  
  + *Training set:* Initial set, which will be used so that the developed models learn the patterns hidden among the data through the adjustment of the models' parameters.
  
  + *Validation set:* Set used to adjust the models' hyperparameters and to objectively select which ones work best without contaminating the process. This part will also use the _feedback_ obtained from the #link(<capa-evaluacion>)[*Model evaluation layer*].
  
  + *Evaluation set:* Dataset not included in either of the previously mentioned sets, used to estimate the model's effectiveness under real conditions and with data it has never worked with.
  The data split was made taking into account the origin of the collected samples, and from carrying out this phase we obtain the _datasets_ indicated in #ref(<tab-4>):

  #figure(
    align(center)[
      #table(
          columns: (3), 
          align: (center,center,center),
          fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") },  
      table.header(
        table.cell(align: center)[*CSV Name*], [*Percentage of data*], [*Number of entries*]),  
      table.cell(align: center)[*train.csv*], 
        table.cell(align: center)[70%],
        table.cell(align: center)[299], 
      table.cell(align: center)[*test.csv*], 
        table.cell(align: center)[15%],
        table.cell(align: center)[64], 
      table.cell(align: center)[*eval.csv*], 
        table.cell(align: center)[15%],
        table.cell(align: center)[65], 
      )],
      caption: [Table of the _datasets_ resulting from phase 1.],
      kind: table,
  )<tab-4>

+ *Predictive model research phase:* The objective of this phase is to have a list of predictive models that can be developed and used, taking into account the requirements of this thesis, as well as conditioning factors such as data format and their number.

  Also in this phase, in addition to the list of predictive models to be developed, a list of parameters to use as variables will be prepared so that the model already has a certain level of quality when performing its first training and evaluation.

+ *Environment configuration phase:* The objective of this phase is to have the environment with the libraries and all the necessary components to be able to run the different models developed throughout the following phase without any issues.

  The result of this phase is an updated version of the requirements.txt file with all the libraries used in this layer.
  
  #colbreak()

+ *Model development phase:* The objective of this phase is to have an initial reduced quantity of models developed and contained within multiple Jupyter Notebooks. In this way, the processes can be carried out within a closed and secure environment.

  The result of this phase is multiple _notebooks_, each with a developed model, ready for their future training.

+ *Model training phase:* The objective of this phase is, once the different models to be used have been created, to run them one by one and train them so that they can subsequently be evaluated and the corresponding corrections made.

  The results of the phase are multiple *.pkl* files with all the trained models, ready for their future use.

Throughout the development of this layer, the following libraries are used:
- *sklearn/scikit-learn#sub([@scikitLearn]):* Library primarily created for _Machine Learning_ and data analysis. Within the library itself we use the functions/submodules shown in #ref(<tab-5>):

  #figure(
    align(center)[
      #table(
        columns: (30%,70%), 
        align: (horizon),
        fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") },  
      table.header(
        table.cell(align: center)[*Submodule*], [*Description*]),  
      table.cell(align: center)[*linear_model._Ridge_*], 
        table.cell(align: left)[Implements linear regression with L2 regularization, this being the base algorithm for _Ridge_ Regression.],
      table.cell(align: center)[*ensemble.RandomForest*], 
        table.cell(align: left)[Implementation of the _Random Forest_ algorithm for regression.],
      table.cell(align: center)[*multioutput.\ RegressorChain*], 
        table.cell(align: left)[Allows wrapping a base model (in our case _Random Forest_) so that, during training, the base model is replicated once for each _target_. This allows the predictions of previous _targets_ to be chained as additional input for predicting the following values.],
      table.cell(align: center)[*model_selection.\ RandomizedSearchCV*], 
        table.cell(align: left)[Performs hyperparameter search, testing all possible combinations of the parameter grid set by the user/developer. The best set of hyperparameters is chosen using cross-validation (CV).],
      table.cell(align: center)[*model_selection.\ cross_validate*], 
        table.cell(align: left)[Runs repeated cross-validation to measure the model's robustness and detect overfitting.],
      table.cell(align: center)[*model_selection.\ RepeatKFold*], 
        table.cell(align: left)[Allows applying the fold-partitioning strategy for validation, thereby obtaining the following:\
          *_$ x "folds" times y "repetitions" = "xy" "evaluations" $_*
      ],
      table.cell(align: center)[*model_selection.KFold*], 
        table.cell(align: left)[Simple variant of *RepeatKFold*.],
      )],
      caption: [Table of scikit-learn submodules used.],
      kind: table,
  )<tab-5>

- *XGBoost#sub([@xgboostDocs, @xgboostIBM]):* Library implementing ML algorithms under the _Gradient Boosting_ framework. Its learning is based on decision trees boosted by the aforementioned framework.\
  In addition to using the library itself, we highlight the following submodule or function:
  
  - *XGBRegressor:* Implements the _gradient boosting_ algorithm on decision trees. It also allows working with multiple outputs using the `multi_strategy=multi_output_tree` argument.
  #colbreak()

- *PyTorch#sub([@pytorchDocs]):* Library mainly used for ML activities and for creating neural networks. It is currently one of the most widely used in academic and research settings.

  From this library we highlight the following elements in #ref(<tab-6>):

  #figure(
    align(center)[
      #table(
        columns: (30%,70%), 
        align: (center,center),
        fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") },  
      table.header(
        table.cell(align: center)[*Submodule/Module*], [*Description*]),  
      table.cell(align: center)[*torch*], 
        table.cell(align: left)[PyTorch's main library, providing tensors, gradient computation (autograd), and the Adam optimizer used to train the neural networks.],
      table.cell(align: center)[*torch.nn*], 
        table.cell(align: left)[torch module responsible for defining and building neural networks. In terms of definition, layers, activation mode, regularization, and the loss function can be defined, among other elements.],
      table.cell(align: center)[*torch.utils.data.\ DataLoader*], 
        table.cell(align: left, rowspan: 2)[Responsible for managing the division of the training set into work batches (_batches_) and their random iteration during each training epoch.],
      table.cell(align: center)[*torch.utils.data.\ TensorDataset*], 
      )],
      caption: [Table of PyTorch submodules used.],
      kind: table,
  )<tab-6>

- *joblib#sub([@joblib]):* Library that allows serializing functions as well as parallel computing. This is very useful when training and working with the different models, especially for handling concurrency and the persistence of the models created using scikit-learn and XGBoost.

#colbreak()

=== Model evaluation layer <capa-evaluacion>

The main objective of this final layer is to evaluate the different models developed in the #link(<capa-modelado>)[*Predictive modeling layer*] and, based on the evaluations carried out, to take the following actions:

+ Choose the models that present the greatest usefulness and functionality for the project.

+ Improve the chosen models over multiple iterations.

Once again, similarly to the previous layers, this layer is divided into the following phases:

+ *Individual validation phase:* During model development, several cells have been integrated into each _notebook_ aimed at performing cross-validation for each model before generating all the resulting models.

  This is done to check, already during model construction, whether the chosen parameters are the most effective ones, or whether they are, on the other hand, causing overfitting in the model. It also helps prevent data leakage caused by deficient or poorly prepared training.

  From this phase, data is obtained that appears in the _outputs_ of the _notebooks_ of each of the designed models, in addition to the resulting models that will be used in the next phase.

+ *Joint validation phase of the generated models:* For the proper development of this phase, two additional _notebooks_ will be created, responsible for carrying out the evaluation and validation of the models from two different points of view, which are the following:

  - *Numerical point of view:* In this _notebook_ we focus on loading all the developed models and evaluating the performance of each of them against the _dataset_ created for testing.\
    Within this point of view we focus on the following metrics, whose definitions can be found in #link(<metricas-de-evaluacion-y-validacion>)[*Evaluation and validation metrics*]:
    - *Global $R^2$.*
    - *$R^2$ per _target_.*
    - *RMSE.*
    - *MAE.*
    From running the _notebook_, the test results can be seen both in the _notebook_'s output cells and in the result files exported in the final execution phase. These files contain the results of the comparison between models and the $R^2$ for each _target_ of all models tested.

  - *Discrete point of view:* This _notebook_ follows a similar testing methodology to the previous _notebook_, but in this case a classification is carried out to view the results, not so much as numbers, but as hits and misses.

    Within this point of view we can focus on other metrics, whose definitions can also be found in #link(<metricas-de-evaluacion-y-validacion>)[*Evaluation and validation metrics*]:
      - *Confusion matrices.*
      - *Cohen's Kappa.*
      - *F1.*
+ *Results analysis and application of improvements:* The main objective of this phase is to analyze the results obtained in the previous phase, in the first round selecting the models with the best performance, and, starting from the second round, applying improvements in an attempt to increase performance.
  
  This phase does not require code development; it consists of viewing the results obtained, analyzing them, and improving them as much as possible based on the capabilities and limitations available.

#colbreak()  

Throughout the development of this layer, the following libraries are used:

- *scikit-learn:* See previous definition. For this layer we use the following scikit-learn submodules, which can be seen in #ref(<tab-7>):

  #figure(
    align(center)[
      #table(
        columns: (30%,70%), 
        align: (horizon),      
        fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
      table.header(
        table.cell(align: center)[*Submodule*], [*Description*]),  
      table.cell(align: center)[*metrics.r2_score*], 
        table.cell(align: left)[Calculates the coefficient of determination $R^2$, the main metric for measuring what proportion of the real variance the model manages to explain.],
      table.cell(align: center)[*metrics.\ mean_squared_error*], 
        table.cell(align: left)[Calculates the mean squared error, used to measure the prediction error, thereby penalizing large errors more heavily.],
      table.cell(align: center)[*metrics.\ mean_absolute_error*], 
        table.cell(align: left)[Calculates the mean absolute error (MAE).],
      table.cell(align: center)[*inspection.\ permutation_importance*], 
        table.cell(align: left)[Measures the importance of each predictor variable by shuffling its values and observing how much the model's performance drops. It is used on models that are compatible with SHAP (non-tree-based models) and also to complement SHAP.],
      table.cell(align: center)[*base.BaseEstimator*], 
        table.cell(align: left, rowspan: 2)[Classes used to wrap a model created with PyTorch in a scikit-learn-compatible interface. It is necessary in order to use permutation_importance on neural networks, since they are incompatible by default.],
      table.cell(align: center)[*base.RegressorMixin*], 
      )],
      caption: [Table of scikit-learn submodules used (for evaluation).],
      kind: table,
  )<tab-7>

  The *RepeatedKFold* and *cross_validate* submodules are also used, which have already been explained in the part on libraries used in the #link(<capa-modelado>)[*Predictive modeling layer*].


- *SHAP#sub([@shapDocs]):* Library that computes Shapley values using TreeExplainer to determine the exact contribution of each variable to each prediction made. This allows us to see graphically how the model works and also see how much impact each of the variables has on the different established _targets_.

- *matplotlib#sub([@matplotlib]):* Library created for generating visualizations of different types in Python, allowing data to be shown graphically and enabling the creation of complex illustrations intuitively and simply. It also serves as the underlying engine for other libraries such as shap and seaborn.

- *seaborn#sub([@seabornDocs, @waskomSeaborn]):* Library based on matplotlib, which allows the creation of data charts with a higher-level interface compared to matplotlib. It is more closely integrated with other libraries used in this thesis, such as pandas.

#colbreak()

== Tools used <herramientas>

This section justifies the third-party tools, services, and programs used throughout this thesis. Some of these elements are mentioned in #link(<arquitectura>)[*General architecture*], already seen previously, where it was described how they are integrated into the data flow.

Here it is explained, for each one, why it was chosen over the available alternatives.

=== Programming language, version control, and libraries <lenguaje-de-programacion-control-de-versiones-y-librerias>

*Programming language:*

*Python*#sub([@pythonOrg]) has been used as the main development language for the models. Its choice is justified by its wide adoption within the fields of data science and machine learning, as well as by the availability of a mature and consolidated ecosystem of libraries specific and specialized in these tasks, which has allowed it to cover all the project's needs without resorting to tools external to the language.

Within this same language, the development of all the models and the different test _notebooks_ has been carried out mainly on *Jupyter Notebook*#sub([@projectJupyter]), given that the format fits naturally with the experimental and iterative workflow described in #link(<resumen-de-la-solucion-propuesta>)[*Summary of the proposed solution*]. 
  
Training, including that of the models that benefit from and can make use of GPU acceleration, was carried out locally, on a machine with a dedicated GPU provided by the supervisor of this thesis.

*Version control:*

For version control, as well as for storing all the work, *Git#sub([@git])* and *GitHub#sub([@github])* have been used. This choice allows maintaining a complete change history, being able to work in isolation on each test through independent branches (see #link(<dist-ramas-y-notebooks>)[*Appendix VI*]), and facilitating traceability between the code and the results obtained in each iteration of the work.

These tools are especially useful given the exploratory approach of this thesis, in which different configurations of the same model have been tested in parallel and can provide varied results.

*Libraries:*

All the libraries used, along with the corresponding submodules/functions used, are indicated in the previous section, each within the architecture layer in which it was used.

=== Remote data acquisition services <servicios-de-obtencion-de-datos-remotos>

Despite there being a large number of available open data sources, the following were chosen for their greater ease of integration with Python and for being focused at the European level, consistent with the scope of the SOB4ES project:
- *Google Earth Engine (GEE)#sub([@googleEarthEngine]):* Chosen as the source of satellite images (Sentinel-2) over other alternatives for the following reasons:


  - Its access is free for research and non-commercial use activities.

  - It presents a catalog of more than 900 public _datasets_, including Sentinel-2 already in Level-2A format (surface reflectance, with atmospheric correction applied), ready for analysis without needing to download the files or carry out local preprocessing.

  - It has integration with the official Python API through the earthengine-api library, which allows geospatial processing to be run directly on Google's infrastructure instead of having to do it locally.
  
  #colbreak()

- *Copernicus Climate Data Store (CDS)#sub([@climateDataStore]):* Chosen as the source of climate reanalysis data (ERA5) for the following reasons:

  - Its European coverage is consistent with the scope of the SOB4ES project.

  - It has an official Python client through the cdsapi library, which is configured with a personal access token and allows the automation of downloads directly from Python _scripts_.

  - It is a free service after registering on the platform and provides data in standard formats (NetCDF/GRIB), which have mature libraries for processing them easily within Python.

- *Copernicus DEM#sub([@copernicusDEM]):* Chosen for obtaining the digital elevation model for the following reasons:  

  - It offers 30-meter resolution at global scale (GLO-30), distributed as _Cloud Optimized GeoTIFF_ and freely available to the general public.

  - Connection via a public AWS S3 bucket, with no authentication or prior registration required.

  - The structure of the AWS S3 server notably simplifies integration into the workflow, compared to other DEM sources that require credentials or manual download portals.

=== Writing and documentation programs <programas-de-redaccion-y-documentacion>

The following tools have been used for writing the report and managing the bibliographic references of this thesis:

- *Google Docs#sub([@googleDocsWikipedia]):* Online text document writing program, used to write a preliminary version (draft) of the report. It was chosen for facilitating collaborative work and draft reviews during meetings with the supervisors (see #link(<seguimiento>)[*Monitoring*]): the comments tool allows corrections and improvement points to be marked directly on the text.

- *Typst#sub([@typstHomepage]):* Technical document writing tool, similar to and compatible with LaTeX. It exists both as a web version and via a local compilation plugin, used in this thesis for the layout of the final version of the document based on the draft written in Google Docs.

- *Scribbr#sub([@scribbrCitationGenerator]):* Used to generate the citation and bibliographic reference format following the IEEE standard. It was chosen for its ease of use, having a citation generator accessible from the browser that streamlines the organization of consulted sources while writing the report draft.

=== Code development programs <programas-de-desarrollo-de-codigo>

For the development of the _notebooks_, as well as of automation _scripts_ for running them (see #link(<elementos-auxiliares>)[*Appendix IV*]), work has alternated between *Visual Studio Code (VSCode)#sub([@vscode])* and *Code - OSS#sub([@vscodeOSS])* depending on the machine used.

This alternation is due to having worked from different computers throughout the development of the thesis, for which both IDEs offer an equivalent experience compatible with the rest of the environment (Python, terminal, and git), allowing work to continue indistinctly from any of the machines used.

#colbreak()

=== Diagram and illustration creation programs <programas-de-creacion-de-diagramas-e-ilustraciones>

*Gantt charts:*
- *gantt-web#sub([@ganttWeb]):* Lightweight tool available on GitHub, developed specifically for creating the Gantt chart; the decision was made to develop an external tool rather than use existing ones, since they did not fit the styles and designs desired for representing this thesis's planning.

The rest of the diagrams/charts were made with the following tools:

- *draw.io#sub([@drawio]):* Free, online diagram creation tool. It offers native support for image export and was selected for its ease of access and intuitiveness when creating all the diagrams for this thesis.

- Analytical charts were generated programmatically with *Matplotlib#sub([@matplotlib])* and *seaborn#sub([@seabornDocs, @waskomSeaborn])*, the same libraries used within the #link(<capa-evaluacion>)[*Model evaluation layer*]. Compared to manually created diagrams, the use of these libraries allows charts to be generated directly from the numerical results obtained in the models, ensuring reproducibility and avoiding transcription errors when representing them.
