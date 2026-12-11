module PrettyTablesOpenDocumentSpreadsheetsExt

using PrettyTables
import OpenDocumentSpreadsheets as ODS
using OpenDocumentSpreadsheets: ODSFile, Worksheet

# Import the functions we're overriding.
import PrettyTables: _ods__print, _is_horizontally_cropped, pretty_table

# Import types we need.
using PrettyTables: PrintingSpec, RenderContext, TableData, PrintingTableState, MergeCells
using PrettyTables: AbstractHighlighter, OdsPrintOptions

# Import internal iterator and helpers.
import PrettyTables: _next, _current_cell, _current_cell_alignment
import PrettyTables: _current_cell_footnote_marks
import PrettyTables: _number_of_printed_columns, _number_of_printed_data_columns
import PrettyTables: _check_backend_keywords, _data_indices, _get_data, _has_summary_rows
import PrettyTables: _check_column_label_styles, _merged_cell_span
import PrettyTables: TableLines, _horizontal_line_after_row, _vertical_line_after_column
import PrettyTables: _vertical_line_after_cell, _line_between_column_label_rows
import PrettyTables: _IGNORE_CELL, _ODS__NO_DECORATION, _sprint_with_context
import PrettyTables: _ods__highlighter_decoration, _ods__native_highlighters
import PrettyTables: _alignment_name, ods_decoration

@static if VERSION >= v"1.11"
    import PrettyTables: _StyledString, _face_regions
end

# Also import Tables.jl for handling table data
using Tables

############################################################################################
#                                         Includes                                         #
############################################################################################

include("helpers.jl")
include("render_cell.jl")
include("write_table.jl")

############################################################################################
#                                        Functions                                         #
############################################################################################

"""
    _ods__print(pspec::PrintingSpec; kwargs...) -> Union{Nothing, String, ODSFile}

Write the table described by `pspec` to an OpenDocument spreadsheet. All other keyword
arguments are gathered in an `OdsPrintOptions` and passed to `_ods__write_table!`.

# Keywords

- `anchor_cell::String`: Top-left cell of the table in A1 notation, allowing placement
    anywhere on the sheet.
    (**Default**: `"A1"`)
- `filename::Union{Nothing, String}`: Path of the OpenDocument spreadsheet to write. When
    `nothing`, no file is created and an in-memory `ODSFile` is returned instead. When a
    string, behavior depends on `mode`.
    (**Default**: `nothing`)
- `sheet::Union{String, Worksheet}`: When a `String`, the name of the worksheet tab.
    If no sheet with that name exists it will be created. When a `Worksheet`, that
    worksheet is updated in place and `nothing` is returned.
    (**Default**: `"prettytable"`)
- `mode::String`: `"w"` to create a new file, `"rw"` to open and update an existing one,
    or `"wr"` as an alias for `"rw"`.
    (**Default**: `"w"`)
- `overwrite::Bool`: Allow overwriting an existing file when `mode = "w"`.
    (**Default**: `false`)

# Returns

- `nothing` when `sheet` is a `Worksheet` (the worksheet is updated in place).
- `ODSFile` when `filename` is `nothing` and `sheet` is a `String`.
- `String` (the filename) when `filename` is a `String` and `mode = "w"`.
- `ODSFile` when `filename` is a `String` and `mode = "rw"` (or `"wr"`).

!!! note

    Save a returned `ODSFile` using `writeods` or `saveods`.
"""
function PrettyTables._ods__print(
    pspec::PrintingSpec;
    filename::Union{Nothing, String} = nothing,
    mode::String = "w",
    overwrite::Bool = false,
    sheet::Union{String, Worksheet} = "prettytable",
    kwargs...,
)
    _check_backend_keywords(OdsPrintOptions, kwargs, "ODS")
    opts = OdsPrintOptions(; kwargs...)

    if isnothing(filename)
        if sheet isa String
            # Return in-memory ODSFile object.
            xf = ODS.newods(sheet)
            sh = xf[1]

            _ods__write_table!(sh, pspec, opts)

            return xf
        end

        _ods__write_table!(sheet, pspec, opts)
        return nothing
    end

    # Check arguments.
    mode ∉ ["w", "rw", "wr"] && throw(
        ArgumentError(
            "Invalid mode \"$mode\". Must be either \"w\" to create a new file, or \"rw\" (or its alias \"wr\") to add a PrettyTable to an existing spreadsheet.",
        ),
    )

    sheet isa Worksheet && throw(
        ArgumentError(
            "Can't specify both `filename` and a `Worksheet`. Either the `sheet` argument must be a `String` with the name of the worksheet to write to, or the filename must be `nothing`.",
        ),
    )

    if mode == "w"
        # Write the PrettyTable to a new `ods` file.
        (!overwrite && isfile(filename)) &&
            error("File \"$filename\" already exists and `overwrite = false`.")

        ODS.openods(filename; mode = "w") do xf
            sh = xf[1]
            sheet == sh.name || ODS.renamesheet!(sh, sheet)

            return _ods__write_table!(sh, pspec, opts)
        end

        return filename
    end

    # If we reach this point, we know that `mode` is "rw" and `filename` is not `nothing`,
    # so we can open the file and write to it.
    xf = ODS.openods(filename; mode = "rw")
    ODS.hassheet(xf, sheet) || ODS.addsheet!(xf, sheet)
    sh = xf[sheet]

    _ods__write_table!(sh, pspec, opts)

    # Returning xf forces the user to save using writeods, reducing the risk of
    # accidentally overwriting data.
    return xf
end

"""
    pretty_table(::Type{ODSFile}, data::Any; kwargs...) -> ODSFile

Render `data` as a PrettyTable and return an in-memory `ODSFile` object. All keyword
arguments are forwarded to `pretty_table`.

# Examples

```julia
julia> using PrettyTables, OpenDocumentSpreadsheets

julia> xf = pretty_table(ODSFile, [1 2 3; 4 5 6]; backend = :ods)

julia> writeods("myfile.ods", xf)
```
"""
function pretty_table(::Type{ODSFile}, @nospecialize(data::Any); kwargs...)
    # Force `backend` to `:ods` and `filename` to `nothing`.
    #
    # NOTE: The overrides must be stripped from the user keywords first and then placed
    # **last**. When keywords are splatted, the rightmost binding wins, so a user-supplied
    # `filename` used to override the `nothing` here and write a file, contradicting both the
    # documentation and this comment.
    kw = Base.structdiff(NamedTuple(kwargs), NamedTuple{(:filename, :backend)})

    return pretty_table(data; kw..., backend = :ods, filename = nothing)
end

############################################################################################
#                                     Precompilation                                       #
############################################################################################

include("precompile.jl")

end # module
