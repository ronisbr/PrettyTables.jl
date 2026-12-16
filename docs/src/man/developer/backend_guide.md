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

1. `pretty_table` (`src/main.jl`) gathers the keywords common to every back end and passes
   them as positional arguments to `_pretty_table`, which validates them, checks that
   `backend` is in `_AVAILABLE_BACKENDS` (or `:auto`), and builds a `TableData`, which
   holds the data together with every table section (title, column labels, row labels,
   summary rows, footnotes, and so on) and the cropping information.
2. The `TableData` is wrapped in a `PrintingSpec`, which also carries the `IOContext`, the
   renderer (`:print` or `:show`), `show_omitted_cell_summary`, and `new_line_at_end`.
3. If `backend` is `:auto`, `_resolve_printing_backend` selects the back end from the type
   of the keyword `table_format` or, if it does not select one, from the type of the
   keyword `style`, falling back to `:text`. Each native table format and table style
   selects its back end through a method of `_backend_of`, except the ones of the text
   back end, which is selected by the fallback.
4. `_pretty_table` calls `_printing_backend(Val(backend), pspec; is_stdout, kwargs...)`,
   where `kwargs` holds only the keywords that `pretty_table` did not consume, i.e., the
   ones specific to the back end. `is_stdout` is `true` if the table is printed to
   `stdout`. Only the HTML and Typst back ends use it: the former displays the output as
   `HTML`, and the latter tries to display it as an image (see
   [Optional Extensions](@ref)).
5. The `_printing_backend` method of the back end calls
   `_resolve_generic_configurations`, which converts the backend-agnostic
   [`TableFormat`](@ref) and [`TableStyle`](@ref) to the native table format and table
   style, and then calls the back end print function `_<b>__print`. The text back end is
   the exception: its print function is `_text__print_table`, and its `_printing_backend`
   also converts the colors of the line designs of a [`TableFormat`](@ref) to the line
   faces of the text table style with `_text__merge_line_style_colors`, since the text
   table format only stores characters.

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

The back ends that produce text write it to the `IO` passed to `pretty_table`, and their
`_printing_backend` method returns `nothing`. `pretty_table(String, data; ...)` and
`pretty_table(HTML, data; ...)` capture that text. The back ends that produce a document
object instead return it from `_printing_backend`: the Excel back end returns the
`XLSX.XLSXFile`, the file name, or `nothing` if the table was written to a worksheet passed
by the user, and the Word back end returns the `WriteDocx.Table` or the file name. If a new
back end returns an object, update the comment in `_pretty_table` that lists such back ends
and document the return value in its docstring and documentation page.

The back ends that produce text must also honor two fields of the `PrintingSpec`:

- `new_line_at_end`: if it is `false`, remove the trailing newline of the output (the back
  ends render the table to a buffer and `chomp` it).
- `show_omitted_cell_summary`: if it is `true` and the table is cropped, print the summary
  returned by `_omitted_cell_summary(table_data, pspec)`, which is empty otherwise. Most of
  these back ends decorate it with the field `omitted_cell_summary` of the native table
  style (the HTML back end uses a CSS class instead).

The back ends that write a document ignore both fields.

## Naming Conventions and File Layout

Every back end follows the same conventions so that its objects can be found by name:

| Object                                     | Name                                         |
|:-------------------------------------------|:---------------------------------------------|
| Value of the keyword `backend`             | `:<b>`                                       |
| Private functions                          | `_<b>__name`                                 |
| Private constants                          | `_<UB>__NAME` (e.g., `_EXCEL__NO_DECORATION`) |
| Default table format and style             | `_DEFAULT_<UB>_TABLE_FORMAT`, `_DEFAULT_<UB>_TABLE_STYLE` |
| Native table format, borders, and style    | `<B>TableFormat`, `<B>TableBorders`, `<B>TableStyle` |
| Native highlighter                         | `<B>Highlighter`                             |
| Conversion of a `Face`                     | `<b>_decoration`                             |
| Conversion of a [`LineStyle`](@ref)        | `<b>_line_style`                             |
| Line presence macros                       | `@<b>__all_horizontal_lines`, etc.           |
| Public alias of `pretty_table`             | `pretty_table_<b>_backend`                   |
| Print options                              | `<B>PrintOptions`                            |

