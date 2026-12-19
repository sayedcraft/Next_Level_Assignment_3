# EventHive – Event Booking Management System

## Project Overview

EventHive is a PostgreSQL database project designed for an event booking management system.

It stores users, events, and bookings, allowing organizers to manage events and users to book tickets. The database helps answer practical questions such as which events have never received a booking, which events are available for booking, and how much revenue each popular event has generated.

This project demonstrates relational database design, including primary keys, foreign keys, constraints, and relationships, along with four essential SQL concepts: INNER JOIN, NOT EXISTS, filtering, and grouping.

---

## Design Considerations

- The database consists of three tables: `users`, `events`, and `bookings`.
- A user can have either an `attendee` or an `organizer` role. The default role is `attendee`.
- An organizer can create multiple events, while each event belongs to one organizer.
- Both attendees and organizers can book tickets for events organized by other users.
- One user can book the same event multiple times.
- One booking belongs to exactly one user and one event.
- Cancelled bookings remain in the booking history but are excluded from ticket sales and revenue calculations.
- Confirmed bookings reduce event availability, while cancellations restore the reserved seats.
- Each booking stores its original total price at the time of booking. Later event price changes do not affect previous booking totals.
- Event titles are not unique because different events can have the same title.
- Event capacity must be positive, and available seats must remain between zero and total capacity.
- Ticket prices and booking totals cannot be negative and are stored with two decimal places.
- Booking statuses are restricted to `confirmed` and `cancelled` using CHECK constraints.
- Passwords are stored as hashes, never as plain text.
- Every table contains `created_at` and `updated_at` timestamps.
- SQL keywords are written in UPPERCASE, and short table aliases are used to improve readability.

---

## Database Tables

### 1. Users Table

The `users` table stores information about all EventHive users, including attendees and organizers.

**Attributes:**

- `id` – Primary Key, auto-generated.
- `name` – User's full name (required).
- `email` – Unique email address (required).
- `password` – Hashed password (required).
- `role` – User role (`attendee` or `organizer`), default `attendee`.
- `created_at` – Account creation timestamp.
- `updated_at` – Last update timestamp.

### 2. Events Table

The `events` table stores information about events created by organizers.

**Attributes:**

- `id` – Primary Key, auto-generated.
- `title` – Event title (required).
- `description` – Event description (required).
- `category` – Event category (required).
- `date` – Event date and time with timezone (required).
- `location` – Event location (required).
- `total_seats` – Total event capacity (greater than zero).
- `available_seats` – Currently available seats (between zero and total capacity).
- `price` – Price per ticket (zero or more, two decimal places).
- `organizer_id` – Foreign Key referencing `users(id)`.
- `created_at` – Event creation timestamp.
- `updated_at` – Last update timestamp.

### 3. Bookings Table

The `bookings` table stores ticket booking records and connects users with events.

**Attributes:**

- `id` – Primary Key, auto-generated.
- `event_id` – Foreign Key referencing `events(id)`.
- `attendee_id` – Foreign Key referencing `users(id)`.
- `tickets_booked` – Number of tickets booked (at least one).
- `total_price` – Original booking amount, stored at booking time (zero or more, two decimal places).
- `status` – Booking status (`confirmed` or `cancelled`), default `confirmed`.
- `created_at` – Booking creation timestamp.
- `updated_at` – Last update timestamp.

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events | 1:N | N:1 | An organizer can create zero or more events. Each event belongs to one organizer. |
| User → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | An event can receive zero or more bookings. Each booking belongs to one event. |
| Users ↔ Events | M:N | M:N | A user can attend many events, and an event can have many attendees. The bookings table manages this relationship. |

The `bookings` table acts as an associative table between `users` and `events`, resolving their many-to-many attendance relationship.

---

## ERD

**EventHive Database Entity Relationship Diagram**

[View EventHive ERD] = https://drawsql.app/teams/muhammad-sayed/diagrams/eventhive-database-erd

