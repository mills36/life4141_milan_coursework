# het_plot.R script
# heterozygosity per fish (vcftools --het on stick.95b, 509,123 SNPs), compared between populations
# Part of LIFE4141 coursework (Milan Khadka, December 2026)

# clear environment
rm(list = ls())

#install.packages("tidyverse")
library(tidyverse)

#the working directory and file path.
setwd("~/Documents/life4141_milan_coursework")
het_path <- "results/heterozygosity/stick.95b.het"

#Reading in the vcftools output
het <- read.table(het_path, header = TRUE)
head(het)

#columns names
names(het) <- c("ind", "O_HOM", "E_HOM", "N_SITES", "F")


#calculating observed and expected heterozygosity
# observed heterozygosity = proportion of genotyped SNPs where the fish is heterozygous
het$Ho <- (het$N_SITES - het$O_HOM) / het$N_SITES
# expected heterozygosity under Hardy-Weinberg
het$He <- (het$N_SITES - het$E_HOM) / het$N_SITES

#adding population from the fish names
het$spp <- NA
het$spp[grep("Cist", het$ind)] <- "cist"
het$spp[grep("Obse", het$ind)] <- "obse"
het$spp[grep("Obsm", het$ind)] <- "obsm"
het$spp[grep("Scad", het$ind)] <- "scad"


#Summary by population
het_summary <- het %>%
  group_by(spp) %>%
  summarise(n = n(),
            mean_Ho = mean(Ho),
            min_Ho = min(Ho),
            max_Ho = max(Ho),
            mean_F = mean(F))
het_summary
write.csv(het_summary, "results/heterozygosity/stick.95b_het_by_population.csv", row.names = FALSE)

#Obse_4_H8 (low-depth Obse fish) compared with the other Obse fish
het %>%
  filter(spp == "obse") %>%
  select(ind, Ho, F) %>%
  arrange(Ho)

#Plot observed heterozygosity by population
pop_colours <- c("cist" = "darkorange", "obse" = "blue", "obsm" = "darkcyan", "scad" = "darkgreen")

g <- ggplot(het, aes(x = spp, y = Ho, fill = spp)) +
  geom_boxplot(outlier.shape = NA, alpha = 0.4) +
  geom_jitter(aes(col = spp), width = 0.15, size = 2) +
  geom_text(data = filter(het, ind == "Obse_4_H8"), aes(label = ind), hjust = -0.2, size = 3) +
  scale_fill_manual(values = pop_colours) +
  scale_colour_manual(values = pop_colours) +
  labs(x = "Population", y = "Observed heterozygosity (proportion of SNPs)") +
  theme_light() +
  theme(legend.position = "none")
g
ggsave("results/heterozygosity/stick.95b_heterozygosity.png", g, width = 6, height = 5)