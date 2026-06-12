// ======================================================================
// OverpassQL Grammar (Peggy)
// Translated from grammar.lark
// ======================================================================

// TOP LEVEL

query
    = settings:("[" _ s:global_setting _ "]" { return s })+ _ ";" _ statements:statement*
        { return {type: "query", settings, statements} }
    / statements:statement*
        { return {type: "query", settings: [], statements} }

// GLOBAL SETTINGS

global_setting
    = "timeout" _ ":" _ global_timeout
    / "maxsize" _ ":" _ global_maxsize
    / "out"     _ ":" _ global_output
    / "bbox"    _ ":" _ global_bbox
    / "date"    _ ":" _ global_date
    / "diff"    _ ":" _ global_diff
    / "adiff"   _ ":" _ global_adiff

global_timeout = value:INTEGER { return {type: "global_timeout", value} }
global_maxsize = value:INTEGER { return {type: "global_maxsize", value} }
global_bbox    = s:NUMBER _ "," _ w:NUMBER _ "," _ n:NUMBER _ "," _ e:NUMBER
    { return {type: "global_bbox", south: s, west: w, north: n, east: e} }
global_date    = value:DATETIME { return {type: "global_date", value} }
global_diff
    = from:DATETIME _ "," _ to:DATETIME { return {type: "global_diff", from, to} }
    / date:DATETIME                     { return {type: "global_diff", from: date, to: null} }
global_adiff
    = from:DATETIME _ "," _ to:DATETIME { return {type: "global_adiff", from, to} }
    / date:DATETIME                     { return {type: "global_adiff", from: date, to: null} }

global_output
    = "csv"   _ "(" _ spec:csv_spec _ ")"    { return {type: "global_output_csv", spec} }
    / "popup" _ "(" _ cfg:popup_config _ ")" { return {type: "global_output_popup", config: cfg} }
    / "popup"                                { return {type: "global_output_popup", config: null} }
    / "custom"                               { return {type: "global_output_custom"} }
    / "json"                                 { return {type: "global_output_json"} }
    / "xml"                                  { return {type: "global_output_xml"} }

csv_spec
    = first:csv_field rest:(_ "," _ f:csv_field { return f })*
      header:(_ ";" _ b:BOOLEAN { return b })?
      sep:(_ ";" _ s:STRING { return s })?
      { return {type: "csv_spec", fields: [first, ...rest], header, sep} }

csv_field
    = "::" _ builtin:csv_builtin { return {type: "csv_field_builtin", builtin} }
    / key:tag_key                { return {type: "csv_field_key", key} }

csv_builtin
    = '"' _ name:csv_builtin_complex _ '"' { return name }
    / '"' _ name:csv_builtin_simple _ '"'  { return name }
    / name:csv_builtin_simple              { return name }

csv_builtin_complex
    = "count:nodes" / "count:ways" / "count:relations" / "count:areas"

csv_builtin_simple
    = "id" / "type" / "otype" / "lat" / "lon"
    / "version" / "timestamp" / "changeset" / "uid" / "user" / "count"

popup_config
    = first:popup_token rest:(_ ";" _ t:popup_token { return t })* _ ";"?
      { return {type: "popup_config", tokens: [first, ...rest]} }

popup_token
    = parts:(STRING / $[^;)"']+)*
      { return {type: "popup_token", parts} }

