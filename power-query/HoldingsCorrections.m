let
  Source = Corrections,
  #"Filtered rows" = Table.SelectRows(Source, each ([source] = "holdings"))
in
  #"Filtered rows"
