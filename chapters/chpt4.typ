= Summary of the proposed solution <resumen-de-la-solucion-propuesta>

The proposed solution is based on a comprehensive data science approach, designed to cover everything from the collection of multiple sources of information to the evaluation of predictive models.

To structure this process, the CRISP-ML(Q) development methodology #sub([@crispML-Q]) has been adopted, which will make it possible to define and carry out the work in a structured manner. In addition to the CRISP-ML(Q) methodology, an incremental iterative development methodology #sub([@desarrolloIterativoIncremental]) will be applied jointly throughout the development of this thesis.

CRISP-ML(Q) (_Cross-Industry Standard Process of Machine Learning with Quality Assurance_) is the de facto standard for lifecycle management in machine learning projects. Unlike traditional software engineering or classic data mining (CRISP-DM #sub([@crispDM])), the development of predictive models requires a mainly experimental, non-linear, and iterative approach, in addition to being a project in which model performance can degrade over time.

To provide this process with a robust and strict engineering framework, CRISP-ML(Q) organizes the workflow into six interconnected cyclical phases, thereby integrating, in a cross-cutting manner, the various QA (_Quality Assurance_) controls at each transition.

#figure(
  image("../media/crisp-ml-process.jpg", height: 17%),
  caption: [Diagram of the different phases of CRISP-ML(Q)],
) <fig-1>

In the diagram shown in #ref(<fig-1>), we can distinguish the following phases:

+ *Business and data understanding:* Definition of the predictive problem and initial feasibility audit of the provided sources.

+ *Data preparation:* Feature and data engineering phase, cleaning, unification, and standardization of the data from the base sources. Along with obtaining external data as well.

+ *Model engineering:* Selection of algorithms/model types, formal training, hyperparameter tuning, and the corresponding development of the necessary models.

+ *Model evaluation:* Validation with the corresponding statistical performance evaluation parameters against blind control data (never used in training nor in any other tests prior to evaluation).

+ *Deployment:* Delivery or integration of the model or reproducible _pipeline_ into the operational environment.

+ *Monitoring and maintenance:* Continuous monitoring to mitigate prediction degradation over time and to apply the corresponding maintenance measures.

In addition, the project also has an iterative incremental methodological component, described below.

*Incremental iterative development* is based on the ability to divide a project into several small blocks and assign them to generally fixed time frames, which can be adapted in the future. These small blocks are called *iterations*.

More specifically, iterations can be defined as mini-projects or as a set of tasks in which "_a similar work process is repeated to provide a complete result regarding the final product_" #sub([@desarrolloIterativoIncremental]). Each iteration results in a functional part of the final product, which is progressively integrated throughout the iterations until the final product is created.

All details related to the phases, milestones, and completion times of the entire project can be found in #link(<planificacion-y-seguimiento>)[*Planning and monitoring*].

The joint application of both methodologies (CRISP-ML(Q), together with incremental iterative development) is justified for the following reasons:

+ *It allows shortening the time of the highest-uncertainty phases of CRISP-ML(Q).*
  - The Model Engineering and Model Evaluation phases are, by their very nature, the ones that require the most trial-and-error cycles in a machine learning project. Treating them as a monolithic block would make it harder to estimate timelines and detect deviations over time; by dividing them into concrete iterations, each one delivers an evaluable result within the bounded time frame.

+ *Each iteration produces a functional and evaluable increment.*
  - In this case, a trained model along with its performance metrics, instead of postponing any tangible result until the end of the project. This allows early detection of cross-cutting problems, such as unexpected model performance or the need to review some predictor variable, without having to wait until the entire _pipeline_ is finished.

+ *It facilitates adapting the scope and modeling decisions as more information becomes available.*
  - Instead of fixing in advance which algorithms, variables, or hyperparameters will be used. This is especially relevant in a thesis that starts from heterogeneous and evolving environmental data within an ongoing European project (SOB4ES), where the knowledge of which variables are actually predictive is refined at each iteration.

+ *It maintains the cross-cutting quality control inherent to CRISP-ML(Q).*
  - Maintaining this control at each iteration allows us to prevent the iterative nature of the development from leading to a loss of methodological rigor: each increment goes through the same validation and evaluation checks before being considered valid, instead of accumulating technical or methodological debt from one iteration to the next.

Below is a brief breakdown of the parts into which this proposed solution is divided. The detailed breakdown, as well as the elements to be used, can be found in the following section (see #link(<marco-teorico-o-practico>)[*Theoretical and practical framework*]).

+ *Data Acquisition and Integration:*
  To feed the models, not only will the SOB4ES project's own data be used (available in files and folders such as `EARTHWORMS_RAW/`), but they will also be complemented and completed with European databases and maps of varying resolution. The external sources used are the following:

  - Geospatial databases such as the *_European Soil Database_* (ESDAC) and *_CORINE Land Cover_* to classify the soil type, land use, physical properties (sand, clay, density), and chemical properties (pH, heavy metals, organic carbon) of the plots.

  - Use of APIs such as *_Google Earth Engine_* (`earthengine-api`) to extract daily temperature and relative humidity averages and vegetation indices (NDVI).

  - Use of the *_Copernicus Climate Data Store_* (`cdsapi`) to record accumulated monthly precipitation and digital elevation models (DEM).

+ *Information Processing:*
  The massive processing of this environmental data will be carried out using various Python libraries. `pandas`, `numpy`, and other libraries will be used for cleaning, efficient manipulation of tabular variables, and writing of CSV/XLSX files. For handling geospatial data and multidimensional files provided by Copernicus and European databases, specific tools such as `rasterio`, `xarray`, and `dbfread` will be used. These libraries are mentioned in more detail in #link(<arquitectura>)[*Architecture used*].

+ *Modeling and Evaluation:*
  Once the final dataset has been consolidated, the final solution will consist of the design, training, and implementation of different machine learning models, applying the previously explained methodology to each of the different models, whose phases/stages are found in the Planning and monitoring and Architecture sections. These models will map the complex relationships between environmental variables and soil biodiversity.

Finally, the models will be evaluated and compared metrically in order to isolate the most robust and generalizable algorithmic solution for future geographic predictions, following the evaluation-improvement cycle described in the *Model engineering* and *Model evaluation* phases of CRISP-ML(Q).
