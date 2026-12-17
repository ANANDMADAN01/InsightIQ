// Query: sellers (3,095 rows)
// Enforces Text on seller_zip_code_prefix to preserve 1,027 leading-zero ZIP codes.
let
    Source = PostgreSQL.Database("localhost:5433", "insightiq"),
    public_sellers = Source{[Schema="public", Item="sellers"]}[Data],
    SelectedColumns = Table.SelectColumns(
        public_sellers,
        {"seller_id", "seller_zip_code_prefix", "seller_city", "seller_state"}
    ),
    TypedColumns = Table.TransformColumnTypes(
        SelectedColumns,
        {
            {"seller_id", type text},
            {"seller_zip_code_prefix", type text},
            {"seller_city", type text},
            {"seller_state", type text}
        }
    )
in
    TypedColumns

