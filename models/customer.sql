WITH customers AS (
    -- Reference the 'stg_customers' model
    SELECT * 
    FROM {{ ref('stg_customers') }}
),

orders AS (
    -- Reference the 'stg_orders' model
    SELECT * 
    FROM {{ ref('stg_orders') }}
),

customer_orders AS (
    -- Aggregate customer orders
    SELECT
        customer_id,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS most_recent_order_date,
        COUNT(order_id) AS number_of_orders
    FROM orders
    GROUP BY customer_id  -- Using 'customer_id' directly instead of 'group by 1'
),

final AS (
    -- Join the customer data with the aggregated order data
    SELECT
        customers.customer_id,
        customers.first_name,
        customers.last_name,
        customer_orders.first_order_date,
        customer_orders.most_recent_order_date,
        COALESCE(customer_orders.number_of_orders, 0) AS number_of_orders
    FROM customers
    LEFT JOIN customer_orders
    USING (customer_id)
)

-- Final selection
SELECT * 
FROM final