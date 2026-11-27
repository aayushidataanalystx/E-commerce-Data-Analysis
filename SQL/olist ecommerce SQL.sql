--  CREATING  CUSTOMER TABLE 

CREATE TABLE customers (
     customer_id VARCHAR(50) PRIMARY KEY,
	 customer_unique_id VARCHAR(50),
	 customer_zip_code_prefix INTEGER,
	 customer_city VARCHAR(100),
	 customer_state VARCHAR(10)
);

SELECT * FROM customers;

SELECT COUNT(*) FROM customers;



--- CREATING ORDER TABLE

CREATE TABLE orders(
    order_id VARCHAR(50) PRIMARY KEY,
	customer_id VARCHAR(50),
	order_status VARCHAR(30),
	order_purchase_timestamp TIMESTAMP,
	order_approved_at TIMESTAMP,
	order_delivered_carrier_date TIMESTAMP,
	order_delivered_customer_date TIMESTAMP,
	order_estimated_delivery_date TIMESTAMP
	
);

SELECT * FROM orders;


SELECT COUNT(*) FROM orders;


--- CREATING PRODUCT CATEGORY TRANSLATION TABLE

CREATE TABLE category_translation (
     product_category_name VARCHAR(100) PRIMARY KEY,
	 product_category_name_english VARCHAR(100)
);


SELECT * FROM  category_translation;


--- CREATING GEOLOCATION TABLE

CREATE TABLE geolocation(

	geolocation_zip_code_prefix INTEGER,
	geolocation_lat NUMERIC(12,8),
	geolocation_lng NUMERIC(12,8),
	geolocation_city VARCHAR(100),
	geolocation_state VARCHAR(100)
    
);

SELECT * FROM geolocation;



--- CREATING SELLERS TABLE

CREATE TABLE sellers(
    seller_id VARCHAR(50) PRIMARY KEY,
	seller_zip_code_prefix INTEGER,
	seller_city VARCHAR(100),
	seller_state VARCHAR(10)
);

SELECT * FROM sellers;

-- CREATING PRODUCTS TABLE

CREATE TABLE products(
    product_id VARCHAR(50) PRIMARY KEY,
	product_category_name VARCHAR(100),
	product_name_length INTEGER,
	product_description_length INTEGER,
	product_photos_qty INTEGER,
	product_weight_g NUMERIC(10,2),
	product_length_cm NUMERIC(10,2),
	product_height_cm NUMERIC(10,2),
	product_width_cm NUMERIC(10,2)
);

SELECT * FROM products;

--- CREATING REVIEWS TABLE

CREATE TABLE reviews (
     review_id VARCHAR(50),
	 order_id VARCHAR(50),
	 review_score INTEGER,
	 review_comment_title TEXT,
	 review_comment_message TEXT,
	 review_creation_date TIMESTAMP,
	 review_answer_timestamp TIMESTAMP
);

SELECT * FROM reviews;


--- CREATING PAYMENTS TABLE

CREATE TABLE payments(
    order_id VARCHAR(50),
	payment_sequential INTEGER,
	payment_type VARCHAR(50),
	payment_installments INTEGER,
	payment_value NUMERIC(10,2)
	
);

SELECT * FROM payments;


--- CREATING ORDER ITEMS TABLES

CREATE TABLE order_items(
    order_id VARCHAR(50),
	order_item_id INTEGER,
	product_id VARCHAR(50),
	seller_id VARCHAR(50),
	shipping_limit_date TIMESTAMP,
	price NUMERIC(10,2),
	freight_value NUMERIC(10,2)
);

SELECT * FROM order_items;



--- BUSINESS QUESTION  

-- Sales & Revenue Analysis

--- Total Revenue

SELECT SUM(price) AS Total_revenue
FROM order_items;


---Display monthly revenue with month name
SELECT 
     TO_CHAR(sales_month, 'Mon YYYY') AS month_name,
	 monthly_revenue 
	 FROM (
          SELECT DATE_TRUNC('month', o.order_purchase_timestamp) AS sales_month,
		  SUM(oi.price) AS monthly_revenue 
		  FROM orders o
		  JOIN order_items oi 
		  ON o.order_id = oi.order_id 
		  GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
	 )AS monthly_sales 
	 ORDER BY sales_month;
	 



-- Find The Month Highest Revenue
SELECT 
     TO_CHAR(sales_month, 'Month  YYYY') AS month_name,
	 monthly_revenue 
	 FROM (
         SELECT DATE_TRUNC('month', o.order_purchase_timestamp) AS sales_month,
		 SUM(oi.price) AS monthly_revenue 
		 FROM orders o 
		 JOIN order_items oi
		 ON o.order_id = oi.order_id
		 GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
	 ) AS monthly_sales
	 ORDER BY monthly_revenue DESC LIMIT 1;


