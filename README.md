# Lab 5 - Complex Queries in SQL

Introduction to Database Systems - Fall 2026

This is the Lab 4 library website, continued: the database now has a seventh table, `review`, and the website has six new pages (F2.1 - F2.6) built with subqueries, set operators, CASE and COALESCE.

## Requirements
- MySQL Server **8.0.31 or later** (F2.6 uses `INTERSECT` and `EXCEPT`)
- Python 3.10+
- MySQL Workbench (optional, for importing and inspecting the database)

## Folder
```
app.py                    Flask application
problem2_DDL.sql          the seven tables (Lab 4 + review) and the view book_details
problem2_DML.sql          seed data for the seven tables
problem2_Queries.sql      the SQL of the Lab 5 pages F2.1 - F2.6
requirements.txt          Python dependencies
website/templates/        HTML templates
website/static/style.css  stylesheet
```

## Run the project on Windows
1. Build the database. Either in MySQL Workbench (open and execute `problem2_DDL.sql`, then `problem2_DML.sql`), or in PowerShell from the project folder:
   ```powershell
   cmd /c "mysql -u root -p < problem2_DDL.sql"
   cmd /c "mysql -u root -p < problem2_DML.sql"
   ```
   The DDL drops and recreates the `library` database, so it can be run again at any time.
2. (Optional) Run the page queries in the MySQL client:
   ```powershell
   cmd /c "mysql -u root -p --table < problem2_Queries.sql"
   ```
3. Install the Python packages:
   ```powershell
   py -m pip install -r .\requirements.txt
   ```
4. Start the website; it asks for your MySQL password without displaying it:
   ```powershell
   py .\app.py
   ```
   Or set the credentials in the same PowerShell window first, then run `py .\app.py`:
   ```powershell
   $env:DB_HOST = "localhost"
   $env:DB_USER = "root"
   $env:DB_PASS = "your_mysql_password"
   ```
   Keep the password private; do not save it in source files.
5. Open http://localhost:8000 and choose **F2.1–F2.6** directly in the top navigation. Keep the PowerShell window open while using the site.

## Database
Seven tables: `author`, `publisher`, `category`, `book`, `member`, `loan`, and the new `review`:

| Column | Type | Rule |
|--------|------|------|
| review_id | INT | primary key, AUTO_INCREMENT |
| book_id | INT | foreign key to `book`, ON DELETE CASCADE |
| member_id | INT | foreign key to `member` |
| rating | TINYINT | CHECK (rating BETWEEN 1 AND 5) |
| review_date | DATE | |

`UNIQUE (book_id, member_id)`: a member can review a book only once. The Lab 4 tables keep their foreign keys and ON DELETE CASCADE rules: deleting an author deletes their books, and deleting a book deletes its loans and reviews.

**Bonus:** `problem2_DDL.sql` also creates the view `book_details` (the join of book, author, publisher and category from the catalogue page). F2.1 and F2.3 select from it instead of repeating the joins.

The seed data (`problem2_DML.sql`) adds 11 reviews. The comment above them lists which rows cover each requirement (a book above the average price, books without a review, a book with several different ratings, and so on).

## Lab 5 pages
The website reads the SQL of these pages from `problem2_Queries.sql` (each query follows a `-- F2.x` comment), so the pages always run the same queries as the file.

| Page | URL | SQL used |
|------|-----|----------|
| F2.1 Above the average | `/lab5/above-average` | scalar subquery, view `book_details` |
| F2.2 Never borrowed | `/lab5/never-borrowed` | NOT EXISTS (checked against the Lab 4 LEFT JOIN) |
| F2.3 Best of the category | `/lab5/best-of-category` | correlated subquery, view `book_details` |
| F2.4 Active members | `/lab5/active-members` | derived table, HAVING + subquery, EXISTS |
| F2.5 Reviews | `/lab5/reviews` | LEFT JOIN, CASE, COALESCE, HAVING |
| F2.6 Countries and people | `/lab5/countries` | UNION, INTERSECT, EXCEPT, UNION ALL |

## Lab 4 pages (still available)
| Page | URL |
|------|-----|
| Search books | `/search` |
| Catalogue | `/catalogue` |
| Reports | `/reports` |
| Loans | `/loans` |
| Most borrowed | `/most-borrowed` |
| Authors and books | `/authors` |
| Manage collection | `/manage` |

On **Manage** you can add, edit and delete books and authors, and delete unused categories. Deleting a book also deletes its loans and reviews; deleting an author deletes all of that author's books, with their loans and reviews. The website asks for confirmation first.
