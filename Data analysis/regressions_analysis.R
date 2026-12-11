# Input: low_level_regression, one row per participant.
library(car)

# Standardize variables for the main regressions (Tables 3 and 4).
vars <- c(
  "homogeneity", "spatial_frequency", "edge_count", "entropy",
  "greenness", "blueness", "snow_ice", "rock", "sand", "sky",
  "Age", "BIM", "GHQ", "Natureconnection",
  "Mental_health1", "Mental_health2", "Mental_health", "Spiritual_health"
)

linear_regression_std <- low_level_regression
linear_regression_std[vars] <- lapply(linear_regression_std[vars], function(x) {
  as.numeric(scale(x))
})

# Table 3. Post-exposure mental health, adjusted for T1 and T2

# Low-level visual characteristics
model3_std <- lm(
  Mental_health ~ homogeneity + spatial_frequency + edge_count + entropy +
    Age + BIM + GHQ + Natureconnection + Mental_health1 + Mental_health2,
  data = linear_regression_std
)
print(summary(model3_std))
print(confint(model3_std))
print(vif(model3_std))

# High-level visual characteristics
model4_std <- lm(
  Mental_health ~ greenness + blueness + snow_ice + rock + sand +
    Age + BIM + GHQ + Natureconnection + Mental_health1 + Mental_health2,
  data = linear_regression_std
)
print(summary(model4_std))
print(confint(model4_std))
print(vif(model4_std))

# Sky
model6_std <- lm(
  Mental_health ~ sky + Age + BIM + GHQ + Natureconnection +
    Mental_health1 + Mental_health2,
  data = linear_regression_std
)
print(summary(model6_std))
print(confint(model6_std))
print(vif(model6_std))

# Table 4. Post-exposure awe-related spiritual health

# Low-level visual characteristics
model7_std <- lm(
  Spiritual_health ~ homogeneity + spatial_frequency + edge_count + entropy +
    Age + BIM + GHQ + Natureconnection,
  data = linear_regression_std
)
print(summary(model7_std))
print(confint(model7_std))
print(vif(model7_std))

# High-level visual characteristics
model8_std <- lm(
  Spiritual_health ~ greenness + blueness + snow_ice + rock + sand +
    Age + BIM + GHQ + Natureconnection,
  data = linear_regression_std
)
print(summary(model8_std))
print(confint(model8_std))
print(vif(model8_std))

# Sky
model9_std <- lm(
  Spiritual_health ~ sky + Age + BIM + GHQ + Natureconnection,
  data = linear_regression_std
)
print(summary(model9_std))
print(confint(model9_std))
print(vif(model9_std))

# Supplementary slope comparisons use the original score scales.
# Groups 1–4: glacier, desert, mountain, deep ocean. Groups 5–6: urban park, urban street.
dat <- as.data.frame(low_level_regression)
dat$Group <- factor(dat$Group, levels = 1:6)
dat$wild <- as.integer(dat$Group %in% c("1", "2", "3", "4"))
dat_wild <- droplevels(subset(dat, wild == 1))

# Slope variation among the four wild conditions
model_wild_common <- lm(
  Mental_health ~ Group + Spiritual_health +
    Age + BIM + GHQ + Natureconnection + Mental_health1 + Mental_health2,
  data = dat_wild
)
model_wild_separate <- lm(
  Mental_health ~ Group * Spiritual_health +
    Age + BIM + GHQ + Natureconnection + Mental_health1 + Mental_health2,
  data = dat_wild
)
print(anova(model_wild_common, model_wild_separate))

# Slope difference between wild and urban conditions (wild minus urban)
model_type <- lm(
  Mental_health ~ Group + Spiritual_health + Spiritual_health:wild +
    Age + BIM + GHQ + Natureconnection + Mental_health1 + Mental_health2,
  data = dat
)
term <- "Spiritual_health:wild"
print(cbind(
  slope_difference = coef(model_type)[term],
  confint(model_type, term, level = 0.95),
  p_value = coef(summary(model_type))[term, "Pr(>|t|)"]
))
