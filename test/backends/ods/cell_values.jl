## Description #############################################################################
#
# ODS Back End: Tests related with the values written to the cells.
#
############################################################################################

@testset "Cell Values" verbose = true begin
    @testset "Native Values" verbose = true begin
        data   = Any[true nothing Int32(3) Float32(1.5)]
        result = pretty_table(ODSFile, data)
        sheet  = result[1]

        @test sheet["A2"] === true
        @test ismissing(sheet["B2"])
        @test sheet["C2"] === Int64(3)
        @test sheet["D2"] === 1.5
    end

    @testset "Renderer" verbose = true begin
        result = pretty_table(ODSFile, [:a "b"]; renderer = :show)
        @test result[1]["A2"] == ":a"

        # Strings are written as they are, without the quotes added by `show`.
        @test result[1]["B2"] == "b"

        result = pretty_table(ODSFile, [:a "b"])
        @test result[1]["A2"] == "a"
    end

    @testset "Boolean Attributes" verbose = true begin
        result = pretty_table(
            ODSFile, [1 2]; style = OdsTableStyle(; data_cell = ["bold" => "false"])
        )
        @test !haskey(ODS.getFont(result[1], "A2").font, "b")

        result = pretty_table(
            ODSFile, [1 2]; style = OdsTableStyle(; data_cell = ["bold" => "true"])
        )
        @test haskey(ODS.getFont(result[1], "A2").font, "b")
    end

    @testset "Line Count of Values That Are Not Strings" verbose = true begin
        ext = Base.get_extension(PrettyTables, :PrettyTablesOpenDocumentSpreadsheetsExt)
        @test ext._ods__text_lines(1) == 1
        @test ext._ods__text_lines("a\nb") == 2
    end
end

@testset "Fallback Without the Extension" begin
    # The fallback in PrettyTables handles the calls when OpenDocumentSpreadsheets.jl is not
    # loaded. The method of the extension requires a `PrintingSpec`, so a call without
    # arguments reaches the fallback even here.
    @test_throws "requires the OpenDocumentSpreadsheets.jl" PrettyTables._ods__print()
end
