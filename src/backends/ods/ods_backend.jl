## Description #############################################################################
#
# ODS backend for PrettyTables.jl
#
############################################################################################

# Default style and format, created once because constructing them allocates.
const _DEFAULT_ODS_TABLE_STYLE  = OdsTableStyle()
const _DEFAULT_ODS_TABLE_FORMAT = OdsTableFormat()

# Empty formatter vector used as the default. It must never be mutated.
const _NO_ODS_FORMATTERS = OdsFormatter[]

############################################################################################
#                                      Print Options                                       #
############################################################################################

"""
    struct OdsPrintOptions

Options of the ODS back end, with one field per keyword of `pretty_table` that is
specific to the table written to the worksheet. The meaning and the default of each field
are documented in the ODS back end section of `pretty_table`. The keywords related to the
file (`filename`, `mode`, `overwrite`, and `sheet`) are handled by `_ods__print`.

The keywords are gathered in this structure so that the rendering body has a single
positional signature. Otherwise, each distinct set of keywords passed by the user would
create a new entry point into the body, and compiling an entry point into such a large
function is expensive (hundreds of milliseconds in Julia 1.12) even when the body itself is
already compiled.
"""
@kwdef struct OdsPrintOptions
    anchor_cell::String                          = "A1"
    data_column_widths::DataColumnWidths         = 0.0
    highlighters::Vector{AbstractHighlighter}    = _NO_HIGHLIGHTERS
    maximum_data_column_widths::DataColumnWidths = 0.0
    minimum_data_column_widths::DataColumnWidths = 0.0
    ods_formatters::Vector{OdsFormatter}         = _NO_ODS_FORMATTERS
    style::OdsTableStyle                         = _DEFAULT_ODS_TABLE_STYLE
    table_format::OdsTableFormat                 = _DEFAULT_ODS_TABLE_FORMAT
end

############################################################################################
#                                       Entry Point                                       #
############################################################################################

"""
    _ods__print(pspec::PrintingSpec; kwargs...) -> Union{Nothing, String, ODSFile}

Write the table described by `pspec` to an OpenDocument spreadsheet. All other keyword
arguments are gathered in an [`OdsPrintOptions`](@ref) and passed to `_ods__write_table!`.

# Keywords

- `filename::Union{Nothing, String}`: Path of the OpenDocument spreadsheet to write. When
    `nothing`, no file is created and an in-memory `ODSFile` is returned instead. When a
    string, behavior depends on `mode`.
    (**Default**: `nothing`)
- `sheet::Union{String, Worksheet}`: When a `String`, the name of the worksheet tab.
    If no sheet with that name exists it will be created. When a `Worksheet`, that
    worksheet is updated in place and `nothing` is returned.
    (**Default**: `"prettytable"`)
- `mode::String`: `"w"` to create a new file or `"rw"` (or its alias `"wr"`) to open and
    update an existing one.
    (**Default**: `"w"`)
- `overwrite::Bool`: Allow overwriting an existing file when `mode = "w"`.
    (**Default**: `false`)
- `anchor_cell::String`: Top-left cell of the table in A1 notation, allowing placement
    anywhere on the sheet.
    (**Default**: `"A1"`)

# Returns

- `nothing` when `sheet` is a `Worksheet` (the worksheet is updated in place).
- `ODSFile` when `filename` is `nothing` and `sheet` is a `String`.
- `String` (the filename) when `filename` is a `String` and `mode = "w"`.
- `ODSFile` when `filename` is a `String` and `mode = "rw"`.

!!! note

    Save a returned `ODSFile` using `writeods` or `saveods`.
"""
function _ods__print(args...; kwargs...)
    error("""
          ODS backend requires the OpenDocumentSpreadsheets.jl package.

          Please install and load it with:

              using Pkg
              Pkg.add("OpenDocumentSpreadsheets")
              using OpenDocumentSpreadsheets

          Then retry your pretty_table call with backend = :ods.
          """)

    return nothing
end
