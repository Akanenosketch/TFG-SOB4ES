== EDA Report (Appendix I) <informe-eda>

This appendix presents the exploratory data analysis (EDA, *_Exploratory Data Analysis_*) carried out on the final _dataset_ obtained after the #link(<capa-procesamiento>)[*Data processing layer*], prior to the development of the predictive models described in the #link(<capa-modelado>)[*Predictive modeling layer*].

The objective of this analysis is threefold:
+ characterize the quality and structure of the available data (missing values, variable distribution, scales),
+ thoroughly document what each of the 84 columns of the clean _dataset_ means, and
+ empirically justify some of the methodological decisions made in #link(<marco-teorico-o-practico>)[*Theoretical and practical framework*], in particular the normalization of the predictor variables (see #link(<regresion-ridge>)[*Ridge Regression*]) and the use of models robust to collinearity (see #link(<seleccion-de-variables>)[*Variable selection*]).

Before training a predictive model, it is worth understanding what is actually in the data: how many observations there are, what each variable means, how they are distributed among countries and land uses, whether values are missing, whether there are variables that move together (collinearity), whether outliers exist, and whether the relationships between predictor variables and target variables are linear or not. These questions require calculating statistics and visualizing the data directly, which is what is done in this appendix.

The conclusions obtained here condition specific decisions in the main body of the thesis, such as which models to use, which regularization algorithm to use (see #link(<regresion-ridge>)[*Ridge Regression*]), whether a multi-output modeling approach makes sense, or what generalization limitations need to be stated in the conclusions.

The appendix is organized into the following blocks:
+ General description of the _dataset_.
+ Geographic distribution.
+ Complete variable catalog.
+ Variables discarded from selection.
+ Missing values and imputation.
  + `outlier_flag` quality indicator.
+ Univariate analysis, variable by variable.
+ Variables by land use.
+ Outliers.
+ Bivariate and multivariate analysis of correlations and external consistency.
+ EDA conclusions.

#colbreak()

=== General description of the dataset <desc-dataset>

The analysis was carried out on `sob4es_final_clean.csv`, the harmonized, unscaled version of the _dataset_ (equivalent to `clean.csv` in the naming convention of the #link(<capa-procesamiento>)[*Data processing layer*]), so that the figures retain their direct agronomic and ecological interpretation before the normalization applied in the #link(<capa-modelado>)[*Predictive modeling layer*].

#ref(<tab-10>) shows the general statistics of the _dataset_.

#figure(
  align(center)[
    #table(
      columns: (35%, 35%),
      align: (left+horizon, center+horizon),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Feature*],
        table.cell(align: center)[*Value*],
      ),
      table.cell(align: center)[*Total number of observations \ (plots)*],
        table.cell()[428],
      table.cell(align: center)[*Number of countries represented*],
        table.cell()[12],
      table.cell(align: center)[*Number of variables \ in the clean dataset*],
        table.cell()[84],
      table.cell(align: center)[*Number of final \ selected predictor variables*],
        table.cell()[34 \ (see #link(<seleccion-de-variables>)[*Variable selection*])],
      table.cell(align: center)[*Null values detected in the clean dataset*],
        table.cell()[0],
      table.cell(align: center)[*Rows with duplicate site_id*],
        table.cell()[0],
    )
  ],
  caption: [General description of the dataset.]
)<tab-10>

Directly comparing the clean _dataset_ (84 columns) with the scaled _dataset_ used in modeling (71 columns), the main changes between the two are the following:

- *13 columns are removed entirely when moving to the scaled version, being categorical identifiers or metadata that cannot be normalized:* `country`, `pedoclimatic_region`, `site_locality`, `sampling_date`, `soil_type`, `land_use_type`, `land_use_intensity`, `dominant_vegetation`, `eu_soil_texture_class`, `eu_env_zone`, `eu_land_cover`, `eu_soil_type_wrb`, `eu_uso_suelo_nombre`.
- *4 columns are kept unscaled:* `site_id`, `latitude`, `longitude`, `outlier_flag`.
- *67 numeric columns are kept, normalized with the `_z` suffix:* physicochemical, trophic, and biodiversity variables, plus environmental covariables `gee_*/dem_*` and reference layers `eu_*`.

That is, *84 = 13 (discarded) + 4 (unscaled) + 67 (normalized `_z`)*.

The set of 67 normalized numeric variables is the actual universe from which, in a later phase of #link(<seleccion-de-variables>)[*Variable selection*], the 34 final predictors and 21 final _targets_ are selected. The difference between 67 and 55 corresponds to numeric variables discarded by the variable selection process (collinearity, near-zero variance, etc.), not identifiers.

According to the final split described in the #link(<capa-modelado>)[*Data partitioning phase*], the set is divided into 299 training observations (70%), 64 _test_ observations (15%), and 65 evaluation observations (15%), out of a total of 428 plots.

#colbreak()

The *result* of the predictor and _target_ selection is explicitly and reproducibly fixed across all trained models (see #link(<modelos-empleados>)[*Appendix II*]), by means of the `FEATURES_AUTORIZADAS` and `TARGETS` constants.

```py
TARGETS = [
    # Shannon
    'nematode_shannon_z',    'macro_shannon_z',
    'earthworm_shannon_z',   'orib_shannon_z',
    'meso_shannon_z',        'coll_shannon_z',
    'bac_shannon_z',         'fun_shannon_z',
    'euk_shannon_z',         'oomy_shannon_z',
    'cerc_shannon_z',
    # Richness
    'macro_order_richness_z',   'earthworm_richness_z',
    'orib_species_richness_z',  'meso_species_richness_z',
    'coll_species_richness_z',  'bac_asv_richness_z',
    'fun_asv_richness_z',       'euk_asv_richness_z',
    'oomy_asv_richness_z',      'cerc_asv_richness_z'
]

FEATURES_AUTORIZADAS = [
    'total_plant_cover_z',        'clay_content_z',
    'silt_content_z',             'sand_content_z',
    'aggregate_stability_z',      'bulk_density_z',
    'soil_moisture_z',            'as_z',
    'cu_z',                       'k_z',
    'mo_z',                       'ni_z',
    'p_z',                        'pb_z',
    'zn_z',                       'soil_ph_z',
    'plot_total_organic_c_z',     'plot_total_n_z',
    'gee_temp_media_C_z',         'gee_humedad_rel_pct_z',
    'gee_ndvi_verano_z',          'dem_elevacion_m_z',
    'dem_pendiente_deg_z',        'dem_orientacion_deg_z',
    'eu_clay_content_z',          'eu_sand_content_z',
    'eu_silt_content_z',          'eu_water_holding_capacity_z',
    'eu_cn_ratio_z',              'eu_p_z',
    'eu_ph_z',                    'eu_as_z',
    'eu_organic_carbon_octop_z',  'eu_zn_z'
]
```

The *predictor variables* (34) are the edaphic, environmental, and satellite/climate-station-source covariates (pH, texture, trace elements, mean temperature, NDVI, elevation, etc.) that the model receives as input to make a prediction.

The *target variables* or _*targets*_ (21) are, for the most part, the soil biodiversity indices (Shannon and richness) that the model attempts to predict from these covariates.

This distinction is what justifies why identifiers such as `site_id` or `country` fall into neither group: they provide no edaphic information nor are they the biological phenomenon being predicted; they only serve for traceability or to stratify the data split (see #link(<dist-geo>)[*Geographic distribution of the samples*]).

Splitting the data into three subsets (`train/test/eval`), rather than the usual two (`train/test`), allows two distinct uses of data not seen by the model during training to be separated:
- The *_test_ set* (`test.csv`) can be used repeatedly while tuning hyperparameters or comparing architectures across the different models developed.
- The *evaluation set* (`eval.csv`) is reserved and consulted only once, at the end, to give an honest estimate of the performance of the model finally chosen.

If only `train/test` were used and the test set were queried many times during model selection, there is a risk that design decisions become indirectly fitted to that test set, artificially inflating the reported performance.

#colbreak()

=== Geographic distribution of the samples <dist-geo>

The distribution of plots by country is as follows (from highest to lowest), verified directly against `sob4es_final_clean.csv`:

#figure(
  align(center)[
    #table(
      columns: (33%, 33%),
      align: (left+horizon, center+horizon),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Country*],
        table.cell(align: center)[*No. of plots*],
      ),
        [*Israel (IL)*],      [51],
        [*Romania (RO)*],     [51],
        [*Switzerland (CH)*], [50],
        [*Ireland (IE)*],     [45],
        [*Slovenia (SI)*],    [45],
        [*Belgium (BE)*],     [36],
        [*Spain (ES)*],       [36],
        [*Netherlands (NL)*], [33],
        [*France (FR)*],      [29],
        [*Sweden (SE)*],      [27],
        [*Germany (DE)*],     [23],
        [*Italy (IT)*],       [2],
      )
  ],
  caption: [Distribution of data by country.],
  kind: table
)<tab-11>

