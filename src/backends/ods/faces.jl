## Description #############################################################################
#
# Conversion of faces into ODS decorations.
#
############################################################################################

export ods_decoration

"""
    ods_decoration(face::Face) -> Vector{OdsPair}

Convert the `face` of StyledStrings.jl into the attributes used by the ODS back end, which
can be passed to an [`OdsHighlighter`](@ref) or to a field of [`OdsTableStyle`](@ref).

The conversion is:

| Face Attribute                | ODS Attribute                                                   |
|:------------------------------|:----------------------------------------------------------------|
| `font`                        | `name`                                                          |
| `height` (`Int`, deci-points) | `size` (rounded to points)                                      |
| `weight`                      | `bold => "true"` (bold weights)                                 |
| `slant`                       | `italic => "true"` (`:italic` and `:oblique`)                   |
| `foreground`                  | `color => "FFRRGGBB"`                                           |
| `background`                  | `cell_fill_pattern => "solid"` and `cell_fill_fgColor => "FFRRGGBB"` |
| `underline`                   | `under => "single"`                                             |
| `strikethrough`               | `strike => "true"`                                              |

The colors are resolved with `StringManipulation.face_color_rgb`, so that the default color
of the terminal and unknown names are ignored. The light weights, a `Float64` `height`, and
the attributes `inverse` and `inherit` are ignored, as well as the color and style of the
underline.

# Examples

```julia
julia> ods_decoration(Face(; weight = :bold, foreground = "#ff0000"))
2-element Vector{Pair{String, String}}:
  "bold" => "true"
 "color" => "FFFF0000"
```
"""
function ods_decoration(face::Face)
    d = OdsPair[]

    _face_is_bold(face) && push!(d, "bold" => "true")
    _face_is_italic(face) && push!(d, "italic" => "true")
    _face_is_underlined(face) && push!(d, "under" => "single")
    _face_is_struck(face) && push!(d, "strike" => "true")

    isnothing(face.font) || push!(d, "name" => face.font)

    if face.height isa Int
        size = max(1, round(Int, face.height / 10, RoundNearestTiesUp))
        push!(d, "size" => string(size))
    end

    fg = _face_color_hex(face.foreground; uppercase = true)
    isnothing(fg) || push!(d, "color" => "FF" * fg)

    bg = _face_color_hex(face.background; uppercase = true)
    isnothing(bg) ||
        push!(d, "cell_fill_pattern" => "solid", "cell_fill_fgColor" => "FF" * bg)

    return d
end

# Define `_ods__decoration`, `_ods__column_label_decoration`, and
# `_ods__highlighter_decoration`.
@_define_decoration_converters(ods, "ODS", ods_decoration, Vector{OdsPair}, Pair)
