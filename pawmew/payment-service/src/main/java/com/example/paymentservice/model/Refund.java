package com.example.paymentservice.model;

import com.example.paymentservice.enums.RefundMethod;
import com.example.paymentservice.enums.RefundReason;
import com.example.paymentservice.enums.RefundStatus;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "refunds")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Refund {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "payment_transaction_id", nullable = false, unique = true)
    private PaymentTransaction paymentTransaction;

    @Column(nullable = false)
    private UUID bookingId;

    @Column(nullable = false)
    private UUID payerId;

    @Column(nullable = false)
    private Long amount;

    @Enumerated(EnumType.STRING)
    @Column(length = 30, nullable = false)
    private RefundReason reason;

    @Builder.Default
    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    private RefundMethod method = RefundMethod.BANK_TRANSFER;

    @Builder.Default
    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    private RefundStatus status = RefundStatus.PENDING;

    @Column(length = 255)
    private String refundBankInfo;

    @Column(length = 100)
    private String transferRef;

    private UUID adminId;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private Instant requestedAt;

    private Instant completedAt;
}
