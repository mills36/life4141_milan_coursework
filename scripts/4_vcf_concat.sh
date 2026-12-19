#!/bin/bash

# script to concatenate the chromosome level VCF files into a single VCF file

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --cpus-per-task=12
#SBATCH --job-name=stickconcat                  #renamed so it is clear in squeue
#SBATCH --mem=20g
#SBATCH --time=01:00:00                         #extra time for safety
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all

# load software
module load bcftools-uoneasy/1.18-GCC-13.2.0

# Stop the script straight away if any command fails, a variable is unset, or any part of a pipe fails
set -euo pipefail

# set variables
# file listing the absolute path to each of my 20 chromosome VCF files from step 3
# (rebuilt from my own VCFs: the provided list pointed at /share/snailomics, which students cannot read)
VCFLIST=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf.list.txt

# specify where you want the output file to be written and what it should be called
OUTFILE=/gpfs01/home/mbxmk5/life4141_milan_coursework/vcf/stick.vcf.gz

# Concatenate all of the single chromosome vcf files into one vcf file
bcftools concat \
--file-list $VCFLIST \
--threads 12 \
-Oz \
--output $OUTFILE

# index the final vcf file
bcftools index $OUTFILE

#report the total number of variant records
echo "Total variants in $OUTFILE: $(bcftools index -n $OUTFILE)"

echo "Finished concatenating VCFs"
