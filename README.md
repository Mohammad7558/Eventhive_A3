# EventHive — Assignment 3

## What is EventHive?

EventHive is a PostgreSQL database for events and ticket bookings. It stores users, events, and bookings. This assignment does not need a website or a backend.

## The three tables

- **users** keeps each person's name, email, password, and role. A person can be an attendee or an organizer.
- **events** keeps the event name, date, place, seat numbers, price, and organizer.
- **bookings** keeps the user who booked, the event, the number of tickets, the total price, and the booking status.

## How the tables connect

- One organizer can run many events. Each event has one organizer.
- One user can make many bookings. Each booking belongs to one user.
- One event can have many bookings. Each booking is for one event.
- Because bookings connect users and events, many users can book many events.

## Files

- `queries.sql` has the four reports required for the assignment.
- `schema.sql` creates the database tables. It is included to help you try the project; the submission checklist specifically requires `README.md` and `queries.sql`.

## Try the queries

You need PostgreSQL and a database program such as pgAdmin or Beekeeper Studio.

1. Create a new, empty database.
2. Run `schema.sql` in that database.
3. Add the example rows from the assignment's `QUERY.md` if you want to compare your results.
4. Run the four queries in `queries.sql`.

## What to submit

Submit these three public links:

1. **GitHub repository:** Keep `README.md` and `queries.sql` in the main folder.
2. **ERD:** Share a diagram showing the three tables, their fields and types, keys, rules, and labeled relationships.
3. **Viva video:** Answer all four questions. Say the question number, keep your face visible, do not share your screen, and make each answer 2–4 minutes long.

Before submitting, open each link in a private or incognito browser window to make sure other people can access it.
