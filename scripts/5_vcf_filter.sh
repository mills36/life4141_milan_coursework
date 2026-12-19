#!/bin/bash

# script to filter your VCF file (95% run)

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --cpus-per-task=1
#SBATCH --job-name=filter_vcf
#SBATCH --mem=4g
#SBATCH --time=4:00:00
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all

# load software
module load bcftools-uoneasy/1.18-GCC-13.2.0
module load vcftools-uoneasy/0.1.16-GCC-12.3.0

# Stop the script straight away if any command fails, a variable is unset, or any part of a pipe fails
set -euo pipefail

#settings changed for each run (run 1: 0.70/70; run 2: 0.90/90; run 3: 1.0/100; run 4: 0.95/95)
# Missing data - is inverted: 0.95 means a genotype call must be present in at least 95% of individuals (43 of 45 fish)   # CHANGED: comment corrected (was "70 individuals"); run 4 = 95%
# Run 4 tests whether the supplied stick.100b.vcf.gz (max 2 of 45 fish missing per site) matches a 95% threshold          # ADDED
MISS=0.95
LABEL=95

# set the path to and name of the input and output files
VCF_IN=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.vcf.gz
VCF_OUT1=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.${LABEL}.vcf.gz
VCF_OUT2=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.${LABEL}b.vcf.gz

# set filters that we will apply to the VCF
MAF=0.05 # Minor allele frequency
QUAL=30 # Quality filter
MIN_DEPTH=1 # Only retain positions that are above a minimum depth of coverage
MAX_DEPTH=50 # Only retain positions that are below a maximum depth of coverage

# Use vcftools to filter data
vcftools \
--gzvcf $VCF_IN \
--remove-indels \
--maf $MAF \
--max-missing $MISS \
--minQ $QUAL \
--min-meanDP $MIN_DEPTH \
--max-meanDP $MAX_DEPTH \
--minDP $MIN_DEPTH \
--maxDP $MAX_DEPTH \
--recode \
--out /gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.${LABEL} \
--stdout | bgzip -c > $VCF_OUT1
#added --out, so each run writes its own vcftools log (stick.95.log etc.) instead of overwriting out.log

# Index the output VCF
bcftools index $VCF_OUT1

# Keep bi-allelic SNPs, get rid of indels, write file to compressed vcf
bcftools view \
-Oz \
--max-alleles 2 \
--exclude-types indels \
-o $VCF_OUT2 $VCF_OUT1

# Index the 2nd output VCF
bcftools index $VCF_OUT2

# Count the number of SNPs in the filtered VCF
bcftools view -H $VCF_OUT2 | wc -l > $VCF_OUT2.SNPS.txt

echo "Threshold ${LABEL}%: $(cat $VCF_OUT2.SNPS.txt) SNPs kept"
echo "Finished filtering at ${LABEL}% threshold"