#figure(
  align(center)[
    #image("../media/eda/01_paises.png", height: 35%)
  ],
  caption: [Chart of data distribution by country.],
  kind: image
)<fig-4>

As can be seen in #ref(<fig-4>) and #ref(<tab-11>) shown previously, the data distribution is imbalanced, with the case of Italy standing out, which only has data from *2 plots*.

#colbreak()

#ref(<fig-5>) shows the existing distribution of the different terrain types and their current uses.

#figure(
  align(center)[
    #image("../media/eda/02_usos_tipos.png")
  ],
  caption: [Chart of soil uses and types.],
  kind: image
)<fig-5>

This is relevant for the #link(<vias-de-trabajo-futuro>)[*Future work*], in which collecting more data appears as one of the possible lines of future work, since the lack of data is a major limitation when training machine learning models.

With only 2 Italian plots out of 428 (0.5% of the _dataset_), the model barely has any information to learn the edaphoclimatic particularities of Italy, and any aggregated error metric (calculated over the entire test set) will be dominated by the better-represented countries (Israel, Romania, Switzerland), masking possible poor performance in the minority countries.

#colbreak()

=== Variable catalog <var-cat>

This section documents the 84 columns of `sob4es_final_clean.csv`, grouped by family. For each variable, its description, unit, and status in the final modeling are indicated: 
- *Predictor:* One of the 34 variables stored in `FEATURES_AUTORIZADAS`. 
- *Target:* One of the 21 variables stored in `TARGETS`.
- *Not selected:* Exists as a `_z` column in `sob4es_final_model_ready.csv`, but is not used either as a predictor or as a _target_ (see #link(<var-descartadas>)[*Discarded variables*]).
- *Discarded:* Categorical or metadata column not kept at all in the scaled version.
- *Unscaled:* Kept in `sob4es_final_model_ready.csv` without transformation. These are identifier-type, coordinate, or quality-indicator variables.

==== Site identification, location, and metadata (13 variables) <var-cat-metadatos>

#ref(<tab-51>) shows the variables related to identifiers, locations, and metadata, as well as their status in the clean _dataset_.

#figure(
  align(center)[
    #table(
      columns: 4,
      align: horizon,
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        [*Variable*],
        [*Description*],
        [*Unit/Values*],
        [*Status*],
      ),
      [*`site_id`*],              [Unique identifier of the sampling site\ (two-letter country prefix).],    [Text],                        [Unscaled],
      [*`country`*],              [Two-letter country code\ (BE, CH, DE, ES, FR, IE, IL, IT, NL, RO, SE, SI).],[Categorical\ (12 classes)],      [Discarded ],
      [*`pedoclimatic_region`*],  [Pedoclimatic region of origin\ (e.g. ATC = Atlantic Central).],                  [Categorical\ (9 classes)],       [Discarded ],
      [*`site_locality`*],        [Locality or place name of the sampling site.],                                    [Text\ (181 values)],         [Discarded ],
      [*`latitude`*],             [Latitude of the site (WGS84).],                                                     [Decimal degrees],             [Unscaled],
      [*`longitude`*],            [Longitude of the site (WGS84).],                                                    [Decimal degrees],             [Unscaled],
      [*`sampling_date`*],        [Field sampling date.],                                                    [Date],                        [Discarded ],
      [*`soil_type`*],            [Soil type according to WRB classification determined in the field.],                    [Categorical\ (22 classes)],      [Discarded ],
      [*`land_use_type`*],        [Land use (Forest, Grassland, Arable, Orchard, Wetland, Urban).],             [Categorical\ (6 classes)],       [Discarded ],
      [*`land_use_intensity`*],   [Intensity of land use management.],                                         [Categorical\ (Low, Mid, High) ],[Discarded ],
      [*`dominant_vegetation`*],  [Dominant vegetation observed in the field.],                                       [Categorical\ (36 classes)],      [Discarded ],
      [*`total_plant_cover`*],    [Total plant cover of the plot.],                                         [%],                            [Predictor ],
      [*`outlier_flag`*],         [Quality/atypicality indicator of the row.],                                    [Boolean\ (True, False)],      [Unscaled],
    )
  ],
  caption: [Table of site identification, location, and metadata variables.],
  kind: table
) <tab-51>

#colbreak()

==== Physical soil properties, _in situ_ (6 variables) <var-cat-fisicas>

#ref(<tab-52>) shows the variables related to physical soil properties, as well as their status in the clean _dataset_.

#figure(
  align(center)[
    #table(
      columns: 4,
      align: horizon,
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        [*Variable*],
        [*Description*],
        [*Unit/Values*],
        [*Status*],
      ),
      [*`clay_content`*],        [Clay content (particles < 0.002 mm).],                                      [%],               [Predictor],
      [*`silt_content`*],        [Silt content (0.002-0.05 mm).],                                                 [%],               [Predictor],
      [*`sand_content`*],        [Sand content (0.05-2 mm).],                                                    [%],               [Predictor],
      [*`aggregate_stability`*], [Stability of soil aggregates against erosion.],                        [Index \ (0 -1)], [Predictor],
      [*`bulk_density`*],        [Bulk density: soil mass per unit volume, an indicator of compaction.], [g/cm³],           [Predictor],
      [*`soil_moisture`*],       [Soil moisture at the time of sampling.],                                      [Fraction],        [Predictor],
    )
  ],
  caption: [Table of physical soil property variables.],
  kind: table
) <tab-52>

==== Chemical soil properties, _in situ_ (9 variables) <var-cat-quimicas>

