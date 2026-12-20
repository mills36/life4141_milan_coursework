#!/bin/bash

#script for per-fish heterozygosity with vcftools, on the core dataset

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --cpus-per-task=1
#SBATCH --job-name=heterozygosity
#SBATCH --mem=4g
#SBATCH --time=00:30:00
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all

# load software
module load vcftools-uoneasy/0.1.16-GCC-12.3.0

# Stop the script straight away if any command or any part of a pipe fails
set -euo pipefail

#using the SNPs genotyped in at least 95% of fish; 509,123 SNPs)
VCF=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.95b.vcf.gz

#creating output folder 
OUTDIR=/gpfs01/home/mbxmk5/life4141_milan_coursework/heterozygosity
PREFIX=$(basename ${VCF%.vcf.gz})
mkdir -p $OUTDIR

# --het: for each fish, count observed and expected homozygous sites and the inbreeding coefficient F
vcftools \
--gzvcf $VCF \
--het \
--out $OUTDIR/$PREFIX

echo "Finished heterozygosity for $PREFIX"
