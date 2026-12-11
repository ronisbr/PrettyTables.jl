## Description #############################################################################
#
# ODS Back End: Test use of files and sheets.
#
############################################################################################

@testset "Files and Sheets" verbose = true begin

    # == Creating and Reading Tables =======================================================

    @testset "Creating and Reading Tables" verbose = true begin
        data = [1 2; 3 4]

        f = pretty_table(data; backend = :ods)
        @test f isa ODSFile
        @test f["prettytable"]["A1:B1"] == Any["Col. 1" "Col. 2"]
        @test f["prettytable"]["A2:B3"] == data

        f = pretty_table(data; backend = :ods, filename = "test.ods")
        @test f == "test.ods"
        @test isfile(f) === true

        ods = readods("test.ods")
        @test ods["prettytable"]["A1:B1"] == Any["Col. 1" "Col. 2"]
        @test ods["prettytable"]["A2:B3"] == data
    end

    # == File Modes ========================================================================

    @testset "File Modes" verbose = true begin
        data = [1 2; 3 4]

        @test_throws ErrorException pretty_table(
            data; backend = :ods, filename = "test.ods", mode = "w"
        )

        @test_throws ArgumentError pretty_table(
            data; backend = :ods, filename = "test.ods", mode = "r"
        )

        data2 = [7 8; 9 0]
        f = pretty_table(
            data2; backend = :ods, filename = "test.ods", mode = "w", overwrite = true
        )
        @test f == "test.ods"

        data3 = [5 6; 7 8]
        f = pretty_table(data3; backend = :ods, filename = "test.ods", mode = "rw")
        @test f isa ODSFile
        @test f["prettytable"]["A1:B1"] == Any["Col. 1" "Col. 2"]
        @test f["prettytable"]["A2:B3"] == data3

        writeods("test.ods", f; overwrite = true)
    end

    # == Anchor Cells ======================================================================

    @testset "Anchor Cells" verbose = true begin
        data = [1 2; 3 4]
        data3 = [5 6; 7 8]

        f = pretty_table(
            data; backend = :ods, filename = "test.ods", mode = "rw", anchor_cell = "D1"
        )
        @test f isa ODSFile
        @test f["prettytable"]["A1:B1"] == Any["Col. 1" "Col. 2"]
        @test f["prettytable"]["A2:B3"] == data3
        @test f["prettytable"]["D1:E1"] == Any["Col. 1" "Col. 2"]
        @test f["prettytable"]["D2:E3"] == data
    end

    # == ODS Worksheets ===================================================================

    @testset "ODS Worksheets" verbose = true begin
        data = [1 2; 3 4]
        data3 = [5 6; 7 8]

        f = openods("test.ods"; mode = "rw")
        newf = pretty_table(
            data; backend = :ods, sheet = ODS.addsheet!(f, "newsheet"), mode = "rw"
        )
        @test isnothing(newf) === true
        @test ODS.hassheet(f, "prettytable")
        @test ODS.hassheet(f, "newsheet")
        @test f["prettytable"]["A1:B1"] == Any["Col. 1" "Col. 2"]
        @test f["prettytable"]["A2:B3"] == data3
        @test f["newsheet"]["A1:B1"] == Any["Col. 1" "Col. 2"]
        @test f["newsheet"]["A2:B3"] == data

        @test_throws ArgumentError pretty_table(
            data;
            backend = :ods,
            filename = "test.ods",
            sheet = f["newsheet"],
            mode = "rw",
        )
    end

    # == Cleanup ===========================================================================

    isfile("test.ods") && rm("test.ods"; force = true)
end

@testset "Tables Without Data Rows" begin
    # The outer border logic used a fallback that computed a row above the first table row,
    # throwing an `ODSError` for tables without data and summary rows.
    result = pretty_table(ODSFile, Matrix{Float64}(undef, 0, 3))
    @test result[1]["A1"] == "Col. 1"

    result = pretty_table(ODSFile, Matrix{Float64}(undef, 0, 3); anchor_cell = "B3")
    @test result[1]["B3"] == "Col. 1"

    result = pretty_table(
        ODSFile, Matrix{Float64}(undef, 0, 3); show_column_labels = false
    )
    @test ismissing(result[1]["A1"])
end
