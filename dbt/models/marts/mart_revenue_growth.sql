with m as (
    select
        d.ym,
        sum(f.total_amount) as revenue
    from {{ ref('fact_sales') }} f
    join {{ ref('dim_date') }}   d on f.date_key = d.date_key
    group by 1
)
select
    ym,
    revenue,
    lag(revenue) over (order by ym) as prev_revenue,
    round(
        (revenue - lag(revenue) over (order by ym)) * 100.0
        / nullif(lag(revenue) over (order by ym), 0),
        2
    ) as growth_pct
from m
order by ym