#ref(<tab-53>) shows the variables related to chemical soil properties, as well as their status in the clean _dataset_.

#figure(
  align(center)[
    #table(
      columns: 4,
      align: horizon,
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        [*Variable*],
        [*Description*],
        [*Unit/Values*],
        [*Status*],
      ),
      [*`as`*],       [Total arsenic concentration.],   [mg/kg],            [Predictor],
      [*`cu`*],       [Total copper concentration.],      [mg/kg],            [Predictor],
      [*`k`*],        [Potassium concentration. ],         [mg/kg],            [Predictor],
      [*`mo`*],       [Molybdenum concentration. ],       [mg/kg],            [Predictor],
      [*`ni`*],       [Nickel concentration. ],          [mg/kg],            [Predictor],
      [*`p`*],        [Phosphorus concentration. ],         [mg/kg],            [Predictor],
      [*`pb`*],       [Lead concentration. ],           [mg/kg],            [Predictor],
      [*`zn`*],       [Zinc concentration. ],            [mg/kg],            [Predictor],
      [*`soil_ph`*],  [Soil pH (acidity/alkalinity).], [Scale\ (0 - 14)], [Predictor],
    )
  ],
  caption: [Table of chemical soil property variables.],
  kind: table
) <tab-53>

#colbreak()

==== Plot-level carbon and nitrogen (3 variables) <var-cat-cn>

#ref(<tab-54>) shows the plot-level carbon and nitrogen variables.

#figure(
  align(center)[
    #table(
      columns: 4,
      align: horizon,
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        [*Variable*],
        [*Description*],
        [*Unit*],
        [*Status*],
      ),
      [*`plot_total_c`*],         [Total soil carbon.],           [%],   [Not selected],
      [*`plot_total_organic_c`*], [Total soil organic carbon.],  [%],   [Predictor],
      [*`plot_total_n`*],         [Total soil nitrogen.],         [%],   [Predictor],
    )
  ],
  caption: [Table of plot-level carbon and nitrogen variables.],
  kind: table
) <tab-54>


==== Soil biodiversity, by taxonomic group (32 variables) <var-cat-biodiv>

All the richness and Shannon indices in #ref(<tab-55>) are model _targets_ (21 in total). 

The abundance/total reads variables are not used either as predictors or as _targets_ (11 non-selected variables), except `nematode_shannon`, the only indicator available for that group. The Shannon indices are explained in detail in #link(<biodiversidad-edafica>)[*Soil biodiversity*] in the univariate analysis.

#figure(
  align(center)[
    #table(
      columns: 4,
      align: horizon,
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        [*Taxonomic group*],
        [*Total abundance \ / total reads*],
        [*Richness*],
        [*Shannon*],
      ),
      [*Nematodes*],                 [*(not available in the dataset)*],         [*(not available)* ],                 [`nematode_shannon`\ *Target*],
      [*Macrofauna*],                [`macro_total_abundance`\ Not selected],  [`macro_order_richness`\ *Target*],   [`macro_shannon`\ *Target*],
      [*Earthworms*],   [`earthworm_abundance`\ Not selected],    [`earthworm_richness`\ *Target*],     [`earthworm_shannon`\ *Target*],
      [*Oribatid mites*],                [`orib_total_abundance`\ Not selected],   [`orib_species_richness`\ *Target*],  [`orib_shannon`\ *Target*],
      [*Mesofauna\ (Mesostigmata)*], [`meso_total_abundance`\ Not selected],   [`meso_species_richness`\ *Target*],  [`meso_shannon`\ *Target*],
      [*Springtails*],                [`coll_total_abundance`\ Not selected\ `coll_nymphs_abundance`\ Not selected],                                                              [`coll_species_richness`\ *Target*],  [`coll_shannon`\ *Target*],
      [*Bacteria\ (16S)*],          [`bac_total_reads`\ Not selected],        [`bac_asv_richness`\ *Target*],       [`bac_shannon`\ *Target*],
      [*Fungi\ (ITS)*],             [`fun_total_reads`\ Not selected],        [`fun_asv_richness`\ *Target*],       [`fun_shannon`\ *Target*],
      [*Eukaryotes\ (18S)*],         [`euk_total_reads`\ Not selected],        [`euk_asv_richness`\ *Target*],       [`euk_shannon`\ *Target*],
      [*Oomycetes*],                 [`oomy_total_reads`\ Not selected],       [`oomy_asv_richness`\ *Target*],      [`oomy_shannon`\ *Target*],
      [*Cercozoans*],                 [`cerc_total_reads`\ Not selected],       [`cerc_asv_richness`\ *Target*],      [`cerc_shannon`\ *Target*],
    )
  ],
  caption: [Table of soil biodiversity variables, by taxonomic group.],
  kind: table
) <tab-55>

#colbreak()

==== Remote sensing and topography - GEE and DEM (6 variables) <var-cat-teledeteccion>

#ref(<tab-56>) shows the remote sensing and topography variables, all of which are predictor variables.

#figure(
  align(center)[
    #table(
      columns: 4,
      align: horizon,
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        [*Variable*],
        [*Description*],
        [*Unit*],
        [*Source*],
      ),
      [*`gee_temp_media_C`*],     [Mean annual temperature at the site point.],                                                         [°C],   [ERA5-Land (GEE) ],
      [*`gee_humedad_rel_pct`*],  [Mean annual relative humidity, calculated from temperature and dew point (Magnus formula).],  [% ],   [ERA5-Land (GEE)],
      [*`gee_ndvi_verano`*],      [Mean summer NDVI (proxy of vegetation vigor/cover).],                                               [Index\ (-1 to 1)],                                                                                                                                          [Sentinel-2 (GEE)],
      [*`dem_elevacion_m`*],      [Elevation above sea level.],                                                                      [m ],   [Copernicus DEM 30m ],
      [*`dem_pendiente_deg`*],    [Terrain slope, derived from the DEM (Horn's central difference method).],                     [° ],   [Copernicus DEM 30m ],
      [*`dem_orientacion_deg`*],  [Slope orientation/aspect (N=0°), derived from the DEM.],                                                  [° ],   [Copernicus DEM 30m ],
    )
  ],
  caption: [Table of remote sensing and topography variables.],
  kind: table
) <tab-56>

#colbreak()

==== European reference layers - ESDAC / CORINE (14 variables) <var-cat-eu>

