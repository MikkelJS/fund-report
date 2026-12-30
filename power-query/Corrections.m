let
  Source = Csv.Document(File.Contents("/path/to/data/corrections.csv"),[Delimiter=",", Columns=5, QuoteStyle=QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"source", type text}, {"date", type date}, {"ticker", type text}, {"corrected_value", type number}, {"reason", type text}}, "en-US")
in
  #"Changed column type"
