* ============================================================================
* Script: convert_dta_to_csv.do
* Purpose: Convert all .dta files in the current directory to .csv format
* Date: December 19, 2025
* ============================================================================

clear all
set maxvar 6000

* Get list of all .dta files in current directory
local dtafiles: dir "." files "*.dta"

* Display number of files found
local nfiles: word count `dtafiles'
display as text "Found `nfiles' .dta files to convert"
display as text "{hline 60}"

* Loop through each .dta file
foreach file of local dtafiles {
    * Extract filename without extension
    local basename = subinstr("`file'", ".dta", "", .)
    
    * Load the .dta file
    display as text "Processing: `file'..."
    use "`file'", clear
    
    * Export as .csv
    export delimited using "`basename'.csv", replace
    
    * Confirm completion
    display as result "  -> Exported to: `basename'.csv"
    display as text ""
}

display as result "{hline 60}"
display as result "Conversion complete! `nfiles' files exported."