Extracted by coordinates from continental reference _rasters_ (see discussion of their consistency with _in situ_ measurements in #link(<refs-externas>)[*Consistency with external reference layers*]).

#ref(<tab-57>) shows the European reference layer variables (ESDAC/CORINE).

#figure(
  align(center)[
    #table(
      columns: 4,
      align: horizon,
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        [*Variable*],
        [*Description*],
        [*Unit/Values*],
        [*Status*],
      ),
      [*`eu_clay_content`*],            [Clay content, ESDAC reference layer.],                         [%],                            [Predictor],
      [*`eu_sand_content`*],            [Sand content, ESDAC reference layer.],                          [%],                            [Predictor],
      [*`eu_silt_content`*],            [Silt content, ESDAC reference layer.],                           [%],                            [Predictor],
      [*`eu_water_holding_capacity`*],  [Water holding capacity, ESDAC layer.],                            [Volume fraction],          [Predictor],
      [*`eu_cn_ratio`*],                [Carbon/nitrogen ratio, ESDAC layer.],                                [Ratio],                        [Predictor],
      [*`eu_p`*],                       [Phosphorus, ESDAC layer.],                                                   [mg/kg],                        [Predictor],
      [*`eu_ph`*],                      [pH, ESDAC layer.],                                                        [Scale\ (0-14)],               [Predictor],
      [*`eu_as`*],                      [Arsenic, ESDAC layer (LUCAS).],                                          [mg/kg],                        [Predictor],
      [*`eu_organic_carbon_octop`*],    [Topsoil organic carbon (OCTOP).],                       [%],                            [Predictor],
      [*`eu_zn`*],                      [Zinc, ESDAC/LUCAS 2009 layer.],                                           [mg/kg],                        [Predictor],
      [*`eu_soil_texture_class`*],      [USDA texture class (code 1-12), ESDAC layer.],                       [Categorical\ (12 classes)],      [Discarded],
      [*`eu_env_zone`*],                [European environmental zone (code 1-14), EEA 2018.],                        [Categorical\ (14 classes)],      [Discarded],
      [*`eu_land_cover`*],              [CORINE land use (3-digit code), 2018.],                      [Categorical\ (code 111-523)], [Discarded],
      [*`eu_soil_type_wrb`*],           [WRB soil type (code 1-30), ESDAC 2006.],                           [Categorical\ (30 classes)],      [Discarded],
      [*`eu_uso_suelo_nombre`*],        [Textual label for `eu_land_cover` (e.g. "Non-irrigated arable land").], [Text],                        [Discarded],
    )
  ],
  caption: [Table of European reference layer variables (ESDAC/CORINE)],
  kind: table
) <tab-57>

#rect[
  *Note:* \
  This subsection lists 15 rows because it includes `eu_uso_suelo_nombre` (the text label of `eu_land_cover`) alongside the 14 actual numeric/code columns. This is why the count of discarded categorical `eu_*` variables in #link(<var-descartadas>)[*Discarded variables*] is 5, not 4.
]

#colbreak()

=== Variables discarded during selection <var-descartadas>

Based on the complete catalog from the previous section and on the direct comparison between `sob4es_final_clean.csv` and `sob4es_final_model_ready.csv` (see #link(<desc-dataset>)[*General description of the dataset*]), the variables that are not used directly as predictors (34) nor as _targets_ (21) are divided into two groups of a different nature: 13 categorical or metadata columns that are removed entirely before scaling, and 12 numeric columns that are scaled (they exist as `_z` in `sob4es_final_model_ready.csv`) but are not selected for the model.

*Group 1 - Categorical/metadata, removed entirely (13 columns):*

#ref(<tab-12>) shows the discarded categorical or metadata variables and the reasons for their exclusion.

#figure(
  align(center)[
    #table(
      columns: (auto, auto),
      align: (left+horizon, left+horizon),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Variable(s)*],
        table.cell(align: center)[*Reason for exclusion as a predictor*]
      ),
        [*`site_id`*],[Unique identifier, no predictive value.],
        [*`country` \ `pedoclimatic_region` \ `site_locality`*],[Categorical geographic identifiers. Used for stratification/cross-validation, not as direct predictors of the final model.],
        [*`latitude` \ `longitude` \ `sampling_date`*],[Used for extracting remote variables (GEE, DEM) and for controlling seasonality, not as direct predictors.],
        [*`soil_type` \ `land_use_type` \ `land_use_intensity` \ `dominant_vegetation` \ `eu_soil_texture_class` \ `eu_env_zone` \ `eu_land_cover` \ `eu_soil_type_wrb` \ `eu_uso_suelo_nombre`*],[Categorical soil type/use variables. None are kept in the scaled dataset. They do not appear in the predictor table of #link(<seleccion-de-variables>)[*Variable selection*], even though the EDA itself shows clear differences in pH and organic carbon depending on `land_use_type`.],
        [*`outlier_flag`*],[Quality control variable, not an ecological predictor. Used as a possible row filter, not a column filter.],
    )
  ],
  caption: [Excluded variables.],
  kind: table
)<tab-12>

*Group 2 - Numeric, scaled, not selected (12 columns):*

#figure(
  align(center)[
    #table(
      columns: 3,
      align: horizon,
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        [*Variable*],[*Family*],[*Reason for exclusion*],
      ),
      [*`plot_total_c`*],         [Plot-level\ carbon/nitrogen],[Redundant with `plot_total_organic_c` (r = 0.976).\ Keeping both would introduce severe collinearity.],
      [*`macro_total_abundance`*],[Macrofauna],                  [Total abundance. `macro_order_richness` and `macro_shannon` are prioritized as biodiversity measures, not raw abundance.],
      [*`earthworm_abundance`*],  [Earthworms],                   [Same: `earthworm_richness`/`earthworm_shannon` are prioritized.],
      [*`orib_total_abundance`*], [Oribatid mites],                  [Same.],
      [*`meso_total_abundance`*], [Mesofauna],                   [Same.],
      [*`coll_total_abundance`*], [Springtails],                  [Same.],
      [*`coll_nymphs_abundance`*],[Springtails],                  [Nymphs without species resolution.\ Provides no taxonomic biodiversity information.],
      [*`bac_total_reads`*],      [Bacteria],                   [Sequencing depth, not biodiversity.\ Correlates with sequencing effort, not with the microbial community itself.],
      [*`fun_total_reads`*],      [Fungi],                      [Same.],
      [*`euk_total_reads`*],      [Eukaryotes],                  [Same.],
      [*`oomy_total_reads`*],     [Oomycetes],                  [Same.],
      [*`cerc_total_reads`*],     [Cercozoans],                  [Same.],
    )
  ], 
  caption: [Numeric, scaled, non-selected variables.],
  kind: table
)<tab-58>

The pattern of Group 2 is consistent and can be seen reflected in #ref(<tab-58>): in 10 of the 11 taxonomic groups with abundance/reads data, that variable is discarded in favor of richness and Shannon metrics, more directly interpretable as "biodiversity." 

=== Missing values and imputation <missing-vals>

The clean _dataset_ shows no null values after the imputation process: the original absence of data is recorded separately in the flags file, with a binary `[variable]_was_missing` column for each imputable variable. 

The imputation method is not mean/median grouped by country or land use, nor KNN, nor spatial interpolation. The actual procedure, applied in this order, is the following:

+ Rows without coordinates (`latitude`/`longitude`) are removed.
+ Ecological counts with the prefix `ew_`, `macro_`, `orib_`, `meso_`, `coll_`, `nuid_`, `uvigo_` are imputed to *0* when missing, under the assumption that the absence of data equals a real absence of the species/taxon in the sampling, not a missing value in the statistical sense.
+ For the rest of the numeric variables: those with *less than 5%* missing values are imputed with the *global median* of the column, with no indicator added.
+ Those with *between 5% and 50%* missing values are also imputed with the global median, but additionally a binary `[variable]_was_missing` column is added.
+ Variables with *more than 50%* missing values would be removed from the _dataset_ before this step.
+ Categorical variables are imputed with the *mode*.

