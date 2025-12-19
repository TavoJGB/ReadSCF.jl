# ReadSCF
Loading the US Survey of Consumer Finances. 



# Installation

The module relies on [DataReader.jl](https://github.com/TavoJGB/DataReader.jl).



# Use

DataReader.jl is no longer prepared to read the original .dta (for computation time reasons). So, some data preparation is needed:
- Converting all .dta files to .csv.
- And changing all variable names to lowercase (the lack of consistency between the full file and the summary file is otherwise a source of errors).

The module includes the file `convert_dta_to_csv.do` which, once placed in a folder with all the .dta files, can be used (from Stata) to make the conversion.