## Description #############################################################################
#
# ODS Back End: Types, structures and constructors.
#
############################################################################################

export OdsPair, OdsHighlighter, OdsTableBorders, OdsTableFormat, OdsTableStyle
export OdsFormatter

############################################################################################
#                                       Constants                                          #
############################################################################################

# Pair that defines ODS properties.
const OdsPair = Pair{String, String}

# Create some default table style definitions to reduce allocations.
const _ODS__NO_DECORATION     = OdsPair[]
const _ODS__BOLD              = ["bold" => "true"]
const _ODS__ITALIC            = ["italic" => "true"]
const _ODS__XLARGE_BOLD       = ["size" => "18", "bold" => "true"]
const _ODS__LARGE_ITALIC      = ["size" => "14", "italic" => "true"]
const _ODS__SMALL             = ["size" => "10"]
const _ODS__SMALL_ITALIC      = ["size" => "10", "italic" => "true"]
const _ODS__SMALL_ITALIC_GRAY = ["color" => "gray", "size" => "10", "italic" => "true"]

const _ODS__MEDIUM_BORDER = ["style" => "medium", "color" => "Black"]
const _ODS__THICK_BORDER  = ["style" => "thick", "color" => "Black"]
const _ODS__THIN_BORDER   = ["style" => "thin", "color" => "Black"]

############################################################################################
#                                       Highlighters                                       #
############################################################################################

"""
    struct OdsHighlighter

Define the default highlighter of a table when using the ODS back end.

# Fields

- `f::Function`: Function with the signature `f(data, i, j)` which should return `true`
    if the element `(i, j)` in `data` must be highlighted, or `false` otherwise.
- `fd::Function`: Function with the signature `f(h, data, i, j)` in which `h` is the
    highlighter. This function must return a `Vector{OdsPair}` with the styling attributes
    to apply to the highlighted cell.
# Remarks

An ODS highlighter can be constructed using the following helpers:

```julia
OdsHighlighter(f::Function, decoration::OdsPair)
OdsHighlighter(f::Function, decoration::Vector{OdsPair})
OdsHighlighter(f::Function, fd::Function)
```

The decoration is a flat `Vector{OdsPair}` (same format as `OdsTableStyle` fields).
Font attributes are passed directly; fill attributes use the `"cell_fill_"` key prefix
(the prefix is stripped before calling the function `setFill` of
OpenDocumentSpreadsheets.jl). Border attributes are not supported in highlighters.

For example, to highlight cells in column 3 with a value greater than 10 in red bold, cells
with value 0 in green with a solid fill, and cells in column 4 greater than 10 in blue:

```julia
highlighters = [
    OdsHighlighter((data, i, j) -> (j == 3) && (data[i, j] > 10), [
        "color" => "red", "bold" => "true",
        "cell_fill_pattern" => "solid", "cell_fill_fgColor" => "grey90",
    ]),
    OdsHighlighter((data, i, j) -> (data[i, j] ≈ 0.0),
        ["color" => "green", "bold" => "true"],
    ),
    OdsHighlighter((data, i, j) -> (j == 4) && (data[i, j] > 10),
        ["color" => "blue", "bold" => "true"],
    ),
]
```

The following helpers create the decoration from a `Face` of StyledStrings.jl, converted
with [`ods_decoration`](@ref), from a `Crayon`, converted to the equivalent face, or from the
keywords of `Face` and `Crayon` (see [`Highlighter`](@ref)):

    OdsHighlighter(f::Function, face::Face)

    OdsHighlighter(f::Function, crayon::Crayon)

    OdsHighlighter(f::Function; kwargs...)
"""
struct OdsHighlighter <: AbstractHighlighter
    f::Function
    fd::Function

    # == Private Fields ====================================================================

    _decoration::Vector{OdsPair}

    # == Constructors ======================================================================

    function OdsHighlighter(f::Function, fd::Function)
        return new(f, fd, OdsPair[])
    end

    function OdsHighlighter(f::Function, decoration::OdsPair)
        return new(f, _ods__default_highlighter_fd, [decoration])
    end

    function OdsHighlighter(f::Function, decoration::Vector{OdsPair})
        return new(f, _ods__default_highlighter_fd, decoration)
    end

    function OdsHighlighter(f::Function, face::Face)
        return OdsHighlighter(f, ods_decoration(face))
    end

    function OdsHighlighter(f::Function, crayon::Crayon)
        return OdsHighlighter(f, _face_from_crayon(crayon))
    end

    function OdsHighlighter(f::Function; kwargs...)
        return OdsHighlighter(f, _face_from_kwargs(; kwargs...))
    end
