ALTER TABLE flight
    ADD COLUMN price DECIMAL(10,2) NOT NULL DEFAULT 5000.00,
    ADD COLUMN total_seats INT NOT NULL DEFAULT 100,
    ADD COLUMN available_seats INT NOT NULL DEFAULT 100;

ALTER TABLE booking
    ADD CONSTRAINT uk_booking_flight_seat
    UNIQUE (flight_id, seat_number);

ALTER TABLE flight
    ADD CONSTRAINT chk_flight_total_seats
    CHECK (total_seats > 0);

ALTER TABLE flight
    ADD CONSTRAINT chk_flight_available_seats
    CHECK (available_seats >= 0 AND available_seats <= total_seats);

UPDATE flight
SET price = CASE id
    WHEN 1 THEN 4500.00
    WHEN 2 THEN 5200.00
    WHEN 3 THEN 6100.00
    ELSE 5000.00
END,
total_seats = 100,
available_seats = 100;