That is, imputation is a *simple global median* (not conditioned by country or land use), accompanied by "missing data" indicators only for the 5-50% range. This has a direct implication for the correlations calculated in #link(<analisis-bivariante-multivariante>)[*Bivariate and multivariate analysis*]: by not preserving the covariance structure between variables (unlike a KNN method), global median imputation may slightly attenuate some real correlations.

#colbreak()

==== The `outlier_flag` quality indicator <outlier>

`outlier_flag` presents the following distribution in the _dataset_: 347 plots marked as `True` versus 81 as `False` (81.1% / 18.9%).

#figure(
  align(center)[
    #image("../media/eda/13_outlierflag_pais.png", height: 35%)
  ],
  caption: [Chart of `outlier_flag` by country.],
  kind: image
)<fig-6>

The pattern of `outlier_flag` by country (#ref(<tab-13>) and #ref(<fig-6>), calculated directly on the clean _dataset_) indicates its use as a quality control that varies systematically depending on the origin of the data.

#figure(
  align(center)[
    #table(
      columns: (auto, auto, auto, auto),
      align: (center+horizon),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da")},
      table.header(
        [*Country*],[*False*],[*True*],[*% False*]
      ),
        [*RO*],[26],[25],[51.0%],
        [*IE*],[16],[29],[35.6%],
        [*BE*],[10],[26],[27.8%],
        [*ES*],[9], [27],[25.0%],
        [*NL*],[6], [27],[18.2%],
        [*SE*],[7], [20],[25.9%],
        [*DE*],[5], [18],[21.7%],
        [*FR*],[2], [27],[6.9%],
        [*CH*],[0], [50],[0.0%],
        [*IL*],[0], [51],[0.0%],
        [*SI*],[0], [45],[0.0%],
        [*IT*],[0], [2], [0.0%],
    )
  ],
  caption:[Table of `outlier_flag` distribution by country.],
  kind: table
)<tab-13>

Four countries (Switzerland, Israel, Slovenia, and Italy, 45% of the plots in the _dataset_) show not a single `False` case, while Romania has an almost even proportion (51% `False`). This sharp discrepancy between countries is direct empirical evidence that `outlier_flag` should not be used as a generic statistical outlier filter without conditioning on country or data origin: for the four countries with no `False` at all, the column provides no row-level discriminative power.

#colbreak()

The actual method by which `outlier_flag` is built (not via *Isolation Forest* nor *Z-score*, but via the function defined in the `data-prep.ipynb` file, see #link(<ficheros-locales>)[*File data ingestion notebook*]) is the following:

```python
def iqr_outlier_mask(series, factor=3.0):
    Q1, Q3 = series.quantile(0.25), series.quantile(0.75)
    IQR = Q3 - Q1
    return (series < Q1 - factor * IQR) | (series > Q3 + factor * IQR)

df_clean['outlier_flag'] = False
for col in df_clean.select_dtypes(include=np.number).columns:
    df_clean['outlier_flag'] |= iqr_outlier_mask(df_clean[col])
```

That is, `outlier_flag` is built using the *same Tukey IQR method* described in #link(<outliers-iqr>)[*Outliers*] in this appendix (not with Isolation Forest or Z-score), but with two important differences from the "standard" criterion in that section:

+ *Wider factor (3.0 instead of 1.5).* The usual Tukey multiplier is 1.5; here 3.0 is used, a looser column-by-column criterion.
+ *Joint evaluation over practically all the numeric columns of the clean _dataset_ at that point in the _pipeline_ (113 columns)*, including the 36 `_was_missing` indicator columns added in the imputation step, using a row-wise logical *OR*: a plot is marked `outlier_flag = True` if it is atypical, according to the widened IQR criterion, in *at least one* of those 113 columns.

This second difference explains two things at once: *(a)* why the overall percentage of `True` is so high (81.1%) despite the 3.0 factor being stricter than the usual 1.5, since combining 113 independent tests with an OR means being atypical in a single one of the 113 variables is enough to be flagged; and *(b)* why the pattern by country is so heterogeneous, since if an entire country presents a systematically different value in even a single covariate (for example, a `eu_*`, `gee_*`, or `dem_*` layer extracted by coordinates, with coverage or resolution differing by region), it is very likely that all or almost all of its plots will end up flagged as atypical in that column, and therefore `True` in `outlier_flag`, without this implying anything anomalous about the biodiversity or soil properties themselves.

The `data-prep.ipynb` outlier report itself also shows that the columns with the most "atypical" counts are, precisely, binary indicator columns: `eu_as_was_missing` (103 rows, 24.1%), `eu_zn_was_missing` (102, 23.8%), `earthworm_shannon_was_missing` / `earthworm_abundance_was_missing` / `earthworm_richness_was_missing` (101 each, 23.6%), among others. In other words, the bias of applying IQR directly to highly imbalanced binary flags (which the data dictionary presented as the problem that Isolation Forest + Z-score would avoid) *does occur in practice*: a non-negligible portion of the plots marked `outlier_flag = True` are so because they had an imputed value in some variable with ~24% imputation (where the value "1," the minority one, behaves as an outlier under the IQR criterion), not because their biological or edaphic values were extreme.

*Isolation Forest* is an unsupervised anomaly detection algorithm that builds multiple random decision trees and measures how many splits are needed to isolate each observation from the rest: outlier points, being different from the majority, tend to be isolated with very few splits, while typical points need many more splits to separate from the bulk of the data. Unlike the IQR method, which evaluates each variable in isolation, Isolation Forest can consider several variables at once, detecting unusual combinations of values that individually would not be atypical, a property that, in fact, would have avoided the OR-aggregation problem described above, and that could be explored as a future improvement to replace the current construction of `outlier_flag`. The *Z-score* threshold measures how many standard deviations a value is from the mean of its variable (Z = (x minus the mean) divided by the standard deviation); a high absolute Z-score (typically above 3) is interpreted as an indication of an outlier value, but it is not the criterion actually applied in this _pipeline_.

#colbreak()

=== Univariate analysis <analisis-univariante>

==== Physical soil properties <prop-del-suelo>

Soil texture is usually described using *three granulometric fractions* that, by definition, add up to approximately 100% of the mineral mass of a sample:
+ *Sand:* larger particles, 0.05 to 2 mm.
+ *Silt:* intermediate particles, 0.002 to 0.05 mm.
+ *Clay:* the finest particles, smaller than 0.002 mm.

This composition conditions key agronomic properties such as *water holding capacity* (greater in clayey soils), *drainage* (greater in sandy soils), and *aeration*, all relevant for explaining the soil biodiversity modeled in this thesis.

The following chart summarizes the dispersion of the three fractions in the set of 428 plots:

#figure(
  align(center)[
    #image("../media/eda/03_textura.png", height: 22.5%)
  ],
  caption: [Chart of soil texture.],
  kind: image
)<fig-7>

The second figure of this section summarizes the univariate distribution of six central physicochemical variables: pH (soil acidity/alkalinity, scale 0 to 14), aggregate stability (cohesion of soil particles, relevant against erosion), bulk density (soil mass per unit volume, an indicator of compaction), soil moisture, and total plot carbon/nitrogen (indicators of fertility and biological activity):

#figure(
  align(center)[
    #image("../media/eda/04_fisicoquimicas.png", height: 33.5%)
  ],
  caption: [Chart of physicochemical data.],
  kind: image
)<fig-8>

