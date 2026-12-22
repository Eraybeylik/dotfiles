-- Generated from matugen/palette.json by apply-theme.sh, do not edit by hand.
return {
<* for name, value in colors *>
    {{name}} = "{{value.default.hex_stripped}}",
<* endfor *>
}
