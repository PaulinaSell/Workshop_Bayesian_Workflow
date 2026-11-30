# Posterior prediction
# Script from day 2, using the foxes example
## What if the foxes had more food available to them? How would their weight change?

data(foxes)
head(foxes)

data <- list(
  W = foxes$weight,
  A = foxes$area,
  F = foxes$avgfood,
  G = foxes$groupsize
)

fit <- ulam(
  alist(
    # Likelihood
    W ~ dnorm(mu, sigma),
    mu <- a + b_F * F + b_G * G,
    # Priors
    a ~ dnorm(0, 1),
    b_F ~ dnorm(0, 1),
    b_G ~ dnorm(0, 1),
    sigma ~ dexp(1)
  ),
  data = data,
  chains = 4,
  iter = 1000,
)

weight ~ a + b_H * H

precis(fit)

post_samples <- extract.samples(fit)

# Traceplot
traceplot(
  fit,
  window = c(501, 1000),
  col = c("#45032c", "#6f0344", "#aa166f", "#eca7c9")
)

# Plotting posterior
dens(post_samples$a)

# Create some food values
new_food <- seq(0, 1.5, length = 100)

df_post <- data.frame(post_samples)

sim_post <- function(post, food, n) {
  a <- post$a
  b_F <- post$b_F
  sigma <- post$sigma

  post_index <- sample(1:nrow(post), n)
  out <- vector(length = length(post_index))

  for (i in seq_along(post_index)) {
    j <- post_index[i]
    mu <- a[j] + b_F[j] * food
    new_weight <- rnorm(1, mu, sigma[j])
    out[i] <- new_weight
  }

  out
}

rich_world <- sim_post(df_post, 2, 1000)
poor_world <- sim_post(df_post, 0.5, 1000)

contrast <- rich_world - poor_world
dens(contrast)
mean(contrast > 0)

dens(rich_world)
dens(poor_world, add = TRUE)
