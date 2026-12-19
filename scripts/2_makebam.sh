#!/bin/bash

# script to map trimmed sequencing reads to a reference genome with bwa
# then removing duplicate reads using picard
# Note that there are many alternative ways to do this - consider exploring them?

#SBATCH --partition=defq
#SBATCH --job-name=makebam
#SBATCH --nodes=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=12g                               #changed to 12g from 8g
#SBATCH --time=3:00:00                          #changed from 1:00:00 given 10 million read pair per fish
#SBATCH --mail-user=mbxmk5@nottingham.ac.uk
#SBATCH --mail-type=all
#SBATCH --array=1-45 # Run 45 iterations of this script, one for each line in /share/BioinfMSc/life4141/names.txt

# Load software
module load samtools-uoneasy/1.18-GCC-12.3.0
module load bwa-uoneasy/0.7.17-GCCcore-12.3.0
module load picard-uoneasy/3.0.0-Java-17

# Stop the script straight away if any command fails, a variable is unset, or any part of a pipe fails
set -euo pipefail                               #moved after module load (module system can fail under set -u)

# Set the sample name for each iteration of this script using SLURM_ARRAY_TASK_ID to print the nth line in the names.txt file
SAMPLE=$(sed -n "${SLURM_ARRAY_TASK_ID}p" /share/BioinfMSc/life4141/names.txt)

# Define the input fastq files (the trimmed files made by 1_fastp.sh)
FILE1=/gpfs01/home/mbxmk5/life4141_milan_coursework/trimmed/${SAMPLE}_R1.trimmed.fq.gz
FILE2=/gpfs01/home/mbxmk5/life4141_milan_coursework/trimmed/${SAMPLE}_R2.trimmed.fq.gz

# Define the genome (already indexed with bwa index for us)
REF=/share/BioinfMSc/life4141/genome/stickleback_v5_assembly.fa

# Set the name and paths of the output files
OUTFILE1=/gpfs01/home/mbxmk5/life4141_milan_coursework/bam/${SAMPLE}.sort.bam
OUTFILE2=/gpfs01/home/mbxmk5/life4141_milan_coursework/bam/${SAMPLE}.rmd.bam

# make the output directory and any parent directories if they don't already exist
mkdir -p $(dirname $OUTFILE1)

# print information about what the script is doing to the slurm output file
echo "Aligning reads for $SAMPLE with bwa"

# Align the reads to the reference genome, convert to BAM and sort by position
# Added -R read group, so each BAM carries its sample name (SM) and the VCF columns get clean names
# Changed samtools sort -T now writes its temporary files into bam/ (was -T $SAMPLE, in the submit folder)
bwa mem \
  -M \
  -t 8 \
  -R "@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ILLUMINA" \
  $REF $FILE1 $FILE2 |
samtools view -b |
samtools sort -T $(dirname $OUTFILE1)/${SAMPLE}.tmp > $OUTFILE1

# Use picard to remove PCR duplicates (identical copies of the same DNA fragment made during library preparation)
# Duplicates inflate read counts, making coverage appear higher than it truly is
# Changed to -Xmx4g (was -Xmx1g) giving Java 4 GB of memory
java -Xmx4g -jar $EBROOTPICARD/picard.jar \
  MarkDuplicates \
  REMOVE_DUPLICATES=true \
  ASSUME_SORTED=true \
  VALIDATION_STRINGENCY=SILENT \
  MAX_FILE_HANDLES_FOR_READ_ENDS_MAP=1000 \
  INPUT=$OUTFILE1 \
  OUTPUT=$OUTFILE2 \
  METRICS_FILE=$OUTFILE2.metrics

# index the final bam file
samtools index $OUTFILE2

# Mapping statistics for the QC table (% mapped, % properly paired)
samtools flagstat $OUTFILE2 > $OUTFILE2.flagstat   # ADDED

# remove the bam file with duplicates not removed (saves space)
rm $OUTFILE1

echo "Finished makebam for $SAMPLE"
