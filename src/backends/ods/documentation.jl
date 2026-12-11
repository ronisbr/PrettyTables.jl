## Description #############################################################################
#
# ODS Back End: Documentation for the ODS backend.
#
############################################################################################

"""
# ODS Backend

The ODS backend can be selected by passing the keyword `backend = :ods` to the function
[`pretty_table`](@ref). It writes the table to an OpenDocument spreadsheet (`.ods`), the
native format of LibreOffice Calc: to a new file, to a new or existing sheet of an existing
file, or to an in-memory `ODSFile`.

The ODS backend's return value depends on the following combination of keywords:

- `nothing` when `sheet` is a `Worksheet` (the worksheet is updated in place).
- `ODSFile` when `filename` is `nothing` and `sheet` is a `String`.
- `String` (the filename) when `filename` is a `String` and `mode = "w"`.
- `ODSFile` when `filename` is a `String` and `mode = "rw"`.

!!! note

    This backend requires
    [OpenDocumentSpreadsheets.jl](https://github.com/TimG1964/OpenDocumentSpreadsheets.jl)
    to be loaded. It uses the functions `setFont`, `setFill`, `setBorder`, `setAlignment`,
    and `setFormat` of that package, which accept the same attributes as the functions of
    the same name in XLSX.jl. Hence, a style written for the Excel back end can be reused
    by replacing the prefix `Excel` of the types with `Ods`. For more information, refer to
    the documentation of OpenDocumentSpreadsheets.jl.

## Keywords

- `anchor_cell::String`: Top-left cell of the table in A1 notation (e.g. `"B3"`).
    (**Default**: `"A1"`)
- `data_column_widths::Union{Real, AbstractVector{<:Real}}`: Explicit width for each data
    column in characters, overriding auto-calculated widths. A scalar applies to all
    columns; a vector sets per-column widths. When set (> 0), `minimum_data_column_widths`
    and `maximum_data_column_widths` are ignored for that column.
    (**Default**: `0.0`)
- `filename::Union{Nothing, String}`: Path of the OpenDocument spreadsheet to write. When
    `nothing`, no file is created and an in-memory `ODSFile` is returned instead. When a
    string, behavior depends on `mode`.
    (**Default**: `nothing`)
- `highlighters::Vector{<:AbstractHighlighter}`: Highlighters to apply to the table. For more
    information, see the section **ODS Highlighters** in the **Extended Help**.
- `maximum_data_column_widths::Union{Real, AbstractVector{<:Real}}`: Maximum width for each
    data column in characters. A scalar applies to all columns; a vector sets per-column
    maximums.
    (**Default**: `0.0`)
- `minimum_data_column_widths::Union{Real, AbstractVector{<:Real}}`: Minimum width for each
    data column in characters. A scalar applies to all columns; a vector sets per-column
    minimums.
    (**Default**: `0.0`)
- `mode::String`: `"w"` to create a new file or `"rw"` (or its alias `"wr"`) to open and
    update an existing one.
    (**Default**: `"w"`)
- `ods_formatters::Vector{OdsFormatter}`: Number-format rules applied to data and
    summary cells. For more information, see the section **ODS Formatters** in the
    **Extended Help**.
    (**Default**: `OdsFormatter[]`)
- `overwrite::Bool`: Allow overwriting an existing file when `mode = "w"`.
    (**Default**: `false`)
- `sheet::Union{String, Worksheet}`: When a `String`, the name of the worksheet tab.
    If no sheet with that name exists it will be created. When a `Worksheet`, that
    worksheet is updated in place and `nothing` is returned.
    (**Default**: `"prettytable"`)
- `style::Union{TableStyle, OdsTableStyle}`: Style of the table. The fields of the
    backend-agnostic [`TableStyle`](@ref) override the ones of the default ODS table
    style. For more information, see the section **ODS Table Style** in the **Extended
    Help**.
- `table_format::Union{TableFormat, OdsTableFormat}`: ODS table format used to render
    the table. The backend-agnostic [`TableFormat`](@ref) is fully supported: its line
    presence and design fields override the ones of the default ODS table format. For
    more information, see the section **ODS Table Format** in the **Extended Help**.

# Extended Help

## ODS Highlighters

A set of highlighters can be passed as a vector of `AbstractHighlighter` to the
`highlighters` keyword. A highlighter can be an instance of the structure
[`OdsHighlighter`](@ref), specific to this back end, or of the general
[`Highlighter`](@ref), which is defined by a `Face` and works with every back end (see
[Faces](@ref)). The face is converted with [`ods_decoration`](@ref). The structure [`OdsHighlighter`](@ref)
contains the following two public fields:

- `f::Function`: Function with the signature `f(data, i, j)`, which should return `true`
  if the element `(i, j)` in `data` must be highlighted, or `false` otherwise.
- `fd::Function`: Function with the signature `f(h, data, i, j)` in which `h` is the
  highlighter. This function must return a `Vector{OdsPair}` with the styling attributes
  to apply to the highlighted cell.

An ODS highlighter can be constructed using the following helpers:

```julia
OdsHighlighter(f::Function, decoration::OdsPair)
OdsHighlighter(f::Function, decoration::Vector{OdsPair})
OdsHighlighter(f::Function, fd::Function)
```

The decoration uses the same `Vector{OdsPair}` format as `OdsTableStyle` fields.
Font attributes are specified directly; fill attributes use the `"cell_fill_"` key prefix
(stripped before calling `setFill`). Border attributes are not supported.

!!! note

    If multiple highlighters are valid for the element `(i, j)`, the applied style will be
    equal to the first match considering the order in the vector `highlighters`.

!!! note

    If the highlighters are used together with [Formatters](@ref), the change in the format
    **will not** affect the parameter `data` passed to the highlighter function `f`. It will
    always receive the original, unformatted value.

For example, if we want to highlight the cells in the third data column with a value greater
than 10 in red with a grey fill, and those in the fourth column in blue:

```julia
highlighters = [
    OdsHighlighter((data, i, j) -> (j == 3) && (data[i, j] > 10), [
        "color" => "red", "bold" => "true",
        "cell_fill_pattern" => "solid", "cell_fill_fgColor" => "grey90",
    ]),
    OdsHighlighter((data, i, j) -> (j == 4) && (data[i, j] > 10),
        ["color" => "blue", "bold" => "true"],
    ),
]
```

## ODS Formatters

It is possible to apply a set of native number formats by passing a `Vector{OdsFormatter}`
to the `ods_formatters` keyword. Each ODS formatter is an instance of the structure
[`OdsFormatter`](@ref).

The first formatter (in the order they are specified) that satisfies the specified condition
in the given table cell is applied, and the remainder of the formatters in the list are
skipped. If none matches, no `OdsFormatter` is applied.

By default, an `OdsFormatter` matches the **data cells** and the value of `i` passed to
its function is the data row index. An `OdsFormatter` can be applied in the summary row,
too, by setting the keyword `region = :summary_row`. In this case, the value of `i` relates
to the summary row index (`1` for the first summary row, `2` for the second, and so on),
rather than the data table row. The value of `j` has the same meaning/values (column
specifier) as in the data table itself.

ODS formatters may be applied in addition to the standard formatters. The standard
formatters control the literal values written to the spreadsheet while the ODS formatters control
how LibreOffice Calc displays the literal cell values.

For example, to apply native number formatting to different columns of a table:

```julia
ods_formatters = [
    OdsFormatter((v, i, j) -> (j==1), ["format" => "#,##0_0_0"])
    OdsFormatter((v, i, j) -> (j==2), ["format" => "#,##0.??_0_0"])
    OdsFormatter((v, i, j) -> (j==3), ["format" => "#,##0.???"])
    OdsFormatter((v, i, j) -> (j==4), ["format" => "0_0_0_0"])
]
```

ODS formatters apply native number formats to native cell values. A value of a type that
OpenDocumentSpreadsheets.jl cannot store natively (for example, a `Complex` or a `Rational`
number) is written as text, converted with `print` (or with `show` if `renderer = :show`).
Hence, an ODS formatter does not change how such a value is displayed.

Styled strings of StyledStrings.jl (Julia 1.11 or newer) are converted to rich text,
where each region of the string becomes a run with the font attributes of its
face (see [Faces](@ref)).

## ODS Table Format

The ODS table format is defined using an object of type [`OdsTableFormat`](@ref) that
contains the following fields:

- `borders::OdsTableBorders`: Border style configuration (see below).
- `horizontal_line_at_beginning::Bool`: Draw a horizontal line at the first table row after
    the title/subtitle section (i.e., the top of the column labels or the first data row).
    Title and subtitle rows are never bordered.
- `horizontal_line_after_column_labels::Bool`: Draw a line under the column header section.
- `horizontal_line_between_column_labels::Bool`: Draw a line between column header rows
    using the design of `header_line`.
- `horizontal_line_at_merged_column_labels::Bool`: Draw a line under merged column headers.
- `horizontal_lines_at_data_rows::Union{Symbol, Vector{Int}}`: Draw underlines after data
    rows. `:all` draws after every row, `:none` draws none, a `Vector{Int}` draws only after
    the specified row indices (e.g., `[1, 3]` draws after rows 1 and 3). The line after the
    last data row is only drawn if `horizontal_line_after_data_rows` is `true`.
- `horizontal_line_after_data_rows::Bool`: Draw a line under the data table section.
- `horizontal_line_before_row_group_label::Bool`: Draw a line above each row group divider.
- `horizontal_line_after_row_group_label::Bool`: Draw a line below each row group divider.
- `horizontal_line_before_summary_rows::Bool`: Draw a line between the data rows and the
    summary rows.
- `horizontal_line_after_summary_rows::Bool`: Draw a line under the last summary row.
- `vertical_line_at_beginning::Bool`: Draw a vertical line on the left side of the content
    area (excludes title/subtitle and footnotes).
- `vertical_line_after_row_number_column::Bool`: Draw a vertical line after the row number
    column.
- `vertical_line_after_row_label_column::Bool`: Draw a vertical line after the row label
    column.
- `vertical_lines_at_data_columns::Union{Symbol, Vector{Int}}`: Draw dividers between data
    columns. `:all` draws after every column, `:none` draws none, a `Vector{Int}` draws only
    after the specified column indices (e.g., `[1, 3]` draws after columns 1 and 3).
- `vertical_line_after_data_columns::Bool`: Draw a vertical line on the right side of the
    content area (excludes title/subtitle and footnotes).
- `vertical_line_after_continuation_column::Bool`: Draw a vertical line after the
    continuation column when the table is horizontally cropped.

We provide a few helpers to configure the table format. For more information, see the
documentation of the following macros:

- [`@ods__all_horizontal_lines`](@ref).
- [`@ods__all_vertical_lines`](@ref).
- [`@ods__no_horizontal_lines`](@ref).
- [`@ods__no_vertical_lines`](@ref).

Border styles are specified using an [`OdsTableBorders`](@ref) object with these fields:

**Horizontal lines:**

- `top_line`: Top of the outside border.
    (**Default**: thick black).
- `header_line`: Line drawn under the column label section.
    (**Default**: medium black).
- `merged_header_cell_line`: Line below merged header cells
    (**Default**: thin black).
- `middle_line`: All other internal horizontal lines — data row underlines, lines around
    row groups, and lines around summary rows.
    (**Default**: thin black).
- `bottom_line`: Bottom of the outside border
    (**Default**: thick black).

**Vertical lines:**

- `left_line`: Left of the outside border.
    (**Default**: thick black).
- `center_line`: Internal vertical lines — after row numbers, after row labels, and between
    data columns.
    (**Default**: thin black).
- `right_line`: Right of the outside border.
    (**Default**: thick black).

### Examples

Apply a preset:

```julia
table_format = OdsTableFormat(; @ods__no_vertical_lines)
```

Apply a preset and override one of its fields. Notice that the keyword must come **after**
the macro, since the last binding wins:

```julia
table_format = OdsTableFormat(;
    @ods__no_vertical_lines,
    vertical_line_at_beginning = true,
)
```

Draw section-separator lines in red:

```julia
table_format = OdsTableFormat(;
    borders = OdsTableBorders(; header_line = ["style" => "thin", "color" => "red"]),
)
```

To combine a preset with customized border styles:

```julia
table_format = OdsTableFormat(;
    @ods__no_vertical_lines,
    borders = OdsTableBorders(;
        header_line = ["style" => "thick", "color" => "red"],
        middle_line = ["style" => "thick", "color" => "red"],
    ),
)
```

When more than one preset is applied, they take effect in order, with the later ones taking
precedence. Any keyword argument provided after them takes precedence over all of them.

## ODS Table Style

The ODS table style is defined using an object of type [`OdsTableStyle`](@ref) that
contains the following fields:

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

Each field corresponds to a table element and should be a vector of `OdsPair`,
*i.e.* `Pair{String, String}`, describing properties and values compatible with the
`setFont` function.

Fill (background color) attributes for a cell can also be included in the same field by
prefixing their keys with `"cell_fill_"`. Any pair whose key starts with `"cell_fill_"` is
routed to `setFill` (with the prefix stripped) instead of `setFont`. Font and
fill pairs may be mixed freely within a single field.

It is only necessary to define those fields for which the default style needs to be
overwritten. For example:

```julia
style = OdsTableStyle(
    column_label                   = [["bold" => "true"], ["color" => "red"]], # assuming two columns
    summary_row_label              = ["size" => "8"],
    first_line_merged_column_label = ["bold" => "true", "color" => "orange"],
    footnote                       = ["italic" => "true", "color" => "cyan"],
    row_group_label                = ["bold" => "true", "color" => "magenta"],
    subtitle                       = ["italic" => "true"],
    title                          = ["bold" => "true", "cell_fill_pattern" => "solid", "cell_fill_fgColor" => "black"],
)
```

Every keyword of the constructor of [`OdsTableStyle`](@ref) also accepts a `Face`, which is
converted to ODS attributes with [`ods_decoration`](@ref) (see [Faces](@ref)).

"""
pretty_table_ods_backend
