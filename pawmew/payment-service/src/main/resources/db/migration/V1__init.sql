-- 15. payment_transactions (VNPay, chia tiền 10%/90%, chi trả người chăm cuối tháng)
CREATE TABLE payment_transactions (
    id                    UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id            UUID         NOT NULL,
    booking_code          VARCHAR(32)  NOT NULL,
    payer_id              UUID         NOT NULL,
    sitter_id             UUID         NOT NULL,
    amount                BIGINT       NOT NULL,
    payment_method        VARCHAR(20)  NOT NULL DEFAULT 'VNPAY',
    vnp_txn_ref           VARCHAR(100) NOT NULL UNIQUE,
    transaction_no        VARCHAR(100) UNIQUE,
    status                VARCHAR(20)  NOT NULL DEFAULT 'PENDING',
    link_expires_at       TIMESTAMPTZ,
    paid_at               TIMESTAMPTZ,
    settlement_type       VARCHAR(30),
    refund_amount         BIGINT       NOT NULL DEFAULT 0,
    platform_fee          BIGINT       NOT NULL DEFAULT 0,
    sitter_earning        BIGINT       NOT NULL DEFAULT 0,
    sitter_penalty_amount BIGINT       NOT NULL DEFAULT 0,
    settled_at            TIMESTAMPTZ,
    payout_status         VARCHAR(20)  NOT NULL DEFAULT 'NONE',
    payout_paid_at        TIMESTAMPTZ,
    payout_transfer_ref   VARCHAR(100),
    created_at            TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at            TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_payment_amount  CHECK (amount > 0),
    CONSTRAINT chk_payment_method  CHECK (payment_method IN ('VNPAY')),
    CONSTRAINT chk_payment_status  CHECK (
        status IN ('PENDING', 'SUCCESS', 'FAILED', 'DUPLICATE', 'ORPHANED')
    ),
    CONSTRAINT chk_payment_payout  CHECK (payout_status IN ('NONE', 'UNPAID', 'PAID')),
    CONSTRAINT chk_payment_split_non_negative CHECK (
        refund_amount >= 0 AND platform_fee >= 0 AND sitter_earning >= 0 AND sitter_penalty_amount >= 0
    ),
    -- Chỉ bắt buộc cộng đủ khi đã chốt tiền
    CONSTRAINT chk_payment_settlement CHECK (
        settled_at IS NULL OR refund_amount + platform_fee + sitter_earning = amount
    )
);

-- Mỗi đơn chỉ có tối đa 1 giao dịch thành công
CREATE UNIQUE INDEX uq_payment_success_per_booking
    ON payment_transactions (booking_id) WHERE status = 'SUCCESS';
CREATE INDEX idx_payment_booking ON payment_transactions (booking_id);
CREATE INDEX idx_payment_payout  ON payment_transactions (sitter_id, payout_status);

-- 16. refunds (Hàng đợi hoàn tiền cho Admin)
CREATE TABLE refunds (
    id                     UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    payment_transaction_id UUID         NOT NULL UNIQUE REFERENCES payment_transactions(id),
    booking_id             UUID         NOT NULL,
    payer_id               UUID         NOT NULL,
    amount                 BIGINT       NOT NULL,
    reason                 VARCHAR(30)  NOT NULL,
    method                 VARCHAR(20)  NOT NULL DEFAULT 'BANK_TRANSFER',
    status                 VARCHAR(20)  NOT NULL DEFAULT 'PENDING',
    refund_bank_info       VARCHAR(255),
    transfer_ref           VARCHAR(100),
    admin_id               UUID,
    requested_at           TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    completed_at           TIMESTAMPTZ,

    CONSTRAINT chk_refunds_amount CHECK (amount > 0),
    CONSTRAINT chk_refunds_reason CHECK (reason IN ('CANCELLATION', 'DUPLICATE', 'ORPHANED')),
    CONSTRAINT chk_refunds_method CHECK (method IN ('BANK_TRANSFER')),
    CONSTRAINT chk_refunds_status CHECK (status IN ('PENDING', 'COMPLETED', 'FAILED'))
);

CREATE INDEX idx_refunds_status ON refunds (status, requested_at);
