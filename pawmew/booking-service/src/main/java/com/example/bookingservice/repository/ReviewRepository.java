package com.example.bookingservice.repository;

import com.example.bookingservice.model.Review;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ReviewRepository extends JpaRepository<Review, String> {
    boolean existsByBookingId(String bookingId);
}
