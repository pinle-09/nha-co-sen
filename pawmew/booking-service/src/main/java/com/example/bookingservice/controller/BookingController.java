package com.example.bookingservice.controller;


import com.example.bookingservice.model.Booking;
import com.example.bookingservice.repository.BookingRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/bookings")

public class BookingController {
    private final BookingRepository bookingRepository;

    BookingController(BookingRepository repository){
        this.bookingRepository=repository;
    }
    @PostMapping("/create")
    public Booking createBooking(Booking booking){
        return bookingRepository.save(booking);
    }
}
