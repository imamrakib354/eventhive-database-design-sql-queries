create DATABASE eventhive;

-- Users table query
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password TEXT NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'attendee' CHECK (role IN ('attendee', 'organizer')),
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Events table query
CREATE TABLE events (
  id SERIAL PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  category VARCHAR(50) NOT NULL,
  date TIMESTAMP WITH TIME ZONE NOT NULL,
  location VARCHAR(255) NOT NULL,
  total_seats INT NOT NULL CHECK (total_seats > 0),
  available_seats INT NOT NULL CHECK (available_seats BETWEEN 0 AND total_seats),
  price NUMERIC(12, 2) NOT NULL CHECK (price >= 0),
  organizer_id INT NOT NULL REFERENCES users (id),
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Bookings table created
CREATE TABLE bookings (
    id SERIAL PRIMARY KEY,
    event_id INT NOT NULL REFERENCES events(id),
    attendee_id INT NOT NULL REFERENCES users(id),
    tickets_booked INT NOT NULL CHECK (tickets_booked > 0),
    total_price NUMERIC(12, 2) NOT NULL CHECK (total_price >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'confirmed'
        CHECK (status IN ('confirmed', 'cancelled')),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Query 1: Booking history - 
-- Return the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status for every booking.
-- Include cancelled bookings and order by booking ID from lowest to highest.
SELECT
  b.id AS booking_id,
  u.name AS attendee_name,
  b.event_id,
  e.title AS event_title,
  b.tickets_booked,
  b.total_price,
  b.status
FROM
  bookings AS b
  INNER JOIN users AS u ON b.attendee_id = u.id
  INNER JOIN events AS e ON b.event_id = e.id
ORDER BY
  b.id ASC;

-- Query 2 · Events with no booking history - 
-- Find events that have never received a booking. 
-- An event with only cancelled bookings still has booking history. 
-- Return the event ID, title, and category in ascending event ID order.
SELECT
  e.id AS event_id,
  e.title,
  e.category
FROM
  events AS e
WHERE
  NOT EXISTS (
    SELECT
      1
    FROM
      bookings AS b
    WHERE
      b.event_id = e.id
  )
ORDER BY
  e.id ASC;

-- Query 3 · Available tech events
-- Find events in the tech category that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka (2027-02-01 09:00:00+06).
-- Use this fixed cutoff even if you run the query on another day.
-- Return the event ID, title, available seats, and price.
-- Sort by start time, then event ID, both ascending.
SELECT
  id AS event_id,
  title,
  available_seats,
  price
FROM
  events
WHERE
  category = 'tech'
  AND available_seats > 0
  AND date >= '2027-02-01 09:00:00+06'
ORDER BY
  date ASC,
  id ASC;

-- Query 4 · Ticket sales and revenue
-- Report only events with more than two confirmed bookings.
-- For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings.
-- Keep events with the same title separate.
-- Show the highest revenue first.
-- If two events have the same revenue, show the smaller event ID first.
SELECT
  e.id AS event_id,
  e.title,
  COUNT(*) AS confirmed_bookings,
  SUM(b.tickets_booked) AS tickets_sold,
  SUM(b.total_price) AS revenue
FROM
  events AS e
  INNER JOIN bookings AS b ON e.id = b.event_id
WHERE
  b.status = 'confirmed'
GROUP BY
  e.id,
  e.title
HAVING
  COUNT(*) > 2
ORDER BY
  revenue DESC,
  e.id ASC;
  