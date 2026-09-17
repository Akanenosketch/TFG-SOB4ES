== Data preparation _notebooks_ (Appendix III) <preparacion-de-datos>

=== File data ingestion _notebook_ <ficheros-locales>

==== Fundamentals and configuration
 
This is the first _notebook_ of the #link(<capa-procesamiento>)[*Data processing layer*]: it integrates the 428 samples of the SOB4ES project (12 European countries) from more than a dozen independent Excel files which contain, among other things, site metadata, physical and chemical soil properties, biological communities from 10 different taxonomic groups (nematodes, macrofauna, earthworms, oribatid mites, mesostigmatids, springtails, bacteria, fungi, eukaryotes, oomycetes, and cercozoans), and an already-extracted layer of European _raster_ variables (`eu_*`).
 
==== Methodology
 
The process follows four phases: 

+ *Name normalization:* A `_to_snake()` function converts all column names (including cases with acronyms such as `pH` or `CN`) to `snake_case` consistently across the 15 sources. 
+ *Calculation of alpha diversity indices:* total abundance, species richness, and the Shannon diversity index $H' = -sum_i p_i ln(p_i)$ are calculated independently for each taxonomic group from its species abundance matrix. 
+ *Source merging:* the 15 sources are combined onto the site metadata table via a `left join` on `site_id`, verifying at all times that no rows are lost or duplicated.
+ *Data cleaning:* covers missing values, values outside the physical range, and duplicates.
 
For one of the priority _targets_, `earthworm_shannon_z`, the _notebook_ performs an especially careful treatment: earthworm abundance data come from *two different institutes* (`NUID/UCD` and UVIGO, each responsible for a subset of countries), which are processed separately and combined at the end. Before accepting the result, a *cross-check* is also run against the official combined file (`DD2.2.7_EARTHWORMS_COM.xlsx`) distributed by the SOB4ES project itself.
 
For missing values, a differentiated strategy is followed: ecological counts (prefixes `ew_`, `macro_`, `orib_`, `meso_`, `coll_`) are filled with 0, continuous variables with less than 5% `NaN` are imputed with the median with no further action, and those with between 5% and 50% `NaN` are imputed with the median but also generate a `_was_missing` indicator column (0/1), so the model can learn that the absence of the data itself is informative. 

Values outside plausible physical limits (for example, a pH outside \[0, 14\] or a texture percentage outside \[0, 100\]) are clipped (`clip`) to their nearest valid limit.

#colbreak()

==== Results
 
*Data quality finding:* the earthworm cross-check detected that the official combined file (`DD2.2.7`) was *inflated or miscalculated in 268 of the 298 comparable sites (90%)*, with discrepancies of up to +3,227 individuals at a single site (`ES_013`). 

Given this discrepancy, it was decided to *discard the official combined file* and keep the abundance matrix reconstructed directly from the raw files of `NUID` (218 sites) and `UVIGO` (162 sites), consolidated into 380 unique sites after removing duplicates. 

#ref(<tab-32>) shows a summary of the results obtained after running this data preparation _notebook_.

#figure(
  align(center)[
    #table(
      columns: (auto, auto),
      align: (left, center),
      fill: (col, row) => if row == 0 or col == 0 { rgb("d6e3da") },
      table.header(
        table.cell(align: center)[*Stage*], 
        [*Result*]),
        [*Integrated sources*],                                                                          [15 (13 local + 2 aggregated combinations)],
        [*Shape after merging*],                                                                        [428 rows × 103 columns],
        [*Removed columns (redundant / artifacts / EU with \<80% coverage / individual taxa)*], [29],
        [*Shape after column cleanup*],                                             [428 rows × 74 columns],
        [*Rows removed for lacking coordinates*],                                                   [0],
        [*`_was_missing` indicators added*],                                                               [32],
        [*Remaining NaN after imputation*],                                                               [0],
        [*Out-of-range values truncated*],                                            [`aggregate_stability`: 36 values],
        [*Rows with texture sum outside \[95, 105\]%*],                                            [40 (renormalized to 100%)],
        [*Rows flagged as _outlier_ (IQR, factor 3)*],                                                [341 (79.7%)],
        [*Scaled variables (`_z`)*],                                                                  [61],
    )
  ],
  caption: [Results of the file-based data preparation.],
  kind: table
)<tab-32>
 
The final export produces three files: 
+ `sob4es_clean_vx.csv` ($428 times 75$, original scale, for inspection), 
+ `sob4es_model_ready_vx.csv` ($428 times 65$, `_z` variables only + `outlier_flag`, for modeling), and 
+ `sob4es_imputation_flags_vx.csv` ($428 times 33$, the `_was_missing` indicators separately). 

#rect[*Note:*\ The *x* in `filename_vx` refers to the *file version number*, since several iterations of the processing were tested before proceeding to the next data preparation phase.]

The high percentage of rows flagged as _outlier_ (79.7%) does not mean they are discarded. It is kept as an informative column (`outlier_flag`) so that the models themselves, or a later analysis, can take it into account, instead of automatically removing four out of every five samples from an already-small _dataset_.

