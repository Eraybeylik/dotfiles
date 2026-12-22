#!/usr/bin/env bash
# Clipboard history for the Quickshell menu. Decodes the newest images to a
# private folder in memory ($XDG_RUNTIME_DIR), where the menu shows them.
dir="$XDG_RUNTIME_DIR/clip-images"
mkdir -pm 700 "$dir"
list=$(cliphist list | tr -d "\0")
while IFS=$'\t' read -r id _; do
    [[ -s "$dir/$id" ]] || cliphist decode "$id" > "$dir/$id"
done < <(grep -aE $'^[0-9]+\t\\[\\[ binary data .*(png|jpe?g|bmp|webp|gif) ' <<< "$list" | head -30)
printf '%s\n' "$list"
