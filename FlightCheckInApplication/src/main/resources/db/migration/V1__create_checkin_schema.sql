CREATE TABLE check_in (
    id BIGINT NOT NULL AUTO_INCREMENT,
    booking_id BIGINT,
    check_in_time DATETIME(6),
    number_of_bags VARCHAR(255),
    PRIMARY KEY (id),
    KEY idx_checkin_booking (booking_id)
) ENGINE=InnoDB;
