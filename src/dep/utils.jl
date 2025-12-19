get_household_id_var(; year::Int, kwargs...) =  year == 1989 ? "x1" : "y1"

filefinder(dir::String; year::Int, kwargs...) = [
    joinpath(dir, "p" * string(year)[3:4] * (year == 1992 ? "i4.csv" : "i6.csv"));
    joinpath(dir, "rscfp$(year).csv")
]


function scf_tenure!(scf::DataFrame)
    scf.h_tenure = map(scf.pr_tenure) do val
        if val == 1
            return :owner
        elseif val == 2
            return :renter
        elseif val ∈ [3;4;5;6]
            return :other
        elseif val == 8
            return :partial_owner
        elseif val == -7
            return :notenure
        else
            return missing
        end
    end
    return nothing
end