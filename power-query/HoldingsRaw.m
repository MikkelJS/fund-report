let
  Source = Csv.Document(File.Contents("/path/to/data/holdings.csv"),[Delimiter=",", Columns=3, QuoteStyle=QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"date", type date}, {"ticker", type text}, {"weight", type number}}, "en-US")
in
  #"Changed column type"
