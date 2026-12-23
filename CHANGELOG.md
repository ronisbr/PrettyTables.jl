PrettyTables.jl Changelog
=========================

Version 3.6.0
-------------

- ![Feature][badge-feature] Add the ODS back end (`backend = :ods`), which writes the table
  to an OpenDocument spreadsheet using
  [OpenDocumentSpreadsheets.jl](https://github.com/TimG1964/OpenDocumentSpreadsheets.jl).
  It mirrors the Excel back end: it supports the same keywords, sections, highlighters
  (`OdsHighlighter`), number formats (`OdsFormatter`), table format (`OdsTableFormat` and
  `OdsTableBorders`), and table style (`OdsTableStyle`), and the backend-agnostic
  `TableFormat` and `TableStyle`. The table is written to a new `ODSFile`, to a file when
  the keyword `filename` is set, or to an existing `Worksheet` passed in the keyword
  `sheet`. It is also available with `pretty_table(ODSFile, data; kwargs...)`.
- ![Info][badge-info] The documentation has a new developer guide, "Creating a Back End",
  which describes how a table reaches a back end, the printing iterator, the table lines,
  the styles and highlighters, and every file that must be changed to add a back end.
- ![Enhancement][badge-enhancement] The table lines are now selected by a system shared by
  all the back ends, which resolves the line presence fields of any table format once per
  table and selects the line that must be drawn between two rows or after a column. Hence,
  every back end draws the lines at the same places, and the following differences between
  the back ends were fixed.
- ![Bugfix][badge-bugfix] The line after the last printed data column is only controlled by
  `vertical_line_after_data_columns` in every back end. The LaTeX and Typst back ends also
  drew it when the column was in `vertical_lines_at_data_columns`, and the HTML back end did
  the same when the table was horizontally cropped.
- ![Bugfix][badge-bugfix] The Excel and Word back ends use the design `center_line` for the
  vertical lines between the data columns, like the other back ends and like the lines after
  the row number and row label columns. They used `middle_line`, which is the design of the
  horizontal lines inside the table.
- ![Bugfix][badge-bugfix] The lines between the column label rows, selected by
  `horizontal_lines_at_column_labels` in the text back end and by
  `horizontal_line_between_column_labels` in the Excel and Word back ends, use the design
  `header_line` in every back end. The Excel and Word back ends used `middle_line`.
- ![Bugfix][badge-bugfix] The line between the column labels and a row group label at the
  first data row is the line after the column labels. Hence, the text back end draws it with
  the design `header_line` instead of `middle_line`, like the other back ends. Moreover, the
  LaTeX and Typst back ends draw it when `horizontal_line_after_column_labels` is `false`
  and `horizontal_line_before_row_group_label` is `true`, like the other back ends.
- ![Bugfix][badge-bugfix] In the middle cropping, the HTML, LaTeX, and Typst back ends draw
  the line above the first row printed after the continuation row if the data row before it
  is in `horizontal_lines_at_data_rows`, like the text, Excel, and Word back ends.
- ![Bugfix][badge-bugfix] The bottom line of a table without data rows follows
  `horizontal_line_after_column_labels` and uses the design `bottom_line` in the Excel and
  Word back ends, like the other back ends. They followed `horizontal_line_after_data_rows`.
- ![Bugfix][badge-bugfix] The text back end drew wrong intersections in the line before the
  summary rows when `suppress_vertical_lines_at_column_labels` was `true` or when the last
  column label row had merged cells.
- ![Bugfix][badge-bugfix] The HTML back end draws the line selected by
  `horizontal_line_before_column_labels` between the title or subtitle and the first row of
  the ruled area even if the column labels are hidden.
- ![Info][badge-info] The HTML back end emits each line between two rows only once: as the
  top border of the row below if it is a row group label, the first summary row, or the
  first row after the title and subtitle, and as the bottom border of the row above
  otherwise. Moreover, the line at the beginning of a table without title and subtitle is
  emitted only in the `<table>` element, even if the first row is a row group label or a
  summary row. The rendered tables are unchanged because the collapsed borders merged the
  borders that were emitted twice. Similarly, the Excel and Word back ends set the line
  before a row group label as the top border of the label even if it is selected by
  `horizontal_lines_at_data_rows`.

Version 3.5.1
-------------

- ![Enhancement][badge-enhancement] Add support for XLSX.jl v0.13. (PRs [#325][gh-pr-325],
  [#326][gh-pr-326])

Version 3.5.0
-------------

- ![Feature][badge-feature] Add the Word back end (`backend = :docx`), which renders the
  table as a Word table using [WriteDocx.jl](https://github.com/PumasAI/WriteDocx.jl). It
  writes a `.docx` file when the keyword `filename` is set (an existing file is only
  replaced if `overwrite = true`) and otherwise returns the `WriteDocx.Table`, so that the
  table can be embedded in a larger document, also available with
  `pretty_table(WriteDocx.Table, data; kwargs...)` and
  `pretty_table(WriteDocx.Document, data; kwargs...)`. The documents created by the back end
  use Calibri as the default font, which can be changed with the keyword `default_font`. The
  back end supports the sections, the highlighters (`DocxHighlighter`), the table format
  (`DocxTableFormat` and `DocxTableBorders`), the table style (`DocxTableStyle`), and the
  column widths (`data_column_widths`, `minimum_data_column_widths`, and
  `maximum_data_column_widths`), as well as the backend-agnostic `TableFormat` and
  `TableStyle`. Footnote markers become superscript text runs and each region of a styled
  string becomes a text run with the attributes of its face. The functions `docx_decoration`
  and `docx_line_style`, the macros `@docx__all_horizontal_lines`,
  `@docx__all_vertical_lines`, `@docx__no_horizontal_lines`, and `@docx__no_vertical_lines`,
  and the function `pretty_table_docx_backend` are exported.
- ![Feature][badge-feature] Add the keyword `line_breaks` to the Typst back end. If `true`,
  the line breaks in the cells are rendered as Typst line breaks. Otherwise, they are
  escaped as in the other back ends, whereas they were emitted as raw line break characters.
- ![Feature][badge-feature] Add support for `StyledStrings.Face` as the decoration of the
  text back end. Every field of `TextTableStyle` and the decoration of `TextHighlighter` are
  now faces, and crayons are still accepted and converted to the equivalent faces. The
  keyword constructor `TextHighlighter(f; kwargs...)` accepts the keywords of both `Face`
  and `Crayon`. StyledStrings.jl is now a dependency, it is re-exported, and `Face` and
  `SimpleColor` are exported.
- ![Feature][badge-feature] Add `Highlighter`, a highlighter defined by a `Face` that works
  with every back end, and the supertype `AbstractHighlighter` of all the highlighters. The
  keyword `highlighters` accepts any vector of `AbstractHighlighter`.
- ![Feature][badge-feature] Accept a `Face` in every keyword of `HtmlTableStyle`,
  `LatexTableStyle`, `MarkdownTableStyle`, `TypstTableStyle`, and `ExcelTableStyle`, which
  is converted to the decoration of the back end at construction. The conversion functions
  `html_decoration`, `latex_decoration`, `markdown_decoration`, `typst_decoration`, and
  `excel_decoration` are exported.
- ![Feature][badge-feature] Render the styled strings of StyledStrings.jl in every back end
  (Julia 1.11 or newer). The regions of the string are decorated with their faces using the
  conversion of each back end. The HTML back end now renders them with `html_decoration`
  instead of the HTML writer of StyledStrings.jl.
- ![Feature][badge-feature] Convert styled strings to Excel's rich text format
  (`XLSX.RichTextString`), where each region of the string becomes a run with the font
  attributes of its face. Backgrounds are dropped because Excel does not support per-run
  fills, and a string whose regions carry no font attributes is still written as plain
  text.
- ![Feature][badge-feature] Add the backend-agnostic table format `TableFormat` and the
  line design `LineStyle`, allowing the user to configure the table lines (presence and
  design) once for every back end. The keyword `table_format` now accepts `TableFormat` in
  every back end: each set field overrides the corresponding field of the back end default
  format, and every field left as `nothing` keeps the back end default. The conversion
  functions `latex_line_style`, `typst_line_style`, and `excel_line_style` are exported.
- ![Feature][badge-feature] Add the backend-agnostic table style `TableStyle`, which
  describes the decoration of each table section with a `Face`. The keyword `style` now
  accepts `TableStyle` in every back end with the same sparse override semantics as
  `TableFormat`: each set field overrides the corresponding field of the back end default
  style.
- ![Feature][badge-feature] Allow customizing each table line independently in the text
  back end. `TextTableFormat` now has the fields `top_line`, `header_line`,
  `merged_header_cell_line`, `middle_line`, `bottom_line` (accepting the new exported
  object `TextTableLine`), `left_line`, `center_line`, and `right_line` (accepting a
  `Char`), which sparsely override the characters in `borders` for a single line.
  `TextTableStyle` now has line faces with the same names to style each line
  independently, falling back to `table_border` when unset. The line design fields of
  `TableFormat` are now fully supported by the text back end: each `LineStyle` is mapped
  to Unicode box-drawing characters, the intersections between the lines are selected
  automatically from the crossing designs, and the line design colors are converted to the
  line faces of the style.
- ![Feature][badge-feature] Add the border configuration to the HTML back end.
  `HtmlTableFormat` now has the field `borders` (the new exported object
  `HtmlTableBorders`, whose line roles are CSS `border` shorthand strings) and the same
  line presence fields as the other back ends, plus three HTML-only ones
  (`horizontal_line_before_column_labels`, `horizontal_line_after_footnotes`, and
  `horizontal_line_at_end`) since the HTML back end places the title inside the ruled area
  and draws the line at the end of the table with a dedicated field. As in the text back
  end, the footnotes and source notes are outside the ruled area: the line at the end of
  the table is drawn after the last summary or data row, before them, and the vertical
  lines at the edges of the table are hidden in their cells. The line after the last row
  of the ruled area uses the bottom line style, as in the other back ends. The lines are
  emitted as inline styles in the table elements, so they are applied in any rendering
  mode instead of only when `stand_alone = true`. Every line is disabled by default,
  keeping the default output free of border decoration. The macros
  `@html__all_horizontal_lines`, `@html__all_vertical_lines`, `@html__no_horizontal_lines`,
  and `@html__no_vertical_lines` and the conversion function `html_line_style` are
  exported, and the HTML back end now fully supports the backend-agnostic `TableFormat`.
- ![Feature][badge-feature] Add the backend-agnostic macros `@all_horizontal_lines`,
  `@all_vertical_lines`, `@no_horizontal_lines`, and `@no_vertical_lines`, which return the
  keyword arguments to show or suppress every line in `TableFormat`, mirroring the
  per-backend macro quadruples. `TableFormat` also gained the presence fields
  `horizontal_line_before_column_labels`, `horizontal_line_after_footnotes`, and
  `horizontal_line_at_end`, which are only honored by the HTML back end and silently
  ignored by the others.
- ![Feature][badge-feature] Accept a `Face`, a `Crayon`, and the keywords of both in the
  constructors of `HtmlHighlighter`, `LatexHighlighter`, `MarkdownHighlighter`,
  `TypstHighlighter`, and `ExcelHighlighter`, converting the face with the decoration
  function of the back end, exactly like `Highlighter` and `TextHighlighter`. Every table
  style, including `TableStyle`, also accepts a `Crayon` wherever it accepts a `Face`.
- ![Feature][badge-feature] Export the native decoration types `HtmlPair`, `TypstPair`, and
  `LatexEnvironments`, like `ExcelPair`.
- ![Feature][badge-feature] Select the back end from a native table style (for example,
  `style = HtmlTableStyle()`) when `backend = :auto` and the table format does not select
  one. Passing the style or the table format of another back end now throws an
  `ArgumentError` with a clear message instead of a `MethodError`.
- ![Info][badge-info] The HTML back end draws no lines by default: every line presence
  field of `HtmlTableFormat` defaults to `false` (or `:none`), and the default output has
  no border decoration (no inline borders, no `border-collapse`, and no `<colgroup>`
  elements), keeping the table appearance fully customizable with CSS. The default `css`
  of `HtmlTableFormat` no longer contains border rules, so a stand-alone table is also
  rendered without borders unless lines are enabled. The underline of merged column labels
  moved from the defaults of `first_line_merged_column_label` and `merged_column_label` in
  `HtmlTableStyle` to the field `horizontal_line_at_merged_column_labels` of
  `HtmlTableFormat`, which is disabled by default like the other lines. A fully ruled
  table can be obtained with
  `HtmlTableFormat(; @html__all_horizontal_lines, @html__all_vertical_lines)`.
- ![Info][badge-info] The conversion of `TableFormat` and `TableStyle` is a best effort:
  the Markdown back end only supports `horizontal_line_before_summary_rows` and ignores
  the style fields its style type does not have, and the LaTeX back end ignores the line
  width and color. With `backend = :auto`, a `TableFormat` does not select a back end and
  the text back end is used.
- ![Enhancement][badge-enhancement] Precompile the most common keywords, the predefined
  formatters, the matrices with elements of type `Any`, the vectors with missing values,
  `pretty_table(HTML, data)`, and the `String` output with a custom style. For example,
  the time to print the first table with `fmt__printf` was reduced from about 170 ms to
  about 24 ms, with a title from about 42 ms to about 21 ms, and with
  `pretty_table(HTML, data)` from about 55 ms to about 24 ms. The time to load the package
  increased by about 2 ms.
- ![Enhancement][badge-enhancement] Compile the text back end only once for all the
  specifications of the lines at the column labels, data rows, and data columns (`:all`,
  `:none`, or a vector of indices) and for all the combinations of optional sections. For
  example, the time to print the first table with row labels, summary rows, and hidden
  column labels was reduced from about 100 ms to about 83 ms, and the compiled package is
  about 0.5 MB smaller.
- ![Enhancement][badge-enhancement] Compile the preprocessing of the table only once for all
  the types of the formatters, summary rows, cell alignments, row labels, and column labels.
  For example, the time to print the first table with a new formatter function was reduced
  from about 115 ms to about 45 ms, and with symbols as column labels, from about 115 ms to
  about 30 ms.
- ![Enhancement][badge-enhancement] Load REPL.jl only in Julia 1.11 and 1.12, where it avoids
  a long precompilation time. In Julia 1.13 or newer, this change reduces the time to load
  the package by about 50 ms.
- ![Enhancement][badge-enhancement] `TextTableStyle` is now a mutable structure with constant
  fields, reducing the time to print the first table with a custom text style from about
  160 ms to about 40 ms. The equality and the hash still consider its fields.
- ![Enhancement][badge-enhancement] Avoid the invalidation of the compiled code of the
  package when other packages define new string types or conversions to `String`, which
  forced the text back end to be compiled again. For example, the time to print the first
  table after loading InlineStrings.jl (a dependency of CSV.jl) was reduced from about
  700 ms to about 30 ms.
- ![Enhancement][badge-enhancement] Render the escape sequences of the style of the text back
  end when the style is created instead of once per cell.
- ![Enhancement][badge-enhancement] Reduce the time to print the first table. Each back end
  now gathers its keywords in an options structure and compiles its rendering body once,
  so a set of keywords not seen before (for example, `line_breaks = true`) costs a few
  milliseconds instead of 150 to 230 ms in Julia 1.12, and a new highlighter vector type or
  width keyword type no longer compiles the rendering body again. The keyword constructors
  of `TextTableStyle`, `TextHighlighter`, and `Highlighter` are compiled once for every set
  of keywords, and the data accessors are no longer specialized on the table type where it
  does not pay off.
- ![Enhancement][badge-enhancement] Emit the vertical lines of the HTML back end as the
  borders of `<col>` elements and the horizontal lines as the borders of the `<tr>`
  elements instead of inline borders in every cell. Since the table borders are collapsed,
  the rendering is the same, but the output of a large table is about 40% smaller and it is
  rendered faster. The line under a merged column label stays in the cell.
- ![Enhancement][badge-enhancement] Keep the back end default for every unset aspect of a
  `LineStyle` in the HTML, Typst, and Excel back ends. For example,
  `TableFormat(; top_line = LineStyle(; color = :red))` now keeps the default width of the
  top line instead of resetting it to the thinnest one. The conversion functions
  `html_line_style`, `typst_line_style`, `excel_line_style`, and `latex_line_style` accept
  the keyword `default` with the default line design.
- ![Enhancement][badge-enhancement] Cover the lines between the column label rows and under
  the merged column labels in `@text__all_horizontal_lines` and
  `@text__no_horizontal_lines`, like the macros of the other back ends cover their
  backend-specific fields.
- ![Enhancement][badge-enhancement] Validate the positional constructor of `LineStyle`
  exactly like the keyword constructor.
- ![Enhancement][badge-enhancement] Convert the general `Highlighter` to the native
  highlighter of the back end once per printed table. `Highlighter` is now immutable and
  it can be shared between tasks.
- ![Info][badge-info] The conversion from `Crayon` to `Face` is lossy: the attributes
  `blink`, `conceal`, and `reset` are dropped with a warning shown once per session, the
  attributes explicitly turned off (for example, `bold = false`) and the default color of
  the terminal are omitted because every styled segment starts after a reset, `bold` has
  priority over `faint` when both are set, and the colors of the 256-color palette (except
  the 16 system colors) are converted to 24-bit colors, which requires a terminal with
  24-bit color support.
- ![Info][badge-info] The line character fields of `TextTableFormat` are placed after the
  other fields, and `TextTableFormat` and `HtmlTableFormat` keep positional constructors
  with the fields of v3.4.8. Hence, the code that builds those objects positionally keeps
  working. The decoration converters of the HTML, LaTeX, Typst, and Excel styles also
  accept any vector, like the constructors of v3.4.8 did.
- ![Enhancement][badge-enhancement] Accept any real number in the keywords
  `data_column_widths`, `minimum_data_column_widths`, and `maximum_data_column_widths` of
  the Excel back end, which previously required `Float64` values.
- ![Info][badge-info] PrettyTables.jl now requires StringManipulation.jl v0.6.1.
- ![Breaking][badge-breaking] `maximum_number_of_columns = 0` now crops the table to zero
  data columns, printing only the continuation column, exactly like
  `maximum_number_of_rows = 0` does for the rows. Previously, it meant "no limit", which is
  still the meaning of a negative value (the default).
- ![Breaking][badge-breaking] A dictionary that complies with the Tables.jl API (e.g., a
  dictionary of column vectors with `Symbol` or `String` keys) is now printed as a table,
  like any other Tables.jl source, instead of a two-column table with its keys and values.
  The other dictionaries are still printed as keys and values.
- ![Enhancement][badge-enhancement] Validate every alignment symbol, throwing an
  `ArgumentError` if it is not `:l`, `:c`, `:r`, or `:n` (or their uppercase versions).
  Invalid symbols were silently accepted, misaligning the cells in the text back end. The
  uppercase symbols now work in every back end, and the text back end renders `:n` as left
  alignment.
- ![Bugfix][badge-bugfix] Document the macro `@latex_cell_str` and the function
  `printable_cell_text` of the custom text cell API, whose docstrings were written as raw
  strings without `@doc` and, hence, were not registered.
- ![Bugfix][badge-bugfix] Escape the plain text of every cell in the HTML back end when the
  renderer is `:print`. A string whose type can be shown as HTML, such as a view into a
  styled string, was emitted without escaping, allowing the injection of HTML code.
  Furthermore, the views into styled strings are now rendered as styled strings in every
  back end.
- ![Bugfix][badge-bugfix] Use the same border for each horizontal line in the HTML, LaTeX,
  and Typst back ends: `top_line` for the line before the first row after the title and
  subtitle, `header_line` only for the line after the column labels, and `middle_line` for
  the lines around the row group labels. The LaTeX back end used `header_line` for the line
  after the title and after the row group labels, and the HTML back end used it for the
  line before the column labels.
- ![Bugfix][badge-bugfix] The HTML back end no longer draws the line after the last data row
  when `horizontal_lines_at_data_rows` contains it. As in the other back ends, this line is
  only drawn if `horizontal_line_after_data_rows` is `true`.
- ![Bugfix][badge-bugfix] Escape the row group labels in the Markdown back end. A `|` in a
  label added a column to the table.
- ![Bugfix][badge-bugfix] Escape the stubhead label and the row number column label in the
  Markdown back end, as the column labels.
- ![Bugfix][badge-bugfix] Always crop the custom text cells to the column width. A custom
  cell in the shrinkable column crossed the column border if the maximum column width was
  larger than the shrunk width.
- ![Bugfix][badge-bugfix] Erase the last line of the previous table when overwriting the
  display with a text table that does not end with a new line. The characters of this line
  that were not overwritten remained in the display.
- ![Bugfix][badge-bugfix] Escape the line breaks in the text of `UrlTextCell`, which is
  always rendered in a single line. A line break broke the table row.
- ![Bugfix][badge-bugfix] Consider the continuation column when shrinking the shrinkable
  column of a text table. The column was not shrunk enough, and the display cropped the
  continuation column and the right border.
- ![Bugfix][badge-bugfix] Assume the minimum width of the columns (three characters) when
  limiting the number of rendered columns of a text table to the display width. The limit
  assumed five characters per column, omitting narrow columns that fit in the display.
- ![Bugfix][badge-bugfix] Keep at least one display line when `reserved_display_lines` is
  equal to or larger than the display height in the text back end. The reserved lines were
  ignored in this case, printing a taller table than when reserving fewer lines.
- ![Bugfix][badge-bugfix] Equalize the widths of the text data columns before cropping the
  cells to the fixed widths. The cells of the columns widened by `equal_data_column_widths`
  remained cropped to their fixed widths.
- ![Bugfix][badge-bugfix] Treat a display width equal to 0 as unlimited when drawing the
  intersections of the horizontal lines in the text back end, as documented. The
  intersections were replaced by the line character.
- ![Bugfix][badge-bugfix] Give `fixed_data_column_widths` precedence over
  `maximum_data_column_widths` in the text back end, as documented. The cells of a column
  with a fixed width were still cropped to its maximum width.
- ![Bugfix][badge-bugfix] Handle the merged column labels when
  `column_label_width_based_on_first_line_only` is `true` in the text back end. The merged
  labels after the first line widened the columns and were cropped to the width of a single
  column.
- ![Bugfix][badge-bugfix] Widen the text table to fit the printed row group labels,
  distributing the additional width among the data columns without a fixed width. If no
  column can be widened, the label is cropped. A long label crossed the right border of the
  table.
- ![Bugfix][badge-bugfix] Compute the width of the row group labels in the text back end
  considering only the vertical lines drawn at the edges of the table, and draw the line at
  the right edge of the labels only if the other rows have it. The right border of the
  labels was shifted when the table had no vertical line at the beginning or at the end.
- ![Bugfix][badge-bugfix] Reset the style of the horizontal lines of the text back end that
  are cropped at the display edge. The style leaked into the rest of the output.
- ![Bugfix][badge-bugfix] Reset the cropping of the custom text cells when they fit in the
  column. The cropping of a line was applied to the other lines of the cell, and the one of
  a position was applied to the other positions of the same cell object.
- ![Bugfix][badge-bugfix] Keep the middle cropping of text tables with line breaks if the
  display does not limit the number of printed rows. It was always replaced by the bottom
  cropping when the table had to fit in the display.
- ![Bugfix][badge-bugfix] Consider the line of the omitted cell summary when fitting a text
  table whose data columns are omitted in the display height. It was only considered if
  data rows were also omitted, making the table one line taller than the display.
- ![Bugfix][badge-bugfix] Count exactly the lines drawn by the text back end when fitting the
  table in the display height. The table could use more lines than available, e.g., with
  row group labels after rows with horizontal lines, in the middle cropping, with lines at
  the merged column labels, or with line breaks, and it could be cropped although it fit,
  e.g., with a row group label at the first row or with line breaks.
- ![Bugfix][badge-bugfix] Do not draw the line before a row group label at the first row of
  the text back end when the column labels are hidden. It was drawn right after the top
  line, which now has no intersections because the label spans the entire table.
- ![Bugfix][badge-bugfix] Use the data row indices to draw the horizontal lines around the
  row group labels in the middle cropping of the text back end. The lines were drawn after
  the wrong rows.
- ![Bugfix][badge-bugfix] Fix the line after the continuation row in the middle cropping of
  the text back end. The line after the data rows was drawn before the data rows printed
  after the continuation row, and a row group label after the continuation row was preceded
  by two lines.
- ![Bugfix][badge-bugfix] Escape the sequences `--`, `---`, and `...` in the Typst back end,
  which Typst converted into dashes and an ellipsis.
- ![Bugfix][badge-bugfix] Escape a `.` or `(` right after a component in the Typst back
  end, such as the footnote superscript or a styled region of a styled string. Typst parsed
  it as a field access or a function call on the component, breaking the document.
- ![Bugfix][badge-bugfix] Escape the double quotes and backslashes of the `Markdown.MD`
  cells in the Typst back end, which are emitted inside string literals.
- ![Bugfix][badge-bugfix] Escape the slashes in the Typst back end, since `//` and `/*`
  started a comment that broke the document, and the markups that Typst recognizes at the
  beginning of a cell (headings, lists, and term lists).
- ![Bugfix][badge-bugfix] Keep the leading and trailing white spaces of a cell outside the
  style markers in the Markdown back end. Markdown does not recognize emphasis markers next
  to a white space, showing them literally.
- ![Bugfix][badge-bugfix] Consider the summary rows in the column widths of the Markdown
  back end when the table has no data rows.
- ![Bugfix][badge-bugfix] Print the header separator of the Markdown back end before the
  first row of the table body when the column labels are hidden. It was missing if the
  table began with the continuation row or the summary rows and printed after the first row
  group label.
- ![Bugfix][badge-bugfix] Print the omitted cell summary in the Markdown back end when the
  column labels are the last row of the table.
- ![Bugfix][badge-bugfix] Always escape the pipes in the Markdown back end, including in
  `Markdown.MD` cells and when `allow_markdown_in_cells` is `true`, unless they are already
  escaped. A pipe split the table cell.
- ![Bugfix][badge-bugfix] Do not escape the Markdown characters inside code spans in the
  Markdown back end, which render their content verbatim, except the pipe. The code span
  delimiter is now longer than any sequence of backticks in the content.
- ![Bugfix][badge-bugfix] Place the footnote references after the style of the cells in the
  Markdown back end, as in the row numbers. Inside a code span, such as in the default style
  of the column labels after the first line, the references did not work.
- ![Bugfix][badge-bugfix] Keep the lower column label rows of the columns under a merged
  cell in the Markdown back end. The entire column label was replaced by the fill that
  represents the merged cell.
- ![Bugfix][badge-bugfix] Escape `|` and `"` as `\textbar{}` and `\textquotedbl{}` in the
  LaTeX back end. Under the default OT1 font encoding, they were typeset as `—` and `”`.
- ![Bugfix][badge-bugfix] Align the source notes with `source_note_alignment` in the LaTeX
  back end. They were aligned with `footnote_alignment`.
- ![Bugfix][badge-bugfix] Always escape the title, subtitle, row group labels, footnotes,
  and source notes in the HTML back end. As documented, `allow_html_in_cells` only applies
  to the table cells, but it also disabled the escaping of those sections.
- ![Bugfix][badge-bugfix] Place the continuation row in the table body of the HTML back end
  when no data row is printed. It was placed in the table head.
- ![Bugfix][badge-bugfix] Close the table header of the Typst back end after the column
  labels. When no data row was printed, the continuation row, the omitted cell summary, and
  the table footer were placed inside it.
- ![Bugfix][badge-bugfix] Keep the insertion order of the CSS properties of the same family
  (e.g., `border` and `border-bottom`) in the HTML back end, so that a shorthand property in
  the user style overrides the longhand properties set by the back end. The properties were
  sorted by name, placing the shorthand before its longhands.
- ![Bugfix][badge-bugfix] Keep the line breaks of `Markdown.MD` cells in the HTML back end,
  preserving the content of code blocks, and replace them with spaces in the LaTeX and
  Markdown back ends (or with `<br>` if `line_breaks` is `true` in the Markdown back end).
  They were removed, joining the words of different lines.
- ![Bugfix][badge-bugfix] Apply only the style of the merged cells to the merged column
  labels in the HTML and Typst back ends, as in the other back ends. The style of the column
  labels was also applied, overriding it. The default style of the merged cells is now bold
  in the first line of the column labels (HTML and Typst) and in the other lines (Typst),
  keeping the default appearance of the tables.
- ![Bugfix][badge-bugfix] Write the cell content verbatim in the HTML back end. The
  minification removed the line breaks and the leading spaces of each line of the content,
  whereas the indentation added spaces to them, corrupting, for example, `<pre>` elements.
- ![Bugfix][badge-bugfix] Escape the style properties in the HTML back end. A quote in a
  property, such as a quoted font family, closed the `style` attribute.
- ![Bugfix][badge-bugfix] Escape the attribute values, such as the column label titles, as
  HTML attributes in the HTML back end. They were escaped as Julia strings, doubling the
  backslashes and showing the line breaks as `\n`.
- ![Bugfix][badge-bugfix] Emit the HTML, LaTeX, or Typst representation of a cell unchanged
  when the renderer is `:show`, instead of escaping it.
- ![Bugfix][badge-bugfix] Validate the length of the vectors with one column label style
  per column in the Typst back end and in the Excel and Word extensions, like the other back
  ends do. A shorter vector used to throw a `BoundsError`, whereas the extra styles of a
  longer vector were silently ignored.
- ![Bugfix][badge-bugfix] Pass the indices of the cell in the data object to every user
  function (formatters, highlighters, cell alignment functions, and Excel formatters).
  Previously, they received the 1-based position of the cell in the printed table, making
  `data[i, j]` throw or return the wrong value for data with arbitrary axes, such as
  `OffsetArray`s, whereas the summary row functions already received the data indices.
- ![Bugfix][badge-bugfix] Fix the outer lines of the Excel back end, which were drawn around
  the footnotes and the source notes instead of only around the content of the table.
- ![Bugfix][badge-bugfix] Fix the line before the row group labels in the Excel back end,
  which was drawn even if `horizontal_line_before_row_group_label` was `false`.
- ![Bugfix][badge-bugfix] Fix the width of the continuation column in the Excel back end,
  which used the widths configured for the first hidden data column.

Version 3.4.8
-------------

- ![Enhancement][badge-enhancement] Remove a type instability when creating the default
  column labels for vectors and matrices.
- ![Bugfix][badge-bugfix] Fix the Excel formatters on numeric cells. The formats were
  applied before the cell value was assigned, and XLSX.jl resets integer-like number
  formats such as `"#,##0"` to `"General"` in that case. (Issue [#318][gh-issue-318])
- ![Bugfix][badge-bugfix] Fix an error when an Excel formatter uses a purely numeric format
  string such as `"0"` (a format code) or `"39"` (a built-in format ID).

Version 3.4.7
-------------

- ![Enhancement][badge-enhancement] Add support for StringManipulation.jl v0.5.

Version 3.4.6
-------------

- ![Enhancement][badge-enhancement] Render each cell only once in the text back end.
  Previously, the printing pass fetched the cells again, running the formatters and the
  summary row functions twice per cell.
- ![Enhancement][badge-enhancement] Skip the `isassigned` check for arrays with an
  `isbits` element type since they can never hold undefined references, halving the number
  of accesses to the user data.
- ![Enhancement][badge-enhancement] Keep the fast access path of row tables when a cell
  contains an undefined reference. Previously, a single undefined cell downgraded every
  subsequent access to the slower iterator path.
- ![Enhancement][badge-enhancement] Reuse a rendering buffer across the entire table in
  all back ends, meaning that converting a cell to a string now pays for a single
  allocation instead of three.
- ![Enhancement][badge-enhancement] Add a fast path for string cells rendered with the
  default `:print` renderer in the HTML, LaTeX, Markdown, and Typst back ends, avoiding an
  unnecessary `sprint` per cell.
- ![Bugfix][badge-bugfix] Fix a crash in the text back end when merged column labels were
  used together with `show_column_labels = false`.
- ![Bugfix][badge-bugfix] Fix a crash in the text and Markdown back ends when a table with
  rows but no columns was printed with summary rows.
- ![Info][badge-info] Fix typos and outdated keyword references in the documentation.

Version 3.4.5
-------------

- ![Info][badge-info] Some unnecessary files were removed.

Version 3.4.4
-------------

- ![Enhancement][badge-enhancement] Fetch the column only once per data cell when printing
  tables that use the Tables.jl column access, halving the dynamic column lookups.
- ![Enhancement][badge-enhancement] Evaluate the alignment anchor regexes only once per
  line by caching the matches found in the first pass.
- ![Enhancement][badge-enhancement] Avoid materializing the lazy iterator that creates the
  default summary row labels.
- ![Enhancement][badge-enhancement] Obtain the object passed to the highlighters once
  before the printing loop instead of once per data cell in the text, HTML, Markdown, and
  Typst back ends.
- ![Enhancement][badge-enhancement] Reduce the number of allocations in the text back end
  when printing horizontal lines and cells with line breaks.
- ![Enhancement][badge-enhancement] Build the HTML tags by streaming into a buffer instead
  of concatenating several intermediate strings per cell. The user style vector is also no
  longer sorted in place when creating the table tag.
- ![Enhancement][badge-enhancement] Reduce the number of allocations per cell in the Typst
  and Excel back ends.
- ![Bugfix][badge-bugfix] Fix a false positive in the circular reference check. The same
  object printed in two different cells of an outer table was rendered as
  `#= circular reference =#` the second time.
- ![Bugfix][badge-bugfix] Fix the footnotes at summary row labels. They were only matched
  if the user passed the column index 0, and the text and Markdown back ends never
  rendered their markers.
- ![Bugfix][badge-bugfix] Show the omitted cell summary in the HTML, LaTeX, Markdown, and
  Typst back ends when `maximum_number_of_rows` is 0.
- ![Bugfix][badge-bugfix] Fix an error when using `show_first_column_label_only` together
  with merged cells in the additional column label rows.
- ![Bugfix][badge-bugfix] Fix crashes in the text back end when using
  `shrinkable_data_column` or `column_label_width_based_on_first_line_only` together with
  `show_column_labels = false`.
- ![Bugfix][badge-bugfix] Crop merged column labels in the text back end considering the
  entire merged span instead of only their first column when using
  `fixed_data_column_widths` or `maximum_data_column_widths`.
- ![Bugfix][badge-bugfix] Stop reserving a display line for a horizontal line at the last
  column label row, which is never drawn, when fitting the table vertically in the text
  back end.
- ![Bugfix][badge-bugfix] Fix the LaTeX `\multicolumn` column descriptors. The alignment
  symbols are now normalized, the vertical line at the left of the cell is no longer
  duplicated, and the borders at the table edges are kept.
- ![Bugfix][badge-bugfix] Terminate the omitted cell summary row with `\\` in the LaTeX
  back end when footnotes or source notes follow it. Otherwise, the document was invalid.
- ![Bugfix][badge-bugfix] Fix the `LatexHighlighter` keyword constructor, which always
  threw a `MethodError`.
- ![Bugfix][badge-bugfix] Fix the tag order in stand-alone HTML documents. The
  `<meta charset>` tag was emitted before `<head>`, and the div that wraps the table was
  closed after `</html>`.
- ![Bugfix][badge-bugfix] Keep the line breaks in raw HTML cells when using
  `allow_html_in_cells = true` without `line_breaks`.
- ![Bugfix][badge-bugfix] Apply the Markdown `row_number` style, which was documented with
  a bold default but never used.
- ![Bugfix][badge-bugfix] Escape the Markdown characters in the title and subtitle, and
  allow rendering them as plain text by setting the heading level to 0.
- ![Bugfix][badge-bugfix] Fix the Typst escaping. The style property values are no longer
  markup-escaped, and the non-printable characters are emitted using the `\u{...}` escape
  sequence instead of the invalid `\xNN` and `\uNNNN` forms.
- ![Bugfix][badge-bugfix] Render all the footnote numbers of a Typst cell inside the same
  superscript.
- ![Bugfix][badge-bugfix] Fix the Typstry.jl integration when PrettyTables.jl is used
  outside the REPL, and fall back to the plain output when the current display cannot
  render images.
- ![Bugfix][badge-bugfix] Fix an error in the Excel back end when printing tables without
  data and summary rows.
- ![Bugfix][badge-bugfix] Apply the Excel highlighters after the section style so that
  their decoration is no longer overwritten, matching the other back ends.
- ![Info][badge-info] Fix several documentation errors, including the `MergeCells` field
  names, the missing `:typst` and `:excel` back ends in the lists, the documented default
  of the `backend` keyword, wrong style field names, and the Excel back end documentation
  that was not included in the package.

Version 3.4.3
-------------

- ![Enhancement][badge-enhancement] Make printing a cropped view of a table independent of
  the number of rows in the source table.
- ![Enhancement][badge-enhancement] Speed up `fmt__round` by skipping the non-numeric cells
  instead of relying on exception control flow.
- ![Enhancement][badge-enhancement] Avoid running the printing state iterator twice per
  action in the text, LaTeX, Typst, and Excel back ends.
- ![Enhancement][badge-enhancement] Stop retrying `Tables.subset` on every row when the row
  table does not support it.
- ![Enhancement][badge-enhancement] Parameterize `ColumnTable` and `RowTable` so that the
  cell access is no longer dynamically dispatched.
- ![Enhancement][badge-enhancement] Reduce the number of allocations per cell in the text
  back end.
- ![Enhancement][badge-enhancement] Reduce the time to first print, notably for
  `pretty_table(String, ...)`, `show(::IO, ::PrettyTable)`, and the first Excel export.
- ![Bugfix][badge-bugfix] Escape all the Typst metacharacters in a cell. Previously, only
  `#` was escaped, meaning that a `[` or a `]` silently broke the document.
- ![Bugfix][badge-bugfix] Escape `^` in the LaTeX back end as `\textasciicircum{}` instead
  of `\^`, which is the circumflex accent command.
- ![Bugfix][badge-bugfix] Escape `\`, `[`, `]`, `<`, and `>` in the Markdown back end.
- ![Bugfix][badge-bugfix] Apply the Markdown `code` style innermost, so that a bold or
  italic code span is no longer rendered with literal markers.
- ![Bugfix][badge-bugfix] Close the HTML table footer with `</tfoot>`, and tag the source
  note rows with the `sourceNotes` class when the table has no footnotes.
- ![Bugfix][badge-bugfix] Fix the Excel `:print` and `:show` renderers, which were
  inverted, and pass the IO context to them.
- ![Bugfix][badge-bugfix] Write every integer and floating point number as a native Excel
  value, and render `nothing` as a blank cell.
- ![Bugfix][badge-bugfix] Apply the first matching highlighter in the LaTeX back end, as
  documented, and pass the object the user gave to `pretty_table` to the highlighter
  callbacks in the LaTeX and Excel back ends.
- ![Bugfix][badge-bugfix] Support `summary_rows` with Tables.jl inputs and with data whose
  column axis is not 1-based.
- ![Bugfix][badge-bugfix] Fix crashes with tables without columns, tables cropped to zero
  rows, and tables whose width is exactly the display width.
- ![Bugfix][badge-bugfix] Treat `maximum_number_of_columns == 0` as "no limit" in every
  back end.
- ![Bugfix][badge-bugfix] Compute the row number column width using `ndigits` and honor
  `first_row_index`.
- ![Bugfix][badge-bugfix] Validate the length of the data column width keywords in the text
  and Excel back ends, and reject the invalid merge cell index 0.
- ![Bugfix][badge-bugfix] Resolve `ExcelTableFormat` to `backend = :excel` and define
  `fmt__excel_stringify` in the package.
- ![Bugfix][badge-bugfix] Honor the alignment of a merged column label in the Typst back
  end, draw an underline for every merged label, and escape the caption.
- ![Bugfix][badge-bugfix] Stop the HTML diagonal continuation cell from inheriting the
  style of the previous cell, and keep the backslashes when `allow_html_in_cells` is
  `true`.
- ![Bugfix][badge-bugfix] Draw the bottom rule of an Excel table independently of
  `horizontal_line_at_beginning`, and set `vertical_line_after_continuation_column` in the
  vertical line macros.
- ![Bugfix][badge-bugfix] Do not write a file when `filename` is passed to
  `pretty_table(XLSX.XLSXFile, ...)`.
- ![Bugfix][badge-bugfix] Fix the multi-line row height, a stray ANSI reset when the color
  is disabled, and the centering of custom text cells in the text back end.
- ![Bugfix][badge-bugfix] Correct the documentation that described constructors and table
  format presets that do not exist.
- ![Bugfix][badge-bugfix] Generate the automatic column labels of a matrix that has columns
  but no rows, which used to fail the "one label per column" validation.
- ![Info][badge-info] Fix typos and grammar in comments, docstrings, and error messages.
- ![Info][badge-info] Expand the test suite, notably covering the index vector form of the
  line specifications, the per-column label styles, malformed UTF-8 in a cell, and the
  Tables.jl wrapper edge cases, which brings `src/tables.jl` to full line coverage.

Version 3.4.2
-------------

- ![Info][badge-info] Remove stale tests for the old Excel formatter.

Version 3.4.1
-------------

- ![Enhancement][badge-enhancement] Improve the text backend performance, including a 13×
  speedup for row tables.
- ![Bugfix][badge-bugfix] Correct a broken image link in the Excel documentation. (PR
  [#314][gh-pr-314])
- ![Bugfix][badge-bugfix] Fix edge cases in the text backend.
- ![Bugfix][badge-bugfix] Remove an unnecessary formatter.

Version 3.4.0
-------------

- ![Feature][badge-feature] Add the Excel back end as a package extension. (PR
  [#298][gh-pr-298])
- ![Feature][badge-feature] Add support for `Vector{Int}` in
  `horizontal_lines_at_data_rows` and `vertical_lines_at_data_columns` of the Excel back
  end.
- ![Feature][badge-feature] Add helper macros for enabling/disabling all lines in the
  Excel back end.
- ![Enhancement][badge-enhancement] Refactor the Excel back end to use the
  PrettyTables.jl printing iterator and consolidate the style and border API.
- ![Enhancement][badge-enhancement] Revamp the `ExcelFormatter` API, moving column widths
  to keyword arguments and replacing border fields with `ExcelTableBorders`.
- ![Enhancement][badge-enhancement] Apply behavioural and consistency cleanups, remove dead
  code, and tidy style issues in the Excel back end.
- ![Bugfix][badge-bugfix] Fix border style semantics, defaults, and bottom line drawing in
  the Excel back end.
- ![Bugfix][badge-bugfix] Fix the vertical line after data columns and horizontal lines at
  summary rows in the Excel back end.
- ![Bugfix][badge-bugfix] Fix footnotes in title and subtitles.
- ![Bugfix][badge-bugfix] Fix cell styling in the Excel back end.
- ![Info][badge-info] Bump CI actions. (PRs [#302][gh-pr-302], [#305][gh-pr-305],
  [#310][gh-pr-310] and [#311][gh-pr-311])

Version 3.3.2
-------------

- Dummy release.

Version 3.3.1
-------------

- ![Bugfix][badge-bugfix] We fixed the column width computation in the text back end when
  merged cells are present in the column labels.

Version 3.3.0
-------------

- ![Feature][badge-feature] The Typst back end now has the option `minify` to reduce the
  number of lines in the output.
- ![Feature][badge-feature] We added support for configuring table borders in the Typst back
  end.
- ![Bugfix][badge-bugfix] We fixed a bug in which the remaining ANSI escape sequences in an
  AnsiCell were being ignored, leading to problems in some edge cases.

Version 3.2.3
-------------

- ![Enhancement][badge-enhancement] We simplified the Typst back end to improve the
  performance and make the API easier to use.

Version 3.2.2
-------------

- ![Enhancement][badge-enhancement] We refactored the code in Typst to make the options and
  table output closer to what we have in LaTeX backend.
- ![Bugfix][badge-bugfix] Allow raw Typst cells.

Version 3.2.1
-------------

- ![Bugfix][badge-bugfix] Fix border rendering in Typst merged cells.
- ![Bugfix][badge-bugfix] Fix alignment in Typst continuation cells.
- ![Enhancement][badge-enhancement] Add type annotation in Typst backend.

Version 3.2.0
-------------

- ![Bugfix][badge-bugfix] Fix reset escape sequence to avoid precompilation issues. (PR
  [#289][gh-pr-289])
- ![Feature][badge-feature] PrettyTables.jl now has a Typst backend. (PRs [#281][gh-pr-281],
  [#283][gh-pr-283], [#287][gh-pr-287], [#290][gh-pr-290] and [#295][gh-pr-295])
- ![Info][badge-info] We improved the markdown documentation. (PR [#282][gh-pr-282])

Version 3.1.2
-------------

- ![Enhancement][badge-enhancement] We improved the compatibility with the PkgCompiler.jl.
  (Issue [#276][gh-issue-276] and PR [#280][gh-pr-280])

Version 3.1.1
-------------

- ![Bugfix][badge-bugfix] The row group decoration is now correctly applied in the LaTeX
  backend. (Issue [#279][gh-issue-279])

Version 3.1.0
-------------

- ![Feature][badge-feature] The text backend now supports setting the minimum data column
  widths using the option `minimum_data_column_widths`.

Version 3.0.11
--------------

- ![Bugfix][badge-bugfix] `TextHighlighter` was missing the constructor that receives the
  function to check for the highlighter and the keyword arguments to be passed to `Crayon`.
  (PR [#273][gh-pr-273])
- ![Bugfix][badge-bugfix] If the fixed column width is 0 in the text backend, we should
  size the column automatically. (PR [#274][gh-pr-274])
- ![Bugfix][badge-bugfix] We improve the verification to check if the user wants to print
  the table to `stdout`.

Version 3.0.10
--------------

- ![Bugfix][badge-bugfix] We fixed the types in `cell_alignment` option.
  (Issue [#271][gh-issue-271])

Version 3.0.9
-------------

- ![Bugfix][badge-bugfix] We fixed a bug that was leading to an error when printing a table
  without column labels in text backend. (Issue [#270][gh-issue-270])

Version 3.0.8
-------------

- ![Enhancement][badge-enhancement] The printing algorithm in text backend was improved to
  prevent blinking on Windows with `overwrite_display`.

Version 3.0.7
-------------

- ![Bugfix][badge-bugfix] Summary row labels must be inferred from the function name if the
  vector `summary_row_labels` is not provided.

Version 3.0.6
-------------

- ![Enhancement][badge-enhancement] We added functions barriers and new precompilation
  statements that reduced a lot the time to print the first table in all backends.

Version 3.0.5
-------------

- ![Bugfix][badge-bugfix] We must not reset the text decoration if the current crayon is
  empty, meaning no decoration.

Version 3.0.4
-------------

- ![Bugfix][badge-bugfix] The HTML tags in properties and style must be sorted.
- ![Bugfix][badge-bugfix] The HTML tag for the continuation row must be `<tr>` in column
  labels.

Version 3.0.3
-------------

- ![Bugfix][badge-bugfix] The documentation build process was fixed.
- ![Bugfix][badge-bugfix] We should not show the continuation line if only one row will be
  hidden because we need one additional row to show the continuation line. In this case, we
  show all the rows.
- ![Bugfix][badge-bugfix] The support for rendering Markdown cells in LaTeX and text backend
  was reincluded. This was accidentally removed in version 3.0.0.

Version 3.0.2
-------------

- ![Bugfix][badge-bugfix] In the version 2, PrettyTables.jl supported different decorations
  for the headers. Hence, we need to also support different decorations for the column
  labels in version 3. However, this support was missing in HTML, LaTeX, and Markdown
  backends and we added it back in this version.
- ![Bugfix][badge-bugfix] We now correctly process StyledStrings.jl in HTML backend if the
  renderer is `:show`.

Version 3.0.1
-------------

- ![Bugfix][badge-bugfix] In the version 2, PrettyTables.jl supported different colors for
  the headers. Hence, we need to also support different colors for the column labels in
  version 3. However, this support was missing and we added it back in this version.

Version 3.0.0
-------------

- ![BREAKING][badge-breaking] This new version contains many breaking changes. The API was
  almost entirely redesigned to improve the package maintainability and to add new features.
  Please, check the documentation for more details.

Version 2.4.0
-------------

- ![Info][badge-info] Bump StringManipulation.jl version.
- ![Deprecation][badge-deprecation] Drop support for Julia versions lower than 1.10.

Version 2.3.3
-------------

- ![Info][badge-info] Bump StringManipulation.jl version.
- ![Deprecation][badge-deprecation] Drop support for Julia versions lower than 1.10.

Version 2.3.2
-------------

- ![Enhancement][badge-enhancement] Minor source-code updates.
- ![Enhancement][badge-enhancement] We updated the documentation. We now generate almost all
  the figures with examples programmatically.

Version 2.3.1
-------------

- ![Bugfix][badge-bugfix] `hline` suffix decoration is now handled properly in the text back
  end when the lines are cropped. (PR [#228][gh-pr-228])
- ![Bugfix][badge-bugfix] We now redirect `stdout` to `devnull` during precompilation to
  avoid hanging in some scenarios. (PR [#231][gh-pr-231])

Version 2.3.0
-------------

- ![Bugfix][badge-bugfix] The function `ft_round` was broken on Julia 1.11.
- ![Feature][badge-feature] PrettyTables.jl now have a true Markdown back end.
- ![Enhancement][badge-enhancement] Custom types can now dispatch easier in `pretty_table`.
  (PR [#219][gh-pr-219])
- ![Enhancement][badge-enhancement] We now use
  [PrecompileTools.jl](https://github.com/JuliaLang/PrecompileTools.jl) to generate the
  precompilation statements.
- ![Enhancement][badge-enhancement] We improved how we handle Tables.jl objects.
  (Issue [#220][gh-issue-220])
- ![Info][badge-info] We improved the internal code style. The line width was changed from
  80 characters to 92 characters, and internal function naming was modified to enhance the
  readability.

Version 2.2.8
-------------

- ![Bugfix][badge-bugfix] The print function was passing the wrong cell reference for
  formatters and highlighters after the middle cropping in HTML back end.

Version 2.2.7
-------------

- ![Bugfix][badge-bugfix] We were not able to overwrite the header when printing
  dictionaries that are not Tables.jl. (Issue [#212][gh-issue-212])
- ![Enhancement][badge-enhancement] PrettyTables.jl switched from Formatting.jl
  to Printf to print formatted text. The former was providing wrong output in
  some scenarios as it can be seen [here][gh-issue-210]. (PR [#211][gh-pr-211])

Version 2.2.6
-------------

- ![Bugfix][badge-bugfix] Fix the algorithm that obtains the cell data type when
  showing the row number. (Issue [#208][gh-issue-208])

Version 2.2.5
-------------

- ![Bugfix][badge-bugfix] Fix the algorithm that obtains the cell data type and
  alignment when using middle vertical crop mode. (Issue [#207][gh-issue-207])

Version 2.2.4
-------------

- ![Bugfix][badge-bugfix] Add `<head>` block in standalone HTML printing.
  (Issue [#198][gh-issue-198], PR [#199][gh-pr-199])

Version 2.2.3
-------------

- ![Bugfix][badge-bugfix] Fix the horizontal lines when the header is omitted.
  (Isssue [#201][gh-issue-201])

Version 2.2.2
-------------

- ![Bugfix][badge-bugfix] `pretty_table` was locking when using a regex with key
  0 together with row labels in text backend.

Version 2.2.1
-------------

- ![Bugfix][badge-bugfix] The algorithm to check whether `io` is `stdout` in
  HTML backend was not working in Jupyter after the commit that implemented
  circular reference check. This commit fixed this bug.

Version 2.2.0
-------------

- ![Bugfix][badge-bugfix] The rendered `show` was not escaping the newline
  character when the object was not a string. (Issue [#194][gh-issue-194])
- ![Enhancement][badge-enhancement] PrettyTables.jl can now handle tables with
  no row or column. In this case, it shows only the header or the row label, if
  available. (Issue [#156][gh-issue-156])
- ![Enhancement][badge-enhancement] PrettyTables.jl can now detect circular
  dependency when showing an object.
- ![Feature][badge-feature] PrettyTables.jl now supports LaTexStrings.
  (PR [#186][gh-pr-186])

Version 2.1.2
-------------

- ![Bugfix][badge-bugfix] The first row when accessing a Table.jl table with row
  access must be obtained using `first` instead of assuming that the first row
  state is 1. (PR [#182][gh-pr-182])

Version 2.1.1
-------------

- ![Bugfix][badge-bugfix] The header must always be printed regardless of the
  display size. This bug was leading to access of undefined memory if the number
  of rows in the display was smaller than that in the header. (Issue
  [#179][gh-issue-179])

Version 2.1.0
-------------

- ![Bugfix][badge-bugfix] The minimum Julia version was bumped to v1.6. Notice
  that this is not breaking because
  [StringManipulation.jl](https://github.com/ronisbr/StringManipulation.jl)
  already requires Julia 1.6.
- ![Feature][badge-feature] The table style (CSS) can be customized in HTML
  output using the keyword `table_style`.

Version 2.0.0
-------------

- ![BREAKING][badge-breaking] The default option of `standalone` in HTML backend
  is new `false` instead of `true`.
- ![BREAKING][badge-breaking] The filters were removed to improve the code
  maintainability. Table filtering must be done now before calling
  `pretty_table`.
- ![BREAKING][badge-breaking] The cells with undefined reference is now handled
  differently to avoid confusion with cells that contains `undef`. (Issue
  [#170][gh-issue-170])
- ![BREAKING][badge-breaking] The support of Julia 1.0 was dropped.
- ![Deprecation][badge-deprecation] The following options and structures were
  renamed (the old versions are now deprecated):
  - `HTMLDecoration => HtmlDecoration`
  - `HTMLHighlighter => HtmlHighlighter`
  - `HTMLTableFormat => HtmlTableFormat`
  - `URLTextCell => UrlTextCell`
  - `crop_num_lines_at_beginning => reserved_display_lines`
  - `noheader => show_header`
  - `nosubheader => show_subheader`
  - `row_name* => row_label*`
  - `rownum_header_crayon => row_number_header_crayon`
- ![Bugfix][badge-bugfix] Many bugs in LaTeX escaping were fixed.
- ![Feature][badge-feature] Two new options were added to limit the number of
  rows and columns that will be printed in all backends: `max_num_of_columns`
  and `max_num_of_rows`.
- ![Feature][badge-feature] The HTML backend now shows the omitted cell summary.
- ![Feature][badge-feature] The HTML backend now have vertical cropping.
- ![Feature][badge-feature] The HTML backend now have a top bar where the user
  can print information.
- ![Feature][badge-feature] The HTML highlight now has an option to change the
  font style.
- ![Feature][badge-feature] The type `HtmlCell` can now be used to add raw HTML
  code to a table cell. (Issue [#166][gh-issue-166])
- ![Feature][badge-feature] The row number and label can now be decorated in
  HTML.
- ![Feature][badge-feature] The option `maximum_columns_width` can be used in
  HTML to limit the maximum width of the cells.
- ![Feature][badge-feature] The option `title` can now be customized for the
  header cells in HTML (`header_cell_titles`).
- ![Enhancement][badge-enhancement] Many internal changes allowed to
  drastically increase the performance. The input tables are now wrapped in a
  new structure that is responsible to merge the data to be printed (header,
  additional columns, etc.).
- ![Enhancement][badge-enhancement] The algorithm to obtain the cells from
  tables with row access (Tables.jl) were improved. (Issue [#174][gh-issue-174])
- ![Enhancement][badge-enhancement] OffsetArrays.jl is now supported. (Issue
  [#110][gh-issue-110])

Version 1.3.1
-------------

- ![Bugfix][badge-bugfix] The function `pretty_table` was returning an error
  when the alignment regex anchor contained a columns that does not exists.
  (Issue [#154][gh-issue-154])

Version 1.3.0
-------------

- ![Bugfix][badge-bugfix] The alignment anchor regex algorithm was not computing
  the alignment row correctly in lines with UTF-8 symbols. (Issue
  [#147][gh-issue-153])
- ![Feature][badge-feature] Two predefined formatters were added: `ft_nomissing`
  and `ft_nonothing`. They can be used to transform, respectively, `missing` and
  `nothing` into an empty string. (Issue [#150][gh-issue-150])

Version 1.2.3
-------------

- ![Bugfix][badge-bugfix] We were not considering the column width configuration
  (`maximum_columns_width`, `minimum_columns_width`, etc.) when computing the
  number of columns we can display in the available size. This behavior was
  leading to incorrect cropping in many situation. (Issue [#149][gh-issue-149])

Version 1.2.2
-------------

- ![Bugfix][badge-bugfix] Newlines must be kept in `AnsiTextCell`. Otherwise, it
  will be impossible to align text between those cells.

Version 1.2.1
-------------

- ![Deprecation][badge-deprecation] The deprecations removed in v1.2.0 were
  added again so that this new version is not breaking.
  (Issue [#146][gh-issue-146])

Version 1.2.0
-------------

- ![Deprecation][badge-deprecation] All deprecations introduced in v0.12 are now
  removed.
- ![Feature][badge-feature] The HTML decoration can now used any custom style.
  (PR [#135][gh-pr-135])
- ![Feature][badge-feature] The HTML backend now has an option to minify the
  output.
- ![Feature][badge-feature] The HTML backend now has the option
  `allow_html_in_cells` so that the user can use HTML code inside the table.
- ![Feature][badge-feature] The alignment option in HTML backend can now be set
  to `:n` so that no alignment annotation is added.
- ![Feature][badge-feature] The option `HTML` can be passed to `pretty_table` so
  that an HTML object is returned. (Issue [#130][gh-issue-130])
- ![Feature][badge-feature] The text backend has now a new custom cell called
  `AnsiTextCell`, which allows adding a cell with ANSI escape sequences inside
  the table. (Issue [#142][gh-issue-142]) (PR [#143][gh-pr-143])
- ![Feature][badge-feature] The keyword `color` can now be used when converting
  a table to string to render the ANSI escape sequences.
- ![Enhancement][badge-enhancement] The HTML rendering now uses the section
  `thead` and `tbody`.
- ![Enhancement][badge-enhancement] Some special characters in HTML are now
  escaped to ensure a correct rendering.
- ![Enhancement][badge-enhancement] The vectors related to filtering are now set
  to `UnitRange` if filtering is not present. Hence, the performance when
  printing huge tables cropped to the display size is highly improved by
  avoiding allocating big vectors. (Issue [#140][gh-issue-140]) (PR
  [#144][gh-pr-144])
- ![Bugfix][badge-bugfix] The horizontal line selection is now consistent if the
  vertical cropping is set to `:middle`. (Issue [#133][gh-issue-133])

Version 1.1.0
-------------

- ![Feature][badge-feature] The text backend now supports custom text cells that
  can have escape characters to apply, for example, decorations. The custom cell
  `URLTextCell` is bundled with PrettyTables.jl to add hyperlinks to text using
  the escape sequence `\e]8`. (Issue [#129][gh-issue-129])
- ![Bugfix][badge-bugfix] The character `%` is now escaped in LaTeX. (Issue
  [#125][gh-issue-125])

Version 1.0.1
-------------

- ![Bugfix][badge-bugfix] The alignment regex keys are now sorted before
  processing. This introduces a slight delay, but avoid a huge wait time for
  very large tables. (Ref:
  https://github.com/JuliaData/DataFrames.jl/issues/2739)

Version 1.0.0
-------------

In this version, the API of text backend is stabilized. It means that current
functionality will always work during the lifespan of v1. There can be new
features, but none will be breaking. The only exception is if Julia printing
system has a breaking change, which is allowed.

The HTML and LaTeX APIs **are not** stabilized. They **can** and will likely
change during the lifespan of v1. However, any breaking change will only occur
when the minor version is bumped. Those two backend must be considered **beta**.

- ![Enhancement][badge-enhancement] Any `AbstractDict` can now be printed.

Verison 0.12.1
--------------

- ![Bugfix][badge-bugfix] The minimum column width must be 1, otherwise
  `pretty_table` will crash when cropping an empty column in text backend.
  (Issue [#118][gh-issue-118])
- ![Enhancement][badge-enhancement] Some despecializations were performed and
  type instabilities were fixed, leading to a slightly performance increase.

Version 0.12.0
--------------

- ![Deprecation][badge-deprecation]![Enhancement][badge-enhancement] The backend
  selection is not handled by a `Symbol` anymore. It is now selected using a
  `Val`. Hence, `backend = :text` must be replaced by `backend = Val(:text)`.
  The old API still works but it is marked as deprecated and will be removed in
  the next version. This drastically reduced the time to print the first table
  in LaTeX and HTML backends.
- ![Deprecation][badge-deprecation]![Enhancement][badge-enhancement] The header
  is not selected by an argument anymore, but by a keyword called `header`. The
  format has also changed. It must be now a tuple of vectors instead of a
  matrix. The first vector is the header whereas the others are the subheaders.
  The old API still works but it is marked as deprecated and will be removed in
  the next version.
- ![Enhancement][badge-enhancement] Many internal code enhancements allowed to
  improve a lot the performance (despecializations, type instabilities fixes,
  code refactoring to avoid unnecessary allocations, tweaking `@inline`
  annotations, etc.). (Issue [#116][gh-issue-116])
- ![Enhancement][badge-enhancement] The package now has a precompilation script
  that reduced a lot the time to print the first table in all backends.
- ![Info][badge-info] End of support of Julia 1.5. The supported versions are
  1.0 and 1.6.

Version 0.11.1
--------------

- ![Bugfix][badge-bugfix] In specific situations, the algorithm that aligns
  columns based on regexes was trying to align columns that were not printed,
  leading to segmentation fault. (Issue [#112][gh-issue-112])

Version 0.11.0
--------------

- ![BREAKING][badge-breaking] By default, all the cells are now rendered using
  the option `:limit => true` of `IOContext`. To return to the old behavior, use
  `limit_printing = false`.
- ![Feature][badge-feature] HTML backend now supports row names.
- ![Feature][badge-feature] LaTeX backend now supports row names.
- ![Feature][badge-feature] A new LaTeX pre-defined format was added:
  `tf_latex_modern`.
- ![Feature][badge-feature] A new LaTeX pre-defined format was added:
  `tf_latex_booktabs`.
- ![Feature][badge-feature] The wrap table environment of LaTeX backend can now
  be changed using the keyword `wrap_table_environment`.
- ![Feature][badge-feature] A new table type of LaTeX backend was added:
  `:array`.
- ![Feature][badge-feature] In Text backend, it is now possible to align the
  column cells using regexes (see `alignment_regex_anchor`).
- ![Feature][badge-feature] It is now possible to select the table label in
  LaTeX backend. (Issue [#103][gh-issue-103])
- ![Enhancement][badge-enhancement] LaTeX tables can now control whether to use
  the `table` environment or not.
- ![Enhancement][badge-enhancement] HTML classes in CSS are now surrounded by
  quotes.
- ![Enhancement][badge-enhancement] An unnecessary space in HTML tags was
  removed.
- ![Enhancement][badge-enhancement] The color of omitted cell text in Text
  backend was changed from red to cyan. (Issue [#94])
- ![Enhancement][badge-enhancement] The compat bounds of Reexport.jl was
  updated. (Issue [#105][gh-issue-105])
- ![Bugfix][badge-bugfix] PrettyTables.jl now support Tables.jl that returns
  tuples as columns. (Issue [#90][gh-issue-90])
- ![Bugfix][badge-bugfix] The option `sortkeys` can now be used when printing
  dictionaries using HTML backend.
- ![Bugfix][badge-bugfix] The first header is now correctly set when using
  `longtable` in LaTeX backend, avoiding multiple entries in list of tables.
  (Issue [#95][gh-issue-95])
- ![Bugfix][badge-bugfix] The formatter `ft_latex_sn` now only modifies
  `Number`.
- ![Bugfix][badge-bugfix] The arguments of `@ptconf` was not being escaped.
  (Issue [#107][gh-issue-107])

Version 0.10.1
--------------

- ![Bugfix][badge-bugfix] The cell width computation when the column has a
  maximum allowed size was fixed. (Issue [#93][gh-issue-93])

Version 0.10.0
--------------

- ![BREAKING][badge-breaking] `same_column_size` was renamed to
  `equal_columns_width`.
- ![BREAKING][badge-breaking] Remove dependency Parameters.jl. This reduced the
  loading time in 30% but some features related to structure copying are now
  missing. (Issue [#79][gh-issue-79])
- ![BREAKING][badge-breaking] All table format variables now has the prefix
  `tf_`. This was required to avoid naming conflicts since some variables like
  `matrix` have common names.
- ![BREAKING][badge-breaking] `screen_size` was renamed to `display_size`.
- ![BREAKING][badge-breaking]![Feature][badge-feature] If a table is cropped in
  text back-end, then a summary indicating the number of omitted rows and
  columns is now printed. This can be disable by the option
  `show_omitted_cell_summary`.
- ![BREAKING][badge-breaking]![Enhancement][badge-enhancement] PrettyTables.jl
  now uses compact printing by default.
- ![BREAKING][badge-breaking]![Enhancement][badge-enhancement] LaTeX tables when
  using `tabular` is now wrapped inside a `table` environment.
- ![BREAKING][badge-breaking] PrettyTables.jl does not print trailing spaces
  anymore.
- ![Feature][badge-feature] Option `crop_subheader` in text back-end. If this
  option is `true`, PrettyTables.jl neglects the subheader length when computing
  the row size, cropping it if necessary.
- ![Feature][badge-feature] Option `minimum_columns_width` in text back-end.
  This option allows the user the specify the minimum allowed size of each
  column.
- ![Feature][badge-feature] Option `maximum_columns_width` in text back-end.
  This option allows the user the specify the maximum allowed size of each
  column.
- ![Feature][badge-feature] Option `title`. It is now possible to define the
  table title in all back-ends. (Issue [#32][gh-issue-32])
- ![Feature][badge-feature] Header cells can now be aligned independently from
  the column alignment. (Issue [#66][gh-issue-66])
- ![Feature][badge-feature] Option `hlines` in LaTeX back-end. The user can now
  define where they want horizontal lines in the LaTeX back-end. (Issue
  [#70][gh-issue-70])
- ![Feature][badge-feature] Option `cell_first_line_only`. If `true`, then only
  the first line of the cells are printed.
- ![Feature][badge-feature] Option `row_number_alignment` in text back-end. This
  option can be used to select the alignment of the row number column in text
  back-end.
- ![Feature][badge-feature] PrettyTables.jl can now render Markdown cells in all
  back-ends. (PR [#63][gh-pr-63] and other commits)
- ![Feature][badge-feature] Option `crop_num_lines_at_beginning` in text
  back-end. This option defines how many lines are skipped at the beginning when
  cropping the table.
- ![Feature][badge-feature] Option `newline_at_end` in text back-end. If
  `false`, then the table is printed without a newline character at end.
- ![Feature][badge-feature] Option `continuation_row_alignment` in text
  back-end. This option allows the user to select the alignment of the
  continuation row.
- ![Feature][badge-feature] Option `row_number_column_title`. This selects the
  title of the row number column.
- ![Feature][badge-feature] A new configuration system is added so that the user
  can create structures storing printing configurations to be reused.
- ![Feature][badge-feature] PrettyTables.jl can now use the function `print` or
  `show` to render the cells. This is selected by the keyword `renderer`.
- ![Feature][badge-feature] Option `ellipsis_line_skip` in text back-end. This
  option configures how many lines are skipped when showing ellipsis to indicate
  that the lines were cropped.
- ![Feature][badge-feature] Text back-end can now crop a table in the middle.
  The behavior can be selected by the keyword `vcrop_mode`.
- ![Enhancement][badge-enhancement] PrettyTables.jl can now handle UTF-8 strings
  with variable character size.
- ![Enhancement][badge-enhancement] PrettyTables.jl now supports `#undef` cells.
- ![Enhancement][badge-enhancement] A lot of optimizations were performed to
  decrease the time to print the first table, which is now almost 45% less.
- ![Enhancement][badge-enhancement] LaTeX output is now indented.
- ![Enhancement][badge-enhancement] HTML output is now indented.
- ![Enhancement][badge-enhancement] The types when printing Tables.jl now has a
  compact representation.
- ![Enhancement][badge-enhancement] `show_row_number` is now available in all
  back-ends.
- ![Enhancement][badge-enhancement] Revamp of internal mechanism of text
  back-end, leading to a much more organized code base.
- ![Bugfix][badge-bugfix] The original data is now passed to highlighters and
  filters when the table complies with Tables.jl API. (Issue [#65][gh-issue-65])
- ![Bugfix][badge-bugfix] LaTeX alignment was wrong in filtered columns.
- ![Bugfix][badge-bugfix] Fix row name crayons in text back-end. (Issue
  [#68][gh-issue-68])
- ![Bugfix][badge-bugfix] Do not throw an error is a table is empty.
- ![Info][badge-info] End of support of Julia 1.4. The supported versions are
  1.0 and 1.5.

Version 0.9.1
-------------

- ![Feature][badge-feature] The option `overwrite` was added to the text
  back-end. It deletes the same amount of lines that will be printed. This can
  be used to provide a way to display a table that updates with time. (PR
  [#56][gh-pr-56])
- ![Enhancement][badge-enhancement] The object that complies with Table.jl API
  can now return any `AbstractVector` as column or row names. (PR
  [#53][gh-pr-53] and [#54][gh-pr-54])

Version 0.9.0
-------------

- ![BREAKING][badge-breaking]![Feature][badge-feature] The table format of the
  text back-end now has the variable `vlines` which defines the vertical lines
  that should be drawn by default. In this case, the variables `left_border` and
  `right_border` were removed because they were not necessary anymore.
- ![BREAKING][badge-breaking]![Feature][badge-feature] The compatibility with
  [Tables.jl](https://github.com/JuliaData/Tables.jl) API was improved. Now,
  tables without a schema can be printed. Furthermore, if a table has a schema
  but the user pass a header, then the user's header will be used instead. Thus,
  this can be breaking. (Issue [#45][gh-issue-45])
- ![BREAKING][badge-breaking]![Enhancement][badge-enhancement] The behavior of
  the keyword `hlines` was modified in text back-end. Now, it can be used to
  draw **any** horizontal line, including the bottom, header, and top lines. A
  variable also named `hlines` was added to the structure `TextFormat` to
  defined which horizontal lines should be drawn by default. Thus, the variables
  `top_line`, `header_line`, and `bottom_line` of the same structure were
  removed since they were not necessary anymore. Furthermore, the old behavior
  of `hlines` and `hlines_format` can be replicated in this version using
  `body_hlines` and `body_hlines_format`, respectively.
- ![BREAKING][badge-breaking]![Enhancement][badge-enhancement] The vertical
  lines behavior in LaTeX back-end was modified to match the behavior selected
  for the text back-end. Thus, the keyword `row_number_vline` was removed, since
  it was not necessary anymore.
- ![Deprecation][badge-deprecation]![Enhancement][badge-enhancement] The API of
  formatters was drastically change to improve the consistency of the package.
  Now, as we have in `highlighters`, the formatters are composed of a function
  or a tuple of functions with the signature `f(value,i,j)`, where `value` is
  the cell value that must be formatted, `i` is the row number, and `j` is the
  column number. These function must return the formatted value for the cell
  `(i,j)`. Since it is now possible to define multiple formatters, the keyword
  name was changed from `formatter` to `formatters`. The old API still works,
  but it marked as deprecated.
- ![Feature][badge-feature] The vertical lines in text back-end can now be
  controlled by the keyword `vlines`. (Issue [#46][gh-issue-46])
- ![Feature][badge-feature] The option `row_names` can be used to append a
  column to the left of the table with the names of the columns.
- ![Enhancement][badge-enhancement] The `highlighters` format of text back-end
  was improved. The user can now create highlighters that will dynamically apply
  `crayons` depending on the data value and the cell coordinate, as it was
  possible with the LaTeX and HTML back-ends.
- ![Enhancement][badge-enhancement] The API of `cell_alignment` was changed to
  improve the consistency of the package. Now, as we have in `highlighters`, the
  `cell_alignment` must be a function or a tuple of functions with the signature
  `f(data,i,j)`, where `data` is the matrix that is being printed, `i` is the
  row number, and `j` is the column number. These function must return the
  alignment symbol for the cell `(i,j)`. For convenience, the old API using
  dictionaries is still available for the simple cases.
- ![Info][badge-info] End of support of Julia 1.3. The supported versions are
  1.0 and 1.4.

Version 0.8.4
-------------

- ![Enhancement][badge-enhancement] Improvements in the documentation of
  functions and macros.

Version 0.8.3
-------------

- ![Feature][badge-feature] The method `pretty_table(String, ...)` can be used
  to return the printed table as a string. Furthermore, all the tests were
  modified to use this function instead of `sprint`. (Issue [#29][gh-issue-29])

Version 0.8.2
-------------

- ![Feature][badge-feature] The table format `matrix` was added to the text and
  HTML back-ends. Thanks @DhruvaSambrani. (PR [#39][gh-pr-39], Issue
  [#33][gh-issue-33])

Version 0.8.1
-------------

- ![Feature][badge-feature] The back-end is now automatically inferred from the
  table type keyword (`tf`). Thanks @DhruvaSambrani. (PRs [#41][gh-pr-41] and
  [#42][gh-pr-42], Issue [#40][gh-issue-40])
- ![Bugfix][badge-bugfix] LaTeX back-end was failing when printing a table with
  an UTF-8 character on it. (Issue [#38][gh-issue-38])
- ![Enhancement][badge-enhancement]
  [Tables.jl](https://github.com/JuliaData/Tables.jl) API is now the priority
  when printing tables. This means that if an object complies with this API,
  then it will be used, even if the object is also derived from a supported type
  like `AbstractVecOrMat`. (Issue [#28][gh-issue-28])

Version 0.8.0
-------------

- ![Feature][badge-feature] The keyword `standalone = false` can be used with
  HTML back-end to print only the table.
- ![Feature][badge-feature] An experimental version of a LaTeX back-end is now
  available. Notice that it still lacks tests and many bugs are expected.
- ![Feature][badge-feature] A table can now be added to a text file using the
  function `include_pt_to_file`. You can define marks that will be used to place
  the table in the file. It works with all back-ends.
- ![Bugfix][badge-bugfix] The support for
  [Tables.jl](https://github.com/JuliaData/Tables.jl) API were fixed for cases
  in which `Tables.columns` did not return a matrix. Thanks @pdeffebach for the
  PR! (Issue [#24][gh-issue-24]) (PR [#25][gh-pr-25])
- ![Info][badge-info] End of support of Julia 1.2. The supported versions are
  1.0 and 1.3.

Version 0.7.0
-------------

- ![Feature][badge-feature] The keyword `columns_width` can be used to select
  the desired width for each column.
- ![Feature][badge-feature] Add the possibility to automatically wrap the table
  cells when using the text back-end and the column size is fixed. This can be
  triggered by the keyword `autowrap`. (Issue [#21][gh-issue-21])
- ![Feature][badge-feature] Initial version of HTML back-end. Notice that this
  is the first version with a minimal set of features. This implementation
  should be considered beta.
- ![Bugfix][badge-bugfix] The character `"` is not escaped anymore when printing
  cells of type `AbstractString`. (Issue [#22][gh-issue-22])
- ![Deprecation][badge-deprecation] When using the text back-end, passing the
  table format as an option to `pretty_table` function is now deprecated. The
  table format in all back-ends must be passed using the keyword `tf`. Thus, for
  example, `pretty_table(data, unicode_rounded)` must be converted to
  `pretty_table(data, tf = unicode_rounded)`.

Version 0.6.0
-------------

- ![Feature][badge-feature] The format of the horizontal line in the table,
  which are drawn using the option `hlines`, can now be selected using the
  keyword `hlines_format`.
- ![Feature][badge-feature] The alignment of a single cell can now be changed
  regardless of the column alignment. This can be achieve by the keyword
  `cell_alignment`.
- ![Feature][badge-feature] The line between the header and the data can now be
  hide using the variable `header_line` of the structure `PrettyTableFormat`.
  (Issue [#15][gh-issue-15])
- ![Feature][badge-feature] New predefined highlighters: `hl_cell`, `hl_col`,
  `hl_row`, which can be used to apply highlights to single cells or to entire
  columns or rows, respectively.
- ![Bugfix][badge-bugfix] The formatter `ft_printf` is now only applied to cells
  that are of type `Number`. (Issue [#19][gh-issue-19])
- ![Enhancement][badge-enhancement] The formatter `ft_printf` can now receive
  one integer if the user wants to format only a single column.
- ![Info][badge-info] End of support of Julia 1.1. The supported versions are
  1.0 and 1.2.

Version 0.5.1
-------------

- ![Bugfix][badge-bugfix] DataFrames with strings were being printed surrounded
  by quotes, which were leading to a wrong escaping. (Issue [#16][gh-issue-16])

Version 0.5.0
-------------

- ![Feature][badge-feature] The macro `@pt` can be used to print tables with
  global configurations. Those configurations can be set by the macro `@ptconf`.
- ![Feature][badge-feature] There is now the option `nosubheader` to suppress
  printing sub-headers. This can be useful when printing `DataFrame` or `Dict`
  and it is desired to hide the types of the columns. (Issue [#14][gh-issue-14])
- ![Enhancement][badge-enhancement] PrettyTables.jl is now compatible with
  Tables.jl 0.2. It means that if an elements that is passed to `pretty_table`
  is not one of those natively supported, then it will call `Tables.columns` to
  automatically convert it. If it fails, than Tables.jl will throw an error
  instead of PrettyTables.jl. (Issue [#13][gh-issue-13])
- ![Enhancement][badge-enhancement] If only one highlighter is wanted, then an
  instance of `Highlighter` can now be directly passed to the keyword
  `highlighters`, *i.e.* it does not must be a `Tuple` anymore.

Version 0.4.2
-------------

- Dummy release to add `Project.toml` and switch to
  [Registrator.jl](https://github.com/JuliaComputing/Registrator.jl).

Version 0.4.1
-------------

- ![Enhancement][badge-enhancement] If the user wants to crop the output, then
  the printing function does not need to process the entire matrix. Thus, now it
  will only process the columns and rows that will be actually printed, which
  yielded a huge performance gain when big matrices are printed with crop on.
- ![Bugfix][badge-bugfix] Matrices with `nothing` and `missing` are now
  correctly printed.

Version 0.4.0
-------------

- ![BREAKING][badge-breaking]![Feature][badge-feature] The text can now be
  horizontally and / or vertically cropped to fit the available screen size.
  Notice that, by default, the screen size is obtained and the text is cropped,
  which is a breaking change compared to the previous version. This behavior can
  be modified by the keywords `crop` and `screen_size`.
- ![Feature][badge-feature] `Vector` can now be printed natively.
- ![Feature][badge-feature] The user can now specify filters for the data using
  the keywords `filters_col` and `filters_row`, so that only a partial subset of
  the input is printed.
- ![Feature][badge-feature] `Dict` can now be printed natively. (Issue
  [#6][gh-issue-6])
- ![Bugfix][badge-bugfix] The formatting was wrong when printing a table with
  sub-headers and the row number column. (Issue [#9][gh-issue-9])
- ![Bugfix][badge-bugfix] The row number column size is now correctly computed
  when the header is omitted. (Issue [#10][gh-issue-10])

Version 0.3.1
-------------

- ![Enhancement][badge-enhancement] `Vector` was replaced by `AbstractVector` in
  predefined formatters. Hence, it is now possible to use range notation. Thus,
  for example `ft_printf("%4.2f", [2,3,4,5,6,7,8,9,10])` can now be rewritten as
  `ft_printf("%4.2f", 2:10)`. (PR [#8][gh-pr-8])

Version 0.3.0
-------------

- ![BREAKING][badge-breaking]![Feature][badge-feature] Every styling option is
  now handled by [Crayons.jl](https://github.com/KristofferC/Crayons.jl).
- ![Bugfix][badge-bugfix] Strings are escaped before printing the header. This
  avoids problems in formatting if escape sequences are present. (Issue
  [#4][gh-issue-4])
- ![Feature][badge-feature] The text inside the cells can have multiple lines.
- ![Feature][badge-feature] The header can be suppressed when printing the
  table. (Issue [#3][gh-issue-3])
- ![Enhancement][badge-enhancement] Many performance improvements.
- ![Enhancement][badge-enhancement] The `hlines` keywords can accept ranges.
  (PR [#5][gh-pr-5])
- ![Enhancement][badge-enhancement] The pre-defined formatter `ft_printf` uses
  the function `sprintf1` from the package
  [Formatting.jl](https://github.com/JuliaIO/Formatting.jl) instead of the macro
  `@sprintf`, leading to a huge performance gain. (Issue [#7][gh-issue-7])

Version 0.2.1
-------------

- ![Bugfix][badge-bugfix] The version of the package was not updated on
  `Project.toml` in the last release.

Version 0.2.0
-------------

- ![BREAKING][badge-breaking] The header is not assumed to be on the data
  anymore. It is now specified by a new parameter called `header`.
- ![Bugfix][badge-bugfix] Only `Matrix{Any}` was allowed to be printed.
- ![Feature][badge-feature] Support for highlighters.
- ![Feature][badge-feature] Some pre-defined highlighters were added.
- ![Feature][badge-feature] Some pre-defined formatters were added.
- ![Feature][badge-feature] Initial support for Tables.jl API.
- ![Feature][badge-feature] New package documentation using Documenter.jl.
- ![Feature][badge-feature] Support for sub-headers.
- ![Feature][badge-feature] There is now an option called `hlines` to draw
  horizontal lines between selected rows.
- ![Enhancement][badge-enhancement] New pre-defined formats: `unicode_rounded`
  and `borderless`.

Version 0.1.0
-------------

- Initial version.

[badge-breaking]: https://img.shields.io/badge/Breaking-DC2626?style=flat-square
[badge-deprecation]: https://img.shields.io/badge/Deprecation-D97706?style=flat-square
[badge-feature]: https://img.shields.io/badge/Feature-16A34A?style=flat-square
[badge-enhancement]: https://img.shields.io/badge/Enhancement-0284C7?style=flat-square
[badge-bugfix]: https://img.shields.io/badge/Bugfix-DB2777?style=flat-square
[badge-info]: https://img.shields.io/badge/Info-475569?style=flat-square

[gh-issue-3]: https://github.com/ronisbr/PrettyTables.jl/issues/3
[gh-issue-4]: https://github.com/ronisbr/PrettyTables.jl/issues/4
[gh-issue-6]: https://github.com/ronisbr/PrettyTables.jl/issues/6
[gh-issue-7]: https://github.com/ronisbr/PrettyTables.jl/issues/7
[gh-issue-9]: https://github.com/ronisbr/PrettyTables.jl/issues/9
[gh-issue-10]: https://github.com/ronisbr/PrettyTables.jl/issues/10
[gh-issue-13]: https://github.com/ronisbr/PrettyTables.jl/issues/13
[gh-issue-14]: https://github.com/ronisbr/PrettyTables.jl/issues/14
[gh-issue-15]: https://github.com/ronisbr/PrettyTables.jl/issues/15
[gh-issue-16]: https://github.com/ronisbr/PrettyTables.jl/issues/16
[gh-issue-19]: https://github.com/ronisbr/PrettyTables.jl/issues/19
[gh-issue-21]: https://github.com/ronisbr/PrettyTables.jl/issues/21
[gh-issue-22]: https://github.com/ronisbr/PrettyTables.jl/issues/22
[gh-issue-24]: https://github.com/ronisbr/PrettyTables.jl/issues/24
[gh-issue-28]: https://github.com/ronisbr/PrettyTables.jl/issues/28
[gh-issue-29]: https://github.com/ronisbr/PrettyTables.jl/issues/29
[gh-issue-32]: https://github.com/ronisbr/PrettyTables.jl/issues/32
[gh-issue-33]: https://github.com/ronisbr/PrettyTables.jl/issues/33
[gh-issue-38]: https://github.com/ronisbr/PrettyTables.jl/issues/38
[gh-issue-40]: https://github.com/ronisbr/PrettyTables.jl/issues/40
[gh-issue-45]: https://github.com/ronisbr/PrettyTables.jl/issues/45
[gh-issue-46]: https://github.com/ronisbr/PrettyTables.jl/issues/46
[gh-issue-65]: https://github.com/ronisbr/PrettyTables.jl/issues/65
[gh-issue-66]: https://github.com/ronisbr/PrettyTables.jl/issues/66
[gh-issue-68]: https://github.com/ronisbr/PrettyTables.jl/issues/68
[gh-issue-70]: https://github.com/ronisbr/PrettyTables.jl/issues/70
[gh-issue-79]: https://github.com/ronisbr/PrettyTables.jl/issues/79
[gh-issue-90]: https://github.com/ronisbr/PrettyTables.jl/issues/90
[gh-issue-93]: https://github.com/ronisbr/PrettyTables.jl/issues/93
[gh-issue-95]: https://github.com/ronisbr/PrettyTables.jl/issues/95
[gh-issue-103]: https://github.com/ronisbr/PrettyTables.jl/issues/103
[gh-issue-105]: https://github.com/ronisbr/PrettyTables.jl/issues/105
[gh-issue-107]: https://github.com/ronisbr/PrettyTables.jl/issues/107
[gh-issue-110]: https://github.com/ronisbr/PrettyTables.jl/issues/110
[gh-issue-112]: https://github.com/ronisbr/PrettyTables.jl/issues/112
[gh-issue-116]: https://github.com/ronisbr/PrettyTables.jl/issues/116
[gh-issue-118]: https://github.com/ronisbr/PrettyTables.jl/issues/118
[gh-issue-125]: https://github.com/ronisbr/PrettyTables.jl/issues/125
[gh-issue-129]: https://github.com/ronisbr/PrettyTables.jl/issues/129
[gh-issue-130]: https://github.com/ronisbr/PrettyTables.jl/issues/130
[gh-issue-133]: https://github.com/ronisbr/PrettyTables.jl/issues/133
[gh-issue-140]: https://github.com/ronisbr/PrettyTables.jl/issues/140
[gh-issue-142]: https://github.com/ronisbr/PrettyTables.jl/issues/142
[gh-issue-146]: https://github.com/ronisbr/PrettyTables.jl/issues/146
[gh-issue-149]: https://github.com/ronisbr/PrettyTables.jl/issues/149
[gh-issue-150]: https://github.com/ronisbr/PrettyTables.jl/issues/150
[gh-issue-153]: https://github.com/ronisbr/PrettyTables.jl/issues/153
[gh-issue-154]: https://github.com/ronisbr/PrettyTables.jl/issues/154
[gh-issue-156]: https://github.com/ronisbr/PrettyTables.jl/issues/156
[gh-issue-166]: https://github.com/ronisbr/PrettyTables.jl/issues/166
[gh-issue-170]: https://github.com/ronisbr/PrettyTables.jl/issues/170
[gh-issue-174]: https://github.com/ronisbr/PrettyTables.jl/issues/174
[gh-issue-179]: https://github.com/ronisbr/PrettyTables.jl/issues/179
[gh-issue-194]: https://github.com/ronisbr/PrettyTables.jl/issues/194
[gh-issue-198]: https://github.com/ronisbr/PrettyTables.jl/issues/198
[gh-issue-201]: https://github.com/ronisbr/PrettyTables.jl/issues/201
[gh-issue-207]: https://github.com/ronisbr/PrettyTables.jl/issues/207
[gh-issue-208]: https://github.com/ronisbr/PrettyTables.jl/issues/208
[gh-issue-210]: https://github.com/ronisbr/PrettyTables.jl/issues/210
[gh-issue-212]: https://github.com/ronisbr/PrettyTables.jl/issues/212
[gh-issue-220]: https://github.com/ronisbr/PrettyTables.jl/issues/220
[gh-issue-270]: https://github.com/ronisbr/PrettyTables.jl/issues/270
[gh-issue-271]: https://github.com/ronisbr/PrettyTables.jl/issues/271
[gh-issue-276]: https://github.com/ronisbr/PrettyTables.jl/issues/276
[gh-issue-279]: https://github.com/ronisbr/PrettyTables.jl/issues/279
[gh-issue-318]: https://github.com/ronisbr/PrettyTables.jl/issues/318

[gh-pr-5]: https://github.com/ronisbr/PrettyTables.jl/pull/5
[gh-pr-8]: https://github.com/ronisbr/PrettyTables.jl/pull/8
[gh-pr-25]: https://github.com/ronisbr/PrettyTables.jl/pull/25
[gh-pr-39]: https://github.com/ronisbr/PrettyTables.jl/pull/39
[gh-pr-41]: https://github.com/ronisbr/PrettyTables.jl/pull/41
[gh-pr-42]: https://github.com/ronisbr/PrettyTables.jl/pull/42
[gh-pr-53]: https://github.com/ronisbr/PrettyTables.jl/pull/53
[gh-pr-54]: https://github.com/ronisbr/PrettyTables.jl/pull/54
[gh-pr-56]: https://github.com/ronisbr/PrettyTables.jl/pull/56
[gh-pr-63]: https://github.com/ronisbr/PrettyTables.jl/pull/63
[gh-pr-135]: https://github.com/ronisbr/PrettyTables.jl/pull/135
[gh-pr-143]: https://github.com/ronisbr/PrettyTables.jl/pull/143
[gh-pr-144]: https://github.com/ronisbr/PrettyTables.jl/pull/144
[gh-pr-182]: https://github.com/ronisbr/PrettyTables.jl/pull/182
[gh-pr-186]: https://github.com/ronisbr/PrettyTables.jl/pull/186
[gh-pr-199]: https://github.com/ronisbr/PrettyTables.jl/pull/199
[gh-pr-211]: https://github.com/ronisbr/PrettyTables.jl/pull/211
[gh-pr-219]: https://github.com/ronisbr/PrettyTables.jl/pull/219
[gh-pr-228]: https://github.com/ronisbr/PrettyTables.jl/pull/228
[gh-pr-231]: https://github.com/ronisbr/PrettyTables.jl/pull/231
[gh-pr-273]: https://github.com/ronisbr/PrettyTables.jl/pull/273
[gh-pr-274]: https://github.com/ronisbr/PrettyTables.jl/pull/274
[gh-pr-280]: https://github.com/ronisbr/PrettyTables.jl/pull/280
[gh-pr-281]: https://github.com/ronisbr/PrettyTables.jl/pull/281
[gh-pr-282]: https://github.com/ronisbr/PrettyTables.jl/pull/282
[gh-pr-283]: https://github.com/ronisbr/PrettyTables.jl/pull/283
[gh-pr-287]: https://github.com/ronisbr/PrettyTables.jl/pull/287
[gh-pr-289]: https://github.com/ronisbr/PrettyTables.jl/pull/289
[gh-pr-290]: https://github.com/ronisbr/PrettyTables.jl/pull/290
[gh-pr-295]: https://github.com/ronisbr/PrettyTables.jl/pull/295
[gh-pr-298]: https://github.com/ronisbr/PrettyTables.jl/pull/298
[gh-pr-302]: https://github.com/ronisbr/PrettyTables.jl/pull/302
[gh-pr-305]: https://github.com/ronisbr/PrettyTables.jl/pull/305
[gh-pr-310]: https://github.com/ronisbr/PrettyTables.jl/pull/310
[gh-pr-311]: https://github.com/ronisbr/PrettyTables.jl/pull/311
[gh-pr-314]: https://github.com/ronisbr/PrettyTables.jl/pull/314
[gh-pr-325]: https://github.com/ronisbr/PrettyTables.jl/pull/325
[gh-pr-326]: https://github.com/ronisbr/PrettyTables.jl/pull/326
