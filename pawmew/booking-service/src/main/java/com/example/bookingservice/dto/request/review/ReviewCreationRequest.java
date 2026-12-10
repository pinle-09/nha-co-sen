package com.example.bookingservice.dto.request.review;

import jakarta.validation.constraints.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class ReviewCreationRequest {
    @NotBlank
    private String bookingId;
    @NotBlank
    private String reviewerId;
    @Min(value = 1,message = "Vui long danh gia thap nhat 1 sao")
    @Max(value = 5,message = "Vui long danh gia cao nhat 5 sao")
    private Integer rating;
    private String comment;

}
