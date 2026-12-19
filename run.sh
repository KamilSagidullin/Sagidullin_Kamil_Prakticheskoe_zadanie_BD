#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
db="${1:-kamil_sportshop}"
mkdir -p run-results
psql_cmd=(psql --no-psqlrc --set ON_ERROR_STOP=1 --dbname "$db")
run() {
    "${psql_cmd[@]}" -f "sql/$1"
}
csv_query() {
    "${psql_cmd[@]}" --quiet --csv -f "sql/$1" > "run-results/$2"
}
plans() {
    local phase=$1
    for i in 1 2 3 4; do
        printf 'RUN %s\n' "$i"
        "${psql_cmd[@]}" --quiet --no-align --tuples-only -f sql/06a_explain.sql
        printf '\n'
    done > "run-results/explain_$phase.txt"
}
"${psql_cmd[@]}" -c 'SELECT version();'
run 01_schema.sql
run 02_seed.sql
csv_query 03_cte_top_products.sql cte_top_products.csv
csv_query 04_join_orders_payment.sql join_orders_payment.csv
csv_query 05_window_sales.sql window_sales.csv
plans before
run 06b_index.sql
plans after
csv_query 03_cte_top_products.sql cte_after.csv
cmp run-results/cte_top_products.csv run-results/cte_after.csv
run 07_warehouse.sql
run 08_load_warehouse.sql
csv_query 09_warehouse_query.sql warehouse_query.csv
run 10_verify.sql
run 11_dashboard.sql
run 12_verify_dashboard.sql
"${psql_cmd[@]}" --quiet --csv -c     'SELECT * FROM analytics.v_monthly_category_sales WHERE month_start=DATE '\''2026-12-01'\'' ORDER BY revenue DESC, category_name;'     > run-results/dashboard_sample.csv
run 08_load_warehouse.sql
run 10_verify.sql
run 12_verify_dashboard.sql
echo 'Все SQL-скрипты успешно выполнены. Результаты: run-results/'
