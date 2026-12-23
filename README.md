# LIFE4141 coursework: reanalysis of Dean et al. (2024) stickleback data

Milan Khadka, MSc Bioinformatics, University of Nottingham (December 2026).

Reanalysis of whole-genome data from 45 three-spined sticklebacks (North Uist) to compare
freshwater resident, saltwater resident and saltwater migratory forms, and to test how SNP
filtering and the F_ST estimator affect the results.

## Workflow (scripts run in order on the Ada HPC with Slurm)|
- 1_fastp.sh | Read filtering and trimming (fastp) |
- 2_makebam.sh | Mapping (BWA-MEM), sorting (SAMtools), duplicate removal (Picard), flagstat |
- 3_vcf_pileup.sh | Variant calling per chromosome (BCFtools) |
- 4_vcf_concat.sh | Join chromosome VCFs |
- 5_vcf_filter.sh | SNP filtering at 70 / 90 / 95 / 100% genotype completeness |
- 6_plink_PCA_prep.sh | LD pruning and PCA (PLINK; chrX renamed so PLINK treats it as an autosome) |
- 7_phylogeny.sh | Maximum-likelihood tree (vcf2phylip, RAxML-NG) |
- 8_fst.scan.sh | Weir & Cockerham F_ST in 5 kb windows (VCFtools) |
- 9_heterozygosity.sh | Per-fish heterozygosity (VCFtools) |
- 10_hudson_fst.sh | Hudson F_ST (PLINK 2) |
- mapping_qc.sh | Mapping summary from flagstat |

Scripts 6 and 8 were rerun for the 70%, 90% and 100% datasets by changing only the `VCF=` line.

## R scripts (laptop)
fastp_qc_table.R (read QC), PC_plot.R (PCA), Fst_plot.R (F_ST scans and top-1% outliers),
het_plot.R (heterozygosity), pca_filter_comparison.R (PCA at four filters).

## Outputs
Plots and summary tables are in `results/`. Large data files (FASTQ, BAM, VCF) are not
included as they are located in Ada under `/share/BioinfMSc/life4141/` and the project folder.

## Software requirements

**Ada HPC modules** (loaded inside each script with `module load`):
- fastp 0.23.4 | `fastp-uoneasy/0.23.4-GCC-12.3.0` |
- BWA 0.7.17 | `bwa-uoneasy/0.7.17-GCCcore-12.3.0` |
- SAMtools 1.18 | `samtools-uoneasy/1.18-GCC-12.3.0` |
- Picard 3.0.0 | `picard-uoneasy/3.0.0-Java-17` |
- BCFtools 1.18 | `bcftools-uoneasy/1.18-GCC-13.2.0` |
- VCFtools 0.1.16 | `vcftools-uoneasy/0.1.16-GCC-12.3.0` |
- PLINK 1.9 / PLINK 2.00a3.7 | `plink-uoneasy/2.00a3.7-foss-2023a` (`plink` for PCA, `plink2` for Hudson F_ST) |
- RAxML-NG 1.2.0 | `raxml-ng-uoneasy/1.2.0-GCC-12.3.0` |
- vcf2phylip 2.0 | `/share/BioinfMSc/vcf2phylip.py` (run with `python3`) |

**R packages** (laptop): tidyverse (ggplot2, dplyr, readr, tibble), jsonlite.

**Other:** FigTree 1.4.4 (tree drawing)
