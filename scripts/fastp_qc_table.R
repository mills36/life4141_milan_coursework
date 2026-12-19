#Script fastp_qc_table.R to build a QC table from the 45 fastp JSON reports (one per fish)
#Script summarises read quality by population
#Milan Khadka (part of LIFE4141 coursework (December 2026))

#clearing environment
rm(list = ls())

#installing required packages
library(jsonlite)   #to read JSON files
library(tidyverse)

#declaring paths
setwd("~/Documents/life4141_milan_coursework")
json_folder <- "results/fastp_json/"
names_path  <- "names.txt"

#reading the 45 sample names (one per line, no header)
sample_names <- read.csv(names_path, header = FALSE)
colnames(sample_names) <- "sample"
head(sample_names)

#making an empty data frame to fill, one row per fish
qc <- data.frame(sample = sample_names$sample)
qc$reads_before <- NA
qc$reads_after  <- NA
qc$q30_after    <- NA
qc$dup_rate     <- NA
qc$insert_peak  <- NA

#a for loop that loops over each fish
#reads its JSON report and pull out the key numbers
for (i in 1:nrow(qc)) {
  json_file <- paste0(json_folder, qc$sample[i], ".json")
  report <- fromJSON(json_file)
  qc$reads_before[i] <- report$summary$before_filtering$total_reads
  qc$reads_after[i]  <- report$summary$after_filtering$total_reads
  qc$q30_after[i]    <- report$summary$after_filtering$q30_rate * 100
  qc$dup_rate[i]     <- report$duplication$rate * 100
  qc$insert_peak[i]  <- report$insert_size$peak
}

#percentage of reads that passed fastp's filters
qc$pct_passed <- round(qc$reads_after / qc$reads_before * 100, 1)

#population, converting "Cist_16001" -> "Cist"
qc$population <- sapply(strsplit(qc$sample, "_"), function(x) x[1])

#inspect the data
head(qc)
str(qc)

#saving the full per-fish table
write.csv(qc, "results/fastp_qc_per_fish.csv", row.names = FALSE)

#getting summary by population (mean of each measure)
qc_summary <- qc %>%
  group_by(population) %>%
  summarise(n_fish = n(),
            mean_reads_after = mean(reads_after),
            mean_pct_passed = mean(pct_passed),
            mean_q30 = mean(q30_after),
            mean_dup_rate = mean(dup_rate))
print(qc_summary)
write.csv(qc_summary, "results/fastp_qc_by_population.csv", row.names = FALSE)

#flagging any fish with fewer than half the median number of reads
low_reads <- qc %>%
  filter(reads_after < 0.5 * median(reads_after))
print(low_reads)

#creating a plot: reads kept per fish, coloured by population
ggplot(aes(x = sample, y = reads_after / 1e6, fill = population), data = qc) +
  geom_col() +
  labs(x = "Fish", y = "Reads after trimming (millions)",
       fill = "Population") +
  theme(axis.text.x = element_text(angle = 90, size = 6))
ggsave("results/fastp_reads_per_fish.png", width = 10, height = 4)