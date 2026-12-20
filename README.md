# EventHive — Database Design & SQL Queries

EventHive is a PostgreSQL-based database design for an event booking system that manages users, events, and ticket bookings. The project focuses on relational database design, data integrity, table relationships, constraints, and SQL reporting.

Developed as part of **Batch 8 — Assignment 3 | Next Level Web Development**.

## Project Objectives

- Design a structured relational database using PostgreSQL.
- Establish valid relationships between database entities.
- Maintain data integrity using keys and constraints.
- Manage booking history, ticket quantities, and seat availability.
- Retrieve meaningful information using SQL queries.

## Tools & Technologies

- **PostgreSQL** — Relational Database Management System
- **SQL** — Database querying and manipulation
- **Beekeeper Studio** — Database management and query execution
- **Lucidchart** — Entity Relationship Diagram design
- **Git & GitHub** — Version control

## Database Design

The database consists of three relational tables:

| Table | Description |
| --- | --- |
| `users` | Stores user accounts, email addresses, passwords, and roles. |
| `events` | Stores event details, ticket prices, seat capacity, and organizer information. |
| `bookings` | Stores booking details, ticket quantities, original booking totals, and booking statuses. |

### Table Relationships

| Relationship | Forward | Reverse | Foreign Key | How to read it |
| --- | --- | --- | --- | --- |
| User organizes events | 1:N | N:1 | `events.organizer_id` → `users.id` | An organizer can run zero or more events. Each event has exactly one organizer. |
| User makes bookings | 1:N | N:1 | `bookings.attendee_id` → `users.id` | A user can make zero or more bookings. Each booking belongs to one user. |
| Event receives bookings | 1:N | N:1 | `bookings.event_id` → `events.id` | An event can have zero or more bookings. Each booking is for one event. |

The many-to-many (M:N) attendance relationship between users and events is resolved through the `bookings` table. A user can attend many events, and an event can have many attendees. The organizer relationship (`events.organizer_id`) is separate from attendance.

Each booking has its own primary key, allowing users to book the same event more than once.

### How EventHive Works

- Both `attendee` and `organizer` users can book tickets for events.
- A confirmed booking reduces the event's `available_seats` by the number of tickets booked.
- Cancelling a booking sets its status to `cancelled`, restores the seats, and keeps the record in booking history.
- Cancelled bookings are excluded from ticket sales and revenue reports.
- A booking's `total_price` is `tickets_booked × ticket price at the time of booking`, so later price changes do not affect earlier bookings.

### Data Integrity & Business Rules

- Every table has a unique primary key.
- User email addresses must be unique.
- Foreign keys maintain referential integrity between tables.
- User roles are restricted to `attendee` and `organizer`.
- Seat capacity must be positive.
- Available seats must remain between zero and total capacity.
- Ticket prices and booking totals cannot be negative.
- Booking statuses are restricted to `confirmed` and `cancelled`.
- Cancelled bookings remain in booking history.
- Historical booking totals remain unchanged when event prices change.

## Entity Relationship Diagram (ERD)

The ER diagram represents the database entities, attributes, data types, primary keys, foreign keys, constraints, and relationship cardinalities.

[View EventHive ER Diagram on Lucidchart](https://lucid.app/lucidchart/91e43e40-5548-43bc-8be2-269bb17aac05/view?page=page1#)

## SQL Queries

The four required reporting queries are available in [queries.sql](./queries.sql).

| Query | Description | SQL Concepts |
| --- | --- | --- |
| Query 1 — Booking History | Retrieves all bookings, including cancelled bookings, with attendee and event information. | INNER JOIN, AS, ORDER BY |
| Query 2 — Events with No Booking History | Finds events that have never received a booking. | NOT EXISTS, Subquery |
| Query 3 — Available Tech Events | Retrieves tech events with available seats that satisfy the specified date and time condition. | WHERE, AND, ORDER BY |
| Query 4 — Ticket Sales and Revenue | Reports events with more than two confirmed bookings, total tickets sold, and total revenue. | INNER JOIN, WHERE, GROUP BY, HAVING, COUNT, SUM |

## Repository Structure

```text
eventhive-database-design-sql-queries/
├── README.md
└── queries.sql
```

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/imamrakib354/eventhive-database-design-sql-queries.git
```

### 2. Navigate to the project directory

```bash
cd eventhive-database-design-sql-queries
```

### 3. Set up the database

- Install PostgreSQL and Beekeeper Studio.
- Connect to your PostgreSQL server.
- Run the `CREATE DATABASE` and `CREATE TABLE` statements at the top of `queries.sql` to create the `eventhive` database and the `users`, `events`, and `bookings` tables.
- Insert the sample data provided in the assignment to test the queries.

### 4. Execute the queries

Run the four reporting queries (`-- Query 1` to `-- Query 4`) in `queries.sql` individually and compare the results with the expected output.

## Assignment Deliverables

| Deliverable | Link |
| --- | --- |
| Entity Relationship Diagram | [View ER Diagram](https://lucid.app/lucidchart/91e43e40-5548-43bc-8be2-269bb17aac05/view?page=page1#) |
| SQL Queries | [View queries.sql](./queries.sql) |
| Viva Video Answers | [Watch All Four Answers](https://drive.google.com/drive/folders/11Ywr_9-0XeKodYm0nPzp1YPnhBH91Fd5?usp=sharing) |

## Author

**Imam Hossain**

- [GitHub](https://github.com/imamrakib354)
- [LinkedIn](https://www.linkedin.com/in/imam-hossain-rakib/)