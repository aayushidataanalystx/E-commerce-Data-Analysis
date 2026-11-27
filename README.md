# 🛒 Olist E-Commerce Analysis (PostgreSQL + Power BI)

End-to-end analysis of the **Olist Brazilian E-Commerce dataset**: data queried in **PostgreSQL** and presented in an interactive **Power BI** dashboard covering sales, delivery, customers, products and reviews.

## 📊 Dashboard Preview

### Sales Overview
![Sales Overview](Screenshots/Sales_Overview.png)

### Order & Delivery Analysis
![Order Delivery Analysis](Screenshots/Order_Delivery_Analysis.png)

### Customer & Product Analysis
![Customer Product Analysis](Screenshots/Customer_Product_Analysis.png)

## 📊 Dataset
[Olist Brazilian E-Commerce (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) · 99,441 orders · Sep 2016 – Oct 2018 · Currency: R$

## 🗄️ SQL Analysis (`olist_ecommerce_SQL.sql`)
Creates 9 tables and answers business questions using JOINs, CTEs, subqueries, window functions and CASE.
- **Sales:** total revenue, monthly revenue, top categories, Average Order Value
- **Customers:** repeat vs one-time customers, top states, high-value customers
- **Sellers:** top sellers by sales, sellers with most late deliveries
- **Delivery:** average delivery time, late-delivery % by state, delivery delay
- **Satisfaction:** average rating, effect of late delivery on ratings, ratings by category

## 📈 Power BI Dashboard (`OLIST_POWERBI.pbix`)
| Page | Highlights |
|------|-----------|
| **Order & Delivery** | Orders, delivery days, late vs on-time deliveries, order status, delivery map |
| **Sales Overview** | Revenue, orders, customers, AOV, monthly trends, top categories and sellers |
| **Customer & Product** | Review scores, top products, location-wise sales table |

Includes slicers (year, month, state, city, payment type, review score, category) and page navigation. Data comes from a mix of CSV and PostgreSQL sources.

### 🧮 DAX Measures
```DAX
Total Revenue = SUM(olist_order_payments_dataset[payment_value])

Total Orders = DISTINCTCOUNT(olist_orders_dataset[order_id])

Total Customers = DISTINCTCOUNT(olist_customers_dataset[customer_unique_id])

Total Products = DISTINCTCOUNT(olist_products_dataset[product_id])

Average_Order_Value = DIVIDE([Total Revenue], [Total Orders])

Average Review Score = AVERAGE(olist_order_reviews_dataset[review_score])

Delivery Orders =
CALCULATE(DISTINCTCOUNT(olist_orders_dataset[order_id]),
    olist_orders_dataset[order_status] = "delivered")

Cancelled Orders =
CALCULATE(DISTINCTCOUNT(olist_orders_dataset[order_id]),
    olist_orders_dataset[order_status] = "canceled")

Average_Delivery_Days =
AVERAGEX(
    FILTER(olist_orders_dataset,
        NOT ISBLANK(olist_orders_dataset[order_delivered_customer_date]) &&
        NOT ISBLANK(olist_orders_dataset[order_purchase_timestamp])),
    DATEDIFF(olist_orders_dataset[order_purchase_timestamp],
             olist_orders_dataset[order_delivered_customer_date], DAY))

Average_Estimated_Days =
AVERAGEX(
    FILTER(olist_orders_dataset,
        NOT ISBLANK(olist_orders_dataset[order_estimated_delivery_date]) &&
        NOT ISBLANK(olist_orders_dataset[order_purchase_timestamp])),
    DATEDIFF(olist_orders_dataset[order_purchase_timestamp],
             olist_orders_dataset[order_estimated_delivery_date], DAY))

Late Deliveries =
CALCULATE(DISTINCTCOUNT(olist_orders_dataset[order_id]),
    FILTER(olist_orders_dataset,
        NOT ISBLANK(olist_orders_dataset[order_delivered_customer_date]) &&
        olist_orders_dataset[order_delivered_customer_date] >
        olist_orders_dataset[order_estimated_delivery_date]))

On Time Deliveries =
CALCULATE(DISTINCTCOUNT(olist_orders_dataset[order_id]),
    FILTER(olist_orders_dataset,
        NOT ISBLANK(olist_orders_dataset[order_delivered_customer_date]) &&
        olist_orders_dataset[order_delivered_customer_date] <=
        olist_orders_dataset[order_estimated_delivery_date]))
```

## 🔎 Key Insights
- Revenue of about **R$ 16.0M** from 99,441 orders (AOV ≈ **R$ 161**)
- **Credit card** is about 78% of payment value
- Average delivery time ≈ **12.5 days**, with about **6.8%** of orders delivered late
- Average review score ≈ **4.09 / 5**

## ▶️ How to Run
1. Create a PostgreSQL database `olist_ecommerce`, run the SQL file and import the CSVs.
2. Open `OLIST_POWERBI.pbix` in Power BI Desktop.
3. Update the data source paths and database connection, then click **Refresh**.

## 📁 Structure
```
├── olist_ecommerce_SQL.sql
├── OLIST_POWERBI.pbix
├── images/
└── README.md
```

## 👩‍💻 Author
**Aayushi** · [GitHub](https:/aayushidataanalystx) · [LinkedIn](https://www.linkedin.com/in/your-profile)
