package com.example.bookingservice.model;

import com.example.bookingservice.enums.CareActivityType;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.Instant;
import java.util.List;

@Entity
@Table(name = "job_care_logs")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class JobCareLog {

    @Id
    @Column(length = 36)
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;

    @Column(length = 36, nullable = false)
    private String sitterId;

    @Column(length = 36)
    private String petId;

    @Enumerated(EnumType.STRING)
    @Column(length = 30, nullable = false)
    private CareActivityType activityType;

    @Column(columnDefinition = "TEXT", nullable = false)
    private String description;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(columnDefinition = "jsonb")
    private List<String> mediaUrls;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private Instant loggedAt;

    // ==================== RELATIONSHIPS ====================
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false)
    private Booking booking;
}
