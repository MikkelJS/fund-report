let
  Source = Corrections,
  #"Filtered rows" = Table.SelectRows(Source, each ([source] = "prices"))
in
  #"Filtered rows"
