// Query: orders (99,441 rows)
// Preserves all legitimate NULL lifecycle timestamps (160 approved, 1,783 carrier, 2,965 delivered).
// Adds order_purchase_date (Date) for clean 1:* relationship to dim_date.
let
    Source = PostgreSQL.Database("localhost:5433", "insightiq"),
    public_orders = Source{[Schema="public", Item="orders"]}[Data],
    SelectedColumns = Table.SelectColumns(
        public_orders,
        {
            "order_id", "customer_id", "order_status",
            "order_purchase_timestamp", "order_approved_at",
            "order_delivered_carrier_date", "order_delivered_customer_date",
            "order_estimated_delivery_date"
        }
    ),
    TypedColumns = Table.TransformColumnTypes(
        SelectedColumns,
        {
            {"order_id", type text},
            {"customer_id", type text},
            {"order_status", type text},
            {"order_purchase_timestamp", type datetime},
            {"order_approved_at", type datetime},
            {"order_delivered_carrier_date", type datetime},
            {"order_delivered_customer_date", type datetime},
            {"order_estimated_delivery_date", type datetime}
        }
    ),
    AddedPurchaseDate = Table.AddColumn(
        TypedColumns, "order_purchase_date",
        each if [order_purchase_timestamp] = null then null else DateTime.Date([order_purchase_timestamp]),
        type date
    ),
    AddedDeliveredDate = Table.AddColumn(
        AddedPurchaseDate, "order_delivered_date",
        each if [order_delivered_customer_date] = null then null else DateTime.Date([order_delivered_customer_date]),
        type date
    ),
    AddedEstimatedDate = Table.AddColumn(
        AddedDeliveredDate, "order_estimated_date",
        each if [order_estimated_delivery_date] = null then null else DateTime.Date([order_estimated_delivery_date]),
        type date
    )
in
    AddedEstimatedDate

