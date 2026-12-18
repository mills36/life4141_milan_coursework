#!/bin/bash
#SBATCH --partition=defq
#SBATCH --job-name=seqtksubseq
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --mem=1g
#SBATCH --time=1:00:00
#SBATCH --mail-user=angus.davison@nottingham.ac.uk
#SBATCH --mail-type=begin
#SBATCH --mail-type=fail
#SBATCH --mail-type=end
#SBATCH --array=0-44   # Adjust based on number of lines in root_names.txt; first sample is "0"!

# Load sample names into an array
mapfile -t ROOTS < names.txt

# Get the current sample name based on SLURM_ARRAY_TASK_ID
SAMPLE=${ROOTS[$SLURM_ARRAY_TASK_ID]}

# Define input files
FILE1=/share/snailomics/raw/stick/trimmed/${SAMPLE}_R1.trimmed.fq.gz
FILE2=/share/snailomics/raw/stick/trimmed/${SAMPLE}_R2.trimmed.fq.gz

# Output directory
OUTDIR=/share/snailomics/raw/stick/downsample
mkdir -p $OUTDIR

# Subsample both R1 and R2 - must use the SAME seed (-s100)
# Subsample a fixed proportion
#seqtk sample -s100 "$FILE1" 0.1 | gzip > "$OUTDIR/${SAMPLE}_R1.downsample.fq.gz"
#seqtk sample -s100 "$FILE2" 0.1 | gzip > "$OUTDIR/${SAMPLE}_R2.downsample.fq.gz"
# Subsample a fixed number
seqtk sample -s100 "$FILE1" 1000000 | gzip > "$OUTDIR/${SAMPLE}_R1.downsample.fq.gz"
seqtk sample -s100 "$FILE2" 1000000 | gzip > "$OUTDIR/${SAMPLE}_R2.downsample.fq.gz"

echo "Subsampling completed for $SAMPLE"
