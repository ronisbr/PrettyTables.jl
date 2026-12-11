# Creating a Back End

This page is for contributors who want to add a back end to **PrettyTables.jl**. It
describes how a table reaches a back end, every file a new back end must touch, and the
internal API the back ends share. The Excel back end is used as the worked example
throughout because it exercises every part of the API, including the package extension
mechanism. The code excerpts are simplified; see the referenced files for the complete
implementation.

In the following, `<b>` is the back end name in lowercase as it appears in the keyword
`backend` (for example, `excel`), and `<B>` is the same name with an initial capital letter
(for example, `Excel`).

!!! note

    Most of the functions described here are private. They are documented with
    docstrings in the source code, which are the reference for their exact behavior, but
    they are not listed in the [Library](@ref) page.

## Architecture

The call `pretty_table(data; backend = :excel, kwargs...)` goes through the following
steps:

1. `pretty_table` (`src/main.jl`) validates the keywords common to every back end, checks
   that `backend` is in `_AVAILABLE_BACKENDS` (or `:auto`), and builds a `TableData`, which
   holds the data together with every table section (title, column labels, row labels,
   summary rows, footnotes, and so on) and the cropping information.
2. The `TableData` is wrapped in a `PrintingSpec`, which also carries the `IOContext`, the
   renderer (`:print` or `:show`), and a few other global options.
3. If `backend` is `:auto`, `_resolve_printing_backend` selects the back end from the type
   of the keyword `table_format` or, if it does not select one, from the type of the
   keyword `style`, falling back to `:text`. Each native table format and table style
   selects its back end through a method of `_backend_of`.
4. `pretty_table` calls `_printing_backend(Val(backend), pspec; is_stdout, kwargs...)`,
   where `kwargs` holds only the keywords that `pretty_table` did not consume, i.e., the
   ones specific to the back end.
5. The `_printing_backend` method of the back end calls
   `_resolve_generic_configurations`, which converts the backend-agnostic
   [`TableFormat`](@ref) and [`TableStyle`](@ref) to the native table format and table
   style, and then calls the back end print function `_<b>__print`:

```julia
function _printing_backend(::Val{:excel}, pspec::PrintingSpec; is_stdout::Bool, kwargs...)
    nt = _resolve_generic_configurations(
        values(kwargs), _excel__table_format, _excel__table_style
    )
    return _excel__print(pspec; nt...)
end
```

The conversion of the generic objects must happen in `_printing_backend` and not inside
the back end. Hence, the back end print function only ever sees native types and reuses the
method instances compiled during precompilation (see
[Print Options and Latency](@ref)).

### Return Values

The back ends that produce text write it to the `IO` passed to `pretty_table` and return
`nothing`. `pretty_table(String, data; ...)` captures that text. The back ends that produce
a document object instead return it: the Excel back end returns the `XLSX.XLSXFile`, the
file name, or `nothing` if the table was written to a worksheet passed by the user. If a new
back end returns an object, update the comment in `pretty_table` that lists such back ends
and document the return value in its docstring and documentation page.

## Naming Conventions and File Layout

Every back end follows the same conventions so that its objects can be found by name:

| Object                                     | Name                                         |
|:-------------------------------------------|:---------------------------------------------|
| Value of the keyword `backend`             | `:<b>`                                       |
| Private functions and constants            | `_<b>__name` and `_<B>__NAME`                |
| Native table format, borders, and style    | `<B>TableFormat`, `<B>TableBorders`, `<B>TableStyle` |
| Native highlighter                         | `<B>Highlighter`                             |
| Conversion of a `Face`                     | `<b>_decoration`                             |
| Conversion of a [`LineStyle`](@ref)        | `<b>_line_style`                             |
| Line presence macros                       | `@<b>__all_horizontal_lines`, etc.           |
| Public alias of `pretty_table`             | `pretty_table_<b>_backend`                   |
| Print options                              | `<B>PrintOptions`                            |

The back end sources live in `src/backends/<b>/`. The Excel back end has these files,
included in this order in `src/PrettyTables.jl`:

| File                       | Content                                                         |
|:---------------------------|:----------------------------------------------------------------|
| `types.jl`                 | Native decorations, highlighter, table format, borders, style   |
| `faces.jl`                 | `<b>_decoration` and the private decoration converters          |
| `table_format.jl`          | `_backend_of`, conversion of `TableFormat` and `TableStyle`, `<b>_line_style`, and the `TableLines` method |
| `documentation.jl`         | Docstring of `pretty_table_<b>_backend` (the keywords)          |
| `helpers.jl`               | Line presence macros                                            |
| `<b>_backend.jl`           | `<B>PrintOptions` and the print function (or its stub)          |