--- Find The Month Lowest Revenue
SELECT 
     TO_CHAR(sales_month, 'Month  YYYY') AS month_name,
	 monthly_revenue 
	 FROM (
         SELECT DATE_TRUNC('month', o.order_purchase_timestamp) AS sales_month,
		 SUM(oi.price) AS monthly_revenue 
		 FROM orders o 
		 JOIN order_items oi
		 ON o.order_id = oi.order_id
		 GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
	 ) AS monthly_sales
	 ORDER BY monthly_revenue ASC LIMIT 1;
PY


--- Find Top 10 Product Categories By Revenue

SELECT 
     COALESCE(ct.product_category_name_english, p.product_category_name) AS category_name,
     SUM(oi.price)  AS total_revenue
	 FROM order_items oi
	 JOIN products p
	 ON oi.product_id = p.product_id 
	 LEFT JOIN category_translation ct
	 ON p.product_category_name = ct.product_category_name
	 GROUP BY category_name
	 ORDER BY total_revenue DESC LIMIT 10;


--- Calculate Average Order Value(AOV)

SELECT 
     ROUND(AVG(order_total),2) AS average_order_value
	 FROM(
        SELECT 
		    order_id,
			SUM(price) AS order_total
		FROM order_items
		GROUP BY order_id
		
	 )AS order_summary;





--- CUSTOMER ANALYSIS

--- Calculate Total Unique Customers
SELECT 
    COUNT(DISTINCT customer_unique_id) AS total_unique_customers
	FROM customers;


--- Identify Repeat Customers

SELECT 
    COUNT(*) AS repeat_customers
FROM(
    SELECT 
	    c.customer_unique_id,
		COUNT(o.order_id) AS total_orders
		FROM customers c
		JOIN orders o
		ON c.customer_id = o.customer_id
		GROUP BY c.customer_unique_id 
		HAVING COUNT(o.order_id) > 1		
)AS repeat_customer_data; 



--- Find states with the highest number of customers 

SELECT 
    customer_state,
	COUNT(DISTINCT customer_unique_id) AS total_customers
	FROM customers
	GROUP BY customer_state
	ORDER BY total_customers DESC LIMIT 10;


--- Identify Top 10 High_Value Customers

SELECT
    c.customer_unique_id,
	SUM(oi.price) AS total_spending
	FROM customers c
	JOIN orders o
	ON c.customer_id = o.customer_id
	JOIN order_items oi
	ON o.order_id = oi.order_id
	GROUP BY c.customer_unique_id
	ORDER BY total_spending DESC
	LIMIT 10;



--- Identify Repeat Customers With Revenue
WITH customer_orders AS(
     SELECT 
	      c.customer_unique_id,
		  COUNT(DISTINCT o.order_id) AS total_orders,
		  SUM(oi.price) AS total_spending
		  FROM customers c
		  JOIN orders o
		  ON c.customer_id = o.customer_id
		  JOIN order_items oi
		  ON o.order_id = oi.order_id
		  GROUP BY c.customer_unique_id 
)

SELECT 
    CASE 
	    WHEN total_orders > 1 THEN 'Repeat Customer'
		ELSE 'One-time Customer'
	END AS customer_type,

	COUNT(*) AS total_customers,
	ROUND(SUM(total_spending),2) AS total_revenue,
	ROUND(
         100.0 * SUM(total_spending) / SUM(SUM(total_spending)) OVER (),2
		 
	)AS revenue_percentage

FROM customer_orders
GROUP BY customer_type
ORDER BY total_revenue DESC;


--- Top Best-Selling Products

SELECT
     oi.product_id,

COALESCE(ct.product_category_name_english, p.product_category_name) AS category_name,
       COUNT(*) AS total_units_sold,
	   ROUND(SUM(oi.price),2) AS total_revenue
	   FROM order_items oi
	   JOIN products p
	   ON oi.product_id = p.product_id
	   LEFT JOIN category_translation ct
	   ON p.product_category_name = ct.product_category_name
	   GROUP BY oi.product_id, category_name
	   ORDER BY total_units_sold DESC;


--- Category-Wise Order Analysis

SELECT 
COALESCE(ct.product_category_name_english, p.product_category_name) AS category_name,
       COUNT(DISTINCT oi.order_id)AS total_orders
	   FROM order_items oi
	   JOIN products p
	   ON oi.product_id = p.product_id
	   LEFT JOIN category_translation ct
	   ON p.product_category_name = ct.product_category_name
	   GROUP BY category_name
	   ORDER BY total_orders DESC;


---Identify Top 10 Sellers By Sales
SELECT
     s.seller_id,
	 s.seller_city,
	 s.seller_state,
	 COUNT(DISTINCT oi.order_id) AS total_orders,
	 ROUND(SUM(oi.price),2) AS total_sales
	 FROM order_items oi
	 JOIN sellers s
	 ON oi.seller_id = s.seller_id
	 GROUP BY s.seller_id,
	          s.seller_city,
			  s.seller_state
	ORDER BY total_sales DESC
	LIMIT 10;


