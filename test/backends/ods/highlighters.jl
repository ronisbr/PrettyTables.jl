## Description #############################################################################
#
# ODS Back End: Test highlighters.
#
############################################################################################

@testset "Highlighters" verbose = true begin
    matrix = [
        1 2 3
        4 5 6
        7 8 9
    ]

    # == Three Constructor Types ===========================================================

    @testset "Three Constructor Types" verbose = true begin
        result = pretty_table(
            ODSFile,
            matrix;
            row_group_labels = [3 => "Group 1"],
            highlighters = [
                OdsHighlighter(
                    (data, i, j) -> (j == 1) && (data[i, j] > 3),
                    [
                        "color" => "red",
                        "bold" => "true",
                        "cell_fill_pattern" => "solid",
                        "cell_fill_fgColor" => "grey90",
                    ],
                ),
                OdsHighlighter(
                    (data, i, j) -> (data[i, j] == 2),
                    ["color" => "green", "bold" => "true"],
                ),
                OdsHighlighter(
                    (data, i, j) -> (j == 3) && (data[i, j] > 3),
                    ["color" => "blue", "bold" => "true"],
                ),
                OdsHighlighter((data, i, j) -> (data[i, j] == 3), "color" => "red"),
            ],
        )

        @test ODS.getFont(result[1], "B2").font["color"] == Dict("rgb" => "FF008000")
        @test ODS.getFont(result[1], "C2").font["color"] == Dict("rgb" => "FFFF0000")
        @test ODS.getFill(result[1], "A3").fill["patternFill"] ==
            Dict("patternType" => "solid", "fgrgb" => "FFE5E5E5")
        @test ODS.getFont(result[1], "C5").font["color"] == Dict("rgb" => "FF0000FF")
    end

    # == With Source Note Row ==============================================================

    @testset "With Source Note Row" verbose = true begin
        result = pretty_table(
            ODSFile,
            matrix;
            row_group_labels = [3 => "Group 1"],
            source_notes = "This is a source note.",
            highlighters = [
                OdsHighlighter(
                    (data, i, j) -> (j == 1) && (data[i, j] > 3),
                    [
                        "color" => "red",
                        "bold" => "true",
                        "cell_fill_pattern" => "solid",
                        "cell_fill_fgColor" => "grey90",
                    ],
                ),
                OdsHighlighter(
                    (data, i, j) -> (data[i, j] == 2),
                    ["color" => "green", "bold" => "true", "size" => "18"],
                ),
                OdsHighlighter(
                    (data, i, j) -> (j == 3) && (data[i, j] > 3),
                    ["color" => "blue", "bold" => "true"],
                ),
                OdsHighlighter((data, i, j) -> (data[i, j] == 3), "color" => "red"),
            ],
        )

        @test ODS.getFont(result[1], "B2").font["color"] == Dict("rgb" => "FF008000")
        @test ODS.getFont(result[1], "B2").font["sz"] == Dict("val" => "18")
        @test ODS.getFont(result[1], "C2").font["color"] == Dict("rgb" => "FFFF0000")
        @test ODS.getFill(result[1], "A3").fill["patternFill"] ==
            Dict("patternType" => "solid", "fgrgb" => "FFE5E5E5")
        @test ODS.getFont(result[1], "C5").font["color"] == Dict("rgb" => "FF0000FF")
    end
end

@testset "Highlighters Take Precedence Over the Data Cell Style" begin
    # The highlighter decoration must be applied after the section style. Otherwise, the
    # font attributes of `data_cell` would overwrite the highlighter.
    result = pretty_table(
        ODSFile,
        [1 2; 3 4];
        highlighters = [
            OdsHighlighter((data, i, j) -> data[i, j] > 2, ["color" => "red"])
        ],
        style = OdsTableStyle(; data_cell = ["italic" => "true"]),
    )

    font = ODS.getFont(result[1], "A3").font

    @test font["color"] == Dict("rgb" => "FFFF0000")
    @test haskey(font, "i")
    @test haskey(ODS.getFont(result[1], "A2").font, "i")
end
