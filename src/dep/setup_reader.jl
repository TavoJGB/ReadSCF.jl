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
    select!(df, unique([string.(ids); vars.varname]))   # Keep only selected variables
    df[!, :imputation] = mod.(df.imputation, 10)        # Fix imputation coding
    scf_tenure!(df)                                     # Tenure variable
    df[!,:age] = map(x -> something(tryparse(Int, string(x)), missing), df.age)  # Age as integer
    # - Remove Missing type from columns that no longer have missing values
    for col in names(df)
        if !any(ismissing, df[!, col])
            df[!, col] = disallowmissing(df[!, col])
        end
    end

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