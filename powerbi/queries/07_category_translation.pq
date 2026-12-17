// Query: stg_category_translation (71 rows — Reference only, Enable Load = False)
let
    Source = PostgreSQL.Database("localhost:5433", "insightiq"),
    public_category_translation = Source{[Schema="public", Item="category_translation"]}[Data],
    SelectedColumns = Table.SelectColumns(
        public_category_translation,
        {"product_category_name", "product_category_name_english"}
    ),
    TypedColumns = Table.TransformColumnTypes(
        SelectedColumns,
        {
            {"product_category_name", type text},
            {"product_category_name_english", type text}
        }
    )
in
    TypedColumns

