package com.example.bookingservice.model;

import com.example.bookingservice.enums.ServiceLocation;
import com.example.bookingservice.enums.ServiceType;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "booking_details",uniqueConstraints = @UniqueConstraint(name = "uq_booking_details_service_type",columnNames = {"booking_id","service_type"}))
@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder

public class BookingDetail {
    @Id
    @Column(length = 36)
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;

    @Enumerated(EnumType.STRING)
    @Column(length = 30, nullable = false)
    private ServiceType serviceType;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    private ServiceLocation serviceLocation;

    @Column(length = 300, nullable = false)
    private String serviceAddress;

    @Column(length = 100, nullable = false)
    private String serviceDistrict;

    @Column(length = 100, nullable = false)
    private String serviceProvince;

    @Column(length = 300)
    private String addressNote;

    @Column(nullable = false)
    private LocalDate startDate;

    @Column(nullable = false)
    private LocalDate endDate;

    @Column(nullable = false)
    private Instant serviceStartAt;

    @Column(nullable = false)
    private Instant serviceEndAt;

    @Column(nullable = false)
    private Integer units;

    @Column(nullable = false)
    private Long subtotalAmount;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    // ==================== RELATIONSHIPS ====================
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false)
    private Booking booking;

    @Builder.Default
    @OneToMany(mappedBy = "bookingDetail", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<BookingPet> pets = new ArrayList<>();

}