end

_ods__default_highlighter_fd(h::OdsHighlighter, ::Any, ::Int, ::Int) = h._decoration

############################################################################################
#                                       Formatters                                         #
############################################################################################

"""
    struct OdsFormatter

Define the number format to apply to a cell.

# Fields

- `f::Function`: Function with the signature `f(data, i, j)` which should return `true`
  if the element `(i, j)` in `data` must be formatted, or `false` otherwise. The first
  argument is the entire data matrix passed to `pretty_table`, allowing `data[i, j]` to be
  inspected inside the predicate.
- `numFmt::Vector{OdsPair}`: Specifies the format to apply to the cell. The format should be
  specified with an `OdsPair` (*i.e.* `Pair{String, String}`) using the formatting
  definitions of the function `setFormat` of OpenDocumentSpreadsheets.jl.
- `region::Symbol`: Region of the table in which the formatter is applied. It can be
  `:data` or `:summary_row`. If it is `:data`, the formatter is applied to the data cells
  and the value of `i` passed to `f` is the **data row** index. If it is `:summary_row`,
  the formatter is applied to the summary row cells and the value of `i` passed to `f` is
  the **summary row** index (*i.e.* `1` for the first summary row, `2` for the second, and
  so on).

# Constructors

```julia
OdsFormatter(f::Function, numFmt::Vector{OdsPair}; region::Symbol = :data)
```

The keyword `region` defaults to `:data`, so the formatter matches data cells based on the
data row index unless `:summary_row` is explicitly requested.

# Remarks

It is possible to apply a set of native number formats by passing a `Vector{OdsFormatter}`
to the `ods_formatters` keyword. Each ODS formatter is an instance of the structure
[`OdsFormatter`](@ref).

The first formatter (in the order they are specified) that satisfies the specified condition
in the given table cell is applied, and the remainder of the formatters in the list are
skipped. If none matches, no `OdsFormatter` is applied.

An `OdsFormatter` can be applied in the summary row, too. In this case, set `region` to
`:summary_row`. The value of `i` passed to `f` then relates to the summary row index (`1`
for the first summary row, `2` for the second, and so on), rather than the data table row.
The value of `j` has the same meaning/values (column specifier) as in the data table
itself.

ODS formatters may be applied in addition to the standard formatters. The standard
formatters control the literal values written to the spreadsheet while the ODS formatters control
how LibreOffice Calc displays the literal cell values.

For example, to apply native number formatting to different columns of a table:

```julia
ods_formatters = [
    OdsFormatter((data, i, j) -> (j==1), ["format" => "#,##0_0_0"])
    OdsFormatter((data, i, j) -> (j==2), ["format" => "#,##0.??_0_0"])
    OdsFormatter((data, i, j) -> (j==3), ["format" => "#,##0.???"])
    OdsFormatter((data, i, j) -> (j==4), ["format" => "0_0_0_0"])
]
```

ODS formatters apply native number formats to native cell values. A value of a type that
OpenDocumentSpreadsheets.jl cannot store natively (for example, a `Complex` or a `Rational`
number) is written as text, converted with `print` (or with `show` if `renderer = :show`).
Hence, an ODS formatter does not change how such a value is displayed.
"""
struct OdsFormatter
    f::Function
    numFmt::Vector{OdsPair}
    region::Symbol

    # == Constructors ======================================================================

    function OdsFormatter(f::Function, numFmt::Vector{OdsPair}; region::Symbol = :data)
        region ∈ (:data, :summary_row) || throw(
            ArgumentError(
                "The `region` of an `OdsFormatter` must be `:data` or `:summary_row`."
            ),
        )

        return new(f, numFmt, region)
    end
