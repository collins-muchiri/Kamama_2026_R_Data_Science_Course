# ============================================================
# Module 40 - Bayesian inference primer (optional)
# Course: Kamama_2026_R_Data_Science_Course
#
# Run top to bottom. Base R only. Working directory: the
# course project root. All quantities are closed-form.
# ============================================================

# ---- 1. Beta-Binomial conjugate update ----------------------

prior_a <- 2; prior_b <- 2
x <- 7; n <- 10

post_a <- prior_a + x
post_b <- prior_b + n - x
c(post_a, post_b)                      #> 9 5

qbeta(c(0.025, 0.5, 0.975), post_a, post_b)
#> 95% credible interval + median of the posterior

pbeta(0.5, post_a, post_b, lower.tail = FALSE)
#> posterior probability that the rate exceeds one half

# ---- 2. Prior, likelihood, posterior - the picture ----------

curve(dbeta(x, 2, 2), 0, 1, col = "grey60", lwd = 2, ylab = "density",
      main = "Prior Beta(2,2) (grey) vs posterior Beta(9,5) (black)")
curve(dbeta(x, 9, 5), 0, 1, add = TRUE, lwd = 2)

# ---- 3. Credible vs frequentist interval, same data ---------

qbeta(c(0.025, 0.975), 9, 5)           #> credible interval
prop.test(7, 10)$conf.int              #> frequentist CI
#> close here: weak prior, moderate data

# ---- 4. Prior sensitivity -----------------------------------

grid <- seq(0.001, 0.999, by = 0.001)
post_uniform <- dbeta(grid, 1 + 7, 1 + 3)   # Beta(1,1) prior
post_mild    <- dbeta(grid, 2 + 7, 2 + 3)   # Beta(2,2) prior
post_strong  <- dbeta(grid, 20 + 7, 20 + 3) # Beta(20,20) prior

matplot(grid, cbind(post_uniform, post_mild, post_strong), type = "l",
        lty = 1, lwd = c(1, 1, 2), col = c("black", "grey40", "grey70"),
        xlab = "p", ylab = "posterior density",
        main = "Same data (7/10), three priors")
legend("topleft", c("Beta(1,1)", "Beta(2,2)", "Beta(20,20)"),
       lty = 1, col = c("black", "grey40", "grey70"))

# ---- 5. The prior fades with more data ----------------------

# Same priors, but 350 successes in 500 trials:
post_uniform_big <- dbeta(grid, 1 + 350, 1 + 150)
post_strong_big  <- dbeta(grid, 20 + 350, 20 + 150)

# Peak locations nearly identical now:
grid[which.max(post_uniform_big)]
grid[which.max(post_strong_big)]

matplot(grid, cbind(post_uniform_big, post_strong_big), type = "l", lty = 1,
        lwd = c(1, 2), col = c("black", "grey60"), xlab = "p",
        ylab = "posterior density", main = "n = 500: priors converge")

# ---- 6. Normal-Normal conjugate model -----------------------

mu0 <- 70; tau2 <- 100       # prior mean 70, prior variance 100
sigma2 <- 25                 # known observation variance (sd 5)
n <- 10; ybar <- 72

post_prec <- 1/tau2 + n/sigma2
post_mean <- (mu0/tau2 + n * ybar/sigma2) / post_prec
post_sd   <- sqrt(1/post_prec)
c(post_mean, post_sd)
#> posterior mean between 70 and 72, pulled toward the data

# As n grows the data dominate:
for (k in c(10, 100, 1000)) {
  prec <- 1/tau2 + k/sigma2
  m <- (mu0/tau2 + k * ybar/sigma2) / prec
  cat("n =", k, "-> posterior mean:", round(m, 3), "\n")
}

# ---- 7. Grid posterior: the general recipe ------------------
# (How Bayes works when there is no conjugate shortcut.)

grid <- seq(0.001, 0.999, by = 0.001)
prior <- dbeta(grid, 2, 2)
lik   <- dbinom(7, 10, grid)               # likelihood of the data
post  <- prior * lik
post  <- post / sum(post)                  # normalize

# Posterior median + 95% interval from the grid:
cum <- cumsum(post)
median_p <- grid[which(cum >= 0.5)[1]]
lo_p     <- grid[which(cum >= 0.025)[1]]
hi_p     <- grid[which(cum >= 0.975)[1]]
c(lo_p, median_p, hi_p)
#> matches the conjugate qbeta answer, to grid resolution

# Done. Tick Module 40 in PROGRESS.md (optional module).
