#!/bin/bash

#script to generate a phylogeny from VCF file

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --job-name=phylogeny
#SBATCH --cpus-per-task=32
#SBATCH --mem=20G
#SBATCH --time=48:00:00
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all

# load software
module load raxml-ng-uoneasy/1.2.0-GCC-12.3.0

# Stop the script straight away if any command fails, a variable is unset, or any part of a pipe fails
set -euo pipefail

# Set your input VCF file
# core dataset: SNPs genotyped in at least 95% of fish (509,123 SNPs; identical to the course-supplied "stick.100b")
INPUT=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.95b.vcf.gz

# set a directory for the output files of this analysis
OUTDIR=/gpfs01/home/mbxmk5/life4141_milan_coursework/phylogeny

#using one name used for every output file (stick.95b)
PREFIX=$(basename ${INPUT%.*.*})

# make the output directory and parents if they don't already exist
mkdir -p $OUTDIR

# move to the output directory
cd $OUTDIR

# The first step is to convert the vcf to phylip format using python script
# writes $OUTDIR/stick.95b.min4.phy (min4 = sites with data in at least 4 fish, the default)
python3 /share/BioinfMSc/vcf2phylip.py \
-i $INPUT \
--output-folder $OUTDIR \
--output-prefix $PREFIX
#added --output-folder, and --output-prefix, so the output name is set explicitly

#checking that RAxML-NG can read the alignment with this model before the long run
raxml-ng \
--parse \
--msa $PREFIX.min4.phy \
--model GTR+G \
--prefix ${PREFIX}_check

# Use raxml to make a bootstrapped phylogeny
# This may take some time to run even with small datasets
# GTR+G = GTR model of evolution with gamma rate variation among sites
# NOTE: ascertainment-bias correction (+ASC_LEWIS) was tested but rejected by RAxML-NG (job 8854016):
# 225,889 of 509,123 columns count as invariant under IUPAC coding (minor allele only in heterozygotes),
# so branch lengths are interpreted in relative terms only; topology and bootstrap support are unaffected
raxml-ng \
--all \
--msa $PREFIX.min4.phy \
--threads 32 \
--force perf_threads \
--model GTR+G \
--prefix $PREFIX \
--seed 12345 \
--bs-trees 100
#changed --threads from 8 to 32 (to match --cpus-per-task)
#changed --model GTR to GTR+G (adds rate variation among sites; ASC_LEWIS was not possible)
#added --seed 12345, so the bootstrap can be reproduced exactly
#changed --prefix and --msa to use $PREFIX

echo "Finished phylogeny for $PREFIX"

# there are many softwares available to visualise trees, output is Newick Standard Format, have a go with some to view your tree