==== Trace elements and nutrients <elementos-traza>

The concentrations of trace elements (`As`, `Cu`, `K`, `Mo`, `Ni`, `P`, `Pb`, `Zn`) present highly skewed distributions, with a minority of plots concentrating values much higher than the rest. In the case of the potentially toxic metalloids and heavy metals of the group (`As`, `Cu`, `Mo`, `Ni`, `Pb`, `Zn`), this behavior is what is expected for soil contamination/toxicity variables #sub([@wuReviewSoilHeavy2022]). `K` and `P`, on the other hand, are not contaminants: they are essential plant macronutrients, and their skewness reflects rather the natural heterogeneity of soil fertility between plots. They are shown on a logarithmic scale in order to be compared on the same chart (see #ref(<fig-9>)).

When a variable has a very skewed distribution (with a long tail of high values, as often occurs with heavy metals or contaminants), plotting it on a linear scale causes most plots (with low, close-together values) to be visually squashed against the axis, while a few extreme plots dominate the range of the chart. Applying a logarithmic transformation compresses high values and expands low values, allowing the shape of the distribution of `As`, `Cu`, `K`, `Mo`, `Ni`, `P`, `Pb`, and `Zn` to be compared at a glance on the same chart, something that would be illegible on a linear scale given that some metals (e.g. K) have concentrations orders of magnitude greater than others (e.g. As).

For modeling purposes, some algorithms (in particular Ridge Regression, which assumes linear relationships) benefit from working with variables whose distribution more closely approximates normal, so applying a `log1p`-type logarithmic transformation to these variables before training is an option worth considering, beyond the visualization in this EDA (see #ref(<fig-9>)). This recommendation is also consistent with what was observed in #link(<outlier>)[*The `outlier_flag` quality indicator*]: if the filter were recalculated after a `log1p` transformation of these skewed variables, it is foreseeable that the number of columns contributing "false" outliers due to natural skewness (rather than measurement error) would be reduced.

#figure(
  align(center)[
    #image("../media/eda/05_metales.png", height: 20%)
  ],
  caption: [Chart of metal data.],
  kind: image
)<fig-9>

#ref(<fig-10>) shows the univariate distributions of the three plot-level carbon/nitrogen variables (`plot_total_c`, `plot_total_organic_c`, `plot_total_n`), whose strong mutual correlation is analyzed in detail in #link(<analisis-bivariante-multivariante>)[*Bivariate and multivariate analysis*]:

#figure(
  align(center)[
    #image("../media/eda/06_c_n.png", height: 25%)
  ],
  caption: [Chart of carbon and nitrogen.],
  kind: image
)<fig-10>

#colbreak()

==== Soil biodiversity <biodiversidad-edafica>

The 11 Shannon indices present in the _dataset_ (one per taxonomic group: nematodes, macrofauna, earthworms, oribatid mites, mesofauna, springtails, bacteria, fungi, eukaryotes, oomycetes, and cercozoans) are the most common measure of biodiversity in ecology and make up the majority of the model's _targets_.

They are calculated as *H' = minus the sum of pᵢ times the natural logarithm of pᵢ*, where *pᵢ* is the proportion of individuals (or genetic reads, for microbial groups) belonging to species or taxon i within the community sampled at a plot.

A low Shannon value indicates a community dominated by a few species (low diversity); a high value indicates a more even community across many species. Unlike a simple species count (richness), the Shannon index also penalizes the dominance of a few species over the others, so two plots with the same number of species can have very different Shannon indices if in one of them a single species dominates overwhelmingly.

The following chart compares the distribution of these 11 indices with one another:

#figure(
  align(center)[
    #image("../media/eda/07_shannon.png", height: 30%)
  ],
  caption: [Chart of Shannon indices by taxonomic group.],
  kind: image
)<fig-11>

It is observed that the different taxonomic groups occupy fairly different Shannon ranges from one another (for example, the microbial groups, bacteria and fungi, tend to show higher, less spread-out values than macroscopic fauna), which is consistent with the very high species richness typical of soil microbial communities compared to fauna groups with fewer potential taxa per plot. This heterogeneity between groups is one of the arguments in favor of modeling each index separately rather than assuming they behave equivalently. See the discussion on correlation between _targets_ in #link(<correlacion-shannon>)[*Correlation between _targets_ (Shannon indices)*].

Alongside the 11 Shannon indices, the remaining 10 richness/ASV _targets_ are: `macro_order_richness_z`, `earthworm_richness_z`, `orib_species_richness_z`, `meso_species_richness_z`, `coll_species_richness_z`, `bac_asv_richness_z`, `fun_asv_richness_z`, `euk_asv_richness_z`, `oomy_asv_richness_z`, and `cerc_asv_richness_z`, thus completing the model's 21 _targets_ (`TARGETS` constant. See #link(<var-cat>)[*Variable catalog*]).

#colbreak()

=== Variables by land use <var-uso-suelo>

Medians recalculated after normalizing the whitespace in `land_use_type` (see #link(<var-descartadas>)[*Variables excluded from the final selection*]).

*Median pH by land use:*

#ref(<tab-14>) shows the median pH by land use.

#figure(
  align(center)[
    #table(
      columns: (25%,25%),
      align:(left+horizon, center+horizon),
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Land use*],
        table.cell(align: center)[*Median pH*],
      ),
        [*Forest*],   [4.33],
        [*Grassland*],[5.80],
        [*Orchard*],  [6.24],
        [*Arable*],   [6.34],
        [*Wetland*],  [6.55],
        [*Urban*],    [6.89],
    )
  ],
  caption: [Median pH by land use.],
  kind: table
)<tab-14>

*Median organic carbon by land use:*

#ref(<tab-15>) shows the median organic carbon by land use.

#figure(
  align(center)[
    #table(
      columns: (25%,25%),
      align:(left+horizon, center+horizon),
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Land use*],
        table.cell(align: center)[*Organic carbon*],
      ),
        [*Arable*],   [2.51],
        [*Orchard*],  [3.25],
        [*Urban*],    [3.93],
        [*Grassland*],[4.23],
        [*Forest*],   [4.49],
        [*Wetland*],  [10.23],
    )
  ],
  caption: [Median organic carbon by land use.],
  kind: table
)<tab-15>

#ref(<fig-12>) shows the previous tables' data graphically.

#figure(
  align(center)[
    #image("../media/eda/08_uso_suelo_ph_c.png", height: 30%)
  ],
  caption: [pH and organic carbon by land use.],
  kind: image
)<fig-12>

These clear differences by `land_use_type` (Wetland more than doubles the median organic carbon of Arable) reinforce the concern noted in #link(<var-descartadas>)[*Discarded variables*]: if `land_use_type` is not being included as a predictor, not even encoded, a variable with real signal could be being left out.

*`Forest`* soils present the lowest median pH (4.33, moderately acidic) because the decomposition of leaf litter and needles releases organic acids and because they do not receive agricultural liming #sub([@bradyWeilNatureProperties2016]); at the other extreme, *`Urban`* (6.89) and *`Wetland`* (6.55) tend toward more neutral values, in the urban case due to the influence of alkaline construction materials in the edaphic environment, and in the case of wetlands due to base accumulation processes under water-saturated conditions #sub([@bradyWeilNatureProperties2016]).

