package com.example.bookingservice.model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.Instant;
import java.time.LocalDate;

@Entity
@Table(
        name = "sitter_schedules",
        uniqueConstraints = @UniqueConstraint(
                name = "uq_sitter_schedules_day",
                columnNames = {"sitter_id", "work_date"}
        )
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SitterSchedule {

    @Id
    @Column(length = 36)
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;

    @Column(length = 36, nullable = false)
    private String sitterId;

    @Column(nullable = false)
    private LocalDate workDate;

    @Builder.Default
    @Column(nullable = false)
    private Integer boardingCapacity = 0;

    @Builder.Default
    @Column(nullable = false)
    private Integer boardingBooked = 0;

    @Builder.Default
    @Column(nullable = false)
    private Integer visitCapacity = 0;

    @Builder.Default
    @Column(nullable = false)
    private Integer visitBooked = 0;

    @Builder.Default
    @Column(nullable = false)
    private Boolean isAvailable = true;

    @Builder.Default
    @Version
    @Column(nullable = false)
    private Long version = 0L;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(nullable = false)
    private Instant updatedAt;
}
