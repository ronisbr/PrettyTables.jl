## Description #############################################################################
#
# ODS Back End: Helpers for building tables.
#
############################################################################################

# Font size used to estimate the cell dimensions when the style does not set one. It is
# the size of the default font of LibreOffice Calc.
const DEFAULT_FONT_SIZE = 10

# Unicode superscript digits for footnote references
const SUPERSCRIPT_DIGITS = ['⁰', '¹', '²', '³', '⁴', '⁵', '⁶', '⁷', '⁸', '⁹']

"""
    _ods__alignment_string(s::Symbol) -> String

Convert the alignment symbol `s` to a string for use in `setAlignment`. The alignment
`:n` (no alignment information) is converted to `"left"`.
"""
_ods__alignment_string(s::Symbol) = _alignment_name(s, "left")

"""
    _ods__to_superscript(n::Int) -> String

Convert the integer `n` to a superscript string using Unicode characters.
"""
function _ods__to_superscript(n::Int)
    return join(SUPERSCRIPT_DIGITS[parse(Int, c) + 1] for c in string(n))
end

"""
    _ods__append_superscript(cell::Any, fn_str::String) -> Union{String, ODS.RichTextString}

Append the footnote superscript `fn_str` to the rendered `cell`. Rich text strings receive
the superscript as an additional unstyled run so the existing runs are preserved, whereas
any other value is converted to a `String` before the concatenation.
"""
_ods__append_superscript(cell::Any, fn_str::String) = string(cell) * fn_str

function _ods__append_superscript(cell::ODS.RichTextString, fn_str::String)
    # Notice that we must build the rich text string from the runs because the
    # concatenation of `RichTextString`s falls back to the one of `AbstractString`, which
    # returns a `String` and drops the runs.
    return ODS.RichTextString([cell.runs; ODS.RichTextRun(fn_str)])
end

"""
    _ods__column_width_for_text(text_length::Number, font_size::Number) -> Number

Estimate the column width needed to display text of `text_length` characters rendered
at `font_size`.
"""
function _ods__column_width_for_text(text_length::Number, font_size::Number)
    # Approximation of the column-width units (characters) for ASCII text in the default
    # font of LibreOffice Calc, Liberation Sans. Its characters (bold included) are, on
    # average, at most 0.55 em wide, and OpenDocumentSpreadsheets.jl converts one
    # character of column width to 0.2152 cm (6.1 pt). Hence, each character needs
    # 0.55 × font_size / 6.1 ≈ font_size / 11 column-width units. We also add a constant
    # padding of 2 for margins.
    return (text_length * font_size) / 11 + 2
end

"""
    _ods__row_height_for_text(line_count::Number, font_size::Number) -> Number

Estimate the row height needed to accommodate `line_count` lines of text rendered at
`font_size`.
"""
function _ods__row_height_for_text(line_count::Number, font_size::Number)
    # Standard row height in points: line_count × (1.2 × font_size), plus a 3-point
    # padding that approximates the default row margins.
    return line_count * (font_size * 1.2) + 3
end

"""
    _ods__text_lines(text::Any) -> Number

Determine the number of lines in `text` by counting newline occurrences. If `text` is not a
string, returns 1.
"""
_ods__text_lines(text::AbstractString) = count('\n', text) + 1
_ods__text_lines(::Any) = 1

# Rich text strings do not support all the string operations used to compute the cell
# dimensions. Hence, we must convert them to `String` first.
_ods__text_lines(text::ODS.RichTextString) = _ods__text_lines(String(text))

"""
    _ods__multilength(text::AbstractString) -> Number

Return the length of the longest line in the multi-line string `text`. If `text` is not a
string, returns 0.
"""
function _ods__multilength(text::AbstractString)
    return maximum(length, split(text, '\n'); init = 0)
end

_ods__multilength(::Any) = 0

# See the note in `_ods__text_lines` about rich text strings.
_ods__multilength(text::ODS.RichTextString) = _ods__multilength(String(text))

"""
    _ods__cell_length_and_height(text::Any, fontsize::Number) -> Tuple{Float64, Float64}

Notice that the returned tuple is `(row_height, col_length)`, in that order.

Compute the estimated row height and column width for a cell containing `text`
rendered at `fontsize`.

# Returns

- `Tuple{Float64, Float64}`: `(row_height, col_length)` in characters. `col_length` is
    zero for non-string values.
"""
function _ods__cell_length_and_height(text::AbstractString, fontsize::Number)
    lines      = _ods__text_lines(text)
    col_length = _ods__column_width_for_text(_ods__multilength(text), fontsize)
    row_height = _ods__row_height_for_text(lines, fontsize)

    return row_height, col_length
end

function _ods__cell_length_and_height(_::Any, fontsize::Number)
    lines      = 1
    col_length = 0.0
    row_height = _ods__row_height_for_text(lines, fontsize)

    return row_height, col_length
end

