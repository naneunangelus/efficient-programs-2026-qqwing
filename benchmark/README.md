# How to run the benchmark

First download the datasets. You can do this automatically using the `download-datasets.sh` script. Make sure that you are in the `benchmark` folder!

*TODO:*
- create a benchmark script that runs a benchmark for each seperate file
- for `gen_puzzles` it might also be interesting to use `--count-solutions`, though that may take long
- decide, if `test.csv` or `train.csv` should be used. The latter is far bigger (~1G) than the former (~10MB). For now `test.csv` was chosen, the file can be changed later one without problem.

# Datasets

The datasets are very similar to the ones used in ![https://github.com/t-dillon/tdoku/tree/master/benchmarks](https://github.com/t-dillon/tdoku/tree/master/benchmarks). They are downloaded from hugging face ![https://huggingface.co/datasets/sapientinc/sudoku-extreme](https://huggingface.co/datasets/sapientinc/sudoku-extreme), containing most of the tdoku files. `gen_puzzles` is added for non-single solution problems.

All files except `gen_puzzles` follow the form `problem,solution`. `gen_puzzles` instead has just the problems, because there may be 0, 1, or 2+ solutions to a problem.
