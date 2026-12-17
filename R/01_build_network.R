# =============================================================================
# 01_build_network.R — Costruzione della rete bipartita dalla lista dei legami
# Primo insieme di nodi: istituzioni nonprofit (Source)
# Secondo insieme di nodi: 14 tipi di entità collettive (Target)
# Input : DATA_DIR/edge_overall_filtered.xlsx  (colonne Source, Target)
# Output: DERIVED_DIR/network.rds
# =============================================================================

source("R/00_setup.R")

edges_raw <- read_excel(file.path(DATA_DIR, "edge_overall_filtered.xlsx"))
edges_raw <- as.data.frame(edges_raw[, c("Source", "Target")], stringsAsFactors = FALSE)

# Rimozione dei duplicati: il legame è dicotomico (presenza/assenza)
edges <- unique(edges_raw)

sources <- unique(edges$Source)   # organizzazioni (modo 1)
targets <- unique(edges$Target)   # tipi di entità (modo 2)
vnames  <- c(sources, targets)
n1      <- length(sources)
n       <- length(vnames)

net <- network.initialize(n, directed = FALSE, bipartite = n1,
                          loops = FALSE, multiple = FALSE)
network.vertex.names(net) <- vnames
add.edges(net, tail = match(edges$Source, vnames), head = match(edges$Target, vnames))

# Tipo di entità sui nodi del modo 2 (livelli del b2factor nei modelli .2)
set.vertex.attribute(net, "type_target", targets, v = (n1 + 1):n)

cat(sprintf("Rete: %d organizzazioni, %d tipi di entità, %d legami\n",
            n1, n - n1, network.edgecount(net)))
# Nella tesi: 37.982 organizzazioni, 14 tipi di entità, 108.098 legami

saveRDS(net, file.path(DERIVED_DIR, "network.rds"))
