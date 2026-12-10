package com.example.bookingservice.model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.Instant;

@Entity
@Table(name = "reviews")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Review {

    @Id
    @Column(length = 36)
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;

    @Column(length = 36, nullable = false)
    private String reviewerId;

    @Column(length = 150, nullable = false)
    private String reviewerNameSnapshot;

    @Column(length = 36, nullable = false)
    private String sitterId;

    @Column(nullable = false)
    private Integer rating;

    @Column(columnDefinition = "TEXT")
    private String comment;

    @Column(columnDefinition = "TEXT")
    private String sitterReply;

    private Instant sitterRepliedAt;

    private Instant userUpdatedAt;

    private Instant sitterUpdatedAt;

    @Builder.Default
    @Column(nullable = false)
    private Boolean isHidden = false;

    @Column(columnDefinition = "TEXT")
    private String hiddenReason;

    @Column(length = 36)
    private String hiddenByAdminId;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(nullable = false)
    private Instant updatedAt;

    // ==================== RELATIONSHIPS ====================
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false, unique = true)
    private Booking booking;
}
