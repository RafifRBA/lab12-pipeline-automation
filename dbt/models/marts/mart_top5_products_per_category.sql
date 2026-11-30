with r as (
    select
        p.category,
        p.product_name,
        sum(f.quantity)     as total_qty,
        sum(f.total_amount) as revenue
    from {{ ref('fact_sales') }}  f
    join {{ ref('dim_product') }} p on f.product_id = p.product_id
    group by 1, 2
),
ranked as (
    select
        *,
        row_number() over (partition by category order by total_qty desc) as rnk
    from r
)
select *
from ranked
where rnk <= 5
order by category, rnk