A back end whose rendering does not depend on another package also has, for example,
`private.jl` and `render_cell.jl` with the rendering code (see the Markdown back end). A
back end that depends on another package keeps its rendering code in a package extension
(see [Back Ends That Require Another Package](@ref)).

Keep each back end grouped in `src/PrettyTables.jl`. The back end files must be included
after the core files (`types.jl`, `faces.jl`, `table_format.jl`, `table_style.jl`, ...) and
before `highlighter.jl` and the printing state files.

## Checklist

The following table lists every place that must be changed to add a back end. The sections
below explain each item.

| File                                  | Change                                                   |
|:--------------------------------------|:---------------------------------------------------------|
| `src/backends/<b>/*.jl`               | New back end sources (see above)                          |
| `src/PrettyTables.jl`                 | Include the back end files                                |
| `src/main.jl`                         | Add `:<b>` to `_AVAILABLE_BACKENDS`; add the `_printing_backend(::Val{:<b>}, ...)` method; export and define `pretty_table_<b>_backend` |
| `src/highlighter.jl`                  | Add `_<b>__native_highlighter` and `_<b>__native_highlighters`; list `<b>_decoration` in the docstring of `Highlighter` |
| `src/documentation.jl`                | Update the number and list of back ends, the options of the keyword `backend`, and the list of `pretty_table_*_backend` methods |
| `src/table_style.jl`, `src/types.jl`  | Update the lists of back ends and native types in the docstrings and comments |
| `src/precompile.jl`                   | Add a representative workload if the back end is in the core package |
| `ext/` and `Project.toml`             | Only for back ends that require another package          |
| `test/backends/<b>/*.jl`              | Back end tests                                            |
| `test/runtests.jl`                    | Register the back end tests                               |
| `test/errors.jl`                      | Update the list of back ends in the error message of an invalid back end; add the back end error cases |
| `test/faces.jl`                       | Test `<b>_decoration`, the native highlighter conversion, and the style constructors |
| `test/table_format.jl`                | Test `<b>_line_style` and the conversion of `TableFormat` |
| `test/internal/lines.jl`              | Add the native table format to the loops over the table formats |
| `docs/src/man/<b>/`                   | Back end page and examples                               |
| `docs/make.jl`                        | Add the pages to the navigation                           |
| `docs/src/index.md`                   | Add the back end to the table of back ends                |
| `docs/src/man/usage.md`               | Add the back end to the keyword `backend` and to the list of back end pages |
| `docs/src/man/faces.md`               | Add `<b>_decoration` to the table and the example         |
| `docs/src/man/table_format.md`        | Add the back end to the support matrix and to the lists of back ends |
| `README.md`, `CHANGELOG.md`           | Mention the new back end                                 |
| `AGENTS.md`                           | Add the back end directory, the extension (if any), and the commit tag |

## The Printing Iterator

Every back end renders the table by iterating over the printing state, which visits the
table sections in order and tells the back end what to emit next. Hence, the back ends
share the logic of which rows and columns are printed, the cropping, the merged cells, and
the position of the row group labels and summary rows.

The state is a `PrintingTableState`, and each call to `_next` returns a tuple with the
action the back end must perform, the current row section, and the next state:

```julia
ps     = PrintingTableState()
action = :initialize

while action != :end_printing
    action, rs, ps = _next(ps, table_data)
    # ...
end
```

`ps.i` and `ps.j` are the row and column indices of the current cell in its section,
counting only the printed rows and columns. They start at 1 in every section.

### Row Sections

The row section `rs` is one of:

| Row section          | Rows                                                       |
|:---------------------|:-----------------------------------------------------------|
| `:table_header`      | Title and subtitle                                         |
| `:column_labels`     | Column label rows                                          |
| `:data`              | Data rows (and their row group labels)                     |
| `:continuation_row`  | Row printed when the table is vertically cropped           |
| `:summary_row`       | Summary rows                                               |
| `:table_footer`      | Footnotes and source notes                                 |

Every row starts with the action `:new_row` and ends with `:end_row`. The cell actions are
emitted in between, from left to right.

### Actions

