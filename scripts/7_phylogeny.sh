#!/bin/bash

#earlier run (for 20 starting trees, 100 bootstraps) took very long
#projecting estimation of more than 48h. Hence editing this script with lighter settings

#script to generate a phylogeny from VCF file

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --job-name=phylogeny
#SBATCH --cpus-per-task=64
#SBATCH --mem=20G
#SBATCH --time=48:00:00
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all

# load software
module load raxml-ng-uoneasy/1.2.0-GCC-12.3.0

# Stop the script straight away if any command or any part of a pipe fails
set -euo pipefail

# Set your input VCF file
# core dataset: SNPs genotyped in at least 95% of fish (509,123 SNPs)
INPUT=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.95b.vcf.gz

# set a directory for the output files of this analysis
OUTDIR=/gpfs01/home/mbxmk5/life4141_milan_coursework/phylogeny

#using one name for every output file (stick.95b)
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
#removed "-o ...phy" 
#added --output-folder and --output-prefix

#checking that RAxML-NG can read the alignment with this model before the long run
raxml-ng \
--parse \
--msa $PREFIX.min4.phy \
--model GTR+G \
--prefix ${PREFIX}_check \
--redo
#added --redo, so it overwrites the check files

# Use raxml to make a bootstrapped phylogeny
# GTR+G = GTR model with gamma rate variation among sites
# ASC_LEWIS was rejected by RAxML-NG  earlier
raxml-ng \
--all \
--msa $PREFIX.min4.phy \
--threads 64 \
--force perf_threads \
--model GTR+G \
--tree pars{5},rand{5} \
--bs-trees 50 \
--prefix $PREFIX \
--seed 12345 \
--redo
#changed --threads from 32 to 64 (to match --cpus-per-task)
#added --tree pars{5},rand{5} = 10 starting trees (5 parsimony + 5 random) instead of the default 20
#changed --bs-trees from 100 to 50 (computational constraint; 48 hour was predicted to be not enough for 100)


echo "Finished phylogeny for $PREFIX"
