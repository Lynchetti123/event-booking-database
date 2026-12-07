# event-booking-database
A MySQL relational database for event management, ticket bookings, payments and accessibility assistance requests.



# Event, Venue & Ticket Booking Management System

## Project Overview

A relational database management system developed as part of my studies at TU Dublin. The system manages events, venues, customers, ticket bookings, payments and staff assignments.

The project also includes an individual extension for managing accessibility requirements and assistance requests.

## Technologies Used

- MySQL
- SQL
- MySQL Workbench
- Draw.io
- Entity Relationship Diagrams (ERDs)

## Key Features

- 15 interconnected database tables
- Database normalisation to Third Normal Form (3NF)
- Customer and event management
- Ticket booking and payment processing
- Staff and venue management
- Accessibility requests and staff assistance assignments
- Revenue and booking analysis
- Database views and role-based permissions
- Transactions using COMMIT and ROLLBACK

## SQL Skills Demonstrated

- CREATE, INSERT, SELECT, UPDATE and DELETE
- INNER JOIN and LEFT JOIN
- Aggregate functions including COUNT and SUM
- GROUP BY, HAVING and ORDER BY
- Primary and foreign keys
- Database constraints and referential integrity
- Subqueries
- Transaction management
- Database security and access control

## Database Design

The database was designed using conceptual, logical and physical ER diagrams before being implemented in MySQL Workbench.

The database includes sample data and 18 SQL tasks demonstrating its functionality.

## Accessibility Extension

The accessibility extension allows customers to request additional assistance when attending events. It uses three additional tables:

- AccessibilityType
- AccessibilityRequest
- AssistanceAssignment

This extension allows staff to manage accessibility requirements and track assistance requests.

## How to Run

1. Download the SQL script from this repository.
2. Open MySQL Workbench.
3. Connect to your MySQL server.
4. Open the SQL script.
5. Execute the script on a fresh database.
6. Run individual SELECT queries to explore the results.

## Author

Developed by Lynchetti123 as part of a university database project at TU Dublin.