| Action                                   | Emitted for                                           |
|:-----------------------------------------|:------------------------------------------------------|
| `:new_row`, `:end_row`                   | Beginning and end of every row                        |
| `:title`, `:subtitle`                    | The title and subtitle rows, which span the table    |
| `:row_number_label`                      | Row number column in the column label rows            |
| `:stubhead_label`                        | Row label column in the column label rows             |
| `:column_label`                          | Column label cell                                     |
| `:row_number`, `:row_label`, `:data`     | Cells of a data row                                   |
| `:row_group_label`                       | A row group label, which is a row with a single cell spanning the table |
| `:summary_row_number`, `:summary_row_label`, `:summary_row_cell` | Cells of a summary row         |
| `:horizontal_continuation_cell`          | Last cell of a row when the table is horizontally cropped |
| `:vertical_continuation_cell`, `:row_number_vertical_continuation_cell`, `:row_label_vertical_continuation_cell` | Cells of the continuation row |
| `:diagonal_continuation_cell`            | Continuation row cell of the continuation column      |
| `:footnote`, `:source_notes`             | Footnote and source note rows, which span the table   |
| `:end_printing`                          | End of the table                                      |

The row number and row label columns are only emitted when they are shown. Hence, the
number of cells in a row is `_number_of_printed_columns(table_data)`, which already
accounts for those columns and for the continuation column. Use
`_number_of_printed_data_columns` and `_number_of_printed_data_rows` for the data area, and
`_is_horizontally_cropped` and `_is_vertically_cropped` to know whether the continuation
column or row exist.

### Cell Content

For a cell action, obtain the cell content with `_current_cell(action, ps, table_data)`.
It applies the formatters to the data cells and computes the summary rows. It also returns
two special values for the column labels:

- a `MergeCells` object for the first cell of a merged column label. Its fields `i`, `j`,
  `column_span`, `data`, and `alignment` describe the merged cell. Use
  `_merged_cell_span(table_data, cell, ps.j)` to obtain the number of printed columns it
  spans, since the merged cell can be cropped;
- `_IGNORE_CELL` for the other cells covered by a merged column label. The back ends that
  merge cells skip them, whereas the back ends that cannot merge cells (such as Markdown)
  must still emit something to keep the table aligned.

The cell content is any Julia object. Convert it to text with the helpers in `src/misc.jl`
(`_cell_to_str`, or `_sprint_with_context` as the Excel back end does) using the renderer
of the `PrintingSpec`, and handle the
types the back end supports natively (for example, the Excel back end writes numbers and
dates as native cell values and styled strings as rich text). Allocate a single
`RenderContext(pspec.context)` per table and reuse it for every cell.

The other information about the current cell is obtained with:

- `_current_cell_alignment(action, ps, table_data)`: alignment of the cell (`:l`, `:c`,
  `:r`, or `:n`, which means no alignment information). `_alignment_name` converts it to a
  name.
- `_current_cell_footnote_marks(convert, table_data, action, ps.i, ps.j, delim)`: the
  references to the footnotes of the cell, where `convert` converts a footnote index to its
  mark (the Excel back end uses superscript digits).
- `_data_indices(table_data, ps.i, ps.j)`: indices of the data cell in the object passed by
  the user, which can have arbitrary axes. Always pass these indices, together with
  `_get_data(table_data.data)`, to the user functions (highlighters, formatters, and so on),
  so that `data[i, j]` works in them.

### Lookahead

Some decisions depend on the next row, for example, whether the line after a row is drawn
or whether the next row is a row group label. Because the iterator is a pure function of
its state, the back end can call `_next(ps, table_data)` again to look ahead without
advancing the main loop. This is a full step of the iterator. Hence, do it only where it is
needed, for example once per `:end_row`:

```julia
elseif action == :end_row
    _, next_rs, _ = _next(ps, table_data)
```

### A Minimal Loop

The skeleton of the Excel back end loop is:

```julia
lines   = TableLines(table_format, table_data)
borders = table_format.borders

ps      = PrintingTableState()
action  = :initialize
prev_rs = :table_header
ir = jr = 0

while action != :end_printing
    action, rs, ps = _next(ps, table_data)
    action == :end_printing && break

    jr += 1

    if action == :new_row
        ir += 1
        jr = 0

    elseif action == :end_row
        _, next_rs, _ = _next(ps, table_data)
        # Draw the horizontal lines of the row (see the next section).
        prev_rs = rs

    else
        cell = _current_cell(action, ps, table_data)
        cell === _IGNORE_CELL && continue

        alignment = _current_cell_alignment(action, ps, table_data)
        fn_marks  = _current_cell_footnote_marks(
            _excel__to_superscript, table_data, action, ps.i, ps.j, ""
        )

        # Render the cell, apply the style of `action` and the highlighters, write it at
        # row `ir` and column `jr`, and draw its vertical line.
    end
end
```