where `<UB>` is the back end name in uppercase (for example, `EXCEL`).

Not every back end has every object. The text back end renders faces directly and draws
its lines with characters. Hence, it has no `text_decoration`, no `text_line_style`, and no
`faces.jl`; its line designs are converted by the functions in `line_designs.jl`. The
Markdown back end cannot express table lines. Hence, it has no borders, no
`markdown_line_style`, no line presence macros, and no `TableLines` method (see
[Table Lines](@ref)). Add only the objects that the target format can express.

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
| `src/main.jl`                         | Add `:<b>` to `_AVAILABLE_BACKENDS`; add the `_printing_backend(::Val{:<b>}, ...)` method; export and define `pretty_table_<b>_backend`; escape the circular reference marker in `_circular_reference_str` if the back end emits raw markup (as LaTeX and Typst do) |
| `src/highlighter.jl`                  | Add `_<b>__native_highlighter` and `_<b>__native_highlighters`; list `<b>_decoration` in the docstring of `Highlighter` |
| `src/documentation.jl`                | Update the number and list of back ends, the options of the keyword `backend`, and the list of `pretty_table_*_backend` methods |
| `src/table_style.jl`, `src/types.jl`  | Update the lists of back ends and native types in the docstrings and comments |
| `src/precompile.jl`                   | Add a representative workload if the back end is in the core package |
| `ext/` and `Project.toml`             | Only for back ends that require another package          |
| `test/backends/<b>/*.jl`              | Back end tests                                            |
| `test/ext/`                           | Tests of an optional extension (see [Optional Extensions](@ref)) |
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

`ps.i` and `ps.j` identify the current cell in its section, and they are the indices
expected by the functions that receive them below:

- In the column label rows, `ps.i` is the index of the column label row.
- In the data rows, `ps.i` is the position of the data row in the table (1 for the first
  row), not the number of printed rows. Hence, it jumps over the omitted rows after the
  continuation row if the table is cropped in the middle (`vertical_crop_mode = :middle`).
- In a row group label, `ps.i` is the position of the first data row of the group.
- In the summary rows and in the footnotes, `ps.i` is the index of the summary row or of
  the footnote.
- In the data columns (column labels, data, summary row cells, and vertical continuation
  cells), `ps.j` is the position of the data column, which matches the printed data
  column because the table is only cropped at the right. It is 0 in the row number and
  row label columns and in the continuation column, and it has no meaning in the cells
  that span the table (title, subtitle, footnotes, and source notes).

Do not use `ps.i` and `ps.j` to locate the cell in the rendered output. Keep your own
counters instead (see [A Minimal Loop](@ref)).

### Row Sections

The row section `rs` is one of:

| Row section          | Rows                                                       |
|:---------------------|:-----------------------------------------------------------|
| `:table_header`      | Title and subtitle                                         |
| `:column_labels`     | Column label rows                                          |
| `:data`              | Data rows                                                  |
| `:row_group_label`   | Row group labels, which are printed between the data rows  |
| `:continuation_row`  | Row printed when the table is vertically cropped           |
| `:summary_row`       | Summary rows                                               |
| `:table_footer`      | Footnotes and source notes                                 |

Every row starts with the action `:new_row` and ends with `:end_row`. The cell actions are
emitted in between, from left to right. The three actions of a row group label row
(`:new_row`, `:row_group_label`, and `:end_row`) have the row section `:row_group_label`,
and the next data row has the row section `:data` again.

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

### Continuation Cells

The continuation cells have no content. The back end must handle the five continuation
actions in a dedicated branch before it handles the other cells, since
`_current_cell` throws an `ArgumentError` for all of them and `_current_cell_alignment`
throws for `:horizontal_continuation_cell` and `:diagonal_continuation_cell`. The back
ends print `⋮` in the vertical continuation cells, `⋯` in the horizontal one, and `⋱` in
the diagonal one (or the equivalent markup, such as `$\vdots$` in LaTeX). The constant
`_VERTICAL_CONTINUATION_CELL_ACTIONS` lists the three vertical actions, which are the only
ones whose alignment can be obtained with `_current_cell_alignment`.

