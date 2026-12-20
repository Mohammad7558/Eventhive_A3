# EventHive — B8A3 Assignment 3

## Project Overview

EventHive is a PostgreSQL database for managing event organizers, events, and ticket bookings. It supports booking history, seat availability, cancellations, and event revenue reports.

## Database Tables

### 1. users
Stores each account's name, unique email, password hash, and role (`attendee` or `organizer`). The default role is `attendee`.

### 2. events
Stores event details, date and time, location, seat capacity, available seats, ticket price, and the organizer who owns the event.

### 3. bookings
Stores the attendee, event, number of tickets, original booking total, and booking status (`confirmed` or `cancelled`).

## Relationships

- One user with the organizer role can organize many events. Each event has one organizer.
- One user can make many bookings. Each booking belongs to one user.
- One event can receive many bookings. Each booking belongs to one event.
- Users and events have a many-to-many attendance relationship through the bookings table.

## Business Rules Implemented

- Event capacity must be positive.
- Available seats must remain between zero and total capacity.
- Ticket price cannot be negative and uses `NUMERIC(10, 2)`.
- A new event starts with all seats available.
- A booking starts as confirmed and reserves its tickets.
- A booking is rejected if there are not enough available seats.
- An organizer cannot book their own event.
- Cancelling a confirmed booking restores its seats and keeps the booking record.
- Booking totals are calculated using the ticket price at booking time.
- Cancelled bookings are excluded from confirmed ticket sales and revenue.
- `updated_at` is refreshed when a row is updated.

## Files

- `schema.sql` — creates the tables, constraints, functions, and triggers.
- `sample_data.sql` — inserts the assignment's sample users, events, and bookings.
- `queries.sql` — contains the four required SQL reports.

## How to Run

1. Create a fresh PostgreSQL database named `eventhive_db`.
2. Connect Beekeeper Studio (or another PostgreSQL client) to `eventhive_db`.
3. Run `schema.sql`.
4. Run `sample_data.sql`.
5. Run the four queries in `queries.sql` and compare the results with the assignment's expected output.

Run the files in this order. Do not run `sample_data.sql` repeatedly on the same database unless you first recreate the database or clear the existing sample data.

## Technologies

- PostgreSQL
- SQL
- Beekeeper Studio
