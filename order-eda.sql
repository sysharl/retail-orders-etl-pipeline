SELECT * FROM orders_analysis.orders;
## find top 10 highest reveue generating products
SELECT product_id, sum(sale_price)as sales FROM orders_analysis.orders as orders GROUP BY product_id ORDER BY sales DESC LIMIT 10;

## find top 5 highest selling products in each region
WITH ranked AS (
	SELECT
		region,
        product_id,
        SUM(sale_price) as sales,
        ROW_NUMBER() OVER (
			partition by region
            ORDER BY SUM(sale_price) DESC
        ) as sales_ranking
    FROM
		orders_analysis.orders 
	GROUP BY region, product_id
)

SELECT *
FROM ranked
WHERE  sales_ranking <= 5;

## find month over month growth comparison for 2022 and 2023 sales eg : jan 2022 vs jan 2023
with sales_month_year AS (
	SELECT 
		YEAR(order_date) as order_date_year, 
		MONTH(order_date) as order_date_month, 
		sum(sale_price) as sales
	FROM orders_analysis.orders
	GROUP BY order_date_year, order_date_month
)
SELECT 
	order_date_month,
	SUM(case when order_date_year=2022 then sales else 0 end) as sales_2022,
	SUM(case when order_date_year=2023 then sales else 0 end) as sales_2023,
    ROUND(
     (SUM(case when order_date_year=2023 then sales else 0 end) - SUM(case when order_date_year=2022 then sales else 0 end))
     / SUM(case when order_date_year=2022 then sales else 0 end) *100 , 2
    ) as growth_percentage
FROM sales_month_year
GROUP BY order_date_month
ORDER BY order_date_month;

## for each category which month had highest sales 
WITH sales_per_category AS (
	SELECT 
		category, 
		DATE_FORMAT(order_date, '%M') as order_date_month, 
        DATE_FORMAT(order_date, '%Y') as order_date_year, 
        sum(sale_price) as sales,
        ROW_NUMBER() OVER (
			partition by category
            ORDER BY SUM(sale_price) DESC
        ) as sales_ranking
	FROM orders_analysis.orders
	GROUP BY category, order_date_year, order_date_month 
)
SELECT * FROM sales_per_category WHERE sales_ranking<=2 ORDER BY category, sales_ranking;


## which sub category had highest growth by profit in 2023 compare to 2022
with sales_sub_category AS (
	SELECT 
		sub_category,
		YEAR(order_date) as order_date_year, 
		sum(profit) as profit
	FROM orders_analysis.orders
	GROUP BY sub_category, order_date_year
)
SELECT 
	sub_category,
	SUM(case when order_date_year=2022 then profit else 0 end) as sales_2022,
	SUM(case when order_date_year=2023 then profit else 0 end) as sales_2023,
    ROUND(
     SUM(case when order_date_year=2023 then profit else 0 end) - SUM(case when order_date_year=2022 then profit else 0 end) , 2
    ) as growth_abs
FROM sales_sub_category
GROUP BY sub_category
ORDER BY growth_abs DESC;