end

############################################################################################
#                                      Table Borders                                       #
############################################################################################

"""
    struct OdsTableBorders

Define the border styles for each line type used when printing a table with the ODS back
end. All fields are `Vector{OdsPair}` compatible with the function `setBorder` of
OpenDocumentSpreadsheets.jl.

# Fields

## Horizontal Lines

- `top_line::Vector{OdsPair}`: Style for the top border of the table.
    (**Default**: `["style" => "thick", "color" => "Black"]`)
- `header_line::Vector{OdsPair}`: Style for the line drawn under the column label
    section.
    (**Default**: `["style" => "medium", "color" => "Black"]`)
- `merged_header_cell_line::Vector{OdsPair}`: Style for the line below merged header
    cells.
    (**Default**: `["style" => "thin", "color" => "Black"]`)
- `middle_line::Vector{OdsPair}`: Style for all other internal horizontal lines (data
    row underlines, lines around row groups, and lines around summary rows).
    (**Default**: `["style" => "thin", "color" => "Black"]`)
- `bottom_line::Vector{OdsPair}`: Style for the bottom border of the table.
    (**Default**: `["style" => "thick", "color" => "Black"]`)

## Vertical Lines

- `left_line::Vector{OdsPair}`: Style for the left border of the table.
    (**Default**: `["style" => "thick", "color" => "Black"]`)
- `center_line::Vector{OdsPair}`: Style for the internal vertical lines (after the row
    number column, after the row label column, and between the data columns).
    (**Default**: `["style" => "thin", "color" => "Black"]`)
- `right_line::Vector{OdsPair}`: Style for the right border of the table.
    (**Default**: `["style" => "thick", "color" => "Black"]`)
"""
@kwdef struct OdsTableBorders
    # == Horizontal Lines ==================================================================

    top_line::Vector{OdsPair}                = _ODS__THICK_BORDER
    header_line::Vector{OdsPair}             = _ODS__MEDIUM_BORDER
    merged_header_cell_line::Vector{OdsPair} = _ODS__THIN_BORDER
    middle_line::Vector{OdsPair}             = _ODS__THIN_BORDER
    bottom_line::Vector{OdsPair}             = _ODS__THICK_BORDER

    # == Vertical Lines ====================================================================

    left_line::Vector{OdsPair}   = _ODS__THICK_BORDER
    center_line::Vector{OdsPair} = _ODS__THIN_BORDER
    right_line::Vector{OdsPair}  = _ODS__THICK_BORDER
end

############################################################################################
#                                       Table Format                                       #
############################################################################################

