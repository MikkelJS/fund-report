let
  Source = Csv.Document(File.Contents("/path/to/data/benchmark.csv"),[Delimiter=",", Columns=3, QuoteStyle=QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"date", type date}, {"index", type number}, {"rate_pa", type number}}, "en-US")
in
  #"Changed column type"
