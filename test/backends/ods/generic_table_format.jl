## Description #############################################################################
#
# ODS Back End: Tests related with the backend-agnostic table format.
#
############################################################################################

@testset "Generic Table Format" begin
    matrix = [1 2; 3 4]

    # == Line Design =======================================================================

    result = pretty_table(
        ODSFile,
        matrix;
        table_format = TableFormat(;
            header_line = LineStyle(; style = :dashed, color = 0xff0000)
        ),
    )

    sheet = result[1]

    # The header line is the bottom border of the column label row. The unset width keeps
    # the default header border width (medium).
    @test ODS.getBorder(sheet, "A1").border["bottom"] ==
        Dict("style" => "mediumDashed", "rgb" => "FFFF0000")

    # The other borders must keep their defaults.
    @test ODS.getBorder(sheet, "A1").border["top"] ==
        Dict("style" => "thick", "rgb" => "FF000000")

    # == Line Presence =====================================================================

    result = pretty_table(
        ODSFile, matrix; table_format = TableFormat(; horizontal_line_at_beginning = false)
    )

    @test ODS.getBorder(result[1], "A1").border["top"] === nothing

    # == Native Format Still Works =========================================================

    result = pretty_table(
        ODSFile,
        matrix;
        table_format = OdsTableFormat(; horizontal_line_at_beginning = false),
    )

    @test ODS.getBorder(result[1], "A1").border["top"] === nothing

    # == Generic Table Style ===============================================================

    result = pretty_table(
        ODSFile,
        matrix;
        style = TableStyle(;
            first_line_column_label = Face(; slant = :italic, foreground = 0xff0000)
        ),
    )

    font = ODS.getFont(result[1], "A1").font
    @test haskey(font, "i")
    @test font["color"] == Dict("rgb" => "FFFF0000")

    # == Back End Selection and Unsupported Types ==========================================

    # A native table format selects the ODS back end when `backend = :auto`.
    @test pretty_table(matrix; table_format = OdsTableFormat()) isa ODSFile
    @test pretty_table(matrix; style = OdsTableStyle()) isa ODSFile

    @test_throws "does not support a table format of type" pretty_table(
        matrix; backend = :ods, table_format = TypstTableFormat()
    )

    @test_throws "does not support a style of type" pretty_table(
        matrix; backend = :ods, style = TypstTableStyle()
    )
end
