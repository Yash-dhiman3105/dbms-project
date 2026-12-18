# ✈️ Airport Lost & Found Management System

## 📌 Project Overview

The **Airport Lost & Found Management System** is a DBMS-based project developed using MySQL. It is designed to manage lost and found items at an airport efficiently.

The system maintains records of passengers, airport staff, lost items, found items, claims, security verifications, and item handovers. It helps airport authorities identify matching lost and found items, verify ownership claims, and return items to their rightful owners.

The project demonstrates the practical implementation of database management concepts, including database normalization, relational tables, primary keys, foreign keys, joins, functions, stored procedures, cursors, triggers, and transaction handling.

## 🎯 Project Objectives

- Maintain records of lost and found items.
- Store passenger and airport staff information.
- Register and manage lost item reports.
- Match lost items with found items based on their attributes.
- Allow passengers to submit claims for found items.
- Verify claims through security officers.
- Approve valid claims and manage item handovers.
- Maintain data accuracy and consistency using database constraints.

## 🛠️ Technologies Used

- **Database:** MySQL
- **Language:** SQL
- **Database Tool:** MySQL Workbench
- **Version Control:** Git and GitHub

## 🗄️ Database Structure

The project consists of **14 relational tables**:

1. Airport
2. Terminal
3. Location
4. Passenger
5. PassengerPhone
6. Staff
7. SecurityOfficer
8. LostItem
9. FoundItem
10. Report
11. Claim
12. Verification
13. Handover
14. ItemMatch

These tables are connected through primary keys, foreign keys, and relational constraints to maintain data integrity.

## ⚙️ Key DBMS Concepts Implemented

### 1. Database Design and Normalization
- Relational database design.
- Entity relationships.
- Primary and foreign keys.
- Composite primary keys.
- Database normalization.
- Referential integrity.

### 2. SQL Operations
- CREATE, INSERT, UPDATE and DELETE.
- SELECT queries.
- WHERE, ORDER BY and GROUP BY.
- INNER JOIN and LEFT JOIN.
- Aggregate functions.

### 3. User-Defined Functions (2)
- `fn_match_score()` – Calculates the similarity score between lost and found items.
- `fn_successful_verification_count()` – Counts successful verifications for a claim.

### 4. Stored Procedures (4)
- `sp_review_pending_claims()` – Reviews pending claims.
- `sp_review_found_inventory()` – Reviews found item inventory by location.
- `sp_register_claim()` – Registers a passenger's claim.
- `sp_approve_verified_claim()` – Approves claims after successful verification.

### 5. Cursors (2)
- Used to process pending claims row by row.
- Used to review found item inventory location-wise.

### 6. Triggers (2)
- `trg_validate_security_officer` – Validates security officer status and claim eligibility before verification.
- `trg_validate_and_update_handover` – Validates handover conditions and updates claim and item statuses after handover insertion.

### 7. Transaction and Exception Handling
- START TRANSACTION
- COMMIT
- ROLLBACK
- SIGNAL SQLSTATE '45000'
- SQL exception handlers

## 🔄 Project Workflow

1. **Passenger Registration:** Passenger details are stored in the database.
2. **Lost Item Reporting:** Passengers report their missing belongings.
3. **Found Item Registration:** Airport staff record recovered items.
4. **Item Matching:** Lost and found items are compared using their attributes.
5. **Claim Registration:** Passengers submit claims for identified items.
6. **Security Verification:** Security officers verify ownership.
7. **Claim Approval:** Valid claims are approved.
8. **Item Handover:** Airport staff return the item to the rightful passenger.
9. **Status Update:** The claim is marked as COMPLETED and the found item as HANDED OVER.

## 📊 Sample Matching Criteria

The system calculates a matching score based on item attributes:

| Attribute | Weight |
|---|---:|
| Category | 30 |
| Brand | 20 |
| Model | 20 |
| Colour | 15 |
| Serial Number | 15 |
| **Total** | **100** |

This helps identify potentially matching lost and found items.

## 🚀 How to Run the Project

1. Install MySQL Server and MySQL Workbench.
2. Clone this repository:

   ```bash
   git clone YOUR_GITHUB_REPOSITORY_URL
   ```

3. Open MySQL Workbench.
4. Open the project SQL script.
5. Execute the SQL script in the correct order.
6. Verify the database tables using:

   ```sql
   SHOW TABLES;
   ```

7. Test the queries, functions, stored procedures, and triggers.

## 📁 Project Files

- `Airport_Lost_Found_Management.sql` – Main SQL implementation script.
- `README.md` – Project documentation.

## 🎓 Learning Outcomes

Through this project, we gained practical experience in:

- Designing and implementing relational databases.
- Understanding relationships between multiple tables.
- Applying normalization techniques.
- Writing complex SQL queries using joins.
- Creating and executing stored procedures and functions.
- Implementing cursors and triggers.
- Managing transactions and handling SQL exceptions.
- Maintaining database consistency and integrity.

## 👨‍💻 Project Information

**Project Title:** Airport Lost & Found Management System

**Domain:** Database Management System (DBMS)

**Database:** MySQL

**Project Type:** Academic Project

---

⭐ This project demonstrates how MySQL database concepts can be applied to solve a real-world airport lost and found management problem.
