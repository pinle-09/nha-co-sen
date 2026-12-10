-- 17. notifications (Nội dung gốc của chuông web; dedupe_key chống tạo trùng từ RabbitMQ)
CREATE TABLE notifications (
    id             UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    dedupe_key     VARCHAR(150) NOT NULL UNIQUE,
    type           VARCHAR(40)  NOT NULL,
    title          VARCHAR(255) NOT NULL,
    content        TEXT         NOT NULL,
    reference_type VARCHAR(30),
    reference_id   UUID,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_notifications_type CHECK (
        type IN ('KYC', 'PAYMENT', 'REFUND', 'PAYOUT', 'REVIEW', 'NEWS')
        OR type LIKE 'BOOKING\_%'
    ),
    CONSTRAINT chk_notifications_reference_type CHECK (
        reference_type IN ('BOOKING', 'PAYMENT', 'REFUND', 'SITTER_PROFILE', 'NEWS')
    )
);

-- 18. notification_recipients (Hộp thư chuông của từng người dùng)
CREATE TABLE notification_recipients (
    id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    notification_id   UUID        NOT NULL REFERENCES notifications(id) ON DELETE CASCADE,
    recipient_user_id UUID        NOT NULL,
    is_read           BOOLEAN     NOT NULL DEFAULT false,
    read_at           TIMESTAMPTZ,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_notification_recipient UNIQUE (notification_id, recipient_user_id),
    CONSTRAINT chk_notification_read CHECK (is_read = false OR read_at IS NOT NULL)
);

CREATE INDEX idx_notification_inbox
    ON notification_recipients (recipient_user_id, is_read, created_at DESC);
