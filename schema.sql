-- B8A3 - EventHive
-- Run this file while connected to the eventhive_db database.

-- 1. USERS
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'attendee'
        CHECK (role IN ('attendee', 'organizer')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. EVENTS
CREATE TABLE events (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(50) NOT NULL,
    date TIMESTAMPTZ NOT NULL,
    location VARCHAR(150) NOT NULL,
    total_seats INTEGER NOT NULL CHECK (total_seats > 0),
    available_seats INTEGER NOT NULL,
    price NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (price >= 0),
    organizer_id INTEGER NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT events_available_seats_range
        CHECK (available_seats >= 0 AND available_seats <= total_seats)
);

-- 3. BOOKINGS
CREATE TABLE bookings (
    id SERIAL PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES events(id),
    attendee_id INTEGER NOT NULL REFERENCES users(id),
    tickets_booked INTEGER NOT NULL CHECK (tickets_booked >= 1),
    total_price NUMERIC(10, 2) NOT NULL CHECK (total_price >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'confirmed'
        CHECK (status IN ('confirmed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Keep updated_at fresh whenever a row is updated.
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_set_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER events_set_updated_at
BEFORE UPDATE ON events
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Validate event ownership and initialize every event with all seats available.
CREATE OR REPLACE FUNCTION prepare_event()
RETURNS TRIGGER AS $$
DECLARE
    organizer_role VARCHAR(20);
BEGIN
    SELECT role INTO organizer_role
    FROM users
    WHERE id = NEW.organizer_id;

    IF organizer_role IS DISTINCT FROM 'organizer' THEN
        RAISE EXCEPTION 'The event owner must have the organizer role';
    END IF;

    IF TG_OP = 'INSERT' THEN
        NEW.available_seats := NEW.total_seats;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER events_prepare_before_insert
BEFORE INSERT ON events
FOR EACH ROW
EXECUTE FUNCTION prepare_event();

-- A booking reserves seats and snapshots the current ticket price.
-- The event row is locked by UPDATE, preventing concurrent overbooking.
CREATE OR REPLACE FUNCTION prepare_booking()
RETURNS TRIGGER AS $$
DECLARE
    event_organizer_id INTEGER;
    current_ticket_price NUMERIC(10, 2);
BEGIN
    IF NEW.status <> 'confirmed' THEN
        RAISE EXCEPTION 'A new booking must start as confirmed';
    END IF;

    SELECT organizer_id, price
    INTO event_organizer_id, current_ticket_price
    FROM events
    WHERE id = NEW.event_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Event % does not exist', NEW.event_id;
    END IF;

    IF NEW.attendee_id = event_organizer_id THEN
        RAISE EXCEPTION 'An organizer cannot book their own event';
    END IF;

    UPDATE events
    SET available_seats = available_seats - NEW.tickets_booked
    WHERE id = NEW.event_id
      AND available_seats >= NEW.tickets_booked;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Not enough available seats for event %', NEW.event_id;
    END IF;

    NEW.total_price := NEW.tickets_booked * current_ticket_price;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER bookings_prepare_before_insert
BEFORE INSERT ON bookings
FOR EACH ROW
EXECUTE FUNCTION prepare_booking();

-- Preserve booking history: only confirmed -> cancelled is allowed.
-- Booking details and the original total cannot be edited afterward.
CREATE OR REPLACE FUNCTION validate_booking_update()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;

    IF NEW.event_id IS DISTINCT FROM OLD.event_id
       OR NEW.attendee_id IS DISTINCT FROM OLD.attendee_id
       OR NEW.tickets_booked IS DISTINCT FROM OLD.tickets_booked
       OR NEW.total_price IS DISTINCT FROM OLD.total_price THEN
        RAISE EXCEPTION 'Booking details and original total cannot be changed';
    END IF;

    IF OLD.status = 'cancelled' AND NEW.status <> 'cancelled' THEN
        RAISE EXCEPTION 'A cancelled booking cannot be reactivated';
    END IF;

    IF OLD.status = 'confirmed' AND NEW.status NOT IN ('confirmed', 'cancelled') THEN
        RAISE EXCEPTION 'Invalid booking status';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER bookings_validate_before_update
BEFORE UPDATE ON bookings
FOR EACH ROW
EXECUTE FUNCTION validate_booking_update();

-- Return seats when a confirmed booking is cancelled.
CREATE OR REPLACE FUNCTION restore_cancelled_booking_seats()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status = 'confirmed' AND NEW.status = 'cancelled' THEN
        UPDATE events
        SET available_seats = available_seats + OLD.tickets_booked
        WHERE id = OLD.event_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER bookings_restore_seats_after_cancel
AFTER UPDATE OF status ON bookings
FOR EACH ROW
EXECUTE FUNCTION restore_cancelled_booking_seats();

-- Optional safety: booking rows should be cancelled, not deleted.
CREATE OR REPLACE FUNCTION prevent_booking_delete()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'Bookings must be cancelled instead of deleted';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER bookings_prevent_delete
BEFORE DELETE ON bookings
FOR EACH ROW
EXECUTE FUNCTION prevent_booking_delete();
