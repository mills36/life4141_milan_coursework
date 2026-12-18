#!/bin/bash

# Output file
output="names.txt"
> "$output"  # Clear file if it exists

# Loop through matching files
for file in ./fastq/*_R1.fq.gz; do
    base=$(basename "$file")      # Remove folder path
    root="${base%%_R*}"           # Strip everything from _R onwards
    echo "$root" >> "$output"
done

echo "Root names written to $output"

