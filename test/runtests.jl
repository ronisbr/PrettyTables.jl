using Test
using PrettyTables

using Crayons
using LaTeXStrings
using Markdown
using OffsetArrays
using StyledStrings
using Tables
using XLSX
import WriteDocx as W
import OpenDocumentSpreadsheets as ODS
using OpenDocumentSpreadsheets: ODSFile, openods, readods, writeods
using Dates

# Force color output for tests to ensure ANSI escape codes are generated.
# This is needed because Crayons.jl may disable colors during precompilation or
# in non-TTY environments like CI.
Crayons.force_color(true)

############################################################################################
#                                   Types and Structures                                   #
############################################################################################

include("./types.jl")

############################################################################################
#                                          Tests                                           #
############################################################################################

@testset "Internal Functions" verbose = true begin
    include("./internal/cell_alignment.jl")
    include("./internal/cell_data.jl")
    include("./internal/lines.jl")
    include("./internal/performance.jl")
    include("./internal/print_state.jl")
end

@testset "Excel Back End Tests" verbose = true begin
    include("./backends/excel/alignment.jl")
    include("./backends/excel/column_headers.jl")
    include("./backends/excel/continuation_cells.jl")
    include("./backends/excel/faces.jl")
    include("./backends/excel/files_and_sheets.jl")
    include("./backends/excel/fills.jl")
    include("./backends/excel/formats.jl")
    include("./backends/excel/generic_table_format.jl")
    include("./backends/excel/formatters.jl")
    include("./backends/excel/heights_and_widths.jl")
    include("./backends/excel/highlighters.jl")
    include("./backends/excel/styles.jl")
end

@testset "Word Back End Tests" verbose = true begin
    include("./backends/docx/helpers.jl")
    include("./backends/docx/alignment.jl")
    include("./backends/docx/column_headers.jl")
    include("./backends/docx/continuation_cells.jl")
    include("./backends/docx/generic_table_format.jl")
    include("./backends/docx/structure.jl")
    include("./backends/docx/table_format.jl")
    include("./backends/docx/styles.jl")
    include("./backends/docx/highlighters.jl")
    include("./backends/docx/faces.jl")
    include("./backends/docx/widths.jl")
    include("./backends/docx/files.jl")
end

@testset "ODS Back End Tests" verbose = true begin
    include("./backends/ods/alignment.jl")
    include("./backends/ods/cell_values.jl")
    include("./backends/ods/column_headers.jl")
    include("./backends/ods/continuation_cells.jl")
    include("./backends/ods/faces.jl")
    include("./backends/ods/files_and_sheets.jl")
    include("./backends/ods/fills.jl")
    include("./backends/ods/formats.jl")
    include("./backends/ods/generic_table_format.jl")
    include("./backends/ods/formatters.jl")
    include("./backends/ods/heights_and_widths.jl")
    include("./backends/ods/highlighters.jl")
    include("./backends/ods/merged_cells.jl")
    include("./backends/ods/styles.jl")
end

@testset "HTML Back End Tests" verbose = true begin
    include("./backends/html/alignment.jl")
    include("./backends/html/cell_titles.jl")
    include("./backends/html/circular_reference.jl")
    include("./backends/html/column_width.jl")
    include("./backends/html/cropping.jl")
    include("./backends/html/decorations.jl")
    include("./backends/html/faces.jl")
    include("./backends/html/default.jl")
    include("./backends/html/divs.jl")
    include("./backends/html/footnotes.jl")
    include("./backends/html/full.jl")
    include("./backends/html/generic_table_format.jl")
    include("./backends/html/highlighters.jl")
    include("./backends/html/issues.jl")
    include("./backends/html/minify.jl")
    include("./backends/html/offset_arrays.jl")
    include("./backends/html/renderers.jl")
    include("./backends/html/special_cells.jl")
    include("./backends/html/stand_alone.jl")
    include("./backends/html/table_format.jl")
end

