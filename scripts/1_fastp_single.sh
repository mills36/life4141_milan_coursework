#!/bin/bash

#test script: running fastp on ONE fish (Scad_240) to check the set-up works

#SBATCH --partition=defq
#SBATCH --job-name=fastp_test
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=4g
#SBATCH --time=1:00:00
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk     #my email
#SBATCH --mail-type=all

# Load fastp software
module load fastp-uoneasy/0.23.4-GCC-12.3.0

# Stop the script straight away if any command fails or a variable is unset
set -euo pipefail

# Name of the test sample
SAMPLE=Scad_240

# Input fastq files, read directly from the class folder (never copied)
FILE1=/share/BioinfMSc/life4141/fastq/${SAMPLE}_R1.fq.gz   # CHANGED: was ~/fastq/...
FILE2=/share/BioinfMSc/life4141/fastq/${SAMPLE}_R2.fq.gz   # CHANGED: was ~/fastq/...

# Output directory inside my project folder
OUTDIR=/gpfs01/home/mbxmk5/life4141_milan_coursework/trimmed

# Make the output directory if it doesn't already exist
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
# ADDED -w 4 (threads) and -j (JSON report, so each fish gets its own file)

# Write a message to the Slurm output file
echo "Finished fastp for $SAMPLE"
