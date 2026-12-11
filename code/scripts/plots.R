#!/usr/bin/env Rscript

library(dplyr)
library(ggplot2)
library(stringr)

plot_heatmap <- function(strain, input_tsv, output_png, mutNum) {

# make correct isolate name vector
isolates <- paste0("RM", 1:mutNum)
    
# load tsv
tsv <- read.delim(input_tsv)

# make empty size column if it doesn't exist already
if (!"size" %in% names(tsv)) {
 tsv$size <- NA
}
  
# define categories of mutations
mutation_categories <- c("nonsense",
                         "frameshift",
                         "insertion",
                         "deletion",
                         "nonsynonymous",
                         "intergenic",
                         "synonymous",
                         "other")

# take unclean mutation category data split across columns,
# add to single clean column
tsv <- tsv %>%
  mutate(
    mutation_category_clean = case_when(
      str_detect(mutation_category, "nonsense|stop") ~ "nonsense",
      str_detect(mutation_category, "frameshift") |
        (type %in% c("INS", "DEL") &
           str_detect(gene_position, "coding") &
           !is.na(size) &
           (as.numeric(size) %% 3 != 0))              ~ "frameshift",
      str_detect(type, "INS")                        ~ "insertion",
      str_detect(type, "DEL")                        ~ "deletion",
      str_detect(mutation_category, "nonsyn")        ~ "nonsynonymous",
      str_detect(mutation_category, "intergenic")    ~ "intergenic",
      str_detect(mutation_category, "synonymous")    ~ "synonymous",
      .default = "other"),
    isolate = str_remove(title, paste0("-", strain)),
    isolate = str_remove(isolate, paste0(strain, "-")))

tsv$mutation_category_clean <- factor(tsv$mutation_category_clean,
                                       levels = mutation_categories)

tsv$isolate <- factor(tsv$isolate,
                       levels = isolates)

pergene <- tsv %>%
  slice_min(order_by = as.integer(mutation_category_clean),
            n = 1,
            with_ties = FALSE,
            by = c(isolate, gene_name, gene_product)) %>%
  select(isolate, gene_name, gene_product, mutation_cat = mutation_category_clean)

genes <- tsv %>%
  group_by(gene_name) %>%
  summarize(gene_product = first(gene_product)) %>%
  arrange(gene_name) %>%
  mutate(gene_product_wrapped = str_wrap(gene_product, width = 35,
                                         whitespace_only = FALSE))


gene_grid <- cross_join(tibble(isolate = factor(isolates, levels = isolates)),
                        tibble(gene_name = unique(pergene$gene_name)))

data <- gene_grid %>%
  left_join(pergene, by = c("isolate", "gene_name")) %>%
  group_by(gene_name) %>%
  mutate(gene_product = first(gene_product, na_rm = TRUE)) %>%
  ungroup() %>%
  mutate(gene_product = factor(gene_product),
         gene_name = factor(gene_name),
         gene_num = as.numeric(gene_name))

# make plot
p <- ggplot(data, aes(x = isolate, y = gene_num, fill = mutation_cat)) +
  geom_tile(linewidth = 0.2, color = "black") +
  scale_fill_discrete(na.value = "white") +
  scale_y_continuous(breaks = seq_along(genes$gene_name),
                     labels = genes$gene_name,
                     sec.axis = dup_axis(
                       labels = genes$gene_product_wrapped,
                       name = "Gene Product"
                     )) +
  labs(x = "Isolate",
       y = "Gene Name",
       fill = "Mutation Category") +
  theme_minimal() +
  theme(
    axis.title.y.left = element_text(angle = 0,
                                     face = "bold",
                                     margin = margin(r = -25)),
    axis.title.y.right = element_text(angle = 0,
                                      face = "bold",
                                      margin = margin(l = -120)),
    axis.text.y.right = element_text(hjust = 0,
                                     margin = margin(r = 50)),
    axis.title.x = element_text(face = "bold"))

height <- max(5, nrow(genes) * 0.25 + 2)

ggsave(filename = output_png,
       plot = p,
       width = 12,
       height = height,
       units = "in",
       bg = "white")

}

plot_heatmap("SM22", "output/tables/SM22-output.tsv", "output/figures/SM22-output.png", 6)
plot_heatmap("SM50", "output/tables/SM50-output.tsv", "output/figures/SM50-output.png", 6)
plot_heatmap("SM71", "output/tables/SM71-output.tsv", "output/figures/SM71-output.png", 5)
