# `Kit.Classical`

**Layer 7 — Model infrastructure** · `Requires: core, random, tensor`

> Estimators for tables of numbers: linear and logistic models, trees, forests, boosting, neighbours, clusters, components, naive Bayes, scaling, encoding, folds, and grid search.

## Formulation

Ridge regression on centred columns minimises

$$
\min_{w} \; \lVert X_c w - y_c \rVert_2^2 + \lambda \lVert w \rVert_2^2
$$

The intercept is the target mean less the column means times $w$, and it is not penalised. The unit solves the problem by an orthogonal factorisation of the stacked matrix $\begin{pmatrix} X_c \\ \sqrt{\lambda}\, I \end{pmatrix}$, never by the normal equations.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Data` | `Table` | Checked table of features and targets, row picking, class lists, matrix helpers, setting checks |
| `Prepare` | `Scaling`, `OneHot` | Standard and min-max scaling, indicator columns for seen values |
| `Linear` | `LeastSquares`, `Logistic` | Ordinary and ridge regression, two-class logistic regression by Newton steps |
| `Trees` | `Tree`, `Forest`, `Boosting` | Regression and classification trees, bagged forests, Newton-scaled gradient boosting |
| `Geometry` | `Neighbours`, `Clusters`, `Components`, `NaiveBayes` | Nearest neighbours, k-means, principal components, Gaussian naive Bayes |
| `Selection` | `Folds`, `Search` | Plain and stratified folds, cross-validated scores, grid search |
