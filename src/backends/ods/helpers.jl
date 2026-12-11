## Description #############################################################################
#
# ODS Back End: Helpers for designing table formats.
#
############################################################################################

export @ods__all_horizontal_lines, @ods__all_vertical_lines
export @ods__no_horizontal_lines, @ods__no_vertical_lines

"""
    @ods__all_horizontal_lines

Return the keyword arguments to be splatted into [`OdsTableFormat`](@ref) to enable all
horizontal lines.

# Examples

```julia
# Enable all horizontal lines.
table_format = OdsTableFormat(; @ods__all_horizontal_lines)

# Enable all horizontal lines but suppress data-row underlines.
table_format = OdsTableFormat(; @ods__all_horizontal_lines, horizontal_lines_at_data_rows = :none)
```
"""
macro ods__all_horizontal_lines()
    return _line_presence_keywords(
        true, _HORIZONTAL_LINE_PRESENCE_FIELDS..., :horizontal_line_between_column_labels
    )
end

"""
    @ods__all_vertical_lines

Return the keyword arguments to be splatted into [`OdsTableFormat`](@ref) to enable all
vertical lines.

# Examples

```julia
# Enable all vertical lines.
table_format = OdsTableFormat(; @ods__all_vertical_lines)

# Enable all vertical lines but suppress the row-number column divider.
table_format = OdsTableFormat(; @ods__all_vertical_lines, vertical_line_after_row_number_column = false)
```
"""
macro ods__all_vertical_lines()
    return _line_presence_keywords(true, _VERTICAL_LINE_PRESENCE_FIELDS...)
end

"""
    @ods__no_horizontal_lines

Return the keyword arguments to be splatted into [`OdsTableFormat`](@ref) to suppress all
horizontal lines.

# Examples

```julia
# Suppress all horizontal lines.
table_format = OdsTableFormat(; @ods__no_horizontal_lines)

# Suppress all horizontal lines except the one after the column labels.
table_format = OdsTableFormat(; @ods__no_horizontal_lines, horizontal_line_after_column_labels = true)
```
"""
macro ods__no_horizontal_lines()
    return _line_presence_keywords(
        false, _HORIZONTAL_LINE_PRESENCE_FIELDS..., :horizontal_line_between_column_labels
    )
end

"""
    @ods__no_vertical_lines

Return the keyword arguments to be splatted into [`OdsTableFormat`](@ref) to suppress all
vertical lines.

# Examples

```julia
# Suppress all vertical lines.
table_format = OdsTableFormat(; @ods__no_vertical_lines)

# Suppress all vertical lines except the one at the beginning.
table_format = OdsTableFormat(; @ods__no_vertical_lines, vertical_line_at_beginning = true)
```
"""
macro ods__no_vertical_lines()
    return _line_presence_keywords(false, _VERTICAL_LINE_PRESENCE_FIELDS...)
end
