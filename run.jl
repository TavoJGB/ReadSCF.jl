using ReadSCF

# Preliminaries
identifier_ranges = (:year => 1989:3:2022,)
datadir = joinpath(pwd(), "..", "..", "IWD_GFC", "HousingEmpirics", "data", "scf")

# Read SCF data
scf_hh = read_scf(
    datadir, identifier_ranges;
    varlists_dir="var_lists", varlist_filename="example_vars.csv"
)