#!/bin/bash

# script to prepare input files for plink and perform a PCA

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --cpus-per-task=1
#SBATCH --job-name=pcaprep
#SBATCH --mem=4g
#SBATCH --time=00:30:00
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all

# load software (bcftools, to rename chrX before plink reads the VCF)
module load bcftools-uoneasy/1.18-GCC-13.2.0
module load plink-uoneasy/2.00a3.7-foss-2023a

# Stop the script straight away if any command or any part of a pipe fails
set -euo pipefail

# An assumption of PCA is that the data is independent, this is not the case for genomic data
# The first step is to prune variants that are in linkage
# This will make series of new files so best to make a new directory and run within that
mkdir -p /gpfs01/home/mbxmk5/life4141_milan_coursework/plink

# move to the directory you created
cd /gpfs01/home/mbxmk5/life4141_milan_coursework/plink

# Set the vcf to use
# core dataset: SNPs genotyped in at least 95% of fish (509,123 SNPs; identical to the course-supplied "stick.100b")
VCF=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.95b.vcf.gz

#naming the outputs after the input file (stick.95b)
PREFIX=$(basename ${VCF%.vcf.gz})

# stickleback chrX is chromosome 10 (an autosome), but plink reads "chrX" as a human sex chromosome
# and leaves it out of the PCA, so rename chrX to chrX_10 in a temporary copy of the VCF
echo -e "chrX\tchrX_10" > ${PREFIX}_rename_chr.txt
bcftools annotate --rename-chrs ${PREFIX}_rename_chr.txt $VCF -Oz -o ${PREFIX}_renamed.vcf.gz

# Perform linkage pruning - i.e. identify prune sites
# Like many softwares plink was developed for use on human genomes, so we have to edit the expectation
# --double-id duplicates the ID of samples, plink typically expects pedigree data, not necessary for us
# --allow-extra-chr plink expects human chromosomes!
# --set-missing-var-ids - so plink does not look for annotated ID names for SNPs
# --indep-pairwise 50 10 0.1: window of 50 SNPs, moved along 10 SNPs at a time; in each window, one SNP of any pair with r-squared > 0.1 is removed

# Identify sites to prune
# CHANGED (--vcf reads the renamed copy)
plink \
--vcf ${PREFIX}_renamed.vcf.gz \
--double-id \
--allow-extra-chr \
--set-missing-var-ids @:# \
--indep-pairwise 50 10 0.1 \
--out $PREFIX

# Prune and create PCA
# --extract only use those positions for pca
#--vcf reads the renamed copy)
plink \
--vcf ${PREFIX}_renamed.vcf.gz \
--double-id \
--allow-extra-chr \
--set-missing-var-ids @:# \
--extract $PREFIX.prune.in \
--make-bed \
--pca \
--out $PREFIX

#to show how many SNPs were kept and removed by pruning
echo "SNPs kept after LD pruning: $(wc -l < $PREFIX.prune.in)"
echo "SNPs removed by LD pruning: $(wc -l < $PREFIX.prune.out)"

# check that no chromosome was dropped from the PCA (this should print nothing)
grep -i "non-autosom" $PREFIX.log || true

# remove the temporary renamed VCF (the original VCF is unchanged)
rm ${PREFIX}_renamed.vcf.gz

echo "Finished PCA for $PREFIX"