### Cell Content

For any other cell action, obtain the cell content with
`_current_cell(action, ps, table_data)`.
It applies the formatters to the data cells and computes the summary rows. It also returns
three special values:

- a `MergeCells` object for the first cell of a merged column label. Its fields `i`, `j`,
  `column_span`, `data`, and `alignment` describe the merged cell. Render `cell.data` as
  the content and use `cell.alignment` as the alignment, instead of
  `_current_cell_alignment`. Use `_merged_cell_span(table_data, cell, ps.j)` to obtain the
  number of printed columns it spans, since the merged cell can be cropped;
- `_IGNORE_CELL` for the other cells covered by a merged column label. The back ends that
  merge cells skip them, whereas the back ends that cannot merge cells (such as Markdown)
  must still emit something to keep the table aligned;
- `_UNDEFINED_CELL` for a data cell whose element is not assigned (`#undef`).
  `_cell_to_str` renders it as `"#undef"`.

The cell content is any Julia object. Convert it to text with the helpers in
`src/misc.jl`:

- `_cell_to_str(cell, rctx, renderer, mime)` returns the rendered string and a `Bool`. If
  the renderer is `:show` and the cell can be shown in `mime` (for example,
  `MIME("text/html")`), the string is that representation and the `Bool` is `true`, which
  means that the string is already in the format of the back end and must not be escaped.
  Pass `nothing` as `mime` if the back end has no such representation.
- `_sprint_with_context(f, rctx, args...)` calls `f(io, args...)` and returns the output.
  The Excel back end uses it directly with `print` or `show(io, MIME("text/plain"), cell)`.

`renderer` must be `Val(:print)` or `Val(:show)`. Build it once per table with
`pspec.renderer === :show ? Val(:show) : Val(:print)` so that the calls are statically
dispatched. Allocate a single `RenderContext(pspec.context)` per table and reuse it for
every cell: it keeps the `IOContext` properties of the caller, including the ones used to
detect circular references in nested tables.

Handle the types the back end supports natively before falling back to the conversion to
text. For example, the Excel back end writes numbers and dates as native cell values and
styled strings as rich text. The styled strings are matched with `_StyledString` and split
into regions with `_face_regions`, which only exist in Julia 1.11 or newer. Hence, guard
those methods with `@static if VERSION >= v"1.11"`.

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
  so that `data[i, j]` works in them. `_get_data` returns the object passed by the user,
  not the internal wrapper, and it does not change during the loop. Hence, call it once
  before the loop.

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

A back end that must know the next row section when a row begins, for example to emit the
borders of a row before its cells as the HTML back end does, can call
`_next_row_section(table_data, rs, ps.i)` at `:new_row` instead. It returns `:data` after a
row group label, and `:table_footer` if the ruled area ends after the row, even if the
table has no footnotes or source notes.

### Two-Pass Back Ends

The column widths of a text-based table depend on every cell. Hence, the text and Markdown
back ends iterate twice: the first pass renders every cell to a matrix of strings and
computes the column widths, and the second pass prints the table. In both passes,
`_update_data_cell_indices(action, rs, ps, ir, jr)` updates the indices of the cell in the
matrices of rendered cells, which only count the printed rows and columns of each
section. Use this structure only if the output format requires it. The other back ends
render the table in a single pass.

### A Minimal Loop

The skeleton of the Excel back end loop is:

