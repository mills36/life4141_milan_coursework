#!/bin/bash
#SBATCH --partition=defq
#SBATCH --job-name=cpbam
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --mem=500m
#SBATCH --time=3:00:00
#SBATCH --mail-user=angus.davison@nottingham.ac.uk
#SBATCH --mail-type=begin
#SBATCH --mail-type=fail
#SBATCH --mail-type=end

cp ./bam/* /share/BioinfMSc/life4141/bam/
