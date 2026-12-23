## Description #############################################################################
#
# Functions to render the table cells in the ODS back end.
#
############################################################################################

# Renderers supported by the ODS back end. Notice that every `_ods__render_cell` method
# must annotate its renderer argument with this exact type so that the dispatch is decided
# solely by the cell type. Otherwise, we would introduce method ambiguities.
const _ODS__RENDERER = Union{Val{:print}, Val{:show}}

# Values that are written to a cell as they are, apart from `Bool` and numbers, which have
# their own methods.
const _ODS__NATIVE_VALUE = Union{
    Missing, ODS.Dates.Date, ODS.Dates.DateTime, ODS.Dates.Time, AbstractString
}

"""
    _ods__render_cell(
        cell::Any,
        context::RenderContext,
        renderer::Union{Val{:print}, Val{:show}}
    ) -> Union{
        Missing,
        Bool,
        Int64,
        Float64,
        Dates.Date,
        Dates.DateTime,
        Dates.Time,
        AbstractString
    }

Render the `cell` in the ODS back end. If the cell type is supported natively by
OpenDocumentSpreadsheets.jl, we return a value that can be stored as such, that is, a value
of type `Missing`, `Bool`, `Int64`, `Float64`, `Dates.Date`, `Dates.DateTime`, `Dates.Time`,
or `AbstractString`. Integers and floating point numbers of any width are converted to
`Int64` and `Float64`, respectively, so that they remain numeric values in the spreadsheet.
Styled strings are converted to `RichTextString` so that the face regions become rich text
runs in the spreadsheet. Otherwise, we convert the cell to a `String` using the `renderer`
and the IO `context`.
"""
function _ods__render_cell(cell::_ODS__NATIVE_VALUE, ::RenderContext, ::_ODS__RENDERER)
    return cell
end

function _ods__render_cell(cell::Bool, ::RenderContext, ::_ODS__RENDERER)
    return cell
end

# Any integer or floating point number must be widened to the types that
# OpenDocumentSpreadsheets.jl supports natively. Otherwise, for example, an `Int32` would be
# written as text, losing the right alignment and becoming unusable in formulas. Notice that
# this is critical on 32-bit platforms, where `Int === Int32`.
function _ods__render_cell(cell::Integer, ::RenderContext, ::_ODS__RENDERER)
    return Int64(cell)
end

function _ods__render_cell(cell::AbstractFloat, ::RenderContext, ::_ODS__RENDERER)
    return Float64(cell)
end

# `nothing` must lead to a blank cell, exactly like `missing`.
function _ods__render_cell(::Nothing, ::RenderContext, ::_ODS__RENDERER)
    return missing
end

function _ods__render_cell(
    cell::MergeCells, context::RenderContext, renderer::_ODS__RENDERER
)
    return _ods__render_cell(cell.data, context, renderer)
end

function _ods__render_cell(cell::Any, context::RenderContext, renderer::_ODS__RENDERER)
    return _ods__cell_to_str(cell, context, renderer)
end

"""
    _ods__cell_to_str(
        cell::Any,
        context::RenderContext,
        renderer::Union{Val{:print}, Val{:show}}
    ) -> String

Convert `cell` to a `String` using `renderer` and the IO `context`. Notice that this
function must not be called directly; use [`_ods__render_cell`](@ref) instead.
"""
function _ods__cell_to_str(cell::Any, context::RenderContext, ::Val{:print})
    return _sprint_with_context(print, context, cell)
end

function _ods__cell_to_str(cell::Any, context::RenderContext, ::Val{:show})
    return _sprint_with_context(show, context, MIME("text/plain"), cell)
end

@static if VERSION >= v"1.11"
    # Styled strings are converted to rich text, where each face region becomes a run with
    # its own font attributes.
    function _ods__render_cell(cell::_StyledString, ::RenderContext, ::_ODS__RENDERER)
        runs                = ODS.RichTextRun[]
        has_font_attributes = false

        for (text, face) in _face_regions(cell)
            isempty(text) && continue

            font_attributes = Pair{Symbol, Any}[]

            if !isnothing(face)
                # Fill attributes are dropped because OpenDocument does not support per-run
                # backgrounds.
                font_attributes, _ = _ods__split_attributes(ods_decoration(face))
            end

            has_font_attributes |= !isempty(font_attributes)

            push!(runs, ODS.RichTextRun(String(text), font_attributes))
        end

        # If no region carries font attributes, the string is effectively plain text.
        # Notice that a rich text string requires at least one run.
        (!has_font_attributes || isempty(runs)) && return String(cell)

        return ODS.RichTextString(runs)
    end
end
