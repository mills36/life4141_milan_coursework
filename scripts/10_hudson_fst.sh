#!/bin/bash

#script for genome-wide Hudson F_ST with plink2, on the core dataset (tool robustness check)

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --cpus-per-task=1
#SBATCH --job-name=hudson_fst
#SBATCH --mem=4g
#SBATCH --time=00:30:00
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all

# Stop the script straight away if any command or any part of a pipe fails
set -euo pipefail

#using the SNPs genotyped in at least 95% of fish; 509,123 SNPs)
VCF=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.95b.vcf.gz

#creating output folder
OUTDIR=/gpfs01/home/mbxmk5/life4141_milan_coursework/hudson_fst
PREFIX=$(basename ${VCF%.vcf.gz})
mkdir -p $OUTDIR

# stickleback chrX is chromosome 10 (an autosome), but PLINK reads "chrX" as a human sex chromosome
# so rename chrX to chrX_10 in a temporary copy of the VCF
module load bcftools-uoneasy/1.18-GCC-13.2.0
echo -e "chrX\tchrX_10" > $OUTDIR/rename_chr.txt
bcftools annotate --rename-chrs $OUTDIR/rename_chr.txt $VCF -Oz -o $OUTDIR/${PREFIX}_renamed.vcf.gz

# population file: one line per fish (fish name, tab, population), built from the F_ST lists
echo -e "#IID\tPOP" > $OUTDIR/pop.txt
for population in obse obsm scad cist
do
awk -v p=$population '{print $1"\t"p}' /gpfs01/home/mbxmk5/life4141_milan_coursework/fst_scan/$population.txt >> $OUTDIR/pop.txt
done
echo "Fish in population file: $(tail -n +2 $OUTDIR/pop.txt | wc -l)"

# load software
module load plink-uoneasy/2.00a3.7

# --vcf now reads the renamed copy, so all 20 chromosomes count as autosomes
# --fst POP method=hudson: Hudson F_ST for every pair of populations in the POP column
# --allow-extra-chr: accepts chromosome names like chrI
# --vcf-half-call missing: treats half-called genotypes (e.g. ./1) as missing
plink2 \
--vcf $OUTDIR/${PREFIX}_renamed.vcf.gz \
--allow-extra-chr \
--vcf-half-call missing \
--pheno $OUTDIR/pop.txt \
--fst POP method=hudson \
--out $OUTDIR/$PREFIX

echo "Hudson F_ST summary:"
cat $OUTDIR/$PREFIX.fst.summary

# remove the temporary renamed VCF (the original stick.95b is unchanged)
rm $OUTDIR/${PREFIX}_renamed.vcf.gz

echo "Finished Hudson F_ST for $PREFIX"
