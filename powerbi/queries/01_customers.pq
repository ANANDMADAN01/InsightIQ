// Query: customers (99,441 rows)
// Fix: Explicitly selects the 5 business columns (drops public.orders navigation column)
// and enforces Text on customer_zip_code_prefix to preserve 23,995 leading-zero ZIPs.
let
    Source = PostgreSQL.Database("localhost:5433", "insightiq"),
    public_customers = Source{[Schema="public", Item="customers"]}[Data],
    SelectedColumns = Table.SelectColumns(
        public_customers,
        {"customer_id", "customer_unique_id", "customer_zip_code_prefix", "customer_city", "customer_state"}
    ),
    TypedColumns = Table.TransformColumnTypes(
        SelectedColumns,
        {
            {"customer_id", type text},
            {"customer_unique_id", type text},
            {"customer_zip_code_prefix", type text},
            {"customer_city", type text},
            {"customer_state", type text}
        }
    )
in
    TypedColumns

