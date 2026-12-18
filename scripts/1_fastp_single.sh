#!/bin/bash
#SBATCH --partition=defq
#SBATCH --job-name=fastp
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --mem=16g
#SBATCH --time=1:00:00
#SBATCH --mail-user=YOUR.NAME@nottingham.ac.uk
#SBATCH --mail-type=all

# Load fastp software
module load fastp-uoneasy/0.23.4-GCC-12.3.0

# Define the input fastq files
FILE1=~/fastq/Scad_240_R1.fq.gz
FILE2=~/fastq/Scad_240_R2.fq.gz

# Set the name and path of the directory you want the output to be written to
# NOTE: you will need to replace XXX with the path to wherever you wish to write the output to
OUTDIR=~/trimmed

# make the output directory and any parent directories if they don't already exist
mkdir -p $OUTDIR

# Run fastp on the paired fastq files. This outputs trimmed sequences and an HTML report
fastp \
  --in1 "$FILE1" \
  --in2 "$FILE2" \
  --out1 "$OUTDIR/${SAMPLE}_R1.trimmed.fq.gz" \
  --out2 "$OUTDIR/${SAMPLE}_R2.trimmed.fq.gz" \
  -l 50 \
  -h "$OUTDIR/${SAMPLE}.html" \
  &> "$OUTDIR/${SAMPLE}.log"

# write information about what the script did to the slurm output file
echo "Finished fastp for $SAMPLE"
