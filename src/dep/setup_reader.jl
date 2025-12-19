function preprocess(ivars, hvars)
    # Flag auxiliary variables
    ivars.type .= "User"
    # hvars.type .= "User"
    # Return updated lists
    return ivars, hvars
end

function postprocess(df::DataFrame, vars::DataFrame)
    
    # Auxiliary
    ids = [:year; :hid; :imputation]
    
    # Adjustments and additional variables
    select!(df, unique([string.(ids); vars.varname]))
    df[!, :imputation] = mod.(df.imputation, 10)
    scf_tenure!(df)

    # Sorting
    sort!(df, ids)

    # Weights PROVISIONAL
    rename!(df, :c_wgt => :weight)

    # Return
    return df
end


# Read EFF
read_scf(datadir::String, identifier_ranges; delim=",", kwargs...) = read_simple_database(
    datadir, identifier_ranges, get_household_id_var; filefinder, postprocess,
    delim, makeunique=true, kwargs...
)