"""
    _ods__get_col_width(
        col::Int,
        max_col_length::Vector{Float64},
        col_offset::Int,
        num_printed_data_columns::Int,
        data_column_widths::AbstractVector{Float64},
        min_data_column_widths::AbstractVector{Float64},
        max_data_column_widths::AbstractVector{Float64}
    ) -> Float64

Resolve the column width for column `col`. Columns that are not data columns, *i.e.*,
the ones at or before `col_offset` (row-number and row-label columns) and the ones after the
`num_printed_data_columns` data columns (continuation column), are returned as-is from
`max_col_length`. For data columns, a positive entry in `data_column_widths` takes
precedence; otherwise the auto-calculated width is clamped between the corresponding entries
of `min_data_column_widths` and `max_data_column_widths` (values ≤ 0 are ignored).
"""
function _ods__get_col_width(
    col::Int,
    max_col_length::Vector{Float64},
    col_offset::Int,
    num_printed_data_columns::Int,
    data_column_widths::AbstractVector{Float64},
    min_data_column_widths::AbstractVector{Float64},
    max_data_column_widths::AbstractVector{Float64},
)
    j = col - col_offset

    # Don't limit non-data cells. Notice that the continuation column must not use the
    # widths of the first hidden data column.
    !(1 <= j <= num_printed_data_columns) && return max_col_length[col]

    # A positive explicit width overrides everything.
    dw = data_column_widths[j]
    dw > 0.0 && return dw

    # Clamp auto-calculated width between min and max.
    col_width = max_col_length[col]

    min_w = min_data_column_widths[j]
    min_w > 0.0 && (col_width = max(col_width, min_w))

    max_w = max_data_column_widths[j]
    max_w > 0.0 && (col_width = min(col_width, max_w))

    return col_width
end

"""
    _ods__data_column_widths(
        widths::Union{Real, AbstractVector{<:Real}},
        num_columns::Int
    ) -> Vector{Float64}

Convert `widths` to a vector with the width of each of the `num_columns` data columns. A
scalar applies to all columns. Notice that the length of a vector must be checked before
calling this function.
"""
function _ods__data_column_widths(widths::Real, num_columns::Int)
    return fill(Float64(widths), num_columns)
end

function _ods__data_column_widths(widths::AbstractVector{<:Real}, ::Int)
    return collect(Float64, widths)
end

function _ods__split_attributes(attributes::Vector{OdsPair})
    font_attributes = Pair{Symbol, Any}[]
    fill_attributes = Pair{Symbol, Any}[]

    for (k, v) in attributes
        if startswith(k, "cell_fill_")
            pv = fill_attributes
            sym = Symbol(@view k[(ncodeunits("cell_fill_") + 1):end])
        else
            pv = font_attributes
            sym = Symbol(k)
        end

        # `setFormat` only accepts strings in the `format` keyword. Hence, we must not
        # convert purely numeric values like "0" (a format code) or "39" (a built-in format
        # ID) to `Int` here.
        if k == "format"
            push!(pv, sym => v)
            continue
        end

        processed_attribute = tryparse(Int, v)

        if isnothing(processed_attribute)
            processed_attribute = if v == "true"
                true
            elseif v == "false"
                false
            else
                v
            end
        end

        push!(pv, sym => processed_attribute)
    end

    return font_attributes, fill_attributes
end

"""
    _ods__apply_cell_style!(
        sheet::Worksheet,
        row::Int,
        col::Int,
        style::Vector{OdsPair},
        alignment::Union{Nothing, Symbol},
        valign::String,
        wrap::Bool,
    ) -> Number

Apply font and fill styling to the cell at (`row`, `col`) in `sheet` and return the
resolved font size.

The font size is taken from the `:size` entry of `style` when present, and from
`DEFAULT_FONT_SIZE` otherwise. When `style` carries no font attributes, no font is written
and a highlighter's prior font settings are preserved. The `:cell_fill_*` entries of
`style` are routed to `setFill` and the remaining entries to `setFont`.
`alignment`, when not `nothing`, is applied via `setAlignment` together with `valign`
and `wrap`.
"""
function _ods__apply_cell_style!(
    sheet::Worksheet,
    row::Int,
    col::Int,
    style::Vector{OdsPair},
    alignment::Union{Nothing, Symbol},
    valign::String,
    wrap::Bool,
)
    font_attributes, fill_attributes = _ods__split_attributes(style)

    if !isempty(font_attributes)
        id = findfirst(p -> first(p) == :size, font_attributes)
        fontsize = isnothing(id) ? DEFAULT_FONT_SIZE : last(font_attributes[id])

        ODS.setFont(sheet, row, col; font_attributes...)
    else
        # Preserve any font previously applied (e.g., by a highlighter) by not calling
        # `setFont`. The default size is used only as a fallback for cell sizing.
        fontsize = DEFAULT_FONT_SIZE
    end

    !isnothing(alignment) && ODS.setAlignment(
        sheet,
        row,
        col;
        vertical = valign,
        horizontal = _ods__alignment_string(alignment),
        wrapText = wrap,
    )

    isempty(fill_attributes) || ODS.setFill(sheet, row, col; fill_attributes...)

    return fontsize
end

"""
    _ods__format_attributes(
        @nospecialize(data::Any),
        odsFormatter::OdsFormatter,
        current_row::Int,
        j::Int
    ) -> Union{Nothing, Vector{Pair{Symbol, Any}}}

Compute the format attributes `odsFormatter` yields for the cell at row `current_row` and
column `j` of `data`, or return `nothing` when the formatter condition is not met. Notice
that `data` must be the object the user passed to `pretty_table`, so that the formatter
condition sees the same object in every back end.
"""
function _ods__format_attributes(
    @nospecialize(data::Any), odsFormatter::OdsFormatter, current_row::Int, j::Int
)
    attributes = odsFormatter.f(data, current_row, j) ? odsFormatter.numFmt : nothing

    isnothing(attributes) && return nothing

    font_attributes, _ = _ods__split_attributes(attributes)

    return font_attributes
end
