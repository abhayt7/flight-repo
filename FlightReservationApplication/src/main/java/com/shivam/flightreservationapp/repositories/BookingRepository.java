package com.shivam.flightreservationapp.repositories;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.shivam.flightreservationapp.entities.Booking;

public interface BookingRepository extends JpaRepository<Booking, Long> {

    List<Booking> findByUserId(Long userId);

    @Query("SELECT CASE WHEN COUNT(b) > 0 THEN true ELSE false END " +
           "FROM Booking b " +
           "WHERE b.flight.id = :flightId AND b.seatNumber = :seatNumber")
    boolean existsByFlightAndSeat(
            @Param("flightId") Long flightId,
            @Param("seatNumber") String seatNumber);
}
