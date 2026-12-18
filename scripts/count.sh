#!/bin/bash
#SBATCH --partition=defq
#SBATCH --job-name=countlinesinfq
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --mem=500m
#SBATCH --time=1:00:00
#SBATCH --mail-user=angus.davison@nottingham.ac.uk
#SBATCH --mail-type=begin
#SBATCH --mail-type=fail
#SBATCH --mail-type=end
#SBATCH --array=0-44   # Adjust based on number of lines in root_names.txt

# Script reads a compressed file and then counts number of lines
# Number of sequences in each fastq file is number of lines / 4 (because fastq)
# Since there are forward and reverse files, then we only need to count one and divide by two to get the total number
# Load sample names into an array from root_names.txt
mapfile -t ROOTS < names.txt


# Get the current sample name based on SLURM_ARRAY_TASK_ID
SAMPLE=${ROOTS[$SLURM_ARRAY_TASK_ID]}

# Define input files
FILE1=/share/snailomics/raw/stick/trimmed/${SAMPLE}_R1.trimmed.fq.gz
FILE2=/share/snailomics/raw/stick/trimmed/${SAMPLE}_R2.trimmed.fq.gz
OUT=/share/snailomics/raw/stick/count
mkdir -p "$OUT"
zcat "$FILE1" | wc -l | awk '{print $1/2}' > "$OUT/${SAMPLE}.txt"
