// Query: order_reviews (99,224 rows)
// Preserves all 99,224 rows (composite key review_id + order_id) and multiline comments.
let
    Source = PostgreSQL.Database("localhost:5433", "insightiq"),
    public_order_reviews = Source{[Schema="public", Item="order_reviews"]}[Data],
    SelectedColumns = Table.SelectColumns(
        public_order_reviews,
        {
            "review_id", "order_id", "review_score",
            "review_comment_title", "review_comment_message",
            "review_creation_date", "review_answer_timestamp"
        }
    ),
    TypedColumns = Table.TransformColumnTypes(
        SelectedColumns,
        {
            {"review_id", type text},
            {"order_id", type text},
            {"review_score", Int64.Type},
            {"review_comment_title", type text},
            {"review_comment_message", type text},
            {"review_creation_date", type datetime},
            {"review_answer_timestamp", type datetime}
        }
    ),
    CleanedComments = Table.TransformColumns(
        TypedColumns,
        {
            {"review_comment_title", fn_clean_text, type text},
            {"review_comment_message", fn_clean_text, type text}
        }
    )
in
    CleanedComments

