package com.example.bookingservice.controller;

import com.example.bookingservice.dto.request.review.ReviewCreationRequest;
import com.example.bookingservice.dto.request.review.UpdateReviewCustomerRequest;
import com.example.bookingservice.dto.request.review.UpdateReviewReplyRequest;
import com.example.bookingservice.model.Review;
import com.example.bookingservice.service.ReviewService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("api/reviews")
@RequiredArgsConstructor
public class ReviewController {
    private final ReviewService reviewService;

    @PostMapping
    Review createReview(@RequestBody @Valid ReviewCreationRequest request){
        return reviewService.createReviewRequest(request);
    }

    @GetMapping
    List <Review> getAllReview(){
        return reviewService.getAllReview();
    }

    @GetMapping("/{reviewId}")
    Review getReviewById(@PathVariable String reviewId){
        return reviewService.getReviewById(reviewId);
    }

    @PutMapping("/{reviewId}")
    Review updateReviewByCustomer(@PathVariable String reviewId,@RequestBody UpdateReviewCustomerRequest request){
        return reviewService.updateReviewCustomer(reviewId,request);
    }

    @PutMapping("/{reviewId}/reply")
    Review updateReviewBySitter(@PathVariable String reviewId,@RequestBody UpdateReviewReplyRequest request){
        return reviewService.updateReviewReply(reviewId,request);
    }

    @DeleteMapping("/{reviewId}")
    String deleteReview(@PathVariable String reviewId){
        reviewService.deleteReview(reviewId);
        return "Da xoa danh gia thanh cong!";
    }
}
