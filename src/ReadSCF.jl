module ReadSCF

    # Settings
    BASE_FOLDER = dirname(@__DIR__)

    # External dependencies
    using CSV, DataFrames
    using DataReader    # https://github.com/TavoJGB/DataReader.jl

    # Internal dependencies
    include(joinpath(BASE_FOLDER, "src", "dep", "utils.jl"))
    include(joinpath(BASE_FOLDER, "src", "dep", "setup_reader.jl"))
        export read_scf

end
