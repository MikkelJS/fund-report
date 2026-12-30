let
  Source = PricesRaw,
  #"Merged queries" = Table.NestedJoin(Source, {"date", "ticker"}, PriceCorrections, {"date", "ticker"}, "PriceCorrections", JoinKind.LeftOuter),
  #"Expanded PriceCorrections" = Table.ExpandTableColumn(#"Merged queries", "PriceCorrections", {"corrected_value"}, {"corrected_value"}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Expanded PriceCorrections", "price_new", each if [corrected_value] <> null then [corrected_value] else [price]), {{"price_new", type number}}),
  #"Removed columns" = Table.RemoveColumns(#"Added custom", {"price", "corrected_value"}),
  #"Removed duplicates" = Table.Distinct(#"Removed columns", {"date", "ticker"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed duplicates", {{"price_new", "price"}})
in
  #"Renamed columns"
