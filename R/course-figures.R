# Reproducible analytic illustrations: independent unit-variance innovations.
innovation_density <- function(x,kind) {
  if (kind=="gaussian") return(dnorm(x))
  if (kind=="student") {s <- sqrt(3/5);return(dt(x/s,df=5)/s)}
  stop("Unknown innovation density")
}
bivariate_density <- function(grid,B,kinds) {
  points <- as.matrix(expand.grid(grid,grid))
  shocks <- points%*%t(solve(B))
  matrix(innovation_density(shocks[,1],kinds[1])*
           innovation_density(shocks[,2],kinds[2])/abs(det(B)),length(grid))
}
plot_density_pair <- function(B,alternative,kinds) {
  grid <- seq(-7,7,length.out=141)
  densities <- list(bivariate_density(grid,B,kinds),bivariate_density(grid,alternative,kinds))
  levels <- c(.01,.05,.2,.5,.8)*max(densities[[1]],densities[[2]])
  par(mfrow=c(1,2),mar=c(3,3,3,1))
  for(i in 1:2) contour(grid,grid,densities[[i]],levels=levels,drawlabels=FALSE,
                       asp=1,xlab="Innovation 1",ylab="Innovation 2",
                       main=c("(a) B times eta","(b) BQ times eta")[i],lwd=1.5)
}
plot_ica_rotation <- function(Q) {
  grid <- seq(-4,4,length.out=141)
  kinds <- list(c("gaussian","gaussian"),c("gaussian","student"),c("student","student"))
  par(mfrow=c(1,3),mar=c(3,3,3,1))
  for(i in 1:3) {
    a <- bivariate_density(grid,diag(2),kinds[[i]])
    b <- bivariate_density(grid,Q,kinds[[i]])
    levels <- c(.02,.15,.4,.75)*max(a,b)
    contour(grid,grid,a,levels=levels,drawlabels=FALSE,asp=1,lwd=1.5,
            xlab="Component 1",ylab="Component 2",
            main=c("(a) Normal / Normal","(b) Normal / Student","(c) Student / Student")[i])
    contour(grid,grid,b,levels=levels,drawlabels=FALSE,add=TRUE,col="red",lwd=1.5)
  }
}