The ERD contains three tables: `users`, `events`, and `bookings`, with their primary keys, foreign keys, attributes, constraints, and one-to-many relationships.

---

## queries.sql Explanation

All four PostgreSQL queries are included in the `queries.sql` file in the required order. Each query is labelled with a comment.

### Query 1: INNER JOIN – Booking History

**Requirement:**

Display every booking with the attendee's name, event information, ticket quantity, original booking total, and booking status.

**Explanation:**

The `bookings` table is joined with the `users` table through `attendee_id` and with the `events` table through `event_id`, using `INNER JOIN`.

The query retrieves the attendee's name and event title along with the booking details.

Both confirmed and cancelled bookings are included because no status filter is applied.

The results are ordered by booking ID in ascending order.

### Query 2: NOT EXISTS – Events with No Booking History

**Requirement:**

Find events that have never received any booking.

**Explanation:**

The query uses `NOT EXISTS` with a correlated subquery to check whether a booking record exists for each event.

An event is returned only when no matching record exists in the `bookings` table.

Cancelled bookings are also considered booking history. Therefore, an event with only cancelled bookings is not included in the result.

The results are ordered by event ID in ascending order.

### Query 3: WHERE – Available Tech Events

**Requirement:**

Find technology events that have available seats and start on or after February 1, 2027, at 09:00 in Dhaka.

**Explanation:**

The query uses `WHERE` and `AND` to apply three conditions:

- The event category must be `tech`.
- The event must have at least one available seat.
- The event date must be on or after `2027-02-01 09:00:00+06`.

The specified cutoff is inclusive, meaning an event starting exactly at that time is also included.

The results are sorted by event date and then event ID, both in ascending order.

### Query 4: GROUP BY and HAVING – Ticket Sales and Revenue

**Requirement:**

Show events with more than two confirmed bookings, including the number of confirmed bookings, total tickets sold, and total revenue.

**Explanation:**

The query joins the `events` and `bookings` tables using `INNER JOIN`.

The `WHERE` clause filters out cancelled bookings before grouping, ensuring that only confirmed bookings contribute to ticket sales and revenue.

`GROUP BY` groups records using event ID and title. Grouping by event ID ensures that events with identical titles remain separate.

The aggregate functions are used as follows:

- `COUNT()` counts the confirmed bookings for each event.
- `SUM()` calculates the total number of tickets sold.
- Another `SUM()` calculates the revenue from confirmed bookings.

The `HAVING` clause filters the grouped results and keeps only events with more than two confirmed bookings.

Finally, the results are sorted by revenue in descending order. If two events have the same revenue, the smaller event ID appears first.

---

## Key Features

- Complete relational database design with three interconnected tables.
- Primary keys and foreign keys to maintain referential integrity.
- Unique email addresses and role-based constraints.
- Event capacity and ticket price validation.
- Booking history preserved after cancellation.
- Original booking price maintained even after event price changes.
- Automatic creation and update timestamps.
- INNER JOIN for retrieving booking history.
- NOT EXISTS for identifying events without booking history.
- WHERE and AND for filtering available technology events.
- GROUP BY, HAVING, COUNT, and SUM for ticket sales and revenue reports.
- Queries designed to work with changing database records.

---

## Viva Video

**Viva Submission:** (https://www.youtube.com/playlist?list=PLdIoTOXYxUXA)

The viva video explains the following four database concepts:

1. Primary Keys
2. Foreign Keys
3. WHERE vs HAVING
4. INNER JOIN vs LEFT JOIN

Each answer is recorded within the required 2–4 minute duration.

---

## Conclusion

EventHive demonstrates how a real-world event booking management system can be designed using PostgreSQL and relational database concepts.

Through the three related tables, the project maintains relationships between users, events, and bookings while enforcing important business rules.

The four SQL queries provide meaningful reports about booking history, events without bookings, available technology events, and ticket sales and revenue.

Overall, this project demonstrates practical knowledge of database design, relational integrity, SQL querying, filtering, joins, and aggregate functions.