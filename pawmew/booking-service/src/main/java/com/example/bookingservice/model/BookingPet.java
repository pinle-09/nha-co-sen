package com.example.bookingservice.model;

import com.example.bookingservice.enums.VaccinationStatus;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;

@Entity
@Table(
        name = "booking_pets",
        uniqueConstraints = @UniqueConstraint(
                name = "uq_booking_pets_unique",
                columnNames = {"booking_detail_id", "pet_id"}
        )
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BookingPet {

    @Id
    @Column(length = 36)
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;

    @Column(length = 36, nullable = false)
    private String petId;

    @Column(length = 36, nullable = false)
    private String animalCategoryId;

    @Column(length = 50, nullable = false)
    private String speciesSnapshot;

    @Column(length = 100, nullable = false)
    private String petNameSnapshot;

    @Column(length = 100)
    private String breedSnapshot;

    @Column(precision = 5, scale = 2)
    private BigDecimal weightKgSnapshot;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    private VaccinationStatus vaccinationStatusSnapshot;

    @Column(columnDefinition = "TEXT")
    private String medicalNotesSnapshot;

    @Column(columnDefinition = "TEXT")
    private String specialCareInstruction;

    @Column(length = 36, nullable = false)
    private String sitterServiceId;

    @Column(nullable = false)
    private Long unitPrice;

    @Column(nullable = false)
    private Integer units;

    @Column(nullable = false)
    private Long lineAmount;

    // ==================== RELATIONSHIPS ====================
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false)
    private Booking booking;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_detail_id", nullable = false)
    private BookingDetail bookingDetail;
}
