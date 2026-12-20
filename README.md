# EventHive — B8A3 Assignment 3

EventHive is a small PostgreSQL database for event organizers and ticket bookings. It keeps event seat counts up to date, preserves cancelled bookings in the history, and provides reports about bookings, available events, and revenue.

This assignment does not need a website or a backend.

## Tables and relationships

- **users** stores attendee and organizer accounts, including a password hash. Email addresses are unique. A user's role is `attendee` by default.
- **events** stores event details, capacity, available seats, ticket price, and the organizer's user ID.
- **bookings** connects a user to an event and stores the number of tickets, the original booking total, and the booking status.

```mermaid
erDiagram
    USERS ||--o{ EVENTS : organizes
    USERS ||--o{ BOOKINGS : makes
    EVENTS ||--o{ BOOKINGS : receives

    USERS {
        integer id PK
        varchar name
        varchar email UK
        text password
        varchar role
        timestamptz created_at
        timestamptz updated_at
    }

    EVENTS {
        integer id PK
        varchar title
        text description
        varchar category
        timestamptz date
        varchar location
        integer total_seats
        integer available_seats
        numeric price
        integer organizer_id FK
        timestamptz created_at
        timestamptz updated_at
    }

    BOOKINGS {
        integer id PK
        integer event_id FK
        integer attendee_id FK
        integer tickets_booked
        numeric total_price
        varchar status
        timestamptz created_at
        timestamptz updated_at
    }
```

An organizer can organize zero or more events, and each event has one organizer. A user can make zero or more bookings, and each booking belongs to one user and one event. The two booking relationships together represent the many-to-many relationship between users and events.

## Important rules

- Primary keys identify rows. Foreign keys connect bookings and events to existing users and events.
- User roles are `attendee` or `organizer`; booking statuses are `confirmed` or `cancelled`. New users default to `attendee`, and new bookings default to `confirmed`.
- Event capacity must be positive. Available seats cannot be less than zero or greater than capacity. New events start with every seat available.
- Prices cannot be negative and use two decimal places.
- A confirmed booking needs at least one ticket and enough available seats. Organizers cannot book their own events.
- A new booking records the ticket price at that time. Changing an event's price later does not change older booking totals.
- Cancelling a booking returns its seats but keeps the booking in the history. Cancelled bookings are not counted as sales or revenue.
- `updated_at` is refreshed when a row changes.

The table definitions and triggers in `schema.sql` enforce these rules. A trigger is database code that runs automatically when a row is inserted or updated.

## Files

- `schema.sql` creates the tables, constraints, and triggers.
- `queries.sql` contains the four required reports.

## Run the project

You need PostgreSQL and a database client, such as pgAdmin or Beekeeper Studio.

1. Create a new, empty database named `eventhive_db`.
2. Connect your database client to `eventhive_db`.
3. Open and run `schema.sql`.
4. To compare with the expected results, enter the sample rows from the assignment's `QUERY.md` into the database.
5. Run each query in `queries.sql` and compare the results with the assignment's expected results.

The assignment's sample data is for testing only and is not included in this repository.

With the sample data, the reports should show:

- Query 2: events `103` and `105` have never been booked.
- Query 3: events `103` and `101` are available tech events at or after the cutoff.
- Query 4: events `101`, `107`, and `104` qualify for the sales report.

## Assignment submission checklist

- Submit this repository with `README.md` and `queries.sql` at its root.
- Create and share a readable ERD that shows the tables, keys, constraints, and labeled relationships. The Mermaid diagram above is a guide to the relationships; check that your submitted diagram also shows the required field types and rules.
- Record and share the four viva answers. Keep your face visible, do not share your screen, and make each answer 2–4 minutes long.

The ERD link and viva video link are separate submission items; add your own shareable links when you submit the assignment.
