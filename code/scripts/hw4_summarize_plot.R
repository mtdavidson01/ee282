#!/usr/bin/env Rscript

pdf(NULL)

# argument 1 is long or short
args <- commandArgs(trailingOnly = TRUE)

library(ggplot2)
data <- read.delim(file("stdin"), col.names = c("length", "gc"))

# plot histogram of sequence length
ggplot(data = data) +
  geom_histogram(mapping = aes(log10(length)), bins = 10) +
  scale_x_log10()

ggsave(filename = paste0("output/figures/hw4-", args[1],"-length.png"))

# plot histogram of %gc content
ggplot(data = data) +
  geom_histogram(mapping = aes(gc), bins = 30)

ggsave(filename = paste0("output/figures/hw4-", args[1], "-gc.png"))