#let file = "../media/anexos/data-prep.pdf"
#let total_pages = 19 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}


=== Remote data source ingestion _notebook_ <ficheros-remotos>

==== Fundamentals and configuration
 
Complements `data-prep` with variables that are not part of the SOB4ES project's local files, obtained at execution time from three remote services described in the #link(<capa-ingesta>)[*Data ingestion layer*]: *Google Earth Engine* (climate and vegetation), *Copernicus Climate Data Store* (precipitation), and *Copernicus DEM* (elevation and topography, via public _tiles_ on AWS, with no authentication required).
 
Each source is defined declaratively via a registry dictionary (`GEE_LAYERS`, `CDS_LAYERS`, `DEM_LAYERS`) that specifies, per variable: the source collection or _dataset_, the necessary bands, the unit, and the valid physical range, so that adding a new remote variable in the future only requires adding an entry to the corresponding dictionary, without touching the rest of the extraction code.
 
==== Methodology
 
From *Google Earth Engine*, 3 variables are extracted over the 428 sampling points: *mean annual temperature* and *mean annual relative humidity* (both from `ECMWF/ERA5_LAND/DAILY_AGGR`, 2015-2020 period), and the *mean summer NDVI* (from `COPERNICUS/S2_SR_HARMONIZED`, filtering Sentinel-2 images with less than 20% cloud cover). 

From *Copernicus DEM*, *elevation*, *slope*, and *orientation* are extracted, reading directly from the COG _tile_ corresponding to each point via `/vsicurl/` (with no prior download) and calculating slope/orientation using Horn's central difference method#sub([@horn1981]) over a $3 times 3$ window around the point.
// TODO: add bibliographic entry "horn1981" to the .bib file: Horn, B.K.P. (1981). "Hill shading and the reflectance map". Proceedings of the IEEE, 69(1), 14-47.

From *Copernicus CDS*, an attempt is made to extract mean monthly precipitation (`reanalysis-era5-land-monthly-means`, 2015-2020).
 
==== Results

#figure(
  align(center)[
    #table(
      columns: (auto, auto, auto),
      align: (left, center, center),
      fill: (col, row) => if row == 0 { rgb("d6e3da") },
      table.header(
        table.cell(align: center)[*Variable*], 
        [*Source*], 
        [*Coverage*]),
      [*`gee_temp_media_C`*],    [GEE / ERA5-Land],  [99.8% (427/428)],
      [*`gee_humedad_rel_pct`*], [GEE / ERA5-Land],  [99.8% (427/428)],
      [*`gee_ndvi_verano`*],     [GEE / Sentinel-2], [97.9% (419/428)],
      [*`dem_elevacion_m`*],     [Copernicus DEM],   [99.1% (424/428)],
      [*`dem_pendiente_deg`*],   [Copernicus DEM],   [99.1% (424/428)],
      [*`dem_orientacion_deg`*], [Copernicus DEM],   [99.1% (424/428)],
      [*`cds_precip_mm_mes`*],   [Copernicus CDS],   [*0.0% (0/428)*],
    )
  ],
  caption: [Coverage percentage of the target data by remote source.],
  kind:table
) <tab-33>
 
As can be seen in #ref(<tab-33>), the precipitation variable (`cds_precip_mm_mes`) obtained 0% coverage across the 428 sites, so the cleaning process itself (`_drop_empty_cols`) discards it before export: it does not make it into the final _dataset_ nor into `FEATURES_AUTORIZADAS`, which is why none of the trained models use any variable with the `cds_` prefix. 

The rest of the online variables (GEE and DEM) comfortably exceeded the 80% coverage threshold. The exported file, `online_features_vx.csv`, ultimately contains 428 rows × 7 columns (`site_id` + 3 GEE + 3 DEM).

#let file = "../media/anexos/data-prep-online.pdf"
#let total_pages = 9 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== Source integration _notebook_ <mixin-de-datos>

==== Fundamentals and configuration
 
Closes out the #link(<capa-procesamiento>)[*Data processing layer*] by combining the output of `data-prep` (clean local data) with that of `data-prep-online` (remote variables), and reorganizes the result into a logical order by thematic blocks before producing the two final files consumed by the rest of the project.
 
==== Methodology
 
After verifying the integrity of the `site_id` keys across the three input files (`sob4es_clean_vx.csv`, `sob4es_model_ready_vx.csv`, `online_features_vx.csv`) and checking that no column names with broken merge patterns remain, a `left join` of `clean` with `online` is performed on `site_id`. 

The numeric online variables follow the same tiered imputation policy already used in `data-prep` (`_was_missing` indicator for 5-50% NaN, median for the rest) and are scaled with an *independent* `StandardScaler` from the one used for the local variables (`scaler_online.pkl`, separate from `scaler.pkl`), before reordering all columns into logical blocks (geography → site description → abiotic → alpha diversity → fauna → microbiome → remote sensing/DEM → EU _rasters_ → metadata).
 
==== Results