```julia
lines   = TableLines(table_format, table_data)
borders = table_format.borders

orig_data = _get_data(table_data.data)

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

    elseif action ∈ (
        :horizontal_continuation_cell,
        :diagonal_continuation_cell,
        :vertical_continuation_cell,
        :row_number_vertical_continuation_cell,
        :row_label_vertical_continuation_cell,
    )
        # Write the continuation mark at row `ir` and column `jr`. Notice that
        # `_current_cell` must not be called for these actions.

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
`ps.i` and `ps.j` because they count every printed row and column. Notice that `jr` is
incremented before an `_IGNORE_CELL` is skipped, so that it still counts the columns
covered by a merged cell.

## Table Lines

The back ends must not interpret the line presence fields of their table formats directly.
Instead, every native table format that has lines defines a method of `TableLines`, and the
back end queries the resulting object, so that all the back ends draw the lines at the same
places. A back end whose format cannot express table lines, such as Markdown, has no
`TableLines` method, borders, or line presence macros. Its table format only has the
options the format can express (for example, `line_before_summary_rows`), and its
conversion of [`TableFormat`](@ref) reads only the corresponding fields.

### The `TableLines` Method

`TableLines(tf, table_data)` resolves the line presence of the table format `tf` once per
table. Its method calls `_table_lines`, which reads the line presence fields shared by all
table formats from `tf` and receives the fields that exist only in some back ends as
keywords:

| Keyword                                    | Default                               | Used by     |
|:-------------------------------------------|:--------------------------------------|:------------|
| `horizontal_line_before_column_labels`     | `tf.horizontal_line_at_beginning`     | HTML        |
| `horizontal_lines_at_column_labels`        | `:none`                               | Text, Excel, Word |
| `horizontal_line_after_footnotes`          | `false`                               | HTML        |
| `horizontal_line_at_end`                   | `false`                               | HTML        |
| `suppress_vertical_lines_at_column_labels` | `false`                               | Text        |

The LaTeX and Typst back ends call `_table_lines(tf, table_data)` without keywords. The
Excel table format has a single field to select the lines between the column label rows,
which is mapped to the generic one:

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

The query functions return a line role, which is the name of a line design field (for
example, `:middle_line`), or `:none` if no line is drawn. The horizontal roles are
`top_line`, `header_line`, `middle_line`, and `bottom_line`, and the vertical ones are
`center_line` and `right_line`. In most back ends, the native borders object has a field
for each role, and the back end obtains the design with `getfield(borders, role)`. The
others map the roles differently:

- The LaTeX borders only have the horizontal rules, because the vertical lines are drawn
  by the column specification of the table environment. Hence, the LaTeX back end only
  uses the vertical queries to decide where a `|` is added to the column specifications
  (of the table and of each `\multicolumn`).
- The text back end stores the line designs of each role in the fields of
  `TextTableFormat` and draws them with the characters of `TextTableBorders`, resolved per
  role by `_text__resolve_table_lines`.

The available queries are:

- `_horizontal_line_after_row(lines, table_data, rs, next_rs, i)`: line between a row of the
  section `rs` and the next row of the section `next_rs`. Pass `rs = :table_header` for the
  line before the first row of the ruled area, even if the table has no title or subtitle.
  For the line after a footer row, pass `rs = next_rs = :table_footer` and the footnote
  index as `i`, or 0 for the source notes. The meaning of `i` in the other cases depends on
  the sections; see the docstring.
- `_line_between_column_label_rows(lines, table_data, rs, i)`: line after the column label
  row `i`, drawn under its unmerged cells.
- `_vertical_line_after_column(lines, table_data, column, j)`: line after a column, where
  `column` is `:row_number`, `:row_label`, `:data` (with the printed data column `j`),
  `:continuation`, or `:last` (the right edge of the table).
- `_vertical_line_after_cell(lines, table_data, action, j)`: line after the cell emitted
  by `action`. For a merged column label, `j` must be the last column it spans. A row group
  label spans the table, so the line after it is the line at its right edge.

Two lines are not returned by the queries. The back ends read them from the fields of the
`TableLines` object instead:

- `lines.vertical_line_at_beginning`: line at the left edge of the table, drawn with the
  design `left_line`.
- `lines.horizontal_line_at_merged_column_labels`: line under the merged column labels,
  drawn with the design `merged_header_cell_line` under the columns spanned by each merged
  cell.

Also, `_has_any_table_line(lines)` returns whether the table has at least one line, which
the HTML back end uses to decide whether the cell borders are collapsed.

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

If the native decoration is a vector, as in every back end but Markdown and text, the macro
`@_define_decoration_converters` creates the private converters after `<b>_decoration` is
defined:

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

The last argument of the macro is the element type of the native vector, which is used to
tell a single decoration from a vector with one decoration per column. If the native
decoration is not a vector, define these three functions by hand: the Markdown back end,
whose decoration is a `MarkdownStyle` structure, does so in
`src/backends/markdown/faces.jl`. The text back end has no conversion at all, since its
native decoration is the `Face` itself.

The native highlighter `<B>Highlighter` must be a subtype of `AbstractHighlighter` with the
fields `f` and `fd`:

- `f(data, i, j)` returns whether the cell `(i, j)` of `data` is highlighted;
- `fd(h, data, i, j)` returns the native decoration of the cell, where `h` is the
  highlighter itself.

It must have the constructors `<B>Highlighter(f, decoration)`, which stores the native
decoration and uses a default `fd` that returns it, and `<B>Highlighter(f, fd::Function)`,
since the conversion of the generic highlighter calls both. For the users, add also
constructors that accept a `Face`, a `Crayon`, and the keywords of `Face` (see
`ExcelHighlighter` in `src/backends/excel/types.jl`).

### Generic Highlighters

The generic [`Highlighter`](@ref) is converted to the native one in `src/highlighter.jl`:

```julia
_excel__native_highlighter(h::Highlighter) =
    _native_highlighter(ExcelHighlighter, excel_decoration, _excel__decoration, h)

