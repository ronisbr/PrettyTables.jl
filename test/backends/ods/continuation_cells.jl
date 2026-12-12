## Description #############################################################################
#
# ODS Back End: Test continuation cells (⋮, ⋯, ⋱).
#
############################################################################################

@testset "Continuation Cells" verbose = true begin
    # == Vertical Cropping Yields ⋮ Cells ==================================================

    @testset "Vertical cropping yields ⋮ cells with default style" verbose = true begin
        # With more rows than `maximum_number_of_rows`, a continuation row is appended.
        # The placeholder characters (\"⋮\") live in the continuation row at every column.
        # Under the default `OdsTableStyle`, the continuation cells must inherit the
        # `data_cell` decoration (an empty `OdsPair` vector), so the rendered font must
        # not contain the `b` (bold) key that `style.row_number_label` would introduce.
        data = reshape(1:9, 3, 3)  # 3 rows, 3 columns
        result = pretty_table(ODSFile, data; backend = :ods, maximum_number_of_rows = 1)

        # Find the continuation row (the row containing \"⋮\") in column A.
        cont_row = nothing
        for r in 1:10
            v = result[1]["A$(r)"]
            if !ismissing(v) && v == "⋮"
                cont_row = r
                break
            end
        end
        @test cont_row !== nothing

        # The continuation cell's font must not carry the bold attribute that the
        # `row_number_label` style (default `[\"bold\" => \"true\"]`) would apply.
        for col in ("A", "B", "C")
            font = ODS.getFont(result[1], "$(col)$(cont_row)").font
            @test !haskey(font, "b")
        end
    end

    # == Cropping in Both Directions Yields a ⋱ Cell =======================================

    @testset "Cropping in both directions yields a ⋱ cell" verbose = true begin
        data = reshape(1:9, 3, 3)
        result = pretty_table(
            ODSFile, data; maximum_number_of_rows = 1, maximum_number_of_columns = 1
        )

        # Column labels, the first data row, and the continuation row.
        @test result[1]["A3"] == "⋮"
        @test result[1]["B1"] == "⋯"
        @test result[1]["B3"] == "⋱"
    end
end