"""
    struct OdsTableFormat

Define the table borders that will be used to form the ODS table.

# Fields

- `borders::OdsTableBorders`: Border style configuration for all line types.
- `horizontal_line_at_beginning::Bool`: Whether to draw a horizontal line at the first
    table row after the title/subtitle section (i.e., the top of the column labels or
    the first data row if there are no column labels). Title and subtitle rows are never
    bordered.
- `horizontal_line_after_column_labels::Bool`: Whether to draw a line under the column
    header section.
- `horizontal_line_between_column_labels::Bool`: Whether to draw a line between (unmerged)
    column header rows, using the design of `header_line`.
- `horizontal_line_at_merged_column_labels::Bool`: Whether to draw a line under merged
    column headers. The default is `true`, whereas the text back end defaults to `false`.
- `horizontal_lines_at_data_rows::Union{Symbol, Vector{Int}}`: Controls which data rows get
    an underline. `:all` draws a line after every data row; `:none` draws none; a
    `Vector{Int}` draws a line only after the listed row indices. The line after the last
    data row is only drawn if `horizontal_line_after_data_rows` is `true`.
- `horizontal_line_after_data_rows::Bool`: Whether to draw a line under the data table
    section.
- `horizontal_line_before_row_group_label::Bool`: Whether to draw a line above each row
    group divider.
- `horizontal_line_after_row_group_label::Bool`: Whether to draw a line below each row
    group divider.
- `horizontal_line_before_summary_rows::Bool`: Whether to draw a line between the data
    rows and the summary rows.
- `horizontal_line_after_summary_rows::Bool`: Whether to draw a line under the last
    summary row.
- `vertical_line_at_beginning::Bool`: Whether to draw a vertical line at the left side of
    the table (spanning only the content rows, not title/subtitle or footnotes).
- `vertical_line_after_row_number_column::Bool`: Whether to draw a vertical line to the
    right of the row number column.
- `vertical_line_after_row_label_column::Bool`: Whether to draw a vertical line to the
    right of the row label column.
- `vertical_lines_at_data_columns::Union{Symbol, Vector{Int}}`: Controls which data columns
    get a right-side divider. `:all` draws after every data column; `:none` draws none; a
    `Vector{Int}` draws only after the listed column indices.
- `vertical_line_after_data_columns::Bool`: Whether to draw a vertical line after the last
    data column (spanning only the content rows, not title/subtitle or footnotes).
- `vertical_line_after_continuation_column::Bool`: If `true`, a vertical line will be
    drawn after the continuation column.
"""
@kwdef struct OdsTableFormat
    borders::OdsTableBorders = OdsTableBorders()

    # == Configuration for the Horizontal and Vertical Lines ===============================

    horizontal_line_at_beginning::Bool = true
    horizontal_line_after_column_labels::Bool = true
    horizontal_line_between_column_labels::Bool = false
    horizontal_line_at_merged_column_labels::Bool = true
    horizontal_lines_at_data_rows::Union{Symbol, Vector{Int}} = :none
    horizontal_line_after_data_rows::Bool = true
    horizontal_line_before_row_group_label::Bool = true
    horizontal_line_after_row_group_label::Bool = true
    horizontal_line_before_summary_rows::Bool = true
    horizontal_line_after_summary_rows::Bool = true

    vertical_line_at_beginning::Bool = true
    vertical_line_after_row_number_column::Bool = true
    vertical_line_after_row_label_column::Bool = true
    vertical_lines_at_data_columns::Union{Symbol, Vector{Int}} = :all
    vertical_line_after_data_columns::Bool = true
    vertical_line_after_continuation_column::Bool = true
end

############################################################################################
#                                       Table Style                                        #
############################################################################################

