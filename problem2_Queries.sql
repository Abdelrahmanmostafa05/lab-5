-- ============================================================
-- Problem 2 : SQL of the Lab 5 website pages F2.1 - F2.6
-- Run: mysql -u root -p library < problem2_Queries.sql
-- (INTERSECT and EXCEPT in F2.6 need MySQL 8.0.31 or later)
--
-- The website reads its queries from this file: every query starts
-- after a "-- F2.x (part)" line and ends with ";".
-- ============================================================
USE library;

-- F2.1 Above the average (scalar subquery, uses the view book_details)
SELECT d.title, d.price,
       (SELECT ROUND(AVG(x.price), 2) FROM book_details x) AS library_average
FROM book_details d
WHERE d.price > (SELECT AVG(x.price) FROM book_details x)
ORDER BY d.price DESC;

-- F2.2 (a) Books never borrowed (NOT EXISTS)
SELECT b.book_id, b.title
FROM book b
WHERE NOT EXISTS (SELECT * FROM loan l WHERE l.book_id = b.book_id)
ORDER BY b.book_id;

-- F2.2 (a-lab4) Same rows with LEFT JOIN (Lab 4), for the check
SELECT b.book_id, b.title
FROM book b
LEFT JOIN loan l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL
ORDER BY b.book_id;

-- F2.2 (b) Members who never borrowed a book (NOT EXISTS)
SELECT m.member_id, m.name, m.email
FROM `member` m
WHERE NOT EXISTS (SELECT * FROM loan l WHERE l.member_id = m.member_id)
ORDER BY m.member_id;

-- F2.2 (b-lab4) Same rows with LEFT JOIN (Lab 4), for the check
SELECT m.member_id, m.name, m.email
FROM `member` m
LEFT JOIN loan l ON l.member_id = m.member_id
WHERE l.loan_id IS NULL
ORDER BY m.member_id;

-- F2.3 (a) For each category, its most expensive book (correlated subquery, uses book_details)
SELECT d.category, d.title, d.price
FROM book_details d
WHERE d.price = (SELECT MAX(x.price)
                 FROM book_details x
                 WHERE x.category_id = d.category_id)
ORDER BY d.category;

-- F2.3 (b) Books that cost more than the average price of their own category
SELECT d.title, d.category, d.price,
       (SELECT ROUND(AVG(x.price), 2)
        FROM book_details x
        WHERE x.category_id = d.category_id) AS category_average
FROM book_details d
WHERE d.price > (SELECT AVG(x.price)
                 FROM book_details x
                 WHERE x.category_id = d.category_id)
ORDER BY d.category, d.price DESC;

-- F2.4 (a1) Average number of loans per member, members with 0 loans included (derived table)
SELECT ROUND(AVG(t.loans), 2) AS average_loans_per_member
FROM (SELECT m.member_id, COUNT(l.loan_id) AS loans
      FROM `member` m
      LEFT JOIN loan l ON l.member_id = m.member_id
      GROUP BY m.member_id) t;

-- F2.4 (a2) Members who have more loans than this average
SELECT m.name, COUNT(*) AS loans
FROM `member` m
JOIN loan l ON l.member_id = m.member_id
GROUP BY m.member_id, m.name
HAVING COUNT(*) > (SELECT AVG(t.loans)
                   FROM (SELECT m2.member_id, COUNT(l2.loan_id) AS loans
                         FROM `member` m2
                         LEFT JOIN loan l2 ON l2.member_id = m2.member_id
                         GROUP BY m2.member_id) t)
ORDER BY loans DESC, m.name;

-- F2.4 (b) Authors who have at least one book that was borrowed (EXISTS)
SELECT a.name AS author, a.country
FROM author a
WHERE EXISTS (SELECT *
              FROM book b
              JOIN loan l ON l.book_id = b.book_id
              WHERE b.author_id = a.author_id)
ORDER BY a.name;

-- F2.5 (a) Every book with its number of reviews, average rating and a label (LEFT JOIN, CASE, COALESCE)
SELECT b.title,
       COUNT(r.review_id) AS reviews,
       COALESCE(ROUND(AVG(r.rating), 2), 0) AS average_rating,
       CASE
           WHEN COUNT(r.review_id) = 0 THEN 'No review'
           WHEN AVG(r.rating) >= 4.5   THEN 'Excellent'
           WHEN AVG(r.rating) >= 3.5   THEN 'Good'
           ELSE 'Fair'
       END AS label
FROM book b
LEFT JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY average_rating DESC, b.title;

-- F2.5 (b) Books whose average rating is higher than the average of all the ratings (HAVING)
SELECT b.title, ROUND(AVG(r.rating), 2) AS average_rating,
       (SELECT ROUND(AVG(rating), 2) FROM review) AS all_ratings_average
FROM book b
JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING AVG(r.rating) > (SELECT AVG(rating) FROM review)
ORDER BY average_rating DESC, b.title;

-- F2.6 (a) Countries of the authors and of the publishers, each country once (UNION)
SELECT country FROM author    WHERE country IS NOT NULL
UNION
SELECT country FROM publisher WHERE country IS NOT NULL
ORDER BY country;

-- F2.6 (b) Countries that have both an author and a publisher (INTERSECT)
SELECT country FROM author    WHERE country IS NOT NULL
INTERSECT
SELECT country FROM publisher WHERE country IS NOT NULL
ORDER BY country;

-- F2.6 (c) Countries that have an author but no publisher (EXCEPT)
SELECT country FROM author    WHERE country IS NOT NULL
EXCEPT
SELECT country FROM publisher WHERE country IS NOT NULL
ORDER BY country;

-- F2.6 (d) Names of the authors and of the members in one list, sorted by name (UNION ALL)
SELECT name, 'Author' AS type FROM author
UNION ALL
SELECT name, 'Member' AS type FROM `member`
ORDER BY name;
