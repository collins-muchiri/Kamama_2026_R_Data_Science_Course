# ============================================================
# Module 39 - Experimental design and causal reasoning
# Course: Kamama_2026_R_Data_Science_Course
#
# Run top to bottom. Base R only. Working directory: the
# course project root. Randomness is seeded for reproducibility.
# ============================================================

set.seed(2026)

# ---- 1. Confounding bias, seen and fixed --------------------

n <- 5000
z <- rbinom(n, 1, 0.5)                # confounder: urban residence
x <- rbinom(n, 1, 0.3 + 0.4 * z)      # treatment: receives cash
y <- 0.2 * z + 0.1 * x + rnorm(n)     # outcome; true cash effect = 0.1

coef(lm(y ~ x))["x"]       #> biased upward: inherits the urban advantage
coef(lm(y ~ x + z))["x"]   #> close to the true 0.1

# Repeat with different seeds to see the bias is systematic,
# not a lucky draw:
for (s in 1:5) {
  set.seed(s)
  zz <- rbinom(n, 1, 0.5)
  xx <- rbinom(n, 1, 0.3 + 0.4 * zz)
  yy <- 0.2 * zz + 0.1 * xx + rnorm(n)
  cat("seed", s,
      "| naive:", round(coef(lm(yy ~ xx))["xx"], 3),
      "| adjusted:", round(coef(lm(yy ~ xx + zz))["xx"], 3), "\n")
}

# ---- 2. Randomization balances confounders ------------------

set.seed(2026)
n <- 400
urban <- rbinom(n, 1, 0.5)
y0 <- 0.3 * urban + rnorm(n, 10, 2)   # potential outcome, no treatment
treat <- sample(c(0, 1), n, replace = TRUE)
y <- y0 + 0.5 * treat                 # true effect = 0.5

tapply(urban, treat, mean)            #> balance: shares close to 0.5
tapply(urban, treat, function(v) sum(v == 1))

t.test(y[treat == 1], y[treat == 0])
#> difference ~0.5 without ever using `urban`

# ---- 3. A/B test analysis -----------------------------------

successes <- c(120, 150)
trials <- c(1000, 1000)
pt <- prop.test(successes, trials)
pt
pt$estimate                            #> 0.12 and 0.15
diff(pt$estimate)                      #> 3 percentage points
pt$conf.int                            #> CI for the difference

# ---- 4. Power intuition by simulation -----------------------

power_sim <- function(n, p1 = 0.12, p2 = 0.15, sims = 1000) {
  hits <- replicate(sims, {
    a <- rbinom(1, n, p1)
    b <- rbinom(1, n, p2)
    suppressWarnings(prop.test(c(a, b), c(n, n))$p.value < 0.05)
  })
  mean(hits)
}
power_sim(300)    #> often below 0.5: underpowered
power_sim(1000)   #> moderate
power_sim(3000)   #> usually > 0.8
suppressWarnings(prop.test(c(36, 45), c(300, 300)))
#> small samples occasionally "detect" noise: peeking risk

# ---- 5. Simpson's paradox (published kidney-stone data) -----

simpson <- data.frame(
  hospital = rep(c("A", "B"), each = 2),
  severity = rep(c("small", "large"), times = 2),
  treated  = c(87, 263, 270, 80),
  success  = c(81, 192, 234, 55)
)
simpson$rate <- simpson$success / simpson$treated
simpson
#> A: small 93.1%, large 73.0%   B: small 86.7%, large 68.8%

by_hosp <- aggregate(cbind(treated, success) ~ hospital, data = simpson, sum)
by_hosp$rate <- by_hosp$success / by_hosp$treated
by_hosp
#> A 78.0% vs B 82.6%: aggregate reverses the stratum verdict

# Done. Tick Module 39 in PROGRESS.md and take the knowledge check.
