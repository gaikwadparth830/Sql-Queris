--Easy Questions
--Q1 
SELECT CONCAT(first_name,' ', last_name) AS EMPLOYEE_NAME,title,levels FROM Employee ORDER BY levels DESC;

--Q2
SELECT COUNT(*) as TOTAL_INVOICE,billing_country FROM Invoice GROUP BY billing_country Order BY TOTAL_INVOICE;

--Q3
SELECT TOP 3 billing_country,total FROM Invoice ORDER BY total DESC ;

--Q4
SELECT TOP 1 billing_country,billing_state,billing_city,total FROM Invoice ORDER BY total DESC;

--Q5
SELECT Customer.customer_id AS ID,SUM(total) AS SUM FROM Customer JOIN Invoice ON Customer.customer_id=Invoice.customer_id GROUP BY Customer.customer_id ORDER BY SUM;

--Modarate Questions
--Q1
SELECT TOP 10 Customer.email,Customer.first_name,Customer.last_name,Genre.name FROM Customer JOIN Invoice ON Customer.customer_id=Invoice.customer_id JOIN Invoice_line ON Invoice.invoice_id=Invoice_line.invoice_id JOIN Track ON Invoice_line.track_id=Track.track_id JOIN Genre ON Track.genre_id=Genre.genre_id WHERE Genre.name= 'Rock';

--Q2
SELECT TOP 10 Artist.name,COUNT(Track.track_id) AS TOTAL FROM Track  JOIN Genre ON Track.genre_id=Genre.genre_id JOIN Album ON Track.album_id=Album.album_id JOIN Artist ON Album.artist_id=Artist.artist_id WHERE Genre.name= 'Rock' GROUP BY Artist.name;

--Q3
SELECT name FROM Track WHERE LEN(name) > (SELECT AVG(LEN(name)) FROM Track)  ;

--Advanced Questions
--Q1
WITH EXPENCE AS(
SELECT Invoice.customer_id,SUM(Invoice_line.unit_price*Invoice_line.quantity) AS SPEND,Artist.name as artist_name
FROM Invoice
JOIN Invoice_line ON Invoice.invoice_id=Invoice_line.invoice_id
JOIN Track ON Invoice_line.track_id=Track.track_id
JOIN Album ON Track.album_id=Album.album_id
JOIN Artist ON Album.artist_id=Artist.artist_id
GROUP BY Invoice.customer_id,Artist.name
)
SELECT Customer.first_name,EXPENCE.artist_name,EXPENCE.SPEND FROM EXPENCE
Join Customer ON EXPENCE.customer_id=Customer.customer_id 
ORDER BY Customer.first_name,artist_name,EXPENCE.SPEND;

--Q2
WITH country_genre_counts AS (
SELECT
i.billing_country,
g.genre_id,
g.name AS genre_name,
COUNT(*) AS purchase_count
FROM invoice i
JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN track t ON il.track_id = t.track_id
JOIN genre g ON t.genre_id = g.genre_id
GROUP BY i.billing_country, g.genre_id, g.name
),
ranked AS (
SELECT
cgc.*,
ROW_NUMBER() OVER (PARTITION BY billing_country ORDER BY purchase_count DESC) AS rn,
RANK() OVER (PARTITION BY billing_country ORDER BY purchase_count DESC) AS rnk
FROM country_genre_counts cgc
)

SELECT billing_country, genre_id, genre_name, purchase_count
FROM ranked
WHERE rn = 1
ORDER BY billing_country;

--Q3
WITH customer_country_spend AS (
SELECT
i.billing_country,
i.customer_id,
SUM(il.unit_price * il.quantity) AS total_spent
FROM invoice i
JOIN invoice_line il ON i.invoice_id = il.invoice_id
GROUP BY i.billing_country, i.customer_id
),
ranked_customers AS (
SELECT
ccs.*,
ROW_NUMBER() OVER (PARTITION BY billing_country ORDER BY total_spent DESC) AS rn,
RANK() OVER (PARTITION BY billing_country ORDER BY total_spent DESC) AS rnk
FROM customer_country_spend ccs
)
SELECT
rc.billing_country,
rc.customer_id,
cu.first_name,
cu.last_name,
rc.total_spent
FROM ranked_customers rc
JOIN customer cu ON rc.customer_id = cu.customer_id
WHERE rc.rn = 1
ORDER BY rc.billing_country;