_excel__native_highlighters(hs::Vector{AbstractHighlighter}) =
    _native_highlighters(_excel__native_highlighter, hs)
```

The back end converts the vector of highlighters once per table, before the loop, with
`_<b>__native_highlighters`. In the loop, the highlighters apply only to the `:data` cells.
A cell is highlighted by the first highlighter whose function `f` returns `true` when
called with `orig_data` and the indices returned by `_data_indices`, and its decoration is
obtained with `_<b>__highlighter_decoration`. The highlighter takes precedence over the
table style. Hence, apply its decoration after the style of the section.

### Table Style

The native table style has one field per table section with the native decoration. Its
fields `first_line_column_label` and `column_label` can also hold one decoration per
column. Hence, the back end must call `_check_column_label_styles` before the loop to
check the length of those vectors.

The fields shared with [`TableStyle`](@ref) must have the same names, since the conversion
of the generic style passes them as keywords (see
[Backend-Agnostic Table Format and Style](@ref)). The native style can have additional
fields, for example `omitted_cell_summary` or the faces of the table lines in the text back
end. If the target format cannot express a section decoration, the conversion must drop
it (as the Markdown back end does for `title`, `subtitle`, and the merged column labels),
and the back end documentation must say so.

## Backend-Agnostic Table Format and Style

The generic [`TableFormat`](@ref), [`LineStyle`](@ref), and [`TableStyle`](@ref) must be
converted to the native objects. The conversions live in `src/backends/<b>/table_format.jl`:

- `_backend_of(::Union{<B>TableFormat, <B>TableStyle}) = :<b>`, so that the native objects
  select the back end when `backend = :auto`.
- `<b>_line_style(line_style::LineStyle; default)`, an exported function that converts a
  line design to the native border design. A field of `line_style` that is `nothing` keeps
  the corresponding value of `default`, as far as the format can express it (the LaTeX back
  end, for example, only converts the field `style`). It is only called for a line design
  that sets at least one field.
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

  `_table_format_borders` builds the native borders positionally from their field names.
  Hence, every field of the native borders must have the name of a line design field of
  [`TableFormat`](@ref) (a subset of them is allowed, as in the LaTeX borders, which have
  no vertical lines). A field listed in the keyword `skip` keeps its default; the LaTeX
  back end uses it for `merged_header_cell_line`, whose design is a command to which the
  column range is appended. `_table_format_presence_fields` merges the line presence
  fields that the native table format has. A back end whose lines are not described by a
  borders object writes this conversion by hand (see `_text__table_format` and
  `_markdown__table_format`).
- `_<b>__table_style`, which returns a native table style unchanged, throws an
  `ArgumentError` for unsupported types, and converts a [`TableStyle`](@ref) with
  `<B>TableStyle(; _table_style_kwargs(style)...)`. Pass the fields the native style does
  not have in the keyword `drop` of `_table_style_kwargs`.

The line presence macros (for example, `@excel__all_horizontal_lines`) are defined in
`src/backends/<b>/helpers.jl` with `_line_presence_keywords`, which receives the shared
fields (`_HORIZONTAL_LINE_PRESENCE_FIELDS` and `_VERTICAL_LINE_PRESENCE_FIELDS`) and the
fields that exist only in the back end. A table format with every line presence field of
[`TableFormat`](@ref), like the HTML one, uses
`_TABLE_FORMAT_HORIZONTAL_LINE_PRESENCE_FIELDS` instead of the shared horizontal fields.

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

The back ends in a package extension follow the same pattern, split differently. The core
package defines the print options, but the keyword entry point `_<b>__print` is defined in
the extension (see [Extension](@ref)). It handles the keywords related to the output file
itself, which are not fields of the print options (for example, `filename`, `mode`,
`overwrite`, and `sheet` in the Excel back end), then checks and gathers the remaining
keywords and calls the `@noinline` method with the single positional signature, which is
also in the extension (`_excel__write_table!(sheet, pspec, opts)` in the Excel back end and
`_docx__render_table(pspec, opts)` in the Word back end).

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

The extension lives in `ext/PrettyTables<Name>Ext/`, with the module in the file of the
same name, where `<Name>` is the name of the back end or of the package it requires (for
example, `PrettyTablesExcelExt` for XLSX.jl and `PrettyTablesWriteDocxExt` for
WriteDocx.jl). It adds a more specific method to the fallback print function, so that
loading the package activates the back end:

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

The private functions of the core package are not exported. Hence, the extension imports
every one it uses explicitly (or qualifies it, as in `PrettyTables._excel__print`), and
changing the signature of one of them breaks the extension without any error in the core
package. Run the complete suite, which also runs the extension tests, after any change to
the shared internal API.

The core precompile workload cannot exercise the extension. Hence, the extension has its own
`precompile.jl` with a workload that writes a representative table.

If convenient, the extension can also add a method `pretty_table(::Type{T}, data;
kwargs...)` that returns the document object of the package (for example,
`pretty_table(XLSX.XLSXFile, data)` or `pretty_table(WriteDocx.Document, data)`). Remove
the keywords `backend` and `filename` from the ones passed by the user and set them last,
since the rightmost keyword wins when they are splatted.

### Optional Extensions

A back end in the core package can also have an optional extension that improves the
integration with another package without requiring it. The Typst back end, for example, is
in the core package, and `PrettyTablesTypstryExt` (a single file,
`ext/PrettyTablesTypstryExt.jl`) adds, when Typstry.jl is loaded:

- methods of `_typst__render_cell` and `_typst__is_raw_typst_cell` that emit the cells of
  type `TypstString` unchanged, specializing the generic methods of the core package;
- the method `pretty_table(::Type{Typst}, data; kwargs...)`, which selects the Typst back
  end if the user does not set another one; and
- its own function `_typst__display`, which the core function of the same name obtains
  with `Base.get_extension(PrettyTables, :PrettyTablesTypstryExt)` to display the table as
  an image when it is printed to `stdout`, returning `false` if the extension is not
  loaded.

The core package must work without the extension. Hence, define in the core package the
generic methods that the extension specializes, and obtain a function that only the
extension defines through `Base.get_extension`. Put the tests of the extension in
`test/ext/` and include them in the test set of the back end.

The HTML back end has a similar method in the core package,
`pretty_table(::Type{HTML}, data; kwargs...)` in `src/main.jl`, which resolves the back end
with `_resolve_printing_backend(kwargs; default = :html)`.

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
