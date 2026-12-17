// Query: order_payments (103,886 rows)
let
    Source = PostgreSQL.Database("localhost:5433", "insightiq"),
    public_order_payments = Source{[Schema="public", Item="order_payments"]}[Data],
    SelectedColumns = Table.SelectColumns(
        public_order_payments,
        {"order_id", "payment_sequential", "payment_type", "payment_installments", "payment_value"}
    ),
    TypedColumns = Table.TransformColumnTypes(
        SelectedColumns,
        {
            {"order_id", type text},
            {"payment_sequential", Int64.Type},
            {"payment_type", type text},
            {"payment_installments", Int64.Type},
            {"payment_value", type number}
        }
    )
in
    TypedColumns