`ir` and `jr` are the row and column of the cell in the rendered table, which differ from
`ps.i` and `ps.j` because they count every printed row and column.

## Table Lines

The back ends must not interpret the line presence fields of their table formats directly.
Instead, every native table format defines a method of `TableLines`, and the back end
queries the resulting object, so that all the back ends draw the lines at the same places.

### The `TableLines` Method

`TableLines(tf, table_data)` resolves the line presence of the table format `tf` once per
table. Its method calls `_table_lines`, which reads the line presence fields shared by all
table formats from `tf` and receives the fields that exist only in some back ends as
keywords. The Excel table format has a single field to select the lines between the column
label rows, which is mapped to the generic one:

```julia
function TableLines(tf::ExcelTableFormat, table_data::TableData)
    horizontal_lines_at_column_labels =
        tf.horizontal_line_between_column_labels ? :all : :none

    return _table_lines(tf, table_data; horizontal_lines_at_column_labels)
end
```

Hence, the native table format must have every field read by `_table_lines`, with the same
names as in the other table formats.

### Querying the Lines

The query functions return the name of a field of the native borders object (for example,
`:middle_line`) with the design of the line to draw, or `:none`. Hence, the native borders
object must have the fields `top_line`, `header_line`, `merged_header_cell_line`,
`middle_line`, `bottom_line`, `left_line`, `center_line`, and `right_line`, and the back end
obtains the design with `getfield(borders, role)`.

- `_horizontal_line_after_row(lines, table_data, rs, next_rs, i)`: line between a row of the
  section `rs` and the next row of the section `next_rs`. Pass `rs = :table_header` for the
  line before the first row of the ruled area, even if the table has no title or subtitle.
  The meaning of `i` depends on the sections; see the docstring.
- `_line_between_column_label_rows(lines, table_data, rs, i)`: line after the column label
  row `i`, drawn under its unmerged cells.
- `_vertical_line_after_column(lines, table_data, column, j)`: line after a column.
- `_vertical_line_after_cell(lines, table_data, action, j)`: line after the cell emitted
  by `action`. For a merged column label, `j` must be the last column it spans. A row group
  label spans the table, so the line after it is the line at its right edge.

Each line must be emitted exactly once. The back end decides whether a line is drawn as the
bottom border of the row above or the top border of the row below. The Excel back end, for
example, draws the line above the first row of the ruled area and above a row group label
as a top border, and every other line as the bottom border of the row above it.

!!! warning

    In a spreadsheet, a merged cell is an anchor cell plus covered cells, and the
    applications differ in which cell provides the borders of the merged area. Set the
    borders of a merged cell on its anchor (first) cell and check the result in the target
    application, not only by reading the file back.

## Styles, Faces, and Highlighters

### Native Decorations and Faces

Each back end has a native decoration type (for the Excel back end, `Vector{ExcelPair}`,
where `ExcelPair = Pair{String, String}`) used in the native table style and highlighters.
The function `<b>_decoration(face::Face)` converts a `Face` of StyledStrings.jl to the
native decoration, so that users can describe every decoration with faces (see
[Faces](@ref)). Use the helpers in `src/faces.jl` (`_face_is_bold`, `_face_color_hex`, and
so on) to read the face.

After defining `<b>_decoration`, the macro `@_define_decoration_converters` creates the
private converters:

```julia
@_define_decoration_converters(excel, "Excel", excel_decoration, Vector{ExcelPair}, Pair)
```

It defines:

- `_<b>__decoration(x)`, which converts a native decoration, a vector, a `Face`, or a
  `Crayon` to the native decoration. The keyword constructor of the native table style
  calls it for every field.
- `_<b>__column_label_decoration(x)`, which also accepts a vector with one decoration per
  column for the column label fields.
- `_<b>__highlighter_decoration(h, data, i, j)`, which returns the decoration of the native
  highlighter `h` and throws an error for any other highlighter type.

The native highlighter `<B>Highlighter` must be a subtype of `AbstractHighlighter` with the
fields `f` (the function that selects the cells) and `fd` (the function that returns the
decoration), and constructors that accept a native decoration, a `Face`, and a `Crayon`.

### Generic Highlighters

The generic [`Highlighter`](@ref) is converted to the native one in `src/highlighter.jl`:

