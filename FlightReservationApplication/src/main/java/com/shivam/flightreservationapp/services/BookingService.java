package com.shivam.flightreservationapp.services;

import java.time.LocalDate;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.shivam.flightreservationapp.entities.Booking;
import com.shivam.flightreservationapp.entities.Flight;
import com.shivam.flightreservationapp.entities.User;
import com.shivam.flightreservationapp.repositories.BookingRepository;
import com.shivam.flightreservationapp.repositories.FlightRepository;
import com.shivam.flightreservationapp.repositories.UserRepository;

@Service
public class BookingService {

    @Autowired
    private BookingRepository bookingRepository;

    @Autowired
    private FlightRepository flightRepository;

    @Autowired
    private UserRepository userRepository;

    @Transactional
    public Booking bookFlight(Long userId, Long flightId, String seatNumber) {

        User user = userRepository.findById(userId)
                .orElseThrow(() ->
                        new IllegalArgumentException("Invalid user ID"));

        if (seatNumber == null || seatNumber.trim().isEmpty()) {
            throw new IllegalArgumentException("Seat number is required");
        }

        String selectedSeat = seatNumber.trim();

        int seat;
        try {
            seat = Integer.parseInt(selectedSeat);
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException(
                    "Seat number must be numeric");
        }

        Flight flight = flightRepository.findByIdForUpdate(flightId)
                .orElseThrow(() ->
                        new IllegalArgumentException("Flight not found"));

        if (flight.getTotalSeats() == null ||
                seat < 1 || seat > flight.getTotalSeats()) {
            throw new IllegalArgumentException(
                    "Invalid seat number for this flight");
        }

        if (flight.getAvailableSeats() == null ||
                flight.getAvailableSeats() <= 0) {
            throw new IllegalStateException(
                    "No seats available for this flight");
        }

        if (bookingRepository.existsByFlightAndSeat(flightId, selectedSeat)) {
            throw new IllegalStateException(
                    "This seat is already booked");
        }

        Booking booking = new Booking();
        booking.setUser(user);
        booking.setFlight(flight);
        booking.setBookingDate(LocalDate.now());
        booking.setSeatNumber(selectedSeat);

        Booking savedBooking = bookingRepository.save(booking);

        flight.setAvailableSeats(flight.getAvailableSeats() - 1);

        return savedBooking;
    }

    public List<Booking> getUserBookings(Long userId) {
        return bookingRepository.findByUserId(userId);
    }

    public java.util.Optional<Booking> getBookingDetails(Long bookingId) {
        return bookingRepository.findById(bookingId);
    }
}