"""
    struct OdsTableStyle

Define the style (font and cell attributes) of each of the table elements used with the
ODS back end.

# Fields

- `title::Vector{OdsPair}`: Style for the title.
- `subtitle::Vector{OdsPair}`: Style for the subtitle.
- `row_number_label::Vector{OdsPair}`: Style for the row number label.
- `row_number::Vector{OdsPair}`: Style for the row number.
- `stubhead_label::Vector{OdsPair}`: Style for the stubhead label.
- `row_label::Vector{OdsPair}`: Style for the row label.
- `row_group_label::Vector{OdsPair}`: Style for the row group label.
- `first_line_column_label::Union{Vector{OdsPair}, Vector{Vector{OdsPair}}}`: Style for
    the first line of the column labels. If a vector of `Vector{OdsPair}` is provided,
    each column label in the first line will use the corresponding style.
- `column_label::Union{Vector{OdsPair}, Vector{Vector{OdsPair}}}`: Style for the rest of
    the column labels. If a vector of `Vector{OdsPair}` is provided, each column label
    will use the corresponding style.
- `first_line_merged_column_label::Vector{OdsPair}`: Style for the merged cells at the
    first column label line.
- `merged_column_label::Vector{OdsPair}`: Style for the merged cells at the rest of the
    column labels.
- `data_cell::Vector{OdsPair}`: Style for the table cells.
- `summary_row_label::Vector{OdsPair}`: Style for the summary row label.
- `summary_row_cell::Vector{OdsPair}`: Style for the summary row cell.
- `footnote::Vector{OdsPair}`: Style for the footnotes.
- `source_note::Vector{OdsPair}`: Style for the source notes.

# Remarks

Each field corresponds to a table element and should be a vector of `OdsPair`, *i.e.*
`Pair{String, String}`, describing properties and values compatible with the function
`setFont` of OpenDocumentSpreadsheets.jl. We can also define properties to be applied to
the cell itself with the function `setFill`. In this case, prefix the parameter name with
`"cell_fill_"` (e.g., `"cell_fill_pattern" => "solid"`).

It is only necessary to define those fields for which the default style needs to be
overwritten. For example:

# Examples

```julia
style = OdsTableStyle(
    column_label                   = [["bold" => "true"], ["color" => "red"]], # assuming two columns
    summary_row_label              = ["size" => "8"],
    first_line_merged_column_label = ["bold" => "true", "color" => "orange"],
    footnote                       = ["italic" => "true", "color" => "cyan"],
    row_group_label                = ["bold" => "true", "color" => "magenta"],
    subtitle                       = ["italic" => "true"],
    title                          = ["bold" => "true", "color" => "orange", "size" => "18", "under" => "single"],
)
```

# Constructor

    OdsTableStyle(; kwargs...)

Create a style in which each field can be passed as a keyword. Every keyword also accepts a
`Face` (or a `Crayon`, converted to the equivalent face), which is converted with [`ods_decoration`](@ref). The keywords
`first_line_column_label` and `column_label` also accept a vector with one decoration
(ODS attributes or `Face`) per column.
"""
struct OdsTableStyle{
    TFCL <: Union{Vector{OdsPair}, Vector{Vector{OdsPair}}},
    TCL <: Union{Vector{OdsPair}, Vector{Vector{OdsPair}}},
}
    title::Vector{OdsPair}
    subtitle::Vector{OdsPair}
    row_number_label::Vector{OdsPair}
    row_number::Vector{OdsPair}
    stubhead_label::Vector{OdsPair}
    row_label::Vector{OdsPair}
    row_group_label::Vector{OdsPair}
    first_line_column_label::TFCL
    column_label::TCL
    first_line_merged_column_label::Vector{OdsPair}
    merged_column_label::Vector{OdsPair}
    data_cell::Vector{OdsPair}
    summary_row_label::Vector{OdsPair}
    summary_row_cell::Vector{OdsPair}
    footnote::Vector{OdsPair}
    source_note::Vector{OdsPair}
end

function OdsTableStyle(;
    title                          = _ODS__XLARGE_BOLD,
    subtitle                       = _ODS__LARGE_ITALIC,
    row_number_label               = _ODS__BOLD,
    row_number                     = _ODS__BOLD,
    stubhead_label                 = _ODS__BOLD,
    row_label                      = _ODS__BOLD,
    row_group_label                = _ODS__BOLD,
    first_line_column_label        = _ODS__BOLD,
    column_label                   = _ODS__NO_DECORATION,
    first_line_merged_column_label = _ODS__BOLD,
    merged_column_label            = _ODS__NO_DECORATION,
    data_cell                      = _ODS__NO_DECORATION,
    summary_row_label              = _ODS__BOLD,
    summary_row_cell               = _ODS__NO_DECORATION,
    footnote                       = _ODS__SMALL,
    source_note                    = _ODS__SMALL_ITALIC_GRAY,
)
    return OdsTableStyle(
        _ods__decoration(title),
        _ods__decoration(subtitle),
        _ods__decoration(row_number_label),
        _ods__decoration(row_number),
        _ods__decoration(stubhead_label),
        _ods__decoration(row_label),
        _ods__decoration(row_group_label),
        _ods__column_label_decoration(first_line_column_label),
        _ods__column_label_decoration(column_label),
        _ods__decoration(first_line_merged_column_label),
        _ods__decoration(merged_column_label),
        _ods__decoration(data_cell),
        _ods__decoration(summary_row_label),
        _ods__decoration(summary_row_cell),
        _ods__decoration(footnote),
        _ods__decoration(source_note),
    )
end
