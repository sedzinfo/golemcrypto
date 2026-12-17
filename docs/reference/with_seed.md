# Run code with a fixed random seed

Runs code with a fixed random seed and puts the random state of the R
session back afterwards, so the code does not change the random numbers
of the user.

## Usage

``` r
with_seed(seed, code)
```

## Arguments

- seed:

  integer for [`set.seed()`](https://rdrr.io/r/base/Random.html)

- code:

  the code to run

## Value

the value of `code`

## Details

The random numbers repeat from one run to the next.

## Examples

``` r
golemcrypto:::with_seed(seed = 1, code = runif(2))
#> [1] 0.2655087 0.3721239
```
