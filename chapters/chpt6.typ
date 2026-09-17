= Planning and monitoring <planificacion-y-seguimiento>
== Planning <planificacion>

The planning for this thesis began in May 2026, at which point the development plan was formalized as indicated in #ref(<tab-8>):

#figure(
  align(center)[
    #table(
      columns: (4), 
      align: (horizon),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") }, 
    table.header(
      table.cell(align: center)[*Period*],
      table.cell(align: center)[*CRISP-ML(Q) Phase*],
      table.cell(align: center)[*Planned Activities*],
      table.cell(align: center)[*Milestones*]),  
    table.cell(align: center)[*May*], 
      table.cell(align: left)[Initial data understanding and preparation.], 
      table.cell(align: left )[Ingestion, cleaning, harmonization, and integration of the data (files and remote sources).], 
      table.cell(align: left)[Intermediate _datasets_ of both the file-based data and the remote request data.], 
    table.cell(align: center)[*Jun 1 - Jun 15*], 
      table.cell(align: left)[Closing of data preparation.], 
      table.cell(align: left)[Corrections to the data ingestion and processing _notebooks_. Initial searches on predictive models.], 
      table.cell(align: left)[Final data _datasets_. List of possible predictive models to test.], 
    table.cell(align: center)[*Jun 16 - Jul 1*], 
      table.cell(align: left)[Model development and training], 
      table.cell(align: left)[Preparing the models to train them and experiment with the different possible variables.], 
      table.cell(align: left)[Trained models. Separate documentation on the different models developed.],
    table.cell(align: center)[*Jul 2 - Aug 15*], 
      table.cell(align: left)[Model evaluation and improvements],
      table.cell(align: left)[Evaluate the models taking into account the metrics resulting from all the tests. Improve the different models based on the results obtained in the tests.], 
      table.cell(align: left)[Reports on the tests carried out on the different models and their corresponding results. Improved predictive models (multiple iterations of them) based on what was obtained in the previous tests.],
    table.cell(align: center)[*Aug 16 - Sept*], 
      table.cell(align: left)[Final documentation, review, and submission],
      table.cell(align: left)[Complete the cleanup and refinement of the final documentation. Verify that everything produced works correctly. Prepare the support material needed for the defense.], 
      table.cell(align: left)[Reviewed and polished documentation. Support materials for the defense (i.e. presentation, additional documentation). All files required for submission.],
    )],
     caption: [Thesis planning.],
     kind: table,
)<tab-8>

Within the planning, elements related to documentation are not detailed, because this is an element that has been planned to be carried out throughout the entire duration of this thesis. This allows all the data and progress made to already be written up, facilitating the polishing and improvement activities of the thesis report's documentation. 

Also, as can be seen in the planning (see #ref(<tab-8>)), the application of CRISP-ML(Q) has been adapted to the needs of this thesis, which is why the names of the phases do not fully match what is indicated in the corresponding documentation on the development methodology.     

#colbreak()

In the following Gantt chart, we can see, in a more graphical way, the planning that has been carried out for the development of this thesis.         

#figure(
  image("../media/diagrama-gantt.png"),
  caption: [Gantt chart with the thesis planning.],
)<fig-3>

In addition to the Gantt chart shown in #ref(<fig-3>), #ref(<tab-9>) shows the distribution of hours and estimated percentage of effort for each of the corresponding development phases of this thesis.

#figure(
  align(center)[
    #table(
      columns: (3), 
      align: (horizon),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") },        
    table.header(
      table.cell(align: center)[*CRISP-ML(Q) Phase*],
      table.cell(align: center)[*Estimated duration \ (in hours)*],
      table.cell(align: center)[*Estimated \ effort percentage (%)*],),  
    table.cell(align: left)[*Initial data understanding and preparation*], 
      table.cell(align: center)[50], 
      table.cell(align: center)[16.7%], 
    table.cell(align: left)[*Closing of data preparation*], 
      table.cell(align: center)[40], 
      table.cell(align: center)[13.3%], 
    table.cell(align: left)[*Model modeling*], 
      table.cell(align: center)[70], 
      table.cell(align: center)[23.3%], 
    table.cell(align: left)[*Model evaluation and improvements*], 
      table.cell(align: center)[110], 
      table.cell(align: center)[36.7%], 
    table.cell(align: left)[*Final documentation, review, and submission*], 
      table.cell(align: center)[30], 
      table.cell(align: center)[10%], 
    table.cell(align: left)[*Total*], 
      table.cell(align: center)[300], 
      table.cell(align: center)[100%],
    )],
     caption: [Distribution of estimated hours and effort percentages.],
     kind: table,
)<tab-9>


