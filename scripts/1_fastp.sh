#!/bin/bash

# Sscript to use fastp to trim paired Illumina sequencing reads
# Runs as a Slurm array: 45 tasks, one per fish listed in names.txt

#SBATCH --partition=defq
#SBATCH --job-name=fastp
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=4                       #4 CPUs to match fastp's 4 threads (-w 4)
#SBATCH --mem=4g
#SBATCH --time=1:00:00
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all
#SBATCH --array=1-45 # Run 45 iterations of this script, one for each line in /share/BioinfMSc/life4141/names.txt

# Load fastp software
module load fastp-uoneasy/0.23.4-GCC-12.3.0

# Stop the script straight away if any command fails or a variable is unset
set -euo pipefail                               #moving after module load

# Set the sample name for each iteration of this script using SLURM_ARRAY_TASK_ID to print the nth line in the names.txt file
SAMPLE=$(sed -n "${SLURM_ARRAY_TASK_ID}p" /share/BioinfMSc/life4141/names.txt)

# Define the input fastq files
FILE1=/share/BioinfMSc/life4141/fastq/${SAMPLE}_R1.fq.gz
FILE2=/share/BioinfMSc/life4141/fastq/${SAMPLE}_R2.fq.gz

# Output directory inside my project folder
OUTDIR=/gpfs01/home/mbxmk5/life4141_milan_coursework/trimmed

# make the output directory and any parent directories if they don't already exist
mkdir -p $OUTDIR

# Run fastp on the paired fastq files: outputs trimmed reads, an HTML report and a JSON report
fastp \
  --in1 "$FILE1" \
  --in2 "$FILE2" \
  --out1 "$OUTDIR/${SAMPLE}_R1.trimmed.fq.gz" \
  --out2 "$OUTDIR/${SAMPLE}_R2.trimmed.fq.gz" \
  -l 50 \
  -w 4 \
  -h "$OUTDIR/${SAMPLE}.html" \
  -j "$OUTDIR/${SAMPLE}.json" \
  &> "$OUTDIR/${SAMPLE}.log"
# -w 4 (threads) and -j (JSON report per fish)

# write information about what the script did to the slurm output file
echo "Finished fastp for $SAMPLE"