@testset "LaTeX Back End Tests" verbose = true begin
    include("./backends/latex/alignment.jl")
    include("./backends/latex/circular_reference.jl")
    include("./backends/latex/cropping.jl")
    include("./backends/latex/faces.jl")
    include("./backends/latex/decorations.jl")
    include("./backends/latex/default.jl")
    include("./backends/latex/full.jl")
    include("./backends/latex/generic_table_format.jl")
    include("./backends/latex/highlighters.jl")
    include("./backends/latex/horizontal_lines.jl")
    include("./backends/latex/offset_arrays.jl")
    include("./backends/latex/renderers.jl")
    include("./backends/latex/special_cells.jl")
    include("./backends/latex/vertical_lines.jl")
end

@testset "Markdown Back End Tests" verbose = true begin
    include("./backends/markdown/alignment.jl")
    include("./backends/markdown/circular_reference.jl")
    include("./backends/markdown/compact.jl")
    include("./backends/markdown/cropping.jl")
    include("./backends/markdown/faces.jl")
    include("./backends/markdown/decorations.jl")
    include("./backends/markdown/default.jl")
    include("./backends/markdown/footnotes.jl")
    include("./backends/markdown/full.jl")
    include("./backends/markdown/generic_table_format.jl")
    include("./backends/markdown/highlighters.jl")
    include("./backends/markdown/offset_arrays.jl")
    include("./backends/markdown/renderers.jl")
    include("./backends/markdown/special_cells.jl")
end

@testset "Text Back End Test" verbose = true begin
    include("./backends/text/alignment.jl")
    include("./backends/text/circular_reference.jl")
    include("./backends/text/column_widths.jl")
    include("./backends/text/cropping.jl")
    include("./backends/text/custom_cells.jl")
    include("./backends/text/decorations.jl")
    include("./backends/text/default.jl")
    include("./backends/text/errors.jl")
    include("./backends/text/faces.jl")
    include("./backends/text/footnotes.jl")
    include("./backends/text/full.jl")
    include("./backends/text/generic_table_format.jl")
    include("./backends/text/highlighters.jl")
    include("./backends/text/horizontal_lines.jl")
    include("./backends/text/issues.jl")
    include("./backends/text/line_breaks.jl")
    include("./backends/text/line_designs.jl")
    include("./backends/text/offset_arrays.jl")
    include("./backends/text/renderers.jl")
    include("./backends/text/special_cells.jl")
end

@testset "Typst Back End Tests" verbose = true begin
    include("./backends/typst/alignment.jl")
    include("./backends/typst/caption.jl")
    include("./backends/typst/circular_reference.jl")
    include("./backends/typst/faces.jl")
    include("./backends/typst/data_column_widths.jl")
    include("./backends/typst/cropping.jl")
    include("./backends/typst/decorations.jl")
    include("./backends/typst/default.jl")
    include("./backends/typst/full.jl")
    include("./backends/typst/generic_table_format.jl")
    include("./backends/typst/highlighters.jl")
    include("./backends/typst/horizontal_lines.jl")
    include("./backends/typst/minify.jl")
    include("./backends/typst/offset_arrays.jl")
    include("./backends/typst/renderers.jl")
    include("./backends/typst/special_cells.jl")
    include("./backends/typst/vertical_lines.jl")
    include("./ext/pretty_tables_typstry_ext.jl")
end

@testset "Tables.jl" verbose = true begin
    include("./tables.jl")
end

@testset "Faces" verbose = true begin
    include("./faces.jl")
end

@testset "Table Format" verbose = true begin
    include("./table_format.jl")
end

@testset "General Tests" verbose = true begin
    include("./general.jl")
end

@testset "PrettyTable Structure" verbose = true begin
    include("./pretty_table_structure.jl")
end

@testset "Pre-defined Formatters" verbose = true begin
    include("./predefined_formatters.jl")
end

@testset "Errors" verbose = true begin
    include("./errors.jl")
end
