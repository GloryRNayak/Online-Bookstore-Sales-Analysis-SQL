 use online_bookstore;
-- 1.	List all books with their price and stock.
SELECT DISTINCT
    TITLE, PRICE, STOCK
FROM
    BOOKS
ORDER BY STOCK DESC;

-- 2.	Find all customers from a particular country (e.g., India).
SELECT 
    name, country
FROM
    customers
WHERE
    COUNTRY = 'India';
    
-- 3.	Get all orders placed after or on  the year 2023 and in december.
SELECT 
    *
FROM
    orders
WHERE
    YEAR(Order_Date) >= 2023
        AND MONTHNAME(Order_Date) = 'December';
        
-- 4.	Show the details of the most expensive book.
SELECT 
    TITLE AS BOOK
FROM
    books
ORDER BY price DESC
LIMIT 1;

-- 5.	Display all books that have less than 10 copies in stock.
SELECT 
    title as Book, stock
FROM
    books
WHERE
    stock < 10;
-- 6. retrieve all books with 'Non-fiction' genre
SELECT 
    title, genre
FROM
    books
WHERE
    genre = 'Non-Fiction'; 
    
-- 7. retrieve all the books that published after the year 1950
SELECT 
    title, published_year
FROM
    books
WHERE
    Published_Year > 1950;
    
-- 8. total stock of the books available
select sum(stock)
from books;

-- 9. total revenue generated
SELECT 
    ROUND(SUM(total_amount)) AS Total_Revenue
FROM
    orders;
    
-- 10.	Find the total number of books sold (by quantity).
SELECT 
    SUM(quantity) AS total_books_sold
FROM
    orders;
    
-- 11.	Show how many customers are from each country.
SELECT 
    country, COUNT(*) AS total_customers
FROM
    customers
GROUP BY country;

-- 12.	Identify the top 5 best-selling books by quantity sold.
SELECT 
    TITLE AS BOOK, GENRE, QUANTITY
FROM
    BOOKS
        JOIN
    ORDERS ON BOOKS.BOOK_ID = ORDERS.BOOK_ID
ORDER BY QUANTITY DESC
LIMIT 5;

-- 13.	Find the customer who has spent the most money overall.
SELECT 
    C.NAME, SUM(O.TOTAL_AMOUNT) AS TOTAL
FROM
    CUSTOMERS AS C
        JOIN
    ORDERS AS O ON C.CUSTOMER_ID = O.CUSTOMER_ID
GROUP BY O.CUSTOMER_ID
ORDER BY TOTAL DESC;

-- 14.	Show the average price of books per genre.
SELECT 
    genre, ROUND(AVG(price), 0) as avg_price
FROM
    books
GROUP BY genre;

-- 15.	Find the total monthly sales revenue for the year 2023.
SELECT 
    monthname(Order_Date) AS Month,
    ROUND(SUM(Total_Amount)) AS Monthly_Revenue
FROM 
    Orders
WHERE 
    YEAR(Order_Date) = 2023
GROUP BY 
     monthname(Order_Date) 
ORDER BY 
     monthname(Order_Date); 
     
-- 16.	Identify customers who have placed more than 5 orders.
SELECT 
    o.Customer_ID,c.name,
    COUNT(*) AS Order_Count
FROM 
    orders as o join customers as c on o.Customer_ID=c.Customer_ID
GROUP BY 
    Customer_ID
HAVING 
    COUNT(*) > 5;
    
-- 17.	Find the most popular genre by total sales quantity.
SELECT 
    B.GENRE, O.TOTAL_AMOUNT
FROM
    BOOKS AS B
        JOIN
    ORDERS AS O ON B.BOOK_ID = O.BOOK_ID
ORDER BY TOTAL_AMOUNT DESC LIMIT 1;

-- 18.	Rank customers by their total spending (highest spender to lowest).
SELECT 
    c.Customer_ID,
    c.Name,
    SUM(o.Total_Amount) AS Total_Spent,
    RANK() OVER (ORDER BY SUM(o.Total_Amount) DESC) AS Ranking
FROM Customers c
JOIN Orders o 
    ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.Name, c.Email
ORDER BY Total_Spent DESC;

-- 19.	Find books that have never been ordered.
SELECT DISTINCT
    b.book_id, b.title as Book
FROM
    books AS b
        LEFT JOIN
    orders AS o ON b.book_id = o.book_id
WHERE
    o.Book_ID IS NULL; 
    
    -- (using left join)

--  by using subquery
SELECT 
    title as Book
FROM
    books
