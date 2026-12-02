# Module 40 - Bayesian inference primer (optional deep track)

**Estimated time:** 4 hours  
**Prerequisites:** Module 38 - Inferential statistics  
**Track:** Optional (deep track)  
**Stage:** 5 (Statistical modeling)

## Learning Objectives

By the end of this module you will be able to:

1. Explain the three ingredients of Bayes' rule: prior, likelihood, posterior. [Understand]
2. Update a Beta prior with binomial data to get a Beta posterior (conjugacy), by hand and in R. [Apply]
3. Read a posterior as a full distribution, and summarize it with medians and credible intervals. [Understand]
4. Contrast credible intervals with frequentist confidence intervals, honestly noting what each claims. [Evaluate]
5. Show, by computation, how the prior's influence fades as data accumulate. [Apply]
6. Fit the Normal-Normal conjugate model for a continuous mean. [Apply]

## 1. The Bayesian idea in one paragraph

Frequentist inference (Module 38) asks: how surprising is my data under a fixed hypothesis? Bayesian inference instead treats the unknown quantity (say, a conversion rate) as uncertain, starts from a **prior** distribution describing what you believed before the data, multiplies in the **likelihood** of the observed data, and normalizes to get the **posterior** - your updated belief. Bayes' rule:

**posterior proportional to prior x likelihood**

## 2. The Beta-Binomial model

For a yes/no outcome (a converted visitor, a disrupted school), the rate p is unknown. The **Beta** family is the natural prior for a proportion - it lives on (0, 1) and is flexible:

- Beta(a, b) has mean a/(a+b); Beta(1, 1) is the uniform "know nothing" prior; Beta(2, 2) is a mild "probably near half" prior.

With `x` successes in `n` trials, the posterior is **Beta(a + x, b + n - x)**. Two additions. That is the whole computation:

```r
prior_a <- 2; prior_b <- 2      # mild prior centred at 0.5
x <- 7; n <- 10                 # 7 conversions in 10 visits

post_a <- prior_a + x
post_b <- prior_b + n - x
c(post_a, post_b)               #> 9, 5

qbeta(c(0.5, 0.025, 0.975), post_a, post_b)   #> median + 95% credible interval
```

Plot the journey - prior, likelihood, posterior:

```r
curve(dbeta(x, 2, 2), 0, 1, col = "grey60", lwd = 2, ylab = "density",
      main = "Prior (grey), posterior (black)")
curve(dbeta(x, 9, 5), 0, 1, add = TRUE, lwd = 2)
```

## 3. Reading the posterior

The posterior is a full probability distribution over p. Summaries:

- **Median** `qbeta(0.5, 9, 5)` - the central estimate.
- **95% credible interval** `qbeta(c(0.025, 0.975), 9, 5)` - the range containing the middle 95% of posterior probability.
- **Direct probability statements are allowed:** `pbeta(0.5, 9, 5)` - the posterior probability that p exceeds one half. Frequentist machinery cannot say this about a fixed parameter; the Bayesian posterior can, because the parameter is treated as uncertain.

## 4. Credible vs confidence intervals - an honest comparison

- **Confidence interval (Module 38):** a statement about the *procedure* - 95% of intervals built this way would capture the true value. It does not say "95% probability for this interval".
- **Credible interval:** given model + prior + data, "there is a 95% probability p lies in this range" - a statement about the parameter itself.

With weak priors and moderate data the two intervals often land close numerically. They answer different questions; report which one you computed.

```r
qbeta(c(0.025, 0.975), 9, 5)      # credible interval
prop.test(7, 10)$conf.int          # frequentist CI, same data
```

## 5. Prior sensitivity and the fade of the prior

Where do priors come from? Past programmes, published rates, expert judgment - stated openly. The duty of a Bayesian analyst is to **show the prior's influence**:

```r
grid <- seq(0.001, 0.999, by = 0.001)
lik <- dbinom(7, 10, grid)        # likelihood of the data across p

post_uniform <- dbeta(grid, 1 + 7, 1 + 3)   # Beta(1,1) prior
post_mild    <- dbeta(grid, 2 + 7, 2 + 3)   # Beta(2,2) prior
post_strong  <- dbeta(grid, 20 + 7, 20 + 3) # strong prior centred ~0.5

plot(grid, post_strong, type = "l", col = "grey60", lwd = 2,
     main = "Same data, three priors", ylab = "posterior density")
lines(grid, post_uniform, lwd = 2)
lines(grid, post_mild, lwd = 2)

# The prior fades with more data: same priors, n = 500:
post_uniform_big <- dbeta(grid, 1 + 350, 1 + 150)
post_strong_big  <- dbeta(grid, 20 + 350, 20 + 150)
mean(post_uniform_big)  # density summaries confirm the priors converge
mean(post_strong_big)
```

With 10 observations the strong prior visibly pulls the posterior toward 0.5; with 500 observations the data dominate and the posteriors nearly coincide. Rule of thumb: small data + strong prior = prior-dominated conclusions; say so explicitly.

## 6. Normal-Normal conjugate model (continuous outcomes)

For a mean with known variance, Gaussian prior + Gaussian likelihood gives a Gaussian posterior - the update is precision-weighted averaging:

```r
mu0 <- 70; tau2 <- 100      # prior: mean 70, sd 10 (household water use, say)
sigma2 <- 25                # known observation sd = 5
n <- 10; ybar <- 72         # data: 10 households, mean 72

post_prec <- 1/tau2 + n/sigma2
post_mean  <- (mu0/tau2 + n * ybar/sigma2) / post_prec
post_sd    <- sqrt(1/post_prec)
c(post_mean, post_sd)
#> posterior mean sits between prior 70 and data 72,
#> closer to the data as n grows
```

## 7. When Bayesian thinking earns its keep

- **Small samples:** the prior regularizes wild estimates (Module 38's n = 10 t-test is fragile; a stated prior is a defensible steadying hand).
- **Sequential decisions:** stopping rules are natural - peek at the posterior, not the p-value.
- **Direct questions:** "What is the probability the rate exceeds 50%?" is answerable, not a category error.
- **Cost:** priors must be justified; computational models (MCMC) are beyond this primer - the conjugate models here are closed-form.

## Check yourself (knowledge check)

1. State Bayes' rule in words: what plays the role of prior, likelihood, posterior?
2. Why is Beta(a, b) + binomial data "conjugate", and what is the posterior after 3 successes in 5 trials with prior Beta(2, 2)?
3. What does `pbeta(0.5, 9, 5)` return, and why can a Bayesian state this but a frequentist cannot?
4. Give one situation where credible and confidence intervals coincide closely, and one where they diverge.
5. With n = 10, how would you defend - and stress-test - your choice of prior?
6. In the Normal-Normal model, what happens to the posterior mean as n -> infinity, and why is that desirable?

*(Answers in `solutions/README.md`.)*

## Further reading

- Statistical Rethinking, 2nd ed. (Richard McElreath), ch. 1-4 - the standard modern introduction (lectures free on YouTube).
- Bayes Rules! (Johnson, Ott, Dogucu), free online: https://www.bayesrulesbook.com/ - R-first Bayes course.
- Kruschke, Doing Bayesian Data Analysis, ch. 5 - the binomial model with pictures.

**Next:** Module 23 - Machine learning fundamentals with tidymodels.

## Free YouTube video and hands-on practice

Open the [free Module 40 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-40-bayesian-primer). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
