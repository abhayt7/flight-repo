CREATE TABLE app_user (
    id BIGINT NOT NULL AUTO_INCREMENT,
    age INT NOT NULL,
    contact_number VARCHAR(255),
    email VARCHAR(255),
    gender VARCHAR(255),
    password VARCHAR(255),
    username VARCHAR(255),
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_username (username),
    UNIQUE KEY uk_user_email (email)
) ENGINE=InnoDB;

CREATE TABLE app_user_roles (
    user_id BIGINT NOT NULL,
    roles VARCHAR(255),
    PRIMARY KEY (user_id, roles),
    CONSTRAINT fk_app_user_roles_user FOREIGN KEY (user_id) REFERENCES app_user (id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE flight (
    id BIGINT NOT NULL AUTO_INCREMENT,
    departure_date DATE,
    departure_time DATETIME(6),
    destination VARCHAR(255),
    flight_number VARCHAR(255),
    origin VARCHAR(255),
    PRIMARY KEY (id),
    KEY idx_flight_route_date (origin, destination, departure_date)
) ENGINE=InnoDB;

CREATE TABLE booking (
    id BIGINT NOT NULL AUTO_INCREMENT,
    booking_date DATE,
    seat_number VARCHAR(255),
    flight_id BIGINT,
    user_id BIGINT,
    PRIMARY KEY (id),
    KEY idx_booking_user (user_id),
    KEY idx_booking_flight (flight_id),
    CONSTRAINT fk_booking_user FOREIGN KEY (user_id) REFERENCES app_user (id),
    CONSTRAINT fk_booking_flight FOREIGN KEY (flight_id) REFERENCES flight (id)
) ENGINE=InnoDB;
