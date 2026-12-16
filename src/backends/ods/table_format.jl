## Description #############################################################################
#
# ODS Back End: Conversion of the backend-agnostic table format and style.
#
############################################################################################

# The native objects of this back end select it when `backend = :auto`.
_backend_of(::Union{OdsTableFormat, OdsTableStyle}) = :ods

"""
    _ods__table_style(style::Union{TableStyle, OdsTableStyle}) -> OdsTableStyle

Convert `style` to an `OdsTableStyle`. A native `OdsTableStyle` is returned unchanged,
whereas the fields of a backend-agnostic [`TableStyle`](@ref) override the ones of the
default ODS table style.
"""
_ods__table_style(style::OdsTableStyle) = style
_ods__table_style(style::TableStyle) = OdsTableStyle(; _table_style_kwargs(style)...)

function _ods__table_style(style::Any)
    return throw(
        ArgumentError(
            "The ODS back end does not support a style of type `$(typeof(style))`. Use `OdsTableStyle` or the backend-agnostic `TableStyle`.",
        ),
    )
end

export ods_line_style

"""
    ods_line_style(line_style::LineStyle; default::Vector{OdsPair} = OdsPair["style" => "thin", "color" => "Black"]) -> Vector{OdsPair}

Convert `line_style` into the border attributes used by the ODS back end.

The ODS border style is selected from the combination of the `style` and `width` fields
(unset fields default to `:solid` and `:thin`):

| `style` \\ `width` | `:thin`    | `:medium`        | `:thick`         |
|:-------------------|:-----------|:-----------------|:-----------------|
| `:solid`           | `thin`     | `medium`         | `thick`          |
| `:dashed`          | `dashed`   | `mediumDashed`   | `mediumDashed`   |
| `:dotted`          | `dotted`   | `dotted`         | `dotted`         |
| `:double`          | `double`   | `double`         | `double`         |

The `color` is converted to the 8-digit value `"FFRRGGBB"`. An unset `style` or `width`
keeps the one of the border attributes in `default`, and a color that is `nothing` or
cannot be resolved to a 24-bit value keeps the color in `default`.
"""
function ods_line_style(
    line_style::LineStyle;
    default::Vector{OdsPair} = OdsPair["style" => "thin", "color" => "Black"],
)
    default_style = something(_ods__pair_value(default, "style"), "thin")
    default_color = something(_ods__pair_value(default, "color"), "Black")

    # The default border style carries a width and a style. We only need them when the
    # corresponding field of the line style is unset.
    default_width_symbol = if (default_style == "thick")
        :thick
    elseif startswith(default_style, "medium")
        :medium
    else
        :thin
    end

    default_style_symbol = if occursin("ashed", default_style)
        :dashed
    elseif (default_style == "dotted")
        :dotted
    elseif (default_style == "double")
        :double
    else
        :solid
    end

    style = isnothing(line_style.style) ? default_style_symbol : line_style.style
    width = isnothing(line_style.width) ? default_width_symbol : line_style.width

    border_style = if style == :dashed
        width == :thin ? "dashed" : "mediumDashed"
    elseif style == :dotted
        "dotted"
    elseif style == :double
        "double"
    else
        width == :thin ? "thin" : (width == :medium ? "medium" : "thick")
    end

    color_hex = _face_color_hex(line_style.color; uppercase = true)
    color     = isnothing(color_hex) ? default_color : "FF" * color_hex

    return OdsPair["style" => border_style, "color" => color]
end

"""
    _ods__pair_value(pairs::Vector{OdsPair}, key::String) -> Union{Nothing, String}

Return the value of the first pair in `pairs` with `key`, or `nothing` if there is none.
"""
function _ods__pair_value(pairs::Vector{OdsPair}, key::String)
    for (k, v) in pairs
        (k == key) && return v
    end

    return nothing
end

"""
    _ods__table_format(table_format::Union{TableFormat, OdsTableFormat}) -> OdsTableFormat

Convert `table_format` to an `OdsTableFormat`. A native `OdsTableFormat` is returned
unchanged, whereas the fields of a backend-agnostic [`TableFormat`](@ref) override the ones
of the default ODS table format. The ODS-only field
`horizontal_line_between_column_labels` keeps its default.
"""
_ods__table_format(table_format::OdsTableFormat) = table_format

function _ods__table_format(table_format::Any)
    return throw(
        ArgumentError(
            "The ODS back end does not support a table format of type `$(typeof(table_format))`. Use `OdsTableFormat` or the backend-agnostic `TableFormat`.",
        ),
    )
end

function _ods__table_format(table_format::TableFormat)
    def = _DEFAULT_ODS_TABLE_FORMAT

    return OdsTableFormat(;
        borders = _table_format_borders(table_format, def.borders, ods_line_style),
        _table_format_presence_fields(table_format, def)...,
    )
end

"""
    TableLines(tf::OdsTableFormat, table_data::TableData) -> TableLines

Resolve the line presence of the ODS table format `tf` for `table_data` (see
[`TableLines`](@ref)). The lines between the column label rows are either all drawn or none.
"""
function TableLines(tf::OdsTableFormat, table_data::TableData)
    horizontal_lines_at_column_labels =
        tf.horizontal_line_between_column_labels ? :all : :none

    return _table_lines(tf, table_data; horizontal_lines_at_column_labels)
end
