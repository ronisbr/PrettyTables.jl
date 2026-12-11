## Description #############################################################################
#
# ODS Back End: Test the borders of merged cells.
#
############################################################################################

@testset "Borders of Merged Cells" verbose = true begin
    # LibreOffice draws the borders of a merged cell from its first (anchor) cell, ignoring
    # the ones of the covered cells. Hence, the line at the right edge of a merged cell must
    # be the right border of the anchor cell.

    @testset "Merged Column Labels" begin
        result = pretty_table(
            ODSFile,
            [1 2 3; 4 5 6];
            column_labels = [["A", "B", "C"], ["a", "b", "c"]],
            merge_column_label_cells = [MergeCells(1, 1, 2, "AB")],
        )

        sheet = result[1]

        @test ODS.getMergedCells(sheet) == [ODS.CellRange("A1:B1")]
        @test ODS.getBorder(sheet, "A1").border["right"] ==
            Dict("rgb" => "FF000000", "style" => "thin")
        @test ODS.getBorder(sheet, "A1").border["bottom"] ==
            Dict("rgb" => "FF000000", "style" => "thin")
    end

    @testset "Merged Column Label at the Right Edge" begin
        result = pretty_table(
            ODSFile,
            [1 2 3; 4 5 6];
            column_labels = [["A", "B", "C"], ["a", "b", "c"]],
            merge_column_label_cells = [MergeCells(1, 2, 2, "BC")],
        )

        sheet = result[1]

        @test ODS.getMergedCells(sheet) == [ODS.CellRange("B1:C1")]
        @test ODS.getBorder(sheet, "B1").border["right"] ==
            Dict("rgb" => "FF000000", "style" => "thick")
    end

    @testset "Row Group Labels" begin
        result = pretty_table(
            ODSFile, [1 2 3; 4 5 6]; row_group_labels = [2 => "Group"]
        )

        sheet = result[1]

        # Rows: column labels (1), first data row (2), row group label (3), second data
        # row (4).
        @test sheet["A3"] == "Group"
        @test ODS.CellRange("A3:C3") ∈ ODS.getMergedCells(sheet)

        border = ODS.getBorder(sheet, "A3").border
        @test border["left"] == Dict("rgb" => "FF000000", "style" => "thick")
        @test border["right"] == Dict("rgb" => "FF000000", "style" => "thick")
    end
end
