# EventHive — Database Design & SQL Queries

## Project Overview

EventHive is a PostgreSQL database project for event and ticket booking.
It stores users, events and bookings, and answers practical questions such as which events have never been booked, which tech events still have seats, and how much each popular event has earned.

The project shows relational design (primary keys, foreign keys, constraints) together with four core SQL query types: joins, existence checks, filtering and grouping. No backend or deployment is needed for this assignment.

## Design Considerations

- The database has three tables: `users`, `events` and `bookings`.
- A user can book the same event more than once, and an event can be booked by many users.
- Roles and booking statuses use `CHECK` constraints, so the allowed values are easy to change later.
- A booking keeps its total price as it was on the day of booking. A later change to an event's ticket price does not change old bookings.
- Available seats always stay between zero and the total capacity.
- A confirmed booking reduces available seats. Cancelling a booking restores the seats and keeps the record in the booking history.
- Cancelled bookings are excluded from ticket sales and revenue.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically, and `updated_at` refreshes whenever a row changes.
- Money is stored with two decimal places.

## Database Tables

### Users Table

Stores the people who use EventHive.

Attributes:

- `id` (Primary Key, auto-generated)
- `name` (required)
- `email` (unique, required)
- `password` (required, hashed)
- `role` (`attendee` or `organizer`, default `attendee`)
- `created_at`, `updated_at`

### Events Table

Stores the events that organizers create.

Attributes:

- `id` (Primary Key, auto-generated)
- `title` (required, not unique because different events can share a title)
- `description` (required)
- `category` (required)
- `date` (required, date and time)
- `location` (required)
- `total_seats` (greater than 0)
- `available_seats` (between 0 and `total_seats`, starts equal to `total_seats`)
- `price` (0 or more, two decimal places)
- `organizer_id` (Foreign Key referencing Users)
- `created_at`, `updated_at`

### Bookings Table

Stores every time a user books tickets for an event. It links users and events.

Attributes:

- `id` (Primary Key, auto-generated)
- `event_id` (Foreign Key referencing Events)
- `attendee_id` (Foreign Key referencing Users)
- `tickets_booked` (at least 1)
- `total_price` (0 or more, fixed at booking time)
- `status` (`confirmed` or `cancelled`, default `confirmed`)
- `created_at`, `updated_at`

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|---|---|---|
| User → Events (organizes) | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User → Bookings (makes) | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings (receives) | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (attends) | M:N | M:N | A user can attend many events and an event can have many attendees. The `bookings` table sits in the middle and holds the extra data such as tickets, total price and status. |

The organizer relationship is separate from attendance. An organizer can book tickets only for events run by someone else.

## ERD

[EventHive ERD](https://dbdiagram.io/d/6b280435a0e1079a3aa2a849)

## queries.sql Explanation

All four queries are written in the `queries.sql` file, in order, and each one is labelled with a comment (`-- Query 1` to `-- Query 4`).

### Query 1: INNER JOIN — Booking history

**Requirement:**
Show every booking with the attendee's name and the event's title, including cancelled bookings, ordered by booking ID.

**Explanation:**
`bookings` is joined to `users` through `attendee_id` and to `events` through `event_id`, both with `INNER JOIN`.
Every booking has a valid user and a valid event because of the foreign keys, so no booking is lost.
Confirmed and cancelled bookings both appear, and `ORDER BY` booking ID gives the required order.

### Query 2: NOT EXISTS — Events with no booking history

**Requirement:**
Find events that have never received a booking.

**Explanation:**
For each event, the inner `SELECT` looks for any row in `bookings` that points to it.
`NOT EXISTS` keeps the event only when that search finds nothing.
An event whose bookings were all cancelled still has booking history, so it is not listed.

### Query 3: WHERE, AND, ORDER BY — Available tech events

**Requirement:**
List tech events that still have a free seat and start on or after `2027-02-01 09:00:00+06`.

**Explanation:**
Three conditions are joined with `AND`: the category is `tech`, `available_seats` is above zero, and the event date is on or after the fixed Dhaka cutoff (the cutoff time itself is included).
An event with no seats left is filtered out.
The result is sorted by start time, then by event ID.

### Query 4: GROUP BY and HAVING — Ticket sales and revenue

**Requirement:**
For events with more than two confirmed bookings, show the number of confirmed bookings, tickets sold and revenue.

**Explanation:**
`WHERE` removes cancelled bookings before the grouping happens, because `WHERE` filters rows.
`GROUP BY` event ID makes one group per event, which keeps two events with the same title separate.
`HAVING COUNT(*) > 2` then removes small groups after `COUNT` and `SUM` are calculated, because `HAVING` filters groups.
The result is sorted by revenue (highest first), then by event ID.

## Files

- `README.md` explains the project and the table relationships.
- `queries.sql` has the four required reports.
- `schema.sql` (optional) creates the tables, so the project is easy to try.

## Try the Queries

You need PostgreSQL and a database tool such as pgAdmin or Beekeeper Studio.

1. Create a new, empty database.
2. Run `schema.sql` in that database.
3. Add the sample rows from the assignment's `QUERY.md` to compare your results.
4. Run the four queries in `queries.sql`.

## Key Features

- Clean three-table design with proper keys and constraints
- Booking total fixed at booking time
- Seat availability protected by constraints
- Use of `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT` and `SUM`
- Queries checked in PostgreSQL against the sample dataset

## Viva Video

[EventHive Viva Video](https://drive.google.com/drive/folders/1J-TSj1kI9jyfsVVd_pL19k9n5RtSN5uL?usp=sharing)

## Conclusion

EventHive shows how an event booking system can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