#ref(<tab-34>) shows the resulting _datasets_ after running the _notebook_.
 
#figure(
  align(center)[
    #table(
      columns: (auto, auto),
      align: (left, center),
      fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") },
      table.header(
        table.cell(align: center)[*Output file*], 
        [*Size*]
        ),
      [*`sob4es_final_clean.csv`*],       [428 rows × 84 columns],
      [*`sob4es_final_model_ready.csv`*], [428 rows × 71 columns (67 `_z`)],
    )
  ],
  caption: [Results of running the data combination _notebook_.],
  kind: table
)<tab-34> 

Imputation of the online variables did not need to generate any new `_was_missing` indicators (0 columns), since all remaining variables (once `cds_precip_mm_mes` was discarded) fell below the 5% missing-value threshold. 

Total NaN in both output files is 0. 

The final breakdown by source confirms the composition of the _dataset_ that actually reaches the modeling _notebooks_: 
- 15 EU _raster_ columns. 
- 12 site metadata columns. 
- 9 chemical abiotic columns. 
- 6 physical abiotic columns.  
- Between 3 and 4 columns for each of the 10 taxonomic groups.
- 6 online variables (3 GEE + 3 DEM).  

This `sob4es_final_model_ready.csv` is precisely the file from which the `data-prep-div` _notebook_ (see #link(<data-div-notebook>)[*Data splitting notebook*]) starts in order to generate `train.csv`, `test.csv`, and `eval.csv`.

#let file = "../media/anexos/data-prep-combination.pdf"
#let total_pages = 5 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}

=== Data splitting _notebook_ <data-div-notebook>

==== Fundamentals and configuration

Once `data-prep`, `data-prep-online`, and `data-prep-combination` (see #link(<notebooks-empleados>)[*Appendix V*]) generate the final harmonized _dataset_ (`sob4es_final_model_ready.csv`), this _notebook_ is responsible for splitting it into the three subsets used by the rest of the project: *training, `test`, and evaluation*. It is, therefore, the last link of the #link(<capa-procesamiento>)[*Data processing layer*] before entering the #link(<capa-modelado>)[*Predictive modeling layer*].

The input _dataset_ contains 428 rows and 71 columns, with no null values whatsoever. The split is configured with `TEST_SIZE=0.30` (fraction reserved jointly for `test`+eval), `EVAL_FRAC=0.50` (half of that reserve for eval, half for `test`), and `RANDOM_SEED=42`.

==== Methodology

The split is performed in two successive steps with scikit-learn's `train_test_split`, stratifying by sample origin country (extracted from the `site_id` prefix, for example BE, IL, RO) to ensure that the three subsets maintain proportional representation of each country.
// TODO: add bibliographic entry "pedregosa2011" to the .bib file: Pedregosa et al. (2011). "Scikit-learn: Machine Learning in Python". Journal of Machine Learning Research, 12, 2825-2830.

Italy (IT), with only 2 rows in the whole _dataset_, is grouped with Germany (DE) solely for stratification purposes, since it is not possible to stratify a country with fewer than 2 samples per _split_.

The resulting splits are as follows:
- *First split:* `train` (70%) versus a temporary set (`temp`, 30%).
- *Second split:* `temp` is in turn split 50/50 between `test` and `eval`.

After the split, it is verified that the proportion of `outlier_flag` (a data quality flag already calculated in earlier phases) remains similar across the three subsets, as an additional check that the split did not introduce a quality bias between _splits_.

#colbreak()

==== Results

#ref(<tab-35>) and #ref(<fig-17>) show the resulting subsets after running the data splitting _notebook_, as well as their stratification by country.

#figure(
    align(center)[
        #table( 
            columns: (auto, auto, auto), 
            align: (center, center, center), 
            fill: (col, row) => if row == 0 or col == 0{ rgb("d6e3da") }, 
            table.header([*Subset*], [*Rows*], [*% of total*]), 
                [*`train.csv`*], [299], [69.9%],
                [*`test.csv`*],  [64],  [15.0%], 
                [*`eval.csv`*],  [65],  [15.2%] 
        )
    ],
    caption: [Subsets resulting from the split of the original _dataset_.]
)<tab-35>

#figure(
    align(center)[
        #image("../media/pie-chart-data.png")
    ],
    caption: [Data split, stratified by country.],
    kind: image
)<fig-17>

The distribution of `outlier_flag` remains practically identical across subsets, confirming that stratification by country has not unbalanced this quality variable. Likewise, the proportion of samples per country remains stable across the three _splits_, with the expected sole exception of Italy, whose 2 unique samples are split one to `test` and one to `eval`, with none in `train`.

#let file = "../media/anexos/data-prep-div.pdf"
#let total_pages = 3 
#set page(number-align: right)
#for p in range(1, total_pages + 1) {
  page(
    margin: (top: 2.5cm, left: 2.5cm, right: 2.5cm, bottom: 2.5cm),
    background: image(file, page: p, width: 90%, height: 90%, fit: "cover"),
    footer: auto 
  )[]
}