== Critical points <puntos-criticos>

Within a project, especially within its life cycle, *critical points* are defined as those components, phases, or tasks that, due to technical complexity or initial unfamiliarity when starting the project, present a higher risk of possibly causing deviations from the initially established timeline. They can also affect, to a greater or lesser degree, the quality of the final product.

Within the scope of this thesis, the main critical points are concentrated in model development and their formal evaluation. Below, the different critical points and their risks will be described in more detail, along with the mitigation strategies applied.

#colbreak()

=== Development and parameterization of the predictive models

The development and parameterization of the predictive models is considered a critical point because the system's final performance will depend on the decisions made at the start of development. Among these decisions, the following stand out:
+ Number and type of models to train and develop.
+ Selection of the available search/compute space and time.

Model selection must take into account the fact that a reduced set of data is available. If models are selected that do not perform well with little data, then, as a consequence, performance will be much worse than expected. 

Additionally, even when choosing models capable of operating with little data, there will always be a certain number of models that present overfitting by default. This can be seen throughout the development of the report and in *Appendix III*.

Poor hyperparameter tuning or a poor choice of the initial search space can cause much greater overfitting than that already predisposed by the lack of data.

=== Model evaluation and quality assurance (QA)

The formal evaluation of the models is very important, because the final selection of the algorithms to be used depends on it. An error in this phase could invalidate all the conclusions of this thesis.

Furthermore, the quality of the input data directly conditions the reliability of any metric obtained, so an undetected failure in the lower layers of the workflow can silently propagate up to the final evaluation.

=== Mitigation strategies

To reduce, as much as possible, the risks arising from the previous points, the following mitigation measures have been applied:
- Systematic use of repeated cross-validation on all developed models, instead of using a single validation split, in order to obtain more robust and precise estimates of real performance.
- Strict separation of the original _dataset_ into three subsets (training, validation, and evaluation) from the initial model development phase. This avoids the evaluation set being used at any point in other processes for which it was not created, such as hyperparameter search.
- Recording of missing fields in the original _datasets_ via an imputation flags file. This allows for greater knowledge and control over the data that is still missing at all times, and also enables determining which data are real measurements and which are estimates. 
- Periodic reviews of the development process in the form of weekly meetings (see #link(<seguimiento>)[*Monitoring*]), thereby allowing errors or deviations in model development and parameterization to be detected before they affect later phases.
- Carrying out complementary tests for the simplification and better selection of the final models (see #link(<pruebas-llevadas-a-cabo>)[*Appendix V*]). These tests also serve to measure the current robustness of the models.

#colbreak()

== Monitoring <seguimiento>

Monitoring of this thesis's progress is carried out through periodic meetings, generally weekly, between the student, the supervisor, and the co-supervisor of the project. These meetings constitute the main mechanism of control and coordination throughout the entire development of the thesis.

These meetings have the following objectives:

+ *Progress communication:* Present the work carried out during the period since the previous meeting, including the results obtained as well as the difficulties or problems encountered.

+ *Resolving questions:* Raise and clarify all technical, methodological, or scope-related questions that have arisen during the development of the tasks.

+ *Defining next steps:* Establish and agree on the tasks to be addressed during the following time interval, adjusting the planning according to the project's actual state.

This continuous monitoring scheme allows constant oversight of the project's evolution to be maintained, facilitating the early detection of deviations from the initial planning and enabling the adoption of corrective measures when necessary. Likewise, the weekly periodicity provides a structured working framework that favors organizing effort into short, well-defined time periods, contributing to an incremental and controlled development of the work.

In cases where the circumstances of the project require it, for example, in the face of relevant milestones or the need to address more important decisions, the frequency of the meetings can be adjusted, intensifying or spacing them out depending on the specific needs of the development.

== Justification of deviations <justificacion-de-desviaciones>

As of 09/02/2026, there are no differences from the planning created.
