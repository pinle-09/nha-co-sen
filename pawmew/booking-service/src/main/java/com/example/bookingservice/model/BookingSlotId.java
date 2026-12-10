package com.example.bookingservice.model;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import lombok.*;

import java.io.Serializable;

@Embeddable
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode
public class BookingSlotId implements Serializable {

    @Column(name = "booking_detail_id", length = 36, nullable = false)
    private String bookingDetailId;

    @Column(name = "schedule_id", length = 36, nullable = false)
    private String scheduleId;
}
