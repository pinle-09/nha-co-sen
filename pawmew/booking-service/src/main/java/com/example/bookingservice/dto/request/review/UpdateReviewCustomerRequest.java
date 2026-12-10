package com.example.bookingservice.dto.request.review;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateReviewCustomerRequest {
    private Integer rating;
    private String comment;
}
