= Future work <vias-de-trabajo-futuro>

Based on the work carried out, the following lines of continuation have been identified:

+ *Expand the geographic and temporal coverage of the dataset* by incorporating new sampling campaigns within the SOB4ES project as they become available, in order to reduce the model's dependence on a small dataset.

+ *Extend the comparison to other soil biodiversity groups* beyond those already integrated into the different models created for this thesis, replicating the same _pipeline_ and methodology.

+ *Explore additional possible deep learning architectures*, such as, for example, the models based on satellite image _embeddings_ previously described in Background and context, once a larger volume of data is available that allows for more effectively mitigating the overfitting risk already present due to the lack of data.

+ *Automate the periodic retraining of the models*, thereby closing the "Monitoring and maintenance" phase of CRISP-ML(Q), which is described in @resumen-de-la-solucion-propuesta, so that the system can incorporate new measurements without having to repeat the entire process manually.

+ *Expose the final models through an API service* that allows a biodiversity prediction to be obtained for a new geographic point based on its environmental variables, thereby facilitating use by third parties outside the development of this thesis.

+ *Create a multi-model system* that allows predictions to be made for all _targets_ while taking into account which models work best for each _target_. This allows all the _targets_ used in the future to be usable, without any specific model rendering them unusable as a _target_.

+ *Develop an index* that facilitates the training of models taking into account the cost of obtaining/processing the data. This would allow for greater ease when training similar models and would result in better predictions.
