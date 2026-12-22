---
type: moc
path: "@root/wiki/src/Kit/Classical/_MOC.md"
tags: [moc, classical]
---

# Classical MOC

The classical unit (`Kit.Classical`, layer 7, status active) holds estimators for tables of numbers. Estimators take a checked `Table` or a checked `Tensor`. Each setting outside its range is refused by name. Results are Float64. The unit requires `core`, `random`, and `tensor`. Its tiers are Data, Prepare, Linear, Trees, Geometry, and Selection, lowest first.

## Data

- [[src/Kit/Classical/Data/Table|Table]]: the checked table, the `Predictor` type, row picking, the class list, matrix conversion, and the setting checks.

## Prepare

- [[src/Kit/Classical/Prepare/Scaling|Scaling]]: per-column standard or min-max scaling, fitted once and inverted on request.
- [[src/Kit/Classical/Prepare/OneHot|OneHot]]: indicator columns for the values seen when fitting.

## Linear

- [[src/Kit/Classical/Linear/LeastSquares|LeastSquares]]: ordinary and ridge regression, solved by an orthogonal factorisation.
- [[src/Kit/Classical/Linear/Logistic|Logistic]]: two-class logistic regression by damped Newton steps.

## Trees

- [[src/Kit/Classical/Trees/Tree|Tree]]: one tree for regression or classification, split by squared error.
- [[src/Kit/Classical/Trees/Forest|Forest]]: bagged trees with forked streams and averaged answers.
- [[src/Kit/Classical/Trees/Boosting|Boosting]]: gradient boosting with Newton-scaled leaves.

## Geometry

- [[src/Kit/Classical/Geometry/Neighbours|Neighbours]]: nearest-neighbour prediction by Euclidean distance.
- [[src/Kit/Classical/Geometry/Clusters|Clusters]]: k-means with spread-out starts and restarts.
- [[src/Kit/Classical/Geometry/Components|Components]]: principal components from the singular value decomposition.
- [[src/Kit/Classical/Geometry/NaiveBayes|NaiveBayes]]: Gaussian naive Bayes with smoothed variances.

## Selection

- [[src/Kit/Classical/Selection/Folds|Folds]]: plain and stratified fold splits.
- [[src/Kit/Classical/Selection/Search|Search]]: cross-validated scores and a grid search.

## Checked by

- [[test/Kit/ClassicalTest]]

## Referenced by

- [[architecture/LAYERS]]
- [[test/Kit/_MOC]]
