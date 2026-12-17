// Query: order_items (112,650 rows)
// CRITICAL FIX: Restores order_id (previously removed by mistake in INSIGHTIQ.pbix)
// while removing only auto-generated navigation columns (public.orders, public.products, public.sellers).
let
    Source = PostgreSQL.Database("localhost:5433", "insightiq"),
    public_order_items = Source{[Schema="public", Item="order_items"]}[Data],
    SelectedColumns = Table.SelectColumns(
        public_order_items,
        {"order_id", "order_item_id", "product_id", "seller_id", "shipping_limit_date", "price", "freight_value"}
    ),
    TypedColumns = Table.TransformColumnTypes(
        SelectedColumns,
        {
            {"order_id", type text},
            {"order_item_id", Int64.Type},
            {"product_id", type text},
            {"seller_id", type text},
            {"shipping_limit_date", type datetime},
            {"price", type number},
            {"freight_value", type number}
        }
    )
in
    TypedColumns