```julia
_excel__native_highlighter(h::Highlighter) =
    _native_highlighter(ExcelHighlighter, excel_decoration, _excel__decoration, h)

_excel__native_highlighters(hs::Vector{AbstractHighlighter}) =
    _native_highlighters(_excel__native_highlighter, hs)
```

The back end converts the vector of highlighters once per table, before the loop, with
`_<b>__native_highlighters`. In the loop, a cell is highlighted by the first highlighter
whose function `f` returns `true`. The highlighter takes precedence over the table style.

### Table Style

The native table style has one field per table section with the native decoration. Its
fields `first_line_column_label` and `column_label` can also hold one decoration per
column. Hence, the back end must call `_check_column_label_styles` before the loop to
check the length of those vectors.

## Backend-Agnostic Table Format and Style

The generic [`TableFormat`](@ref), [`LineStyle`](@ref), and [`TableStyle`](@ref) must be
converted to the native objects. The conversions live in `src/backends/<b>/table_format.jl`:

- `_backend_of(::Union{<B>TableFormat, <B>TableStyle}) = :<b>`, so that the native objects
  select the back end when `backend = :auto`.
- `<b>_line_style(line_style::LineStyle; default)`, an exported function that converts a
  line design to the native border design. A field of `line_style` that is `nothing` keeps
  the corresponding value of `default`.
- `_<b>__table_format`, which returns a native table format unchanged, throws an
  `ArgumentError` for unsupported types, and converts a [`TableFormat`](@ref) using the
  shared helpers:

```julia
function _excel__table_format(table_format::TableFormat)
    def = _DEFAULT_EXCEL_TABLE_FORMAT

    return ExcelTableFormat(;
        borders = _table_format_borders(table_format, def.borders, excel_line_style),
        _table_format_presence_fields(table_format, def)...,
    )
end
```

  `_table_format_borders` converts each line design of the table format whose name matches
  a field of the native borders, and `_table_format_presence_fields` merges the line
  presence fields that the native table format has.
- `_<b>__table_style`, which returns a native table style unchanged, throws an
  `ArgumentError` for unsupported types, and converts a [`TableStyle`](@ref) with
  `<B>TableStyle(; _table_style_kwargs(style)...)`.

The line presence macros (for example, `@excel__all_horizontal_lines`) are defined in
`src/backends/<b>/helpers.jl` with `_line_presence_keywords`, which receives the shared
fields (`_HORIZONTAL_LINE_PRESENCE_FIELDS` and `_VERTICAL_LINE_PRESENCE_FIELDS`) and the
fields that exist only in the back end.

## Print Options and Latency

The keywords specific to a back end are gathered in a `@kwdef` structure, with one field
per keyword and its default value:

```julia
@kwdef struct ExcelPrintOptions
    anchor_cell::String                          = "A1"
    data_column_widths::DataColumnWidths         = 0.0
    excel_formatters::Vector{ExcelFormatter}     = _NO_EXCEL_FORMATTERS
    highlighters::Vector{AbstractHighlighter}    = _NO_HIGHLIGHTERS
    maximum_data_column_widths::DataColumnWidths = 0.0
    minimum_data_column_widths::DataColumnWidths = 0.0
    style::ExcelTableStyle                       = _DEFAULT_EXCEL_TABLE_STYLE
    table_format::ExcelTableFormat               = _DEFAULT_EXCEL_TABLE_FORMAT
end
```

The print function has a small keyword entry point that checks the keywords and builds the
options, and an `@noinline` method with a single positional signature that calls the
rendering body:

```julia
function _markdown__print(pspec::PrintingSpec; kwargs...)
    _check_backend_keywords(MarkdownPrintOptions, kwargs, "Markdown")
    return _markdown__print(pspec, MarkdownPrintOptions(; kwargs...))
end

@noinline function _markdown__print(pspec::PrintingSpec, opts::MarkdownPrintOptions)
    return _markdown__print_core(pspec, opts)
end
```

Each distinct set of keywords creates a new method instance of a function with keywords.
With this pattern, only the tiny entry point is compiled again, whereas the large rendering
body is compiled once. `_check_backend_keywords` turns a misspelled keyword into a clear
`ArgumentError` instead of a `MethodError` from the constructor of the options.

Keep the default values in constants (for example, `_DEFAULT_EXCEL_TABLE_STYLE`) so that
they are not allocated at every call. For a back end in the core package, add a
representative workload to `src/precompile.jl`.

## Back Ends That Require Another Package

When the back end needs another package (XLSX.jl for the Excel back end), the rendering
code goes in a package extension, so that PrettyTables.jl does not depend on that package.

