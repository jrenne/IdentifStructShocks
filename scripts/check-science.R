# Independent numerical checks of identities used in the scientific review.
source("R/companion-packages.R")
use_companion_packages()
source("R/course-figures.R")
near <- function(x,y,tol=1e-8) stopifnot(max(abs(x-y))<tol)
a <- (gamma(3/4)/gamma(1/4))^2
quartic <- function(x) 2*a^.25/gamma(.25)*exp(-a*x^4)
near(integrate(quartic,-Inf,Inf)$value,1)
near(integrate(function(x)x^2*quartic(x),-Inf,Inf)$value,1)
stopifnot(integrate(function(x)x^4*quartic(x),-Inf,Inf)$value<3)
near(integrate(function(x)innovation_density(x,"student"),-Inf,Inf)$value,1)
near(integrate(function(x)x^2*innovation_density(x,"student"),-Inf,Inf)$value,1)
x <- c(-1.3,-.2,.6,1.8); nu <- 7; step <- 1e-4
f <- function(x) -(nu+1)/2*log1p(x^2/(nu-2))
near((f(x+step)-f(x-step))/(2*step),-(nu+1)*x/(nu-2+x^2))
near((f(x+step)-2*f(x)+f(x-step))/step^2,
     -(nu+1)*(nu-2-x^2)/(nu-2+x^2)^2,tol=1e-6)
normal <- pnorm(outer((0:29)/10,(0:9)/100,"+"))
near(normal[1,2],pnorm(.01));near(normal[20,7],.97500210485178)
B <- matrix(c(1,-1,2,1),2)
Q <- matrix(c(cos(.7),sin(.7),-sin(.7),cos(.7)),2)
near(tcrossprod(B),tcrossprod(B%*%Q))
grid <- seq(-3,3,length.out=31)
near(bivariate_density(grid,B,c("gaussian","gaussian")),
     bivariate_density(grid,B%*%Q,c("gaussian","gaussian")))
stopifnot(max(abs(bivariate_density(grid,B,c("student","gaussian"))-
                     bivariate_density(grid,B%*%Q,c("student","gaussian"))))>1e-3)
# The proxy covariance identifies one-standard-deviation scale under Omega=BB'.
m <- 1.7*B[,1];near(m/sqrt(drop(t(m)%*%solve(tcrossprod(B),m))),B[,1])
# FEVM window weights retain early impulse responses when H1 exceeds one.
for(H1 in 1:5) for(H2 in H1:7) {
  explicit <- tabulate(unlist(lapply(H1:H2,seq_len)),nbins=H2)
  near(explicit,H2+1-pmax(H1,1:H2))
}
cat("PASS: normalized densities, scores, normal CDF, Gaussian rotation, proxy scale and FEVM window identities.\n")