WHERE
    book_id NOT IN (SELECT 
            book_id
        FROM
            orders);
            
-- 20.	Find the top-selling book in each genre.
SELECT Genre, Title, Total_Sold
FROM (
    SELECT 
        b.Genre,
        b.Title ,
        SUM(o.Quantity) AS Total_Sold,
        RANK() OVER (PARTITION BY b.Genre ORDER BY SUM(o.Quantity) DESC) AS rnk
    FROM Orders o
    JOIN Books b ON o.Book_ID = b.Book_ID
    GROUP BY b.Genre, b.Title
) ranked
WHERE rnk = 1;

-- 21.	Calculate the year-over-year sales growth percentage.
SELECT 
    YEAR(Order_Date) AS Year,
    SUM(Total_Amount) AS Revenue,
    LAG(SUM(Total_Amount)) OVER (ORDER BY YEAR(Order_Date)) AS Prev_Year_Revenue,
    ROUND(
        (SUM(Total_Amount) - LAG(SUM(Total_Amount)) OVER (ORDER BY YEAR(Order_Date)))
        / LAG(SUM(Total_Amount)) OVER (ORDER BY YEAR(Order_Date)) * 100, 2
    ) AS Growth_Percentage
FROM Orders
GROUP BY YEAR(Order_Date)
ORDER BY Year;

-- 22.	Show the top 3 authors with the highest total book sales.
SELECT 
    b.Author, ROUND(SUM(o.Total_Amount)) AS Total_Sales
FROM
    Orders o
        JOIN
    Books b ON o.Book_ID = b.Book_ID
GROUP BY b.Author
ORDER BY Total_Sales DESC
LIMIT 3;

-- 23.	Identify customers who ordered books from more than 3 different genres.
SELECT c.Customer_ID, c.Name, COUNT(DISTINCT b.Genre) AS Genre_Count
FROM Orders o
JOIN Customers c ON o.Customer_ID = c.Customer_ID
JOIN Books b ON o.Book_ID = b.Book_ID
GROUP BY c.Customer_ID, c.Name
HAVING COUNT(DISTINCT b.Genre) = 3;

-- 24 Retrieve the total number of books sold for each genre
SELECT 
    b.genre, SUM(o.quantity)
FROM
    books b
        JOIN
    orders o ON b.book_id = o.book_id
GROUP BY b.genre;

-- 25) List customers who have placed at least 3 orders
SELECT 
    c.Customer_ID,
    c.Name,
    COUNT(o.Order_ID) AS Num_Orders
FROM Customers c
JOIN Orders o ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.Name
HAVING COUNT(o.Order_ID) >= 3;

-- 26) Find the most frequently ordered book
SELECT 
    b.Book_ID,
    b.Title,
    b.Author,
    SUM(o.Quantity) AS Total_Ordered
FROM Orders o
JOIN Books b ON o.Book_ID = b.Book_ID
GROUP BY b.Book_ID, b.Title, b.Author
ORDER BY Total_Ordered DESC
LIMIT 1;

-- 27) Retrieve the total quantity of books sold by each author
SELECT 
    b.Author,
    SUM(o.Quantity) AS Total_Books_Sold
FROM Orders o
JOIN Books b ON o.Book_ID = b.Book_ID
GROUP BY b.Author
ORDER BY Total_Books_Sold DESC;

-- 28) List the cities where customers who spent over $30 
SELECT DISTINCT 
    c.City
FROM Customers c
JOIN Orders o ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.City
HAVING SUM(o.Total_Amount) > 30;

-- 29) Find the customer who spent the most on orders
SELECT 
    c.Customer_ID,
    c.Name,
    SUM(o.Total_Amount) AS Total_Spent
FROM Customers c
JOIN Orders o ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.Name
ORDER BY Total_Spent DESC
LIMIT 1;

-- 30) Calculate the stock remaining after fulfilling all orders
SELECT 
    b.Book_ID,
    b.Title,
    b.Stock - COALESCE(SUM(o.Quantity), 0) AS Stock_Remaining
FROM Books b
LEFT JOIN Orders o ON b.Book_ID = o.Book_ID
GROUP BY b.Book_ID, b.Title, b.Stock;

 -- 30) Calculate the stock remaining after fulfilling all orders
 SELECT 
    b.Book_ID,
    b.Title,
    b.Stock - COALESCE(SUM(o.Quantity), 0) AS Stock_Remaining
FROM Books b
LEFT JOIN Orders o ON b.Book_ID = o.Book_ID
GROUP BY b.Book_ID, b.Title, b.Stock;
