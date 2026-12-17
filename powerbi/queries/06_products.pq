// Query: products (32,951 rows)
// Fix: Reads public.products with Value.NativeQuery(..., [EnableFolding = false]) so
// Power BI's PostgreSQL connector streams all 32,951 rows in a single query instead of
// falling back to PagingEnumerator (which splits LIMIT 4096 + unordered OFFSET 4096
// when downstream M steps break folding, causing duplicate/skipped product_ids).
// Preserves MergedTranslation -> ExpandedTranslation -> AddedResolvedCategory cleanly.
let
    Source = PostgreSQL.Database("localhost:5433", "insightiq"),
    public_products = Value.NativeQuery(
        Source,
        "SELECT product_id, product_category_name, product_name_lenght, product_description_lenght, product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm FROM public.products",
        null,
        [EnableFolding = false]
    ),
    TypedColumns = Table.TransformColumnTypes(
        public_products,
        {
            {"product_id", type text},
            {"product_category_name", type text},
            {"product_name_lenght", Int64.Type},
            {"product_description_lenght", Int64.Type},
            {"product_photos_qty", Int64.Type},
            {"product_weight_g", Int64.Type},
            {"product_length_cm", Int64.Type},
            {"product_height_cm", Int64.Type},
            {"product_width_cm", Int64.Type}
        }
    ),
    CategoryTranslation = Table.Buffer(
        Table.SelectColumns(
            Source{[Schema="public", Item="category_translation"]}[Data],
            {"product_category_name", "product_category_name_english"}
        )
    ),
    MergedTranslation = Table.NestedJoin(
        TypedColumns,
        {"product_category_name"},
        CategoryTranslation,
        {"product_category_name"},
        "CategoryTranslation",
        JoinKind.LeftOuter
    ),
    ExpandedTranslation = Table.ExpandTableColumn(
        MergedTranslation,
        "CategoryTranslation",
        {"product_category_name_english"},
        {"product_category_name_english"}
    ),
    AddedResolvedCategory = Table.AddColumn(
        ExpandedTranslation,
        "product_category_resolved",
        each
            if [product_category_name_english] <> null then [product_category_name_english]
            else if [product_category_name] <> null then [product_category_name]
            else "Unknown",
        type text
    )
in
    AddedResolvedCategory
