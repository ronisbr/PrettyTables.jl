module PrettyTables

using Markdown
using Printf
using Reexport
using StringManipulation
using Tables

# We add REPL.jl as dependency only to decrease the enormous precompilation time observed in
# Julia 1.11 and 1.12. For more information, check:
#
#   https://github.com/JuliaLang/julia/issues/56080
#
# In Julia 1.13 or newer, loading it does not reduce the precompilation time, but it increases
# the time to load the package by about 50 ms.
@static if v"1.11" <= VERSION < v"1.13"
    using REPL
end

@reexport using Crayons
@reexport using StyledStrings

# `Face` and `SimpleColor` are public in StyledStrings.jl but not exported. Hence, we export
# them so that the user can style the tables without importing StyledStrings.jl.
using StyledStrings: Face, SimpleColor
export Face, SimpleColor

import Base: @kwdef, axes, getindex, show
import LaTeXStrings: LaTeXString

# The performance of PrettyTables.jl does not increase by a lot of optimizations that is
# performed by the compiler. Hence, we disable them to improve compile time.
if isdefined(Base, :Experimental) && isdefined(Base.Experimental, Symbol("@optlevel"))
    @eval Base.Experimental.@optlevel 1
end

############################################################################################
#                                          Types                                           #
############################################################################################

include("./types.jl")
include("./faces.jl")
include("./table_format.jl")
include("./table_style.jl")

############################################################################################
#                                         Includes                                         #
############################################################################################

include("./documentation.jl")
include("./helpers.jl")
include("./main.jl")
include("./misc.jl")
include("./predefined_formatters.jl")
include("./private.jl")
include("./tables.jl")

include("./backends/latex/types.jl")
include("./backends/latex/faces.jl")
include("./backends/latex/table_format.jl")
include("./backends/latex/documentation.jl")
include("./backends/latex/helpers.jl")
include("./backends/latex/latex_backend.jl")
include("./backends/latex/predefined_formats.jl")
include("./backends/latex/private.jl")
include("./backends/latex/render_cell.jl")

include("./backends/html/types.jl")
include("./backends/html/faces.jl")
include("./backends/html/table_format.jl")
include("./backends/html/documentation.jl")
include("./backends/html/helpers.jl")
include("./backends/html/html_backend.jl")
include("./backends/html/private.jl")
include("./backends/html/render_cell.jl")

include("./backends/markdown/types.jl")
include("./backends/markdown/faces.jl")
include("./backends/markdown/table_format.jl")
include("./backends/markdown/documentation.jl")
include("./backends/markdown/markdown_backend.jl")
include("./backends/markdown/private.jl")
include("./backends/markdown/render_cell.jl")

include("./backends/text/types.jl")
include("./backends/text/line_designs.jl")
include("./backends/text/table_format.jl")
include("./backends/text/documentation.jl")
include("./backends/text/column_widths.jl")
include("./backends/text/display.jl")
include("./backends/text/helpers.jl")
include("./backends/text/predefined_formats.jl")
include("./backends/text/private.jl")
include("./backends/text/render_cell.jl")
include("./backends/text/render_table.jl")
include("./backends/text/text_backend.jl")

include("./backends/excel/types.jl")
include("./backends/excel/faces.jl")
include("./backends/excel/table_format.jl")
include("./backends/excel/documentation.jl")
include("./backends/excel/helpers.jl")
include("./backends/excel/excel_backend.jl")

include("./backends/docx/types.jl")
include("./backends/docx/faces.jl")
include("./backends/docx/table_format.jl")
include("./backends/docx/documentation.jl")
include("./backends/docx/helpers.jl")
include("./backends/docx/docx_backend.jl")

include("./backends/ods/types.jl")
include("./backends/ods/faces.jl")
include("./backends/ods/table_format.jl")
include("./backends/ods/documentation.jl")
include("./backends/ods/helpers.jl")
include("./backends/ods/ods_backend.jl")

include("./backends/typst/types.jl")
include("./backends/typst/faces.jl")
include("./backends/typst/table_format.jl")
include("./backends/typst/documentation.jl")
include("./backends/typst/helpers.jl")
include("./backends/typst/typst_backend.jl")
include("./backends/typst/private.jl")
include("./backends/typst/render_cell.jl")

include("./highlighter.jl")

include("./printing_state/alignment.jl")
include("./printing_state/data.jl")
include("./printing_state/information.jl")
include("./printing_state/iterator.jl")
include("./printing_state/lines.jl")

############################################################################################
#                                      Precompilation                                      #
############################################################################################

include("./precompile.jl")

end # module