### Core Package

The core package keeps everything that does not need the other package: the types, the
conversions, the documentation, the print options, and a fallback print function that
explains how to enable the back end:

```julia
function _excel__print(args...; kwargs...)
    error("""
          Excel backend requires the XLSX.jl package.

          Please install and load it with:

              using Pkg
              Pkg.add("XLSX")
              using XLSX

          Then retry your pretty_table call with backend = :excel.
          """)
end
```

### Project.toml

Add the package to `[weakdeps]`, the extension to `[extensions]`, a compat entry to
`[compat]`, and the package to `[extras]` and to the `test` target:

```toml
[weakdeps]
XLSX = "fdbf4ff8-1666-58a4-91e7-1b58723a45e0"

[extensions]
PrettyTablesExcelExt = "XLSX"
```

### Extension

The extension lives in `ext/PrettyTables<Package>Ext/`, with the module in the file of the
same name. It adds a more specific method to the fallback print function, so that loading
the package activates the back end:

```julia
module PrettyTablesExcelExt

using PrettyTables
using XLSX

import PrettyTables: _excel__print, pretty_table

using PrettyTables: PrintingSpec, RenderContext, TableData, PrintingTableState, MergeCells
using PrettyTables: AbstractHighlighter, ExcelPrintOptions

import PrettyTables: _next, _current_cell, _current_cell_alignment
# ...

include("helpers.jl")
include("render_cell.jl")
include("write_table.jl")

function _excel__print(
    pspec::PrintingSpec;
    filename::Union{Nothing, String} = nothing,
    # ...
    kwargs...
)
    # Handle the file keywords, then gather the remaining keywords in the print options.
end

# The workload must be included after every method it calls is defined.
include("precompile.jl")

end
```

The extension can only use the names it imports. Hence, every private function of the core
package used by the extension must be imported explicitly, and changing the signature of
one of them breaks the extension even though the core package tests pass. Run the
extension tests after any change to the shared internal API.

The core precompile workload cannot exercise the extension. Hence, the extension has its own
`precompile.jl` with a workload that writes a representative table.

If convenient, the extension can also add a method `pretty_table(::Type{T}, data;
kwargs...)` that returns the document object of the package (for example,
`pretty_table(XLSX.XLSXFile, data)`).

## Testing and Documentation

### Tests

Put the back end tests in `test/backends/<b>/`, one file per topic (alignment, column
labels, continuation cells, faces, formatters, highlighters, lines, styles, and so on), and
register them in `test/runtests.jl` in a test set:

```julia
@testset "Excel Back End Tests" verbose = true begin
    include("./backends/excel/alignment.jl")
    # ...
end
```

There is no `test/Project.toml`. The test dependencies are the `[extras]` and the `test`
target in the root `Project.toml`. If the back end requires another package, load it in
`test/runtests.jl`.

Also update the shared tests that loop over or enumerate the back ends:

- `test/errors.jl`: the error message of an invalid back end lists every back end. Add the
  error cases of the new back end (unsupported keywords, wrong vector lengths, and so on).
- `test/faces.jl`: `<b>_decoration`, the conversion of the generic highlighter, and the
  native highlighter and table style constructors with faces and crayons.
- `test/table_format.jl`: `<b>_line_style`, the conversion of [`TableFormat`](@ref) and
  [`TableStyle`](@ref), and the line presence macros.
- `test/internal/lines.jl`: add the native table format to the loops over the table formats.

Compare the exact output whenever the back end produces text. For back ends that produce
files, read the file back and check the values, styles, merged cells, borders, and sizes,
and inspect the result at least once in the target application, since some properties
(such as the borders of merged cells) depend on how the application interprets the file.

Run the complete suite with `julia --project=. -e 'using Pkg; Pkg.test()'`.

### Documentation

Add the back end page (`docs/src/man/<b>/<b>_backend.md`) with the keywords, the native
objects, and the highlighters, and an examples page. Add them to the navigation in
`docs/make.jl`, and update the pages listed in the [Checklist](@ref). The docstring of
`pretty_table_<b>_backend` in `src/backends/<b>/documentation.jl` documents the keywords
and is shown in the back end page.

If the back end requires another package that is not in `docs/Project.toml`, use
non-executed `julia` code blocks in its pages and add images of the results.

### Commits

Follow `COMMITS.md`. A commit that touches only one back end starts its summary with the
back end tag after the emoji (for example, `:sparkles: [Excel] Add the anchor cell`). Add
the tag of the new back end to the list in `AGENTS.md`.