--- Find Sellers With Highest Late Deliveries

SELECT
     s.seller_id,
	 s.seller_city,
	 COUNT(DISTINCT o.order_id) AS total_orders,
	 COUNT(DISTINCT o.order_id)
	     FILTER(
             WHERE o.order_delivered_customer_date > o.order_estimated_delivery_date
		 )AS late_orders,
	ROUND(
         100.0 * COUNT(DISTINCT o.order_id)
		 FILTER (
             WHERE o.order_delivered_customer_date > o.order_estimated_delivery_date

		 )
	/NULLIF(COUNT(DISTINCT o.order_id), 0),2

	
	) AS late_delivery_percentage

FROM order_items oi
JOIN orders o
ON oi.order_id = o.order_id 
JOIN sellers s
ON oi.seller_id = s.seller_id

WHERE o.order_delivered_customer_date IS NOT NULL
AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY s.seller_id, s.seller_city 
HAVING COUNT(DISTINCT o.order_id) >= 20
ORDER BY late_delivery_percentage DESC
LIMIT 10;


--- Order Status Analysis
SELECT order_status,
COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Seller-wise Revenue Analysis
SELECT 
     seller_id,
	 SUM(price) AS total_revenue
FROM order_items
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;


---DELIVERY & LOGISTIC ANALYSIS
--- Average Delivery Time

SELECT
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM(
order_delivered_customer_date - order_purchase_timestamp

			))/ 86400
		),
		2
	)AS average_delivery_days
FROM orders
WHERE order_delivered_customer_date IS NOT NULL;



---Identify Total Delivered Orders
SELECT COUNT(*) AS total_late_orders
FROM orders
WHERE order_delivered_customer_date > order_estimated_delivery_date;


---State-Wise Late Delivery Percentage
SELECT c.customer_state, COUNT(*) AS total_orders,
SUM(
    CASE
	    WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
		THEN 1
		ELSE 0
	END
	
) AS late_orders,

ROUND(
    100.0 * SUM(
        CASE
		    WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date 
			THEN 1
			ELSE 0
		END
		
	)/ COUNT(*),
	2
	
) AS late_delivery_percentage

FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL 
AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*)>=100
ORDER BY late_delivery_percentage DESC;


--- Identify Average Delivery Delay 

SELECT 
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM(
order_delivered_customer_date - order_estimated_delivery_date
			))/86400
		),
		2
	)AS average_delay_days
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL;



---CUSTOMER SATISFACTION ANALYSIS

--- Find Customer Average Reviews Score

SELECT 
     ROUND(AVG(review_score),2) AS average_review_score
	 FROM reviews;


---Identify Late Delivery affect customer ratings
SELECT 
      CASE
	      WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
		  THEN 'Late Delivery'
		  ELSE 'On Time Delivery'
	  END AS delivery_status,

	  ROUND(AVG(r.review_score),2) AS average_rating

FROM orders o
JOIN reviews r
ON o.order_id = r.order_id

WHERE o.order_delivered_customer_date IS NOT NULL
AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status;



--- Identify Which product category receives the highest and lowest customer ratings
SELECT p.product_category_name, ROUND(AVG(r.review_score),2) AS average_rating

FROM reviews r
JOIN orders o
ON r.order_id = o.order_id
JOIN order_items oi
ON o.order_id = oi.order_id
JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY average_rating DESC;


-- Calcuate total reviews, positive reviews (4 and 5 stars),
-- and overall customer satisfaction percentage

SELECT 
      COUNT(*) AS total_reviews,
	  SUM(CASE 
	      WHEN review_score IN (4,5) THEN 1
		  ELSE 0
		END) AS positive_reviews,

	  ROUND(
          SUM(CASE
		      WHEN review_score IN (4,5) THEN 1
			  ELSE 0
		  END) * 100.0/ COUNT(*),2 
	)AS satisfaction_percentage

FROM reviews;





--- Calculate monthly average customer ratings and total reviews,
---then identify months with the highest average rating

SELECT 
    TO_CHAR(review_creation_date, 'Month YYYY') AS review_month,
	ROUND(AVG(review_score), 2) AS average_rating,
	COUNT(*) AS total_reviews

FROM reviews
GROUP BY DATE_TRUNC('month', review_creation_date),
          TO_CHAR(review_creation_date, 'Month YYYY')
ORDER BY DATE_TRUNC('month', review_creation_date);



---Count customer reviews that contain written feedback.
SELECT COUNT(*) AS total_reviews_with_comments
FROM reviews
WHERE review_comment_message IS NOT NULL 
AND TRIM(review_comment_message) <> '';