Regarding organic carbon, the fact that *`Wetland`* (10.23) more than doubles the rest of the land uses is a classic pattern in soil science: water saturation limits oxygen availability, drastically slowing the microbial decomposition of organic matter and causing its long-term accumulation, the same process that gives rise to peat bogs. By contrast, `Arable` presents the lowest organic carbon (2.51) because repeated agricultural tillage aerates the soil, accelerates organic matter decomposition, and usually exports biomass (harvests) that does not return to the system. This contrast, so marked and ecologically well grounded, is the strongest argument for reconsidering the exclusion of `land_use_type` as a model predictor.

=== Outliers (IQR method) <outliers-iqr>

The *interquartile range (IQR)* is a measure of dispersion robust to extreme values, defined as $"IQR" = "Q3" minus "Q1"$, where Q1 and Q3 are the first and third quartiles (25th and 75th percentiles) of the variable. The *standard Tukey criterion* flags as an outlier any value below Q1 minus 1.5 times the IQR or above Q3 plus 1.5 times the IQR: the 1.5 multiplier is a convention (not a statistical threshold with an associated probability) that, for an approximately normal distribution, would flag around 0.7% of the data as atypical, but that can flag a much higher percentage in highly skewed variables like the metals or biological abundances in this _dataset_. Hence the recommendation to consider a logarithmic transformation before applying this criterion.

The table below uses the *standard* Tukey criterion (factor 1.5), distinct from the factor-3.0 filter used to build the `outlier_flag` column (see the #link(<outlier>)[*The `outlier_flag` quality indicator*] section): this table illustrates which individual variables are most problematic under the standard academic criterion, while that section documents the criterion actually implemented in the _pipeline_ for that _dataset_ column.

*Continuous variables with the most outliers detected using the standard IQR method* (excluding numeric categorical codes):

#figure(
  align(center)[
    #table(
      columns: (30%,25%),
      align:(left+horizon, center+horizon),
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Variable*],
        table.cell(align: center)[*Outliers*],
      ),
        [*gee_temp_media_C*],           [63],
        [*coll_nymphs_abundance*],      [62],
        [*total_plant_cover*],          [61],
        [*aggregate_stability*],        [58],
        [*latitude*],                   [51],
        [*eu_organic_carbon_octop*],    [50],
        [*eu_water_holding_capacity*],  [49],
        [*orib_total_abundance*],       [48],
    )
  ],
  caption: [Variables with the highest number of outliers.],
  kind: table
)<tab-16>

The metal concentration and biological abundance variables, as can be seen in #ref(<tab-16>), tend to be naturally skewed.

#colbreak()

=== Bivariate and multivariate analysis <analisis-bivariante-multivariante>

==== Correlations between physicochemical properties <fisico-quimicas>

The *Pearson correlation coefficient (r)* measures the strength and direction of the linear relationship between two continuous variables, and ranges between -1 (perfect negative linear relationship) and +1 (perfect positive linear relationship), with 0 indicating no linear relationship, although a non-linear relationship not captured by this coefficient could still exist. When two or more predictor variables are highly correlated with one another (collinearity), a linear regression model such as Ridge has difficulty stably attributing the effect on the _target_ to one variable or another: small changes in the training data can cause the estimated coefficients to fluctuate greatly, even though the model's overall prediction remains reasonable. Ridge regularization spreads the weight between correlated variables instead of concentrating it arbitrarily on a single one, which stabilizes the estimate at the cost of introducing a controlled bias.

#ref(<tab-17>) shows the pairs of variables with the highest correlation (absolute value), and #ref(<fig-13>) shows the correlation levels between the different physicochemical variables.

#figure(
  align(center)[
    #table(
      columns: (auto,25%),
      align:(left+horizon, center+horizon),
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Pair of variables*],
        table.cell(align: center)[*Correlation (abs)*],
      ),
        [*plot_total_c / plot_total_organic_c*],  [0.976],
        [*plot_total_n / plot_total_c*],          [0.954],
        [*plot_total_n / plot_total_organic_c*],  [0.952],
        [*sand_content / silt_content*],          [0.841],
        [*sand_content / clay_content*],          [0.810],
        [*mo / ni*],                              [0.770],
    )
  ],
  caption: [Physicochemical variables with the highest absolute correlation level.],
  kind: table
)<tab-17>

#figure(
  align(center)[
    #image("../media/eda/09_corr_physchem.png", height: 40%)
  ],
  caption: [Physicochemical correlation chart.],
  kind: image
)<fig-13>

#colbreak()

These very high correlations (0.95 to 0.98 between the three plot-level carbon/nitrogen variables) are the direct empirical evidence that justifies the use of Ridge and the need for regularization mentioned in #link(<regresion-ridge>)[*Ridge Regression*]. They also explain, together with the systematic pattern from #link(<var-descartadas>)[*Discarded variables*], why `plot_total_c` is precisely one of the 12 non-selected variables: being almost perfectly correlated with `plot_total_organic_c` (r=0.976), it contributes little additional information as a predictor.

This justification is further reinforced by the very `alpha` values selected by Ridge's hyperparameter tuning for the 21 production models: values far from 0 (between ≈106 and ≈720, depending on the _target_), which empirically indicates that substantial regularization is necessary to keep the _train-CV_ gap below the fixed stability threshold (0.10), consistent with the collinearity detected in this section. 

The complete correlation matrix (see #ref(<fig-13>)) also shows that `sand_content` correlates negatively and strongly with both `silt_content` and `clay_content`, an expected mechanical relationship since the three granulometric fractions add up to approximately 100%, which adds a third relevant block of collinearity beyond C/N and Mo/Ni.

#colbreak()

==== Correlation between _targets_ (Shannon indices) <correlacion-shannon>

A multi-output model predicts several _targets_ at once while sharing a common internal representation, instead of training an independent model for each _target_. 

The usual theoretical justification for preferring the multi-output approach is that, *if the _targets_ are correlated with one another, learning to predict one provides useful information for predicting the others*, reducing the model's variance with the same amount of training data. This is the logic that motivated the thesis's original hypothesis. The following analysis tests that hypothesis by empirically measuring how correlated the 21 _targets_ actually are with one another.

#ref(<tab-18>) shows the _targets_ with the highest absolute correlation level, along with the correlation chart for all the _targets_, shown in #ref(<fig-14>).

#figure(
  align(center)[
    #table(
      columns: (auto,25%),
      align:(left+horizon, center+horizon),
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Pair of _targets_*],
        table.cell(align: center)[*Correlation (abs)*],
      ),
        [*orib_shannon / meso_shannon*],       [0.383],
        [*meso_shannon / coll_shannon*],       [0.312],
        [*macro_shannon / nematode_shannon*],  [0.227],
        [*cerc_shannon / oomy_shannon*],       [0.208],
    )
  ],
  caption: [_Targets_ with the highest absolute correlation level.],
  kind: table
)<tab-18>

#figure(
  align(center)[
    #image("../media/eda/10_corr_shannon.png", height: 40%)
  ],
  caption: [Correlation chart of the Shannon indices.],
  kind: image
)<fig-14>

This is probably the most relevant result of the entire EDA for the thesis discussion: the correlations between _targets_ are modest (maximum 0.38), not high. 

The complete matrix (see #ref(<fig-14>)) confirms that this pattern extends to the rest of the pairs: no pair among the 11 Shannon indices exceeds r=0.4, and most fall below 0.2. This qualifies the original hypothesis about the expected advantages of multi-output modeling: if the _targets_ are not strongly correlated with one another, the theoretical gain from sharing a common representation among them is limited, which helps explain why the multi-output variants do not clearly outperform the single-output ones in the results obtained. 

#colbreak()

==== Soil-biodiversity relationship <relacion-suelo-bio>

#figure(
  align(center)[
    #image("../media/eda/11_suelo_vs_biodiv.png")
  ],
  caption: [Soil vs. biodiversity chart.],
  kind: image
)<fig-15>

#ref(<fig-15>) shows the relationship between four representative edaphic variables (`pH`, `organic carbon`, `clay content`, and `aggregate stability`) and four biodiversity indices from different taxonomic groups (`oribatid mites`, `macrofauna`, `bacteria`, and `nematodes`), with the Pearson correlation coefficient indicated in each panel. 

In line with what was observed previously for the _targets_ among themselves, the direct relationships between individual edaphic variables and biodiversity indices are generally weak, with most coefficients below 0.3 in absolute value, with no pair standing out with a clearly strong relationship. This is consistent with the ecological nature of the problem: soil biodiversity rarely responds linearly to a single covariate, but rather to combinations of factors (texture, pH, nutrient availability, land use, climate), which reinforces the need for non-linear, multivariate models, such as the decision trees and _ensembles_ already used in the #link(<capa-modelado>)[*Predictive modeling layer*], over a simple variable-by-variable linear regression approach.

#colbreak()

==== Consistency between own measurements and external reference layers (SOB4ES vs. EU layers) <refs-externas>

ESDAC (European Soil Data Centre) and CORINE (Coordination of Information on the Environment) are European reference databases that offer maps of edaphic and land cover variables at a continental scale, generated from statistical models that interpolate a limited number of real sampling points onto a regular grid. Their advantage is complete and homogeneous spatial coverage across the whole of Europe without needing to sample every point; their inherent limitation is that, being an interpolated value and not a direct measurement, they do not capture the real edaphic variability at the plot scale, which can be very high especially for variables with highly localized distribution patterns such as micronutrients or contaminants.

#ref(<tab-19>) shows the correlation between the own (_in situ_, SOB4ES) measurement and the equivalent external reference layer (ESDAC/CORINE), by variable, verified against the actual data. Additionally, #ref(<fig-16>) shows the corresponding consistency charts.

#figure(
  align(center)[
    #table(
      columns: (auto,25%),
      align:(left+horizon, center+horizon),
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da")},
      table.header(
        table.cell(align: center)[*Variable*],
        table.cell(align: center)[*Correlation (r)*],
      ),
        [*pH*],       [0.53],
        [*Phosphorus*],  [0.19],
        [*Arsenic*], [0.22],
        [*Zinc*],     [0.36],
        [*Clay*],  [0.55],
        [*Sand*],    [0.61],
    )
  ],
  caption: [Correlations between SOB4ES project variables \ and their corresponding ESDAC/CORINE variables.],
  kind: table
)<tab-19>

#figure(
  align(center)[
    #image("../media/eda/12_consistencia_eu.png")
  ],
  caption: [Consistency charts against external layers.],
  kind: image
)<fig-16>

These correlations are, at best, moderate (sand, clay) and at worst weak (phosphorus, arsenic). 

This is a result directly connected to the #link(<antecedentes-y-contexto>)[*Background and context*] of the thesis: it empirically supports, with our own data, the conclusion of Phillips _et al._#sub([@phillipsEarthwormDiversity]) that high-quality _in situ_ data provides information that global derived layers do not capture.

#ref(<fig-16>) further confirms that, for phosphorus and arsenic in particular, the point cloud moves considerably away from the 1:1 diagonal, which indicates that the external layer has lower resolution and precision than the direct measurement and should be treated as a contextual covariate rather than as an independent validation of the _in situ_ measurement. 

The actual coverage of these layers, verified in the clean _dataset_, is also relevant here: `eu_p`, `eu_ph`, `eu_cn_ratio`, `eu_k`, and `eu_n` only cover 72.9% of the 428 plots before imputation (116 missing values each), and `eu_as`, `eu_cu`, `eu_ni`, `eu_pb`, `eu_zn` between 75.9% and 76.4%. This incomplete coverage, combined with the global median imputation from #link(<missing-vals>)[*Missing values and imputation*], adds an additional source of noise to the correlations in this table that should be mentioned alongside the spatial resolution limitation already noted.

#colbreak()

=== EDA conclusions <conclusiones-EDA>

- The complete catalog of the 84 dataset variables (see #link(<var-cat>)[*Variable catalog*]) confirms that the final 34 predictors and 21 _targets_ (55 in total) are selected manually, not automatically, from the 67 normalized numeric variables.
- The clean _dataset_ shows no remaining null values. The method is global median imputation (not by group, not KNN, not spatial), with a `_was_missing` indicator only for variables with 5-50% missing values, and a fill of 0 for missing ecological counts.
- The geographic distribution is imbalanced by country (Italy with only 2 plots compared to 45-51 for other countries).
- There is strong, confirmed collinearity between carbon/nitrogen variables (r > 0.95), between granulometric fractions (r > 0.8, with an expected mechanical relationship between sand, silt, and clay), and between Mo and Ni (r = 0.77), which empirically justifies the use of regularization (Ridge) and the collinearity tolerance required of the tree-based models.
- The correlation between the Shannon indices is generally low (maximum 0.38 between oribatid mites and mesofauna, most below 0.2), which qualifies, without necessarily invalidating, the original hypothesis about the advantages of multi-output modeling. The bivariate soil-biodiversity relationships are equally weak, which reinforces the need for non-linear, multivariate models, and is consistent with the low performance seen in some of the models on `eval.csv`.
- The consistency between _in situ_ measurements and European reference layers ranges from moderate to low depending on the variable (0.19-0.61), providing own evidence in favor of the informational advantage of _in situ_ data already discussed in #link(<antecedentes-y-contexto>)[*Background and context*]. This limited consistency also coincides with incomplete coverage of the EU layers (72.9%-76.4% before imputation).
- `outlier_flag` (347 `True` / 81 `False`) is not generated via Isolation Forest or Z-score, but via an IQR filter with a widened factor (3.0) applied to 113 numeric columns (including the 36 `_was_missing` indicator columns) and aggregated via a row-wise OR. This explains both the very high overall percentage of `True` (81.1%) and the strong heterogeneity by country: Switzerland, Israel, Slovenia, and Italy show no `False` cases at all, while Romania has an almost even proportion (51% `False`). *It should not be used as an outlier filter*.
- Of the 84 columns in the clean _dataset_, 13 are discarded categorical identifiers/metadata, 4 are kept unscaled (`site_id`, `latitude`, `longitude`, `outlier_flag`), and 67 are normalized numeric variables (`_z`) in the scaled _dataset_. The final subset of 34 predictors + 21 _targets_ (55 variables) is selected from these 67, not directly from the 84.
