### plot-recipes.jl
#
# Copyright (C) 2017 Mosè Giordano.
#
# Maintainer: Mosè Giordano <mose AT gnu DOT org>
# Keywords: uncertainty, error propagation, physics, plots
#
# This file is a part of Measurements.jl.
#
# License is MIT "Expat".
#
### Commentary:
#
# This file defines the recipes to plot Measurements vectors with Plots.jl package in 2D.
#
### Code:
module MeasurementsRecipesBaseExt

using Measurements: Measurement, value, uncertainty
using RecipesBase

const unrecognised_uncertainty_plot_message = """
Unrecognized value for `uncertainty_plot` keyword.
Expecting either of `:bar` (default), `:ribbon`, or `:none`.
"""

# Include arrays of concrete measurements interspersed with missing data, but
# not arrays of Missing alone (which need no measurement recipe).
const MeasurementArray = Union{
    AbstractArray{<:Measurement},
    AbstractArray{Union{Missing, Measurement{T}}} where {T<:AbstractFloat}
}

plot_uncertainty(y) = uncertainty.(y)
function plot_uncertainty(y::AbstractArray{Union{Missing, Measurement{T}}}) where {T<:AbstractFloat}
    # Keep the gaps aligned with the plotted values, including for ribbons.
    map(v -> ismissing(v) ? T(NaN) : uncertainty(v), y)
end

@recipe function f(y::MeasurementArray; uncertainty_plot = :bar)
    if uncertainty_plot === :ribbon
        ribbon := plot_uncertainty(y)
    elseif uncertainty_plot === :bar
        yerror := plot_uncertainty(y)
    elseif uncertainty_plot === :none
        nothing
    else
        error(unrecognised_uncertainty_plot_message)
    end
    value.(y)
end

@recipe function f(func::Function, x::AbstractArray{<:Measurement})
    y = func.(x)
    xerror := uncertainty.(x)
    yerror := uncertainty.(y)
    value.(x), value.(y)
end

@recipe function f(x::MeasurementArray, y::MeasurementArray)
    xerror := plot_uncertainty(x)
    yerror := plot_uncertainty(y)
    value.(x), value.(y)
end

@recipe function f(x::MeasurementArray, y::AbstractArray)
    xerror := plot_uncertainty(x)
    value.(x), y
end

@recipe function f(x::AbstractArray, y::MeasurementArray; uncertainty_plot = :bar)
    if uncertainty_plot === :ribbon
        ribbon := plot_uncertainty(y)
    elseif uncertainty_plot === :bar
        yerror := plot_uncertainty(y)
    elseif uncertainty_plot === :none
        nothing
    else
        error(unrecognised_uncertainty_plot_message)
    end
    x, value.(y)
end

end
