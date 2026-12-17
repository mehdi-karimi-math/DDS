# Hyperbolic Programming Library
This repository provides a library of hyperbolic programming problems, a class of convex optimization problems involving constraints defined by hyperbolicity cones.
Many interesting hyperbolic polynomials are efficiently representable as straight-line programs. To learn more about our recent advances in hyperbolic programming, including the new straight-line program (SLP) framework, the release of DDS 3.0, and the development of this benchmarking library, please refer to our manuscript:

[Efficient Interior-Point Methods for Hyperbolic Programming via Straight-Line Programs](https://arxiv.org/abs/2602.23260)

## Reproducing the numerical results in the paper

### 1. Download and install DDS 3.0

Download the official DDS 3.0 release from:

https://github.com/mehdi-karimi-math/DDS/releases

A fixed version of DDS 3.0 has been released on GitHub to ensure
the reproducibility of the numerical results reported in the paper.
The `Hyperbolic Programming` folder, containing the benchmark
instances and numerical experiment scripts, is included in this
release. Therefore, no separate download of this folder is required.

To install DDS, run the following MATLAB file from the main DDS folder:

```matlab
DDS_startup
```

### 2. Run the numerical experiments

Navigate to the `Hyperbolic Programming` folder and run:

```matlab
Create_Tables_Paper
```

The script provides an interactive menu that allows users to:

- Reproduce all tables and figures in the paper.
- Reproduce an entire selected table.
- Reproduce individual or multiple experiments within a selected table.
- Reproduce Figure 2 independently.

The experiment numbers correspond to those specified in the tables
of the paper. Enter `0` to reproduce all experiments within a selected
table, a single experiment number to reproduce an individual experiment,
or a vector of experiment numbers (e.g., `[1 3 5]`) to reproduce
multiple experiments.

**Important notes:**

- Each experiment in Tables 2 and 3 consists of 10 problem instances.
  The reported results are the mean and standard deviation over these
  instances. Selecting an experiment automatically runs all 10 instances.
- Each experiment in Table 6 consists of two optimization problems:
  one with an optimal solution and one that is unbounded.
- Some of the larger benchmark instances may require up to approximately
  4000 seconds to complete.

### 3. Output files

The numerical results are displayed as MATLAB tables in the command
window and saved in the `Results` subfolder in three formats:

- `.txt`: LaTeX-formatted table entries.
- `.csv`: Numerical results with descriptive column headers.
- `.mat`: MATLAB tables for further analysis.

The output filenames identify the selected table and experiments.
For example:

- `Table-3.csv`: Complete results for Table 3.
- `Table-3-Row-5.csv`: Results for experiment 5 of Table 3.
- `Table-3-Rows-1-3-5.csv`: Results for experiments 1, 3, and 5 of Table 3.

The experiment numbers are also included in the MATLAB and CSV tables
to facilitate direct comparison with the results reported in the paper.

The two figures generated for Figure 2 are saved in the
`Hyperbolic Programming` folder.

### 4. Reproducing Table 2 (DDS vs. Frank–Wolfe)

Table 2 compares DDS 3.0 with the Frank–Wolfe (FW) implementation
available at:

https://github.com/bflourenco/dfw_projection

The numerical experiment script automatically downloads and configures
the FW solver when required, provided that an internet connection
is available.

Alternatively, users may manually download the FW repository and place
its `solver` folder directly inside the `Hyperbolic Programming` folder.
The script will detect and use the existing installation.

The FW solver remains an external package distributed under its
original license.

### 5. Results obtained using DDS 2.2

Tables 1 and 7 also include numerical results obtained using DDS 2.2.
These results were generated separately using the earlier version
of DDS. The current numerical experiment scripts reproduce the
DDS 3.0 results, but not the DDS 2.2 results.

### 6. Reproducibility

The benchmark instances included in the release are the instances
used to generate the numerical results reported in the paper.
Running times and, to a lesser extent, iteration counts may vary
depending on the hardware, operating system, and MATLAB version.
  
  
## Benchmark Details

The library is organized into folders, each corresponding to a different construction method for hyperbolicity cones and combined with other classes of convex optimization 
problems. The folders are
   - **Entropy-ESP**: These are problems of minimizing the vector entropy of a vector subject to a hyperbolic constraint and some linear constraints.
   - **Projection-Hyper Cone**: These are problems of projecting a vector on a given hyperbolicity cone. The hyperbolic polynomials are:
     * Elementary symmetric polynomials
     * Vamos-like hyperbolic polynomials
   - **Composite Hyperbolic**: The hyperbolic polynomails in these problems are created by composing two hyperbolic polynomials.
   - **QRE-Hyper cone**: These problems are minimizing the quantum relative entropy of two matrix pencils subject to a hyperbolic constraint and some linear constraints.
   - **HB_Unbounded**: These problems involve two hyperbolicity cones and can be unbounded or have an optimal solution.  
