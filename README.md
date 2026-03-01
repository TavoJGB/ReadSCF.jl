# ReadSCF.jl

A Julia package for loading and harmonizing data from the [U.S. Survey of Consumer Finances (SCF)](https://www.federalreserve.gov/econres/scfindex.htm), built on top of [DataReader.jl](https://github.com/TavoJGB/DataReader.jl).


## Overview

The SCF is a triennial cross-sectional survey of U.S. families conducted by the Federal Reserve Board. Each survey wave is distributed across **multiple CSV files** (a summary extract file and a full public dataset) and includes **five imputations** per household.

ReadSCF wraps DataReader's `read_database` to:

1. Automatically locate and merge the relevant CSV data files for each survey wave.
2. Harmonize variable names that change across waves (e.g., the household ID variable is `x1` in 1989 but `y1` from 1992 onwards).
3. Stack multiple waves into a single, analysis-ready `DataFrame`.


## Installation

```julia
using Pkg
Pkg.add(url="https://github.com/TavoJGB/ReadSCF.jl")
```


## Quick start

```julia
using ReadSCF

# Define which waves to load (triennial from 1989 to 2022)
identifier_ranges = (:year => 1989:3:2022,)

# Path to the directory that contains the SCF CSV files
datadir = "/path/to/scf/data"

# Read and harmonize all selected waves
scf = read_scf(
    datadir, identifier_ranges;
    varlists_dir = "var_lists",
    varlist_filename = "example_vars.csv"
)
```

This returns a single `DataFrame` with all waves stacked, variables harmonized, and imputations correctly coded (1–5).


## Data preparation

The SCF is originally distributed as Stata `.dta` files. Before using this package, convert them to CSV. A helper Stata script is included:

- [convert_dta_to_csv.do](convert_dta_to_csv.do) — run it from the directory containing the `.dta` files to batch-convert all of them to `.csv`.

After conversion, the data directory should contain files like:

| File pattern | Description |
|---|---|
| `p89i4.csv`, `p92i6.csv`, `p95i6.csv`, … | Summary extract files (one per wave) |
| `rscfp1989.csv`, `rscfp1992.csv`, … | Full public dataset files (one per wave) |

For each wave, ReadSCF merges the summary extract with the full public dataset on the household ID variable.


## How `read_scf` works

`read_scf` is a thin wrapper around `DataReader.read_database` in **iterative mode**. It passes key customization hooks:

```julia
read_scf(datadir, identifier_ranges; kwargs...) = read_database(
    datadir, identifier_ranges, get_household_id_var;
    filefinder, postprocess, delim=",", makeunique=true,
    variable_mapper=get_time_filtered_variables, kwargs...
)
```

### Step-by-step flow

1. **Variable list (CSV) loaded** — DataReader reads the CSV file specified by `varlist_filename` (default: `example_vars.csv`) from the `varlists_dir` directory. This CSV tells DataReader which raw variables to extract and what to rename them to (see [Variable list CSV files](#variable-list-csv-files) below).

2. **Identifier expansion** — The `identifier_ranges` tuple is expanded into all combinations. For `(:year => 1989:3:2022,)`, this produces `(year=1989,)`, `(year=1992,)`, …, `(year=2022,)`.

3. **For each wave/year:**
   - **`get_household_id_var`** returns the household ID column name for that year (`"x1"` for 1989, `"y1"` otherwise). This is the key used to merge files within the same wave.
   - **`filefinder`** resolves the two CSV file paths for that year (e.g., for 1995: `p95i6.csv` and `rscfp1995.csv`).
   - DataReader reads both CSVs, selects only the columns listed in the variable list (filtered by year via `get_time_filtered_variables`), and merges them on the household ID.
   - A `year` column is added automatically.

4. **All waves are stacked** (row-bound) into a single `DataFrame`.

5. **`postprocess`** is applied to clean the result:
   - Keeps only the selected variables.
   - Fixes imputation coding to 1–5 (using `mod(., 10)`).
   - Computes a categorical `h_tenure` variable from `pr_tenure`.
   - Converts `age` to integer.
   - Removes unnecessary `Missing` types from columns.
   - Renames `c_wgt` to `weight`.
   - Sorts by `year`, `hid`, and `imputation`.


## Variable list CSV files

The variable list CSV is the central configuration file. It tells DataReader **which variables to extract** from the raw data and **how to rename them** in the output. ReadSCF ships with an example at [var_lists/example_vars.csv](var_lists/example_vars.csv).

### Format

| Column | Description |
|---|---|
| `varname` | Output (harmonized) variable name in the final `DataFrame` |
| `varkey` | Raw variable name as it appears in the source CSV files |
| `firsttime` | First survey year in which this variable exists |
| `lasttime` | Last survey year in which this variable exists |

Lines starting with `#` are treated as comments.

### Example

```csv
varname,varkey,firsttime,lasttime

# Household characteristics
hid,xx1,1989,1989
hid,yy1,1990,2099
imputation,x1,1989,1989
imputation,y1,1990,2099
age,x8022,1989,2099
c_wgt,wgt,1989,2099
h_size,x101,1989,2099

# Monetary
income,income,1989,2099
wealth,networth,1989,2099

# Homeownership
pr_tenure,x701,1989,2099
```

**Key points:**

- A harmonized variable whose raw name **changes across years** appears in multiple rows. For instance, the household ID (`hid`) is called `xx1` in 1989 and `yy1` from 1990 onwards — each mapping gets its own row with the appropriate `firsttime`/`lasttime` range.
- The `firsttime`/`lasttime` range controls which years include a given variable. Setting `lasttime` to `2099` effectively means "all future waves."
- To add a new variable, simply add a row with the harmonized name, its raw name in the source data, and the applicable year range.

### Why CSV?

Using a CSV file to specify variables (instead of hardcoding them) makes ReadSCF **flexible and user-driven**:

- **No code changes needed** — users select different sets of variables by editing or swapping CSV files.
- **Multiple configurations** — different analyses can use different variable lists by passing a different `varlist_filename`.
- **Transparent mapping** — the CSV clearly documents which raw columns map to which output names, and for which survey years.


## Output

The resulting `DataFrame` contains one row per household × imputation × year, with columns:

| Column | Description |
|---|---|
| `year` | Survey wave year |
| `hid` | Household identifier |
| `imputation` | Imputation number (1–5) |
| `weight` | Survey weight (renamed from `c_wgt`) |
| `h_tenure` | Categorical tenure (`:owner`, `:renter`, `:other`, `:partial_owner`, `:notenure`, or `missing`) |
| … | Any other variables listed in the variable list CSV |


## Dependencies

- [DataReader.jl](https://github.com/TavoJGB/DataReader.jl) — core database reading and harmonization engine
- [CSV.jl](https://github.com/JuliaData/CSV.jl) — CSV file I/O
- [DataFrames.jl](https://github.com/JuliaData/DataFrames.jl) — tabular data structures


## License

See [LICENSE](LICENSE).
