// fn_clean_text: Null-safe whitespace trimmer for Power Query M.
(input as nullable text) as nullable text =>
let
    trimmed = if input = null then null else Text.Trim(input),
    result = if trimmed = "" then null else trimmed
in
    result

