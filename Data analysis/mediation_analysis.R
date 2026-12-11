# Tables 5–6 and Figures 5–6. Run once per focal visual characteristic.
# Load linear_regression_visual in R and place the study's PROCESS 4.3.1
# script (process.R) in the working directory. The mediation package is also required.
source("process.R")

x_name <- "rock"
m_name <- "Spiritual_health"
y_name <- "Mental_health"

# Adjust for the other indicators in the same set. Sky is modeled separately.
low_vars  <- c("homogeneity", "spatial_frequency", "edge_count", "entropy")
high_vars <- c("greenness", "blueness", "sand", "snow_ice", "rock")
stopifnot(x_name %in% c(low_vars, high_vars, "sky"))

other_visual <- character(0)
if (x_name %in% low_vars)  other_visual <- setdiff(low_vars, x_name)
if (x_name %in% high_vars) other_visual <- setdiff(high_vars, x_name)

covars_m <- c(other_visual, "Age", "BIM", "GHQ", "Natureconnection")
covars_y <- c(covars_m, "Mental_health1", "Mental_health2")

# Use the same complete cases in both equations, then standardize.
vars <- c(x_name, m_name, y_name, covars_y)
df_std <- na.omit(as.data.frame(linear_regression_visual)[, vars, drop = FALSE])
df_std[] <- lapply(df_std, function(x) as.numeric(scale(x)))

# PROCESS Model 4: original-sample paths and direct, indirect and total estimates.
# For the indirect association, report BootLLCI and BootULCI from this output.
# cmatrix specifies the M equation first, then the Y equation. T1/T2 enter only Y.
cov_matrix <- c(as.integer(covars_y %in% covars_m), rep(1L, length(covars_y)))
process(
  data = df_std, x = x_name, m = m_name, y = y_name,
  cov = covars_y, cmatrix = cov_matrix, model = 4, total = 1,
  stand = 0, modelbt = 1, boot = 10000, conf = 95, seed = 1234
)

# Unadjusted two-sided bootstrap p value for the indirect association.
model.m <- lm(reformulate(c(x_name, covars_m), response = m_name), data = df_std)
model.y <- lm(reformulate(c(x_name, m_name, covars_y), response = y_name), data = df_std)

set.seed(1234)
med <- mediation::mediate(
  model.m, model.y, treat = x_name, mediator = m_name,
  boot = TRUE, boot.ci.type = "perc", sims = 10000, conf.level = 0.95
)
print(data.frame(indicator = x_name, p_indirect = med$d.avg.p))
