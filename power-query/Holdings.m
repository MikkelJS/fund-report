let
  Source = HoldingsRaw,
  #"Merged queries" = Table.NestedJoin(Source, {"date", "ticker"}, HoldingsCorrections, {"date", "ticker"}, "HoldingsCorrections", JoinKind.LeftOuter),
  #"Expanded HoldingsCorrections" = Table.ExpandTableColumn(#"Merged queries", "HoldingsCorrections", {"corrected_value"}, {"corrected_value"}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Expanded HoldingsCorrections", "weight_new", each if [corrected_value] <> null then [corrected_value] else [weight]), {{"weight_new", type number}}),
  #"Removed columns" = Table.RemoveColumns(#"Added custom", {"weight", "corrected_value"}),
  #"Removed duplicates" = Table.Distinct(#"Removed columns", {"date", "ticker"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed duplicates", {{"weight_new", "weight"}})
in
  #"Renamed columns"
