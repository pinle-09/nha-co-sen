CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 9. bookings (Header đơn đặt lịch — hỗ trợ đặt nhiều dịch vụ qua booking_details)
CREATE TABLE bookings (
    id                       VARCHAR(36)  PRIMARY KEY DEFAULT gen_random_uuid()::text,
    booking_code             VARCHAR(32)  NOT NULL UNIQUE,
    customer_id              VARCHAR(36)  NOT NULL,
    customer_name_snapshot   VARCHAR(150) NOT NULL,
    customer_phone_snapshot  VARCHAR(20)  NOT NULL,
    sitter_id                VARCHAR(36)  NOT NULL,
    sitter_name_snapshot     VARCHAR(150) NOT NULL,
    sitter_phone_snapshot    VARCHAR(20),
    service_start_at         TIMESTAMPTZ  NOT NULL,
    service_end_at           TIMESTAMPTZ  NOT NULL,
    pet_count                INT          NOT NULL,
    total_amount             BIGINT       NOT NULL,
    customer_note            TEXT,
    status                   VARCHAR(30)  NOT NULL DEFAULT 'PENDING_SITTER',
    sitter_response_deadline TIMESTAMPTZ  NOT NULL,
    accepted_at              TIMESTAMPTZ,
    payment_expires_at       TIMESTAMPTZ,
    confirmed_at             TIMESTAMPTZ,
    free_cancel_until        TIMESTAMPTZ,
    started_at               TIMESTAMPTZ,
    completed_at             TIMESTAMPTZ,
    rejected_at              TIMESTAMPTZ,
    expired_at               TIMESTAMPTZ,
    cancelled_at             TIMESTAMPTZ,
    cancelled_by             VARCHAR(20),
    cancel_reason            TEXT,
    is_late_cancellation     BOOLEAN      NOT NULL DEFAULT false,
    version                  BIGINT       NOT NULL DEFAULT 0,
    created_at               TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at               TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_bookings_time_range CHECK (service_end_at > service_start_at),
    CONSTRAINT chk_bookings_amounts    CHECK (pet_count > 0 AND total_amount > 0),
    CONSTRAINT chk_bookings_deadlines  CHECK (
        sitter_response_deadline <= service_start_at
        AND (payment_expires_at IS NULL OR payment_expires_at <= service_start_at)
        AND (free_cancel_until IS NULL OR free_cancel_until <= service_start_at)
    ),
    CONSTRAINT chk_bookings_status CHECK (
        status IN (
            'PENDING_SITTER', 'AWAITING_PAYMENT', 'CONFIRMED', 'IN_PROGRESS',
            'COMPLETED', 'REJECTED', 'EXPIRED', 'CANCELLED'
        )
    ),
    CONSTRAINT chk_bookings_cancelled_by CHECK (
        cancelled_by IS NULL OR cancelled_by IN ('CUSTOMER', 'SITTER', 'SYSTEM', 'ADMIN')
    ),
    CONSTRAINT chk_bookings_st_awaiting CHECK (
        status <> 'AWAITING_PAYMENT' OR (accepted_at IS NOT NULL AND payment_expires_at IS NOT NULL)
    ),
    CONSTRAINT chk_bookings_st_confirmed CHECK (
        status NOT IN ('CONFIRMED', 'IN_PROGRESS', 'COMPLETED')
        OR (confirmed_at IS NOT NULL AND free_cancel_until IS NOT NULL)
    ),
    CONSTRAINT chk_bookings_st_started CHECK (
        status NOT IN ('IN_PROGRESS', 'COMPLETED') OR started_at IS NOT NULL
    ),
    CONSTRAINT chk_bookings_st_completed CHECK (
        status <> 'COMPLETED' OR completed_at IS NOT NULL
    ),
    CONSTRAINT chk_bookings_st_rejected  CHECK (status <> 'REJECTED' OR rejected_at IS NOT NULL),
    CONSTRAINT chk_bookings_st_expired   CHECK (status <> 'EXPIRED'  OR expired_at  IS NOT NULL),
    CONSTRAINT chk_bookings_st_cancelled CHECK (
        status <> 'CANCELLED' OR (cancelled_at IS NOT NULL AND cancelled_by IS NOT NULL)
    )
);

CREATE INDEX idx_bookings_sitter_status   ON bookings (sitter_id, status);
CREATE INDEX idx_bookings_customer_recent ON bookings (customer_id, created_at DESC);
CREATE INDEX idx_bookings_job_sitter_deadline ON bookings (sitter_response_deadline)
    WHERE status = 'PENDING_SITTER';
CREATE INDEX idx_bookings_job_payment_expires ON bookings (payment_expires_at)
    WHERE status = 'AWAITING_PAYMENT';

-- 10. booking_details (Danh sách các dịch vụ khách chọn trong 1 đơn đặt lịch)
CREATE TABLE booking_details (
    id               VARCHAR(36)  PRIMARY KEY DEFAULT gen_random_uuid()::text,
    booking_id       VARCHAR(36)  NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    service_type     VARCHAR(30)  NOT NULL,
    service_location VARCHAR(20)  NOT NULL,
    service_address  VARCHAR(300) NOT NULL,
    service_district VARCHAR(100) NOT NULL,
    service_province VARCHAR(100) NOT NULL,
    address_note     VARCHAR(300),
    start_date       DATE         NOT NULL,
    end_date         DATE         NOT NULL,
    service_start_at TIMESTAMPTZ  NOT NULL,
    service_end_at   TIMESTAMPTZ  NOT NULL,
    units            INT          NOT NULL,
    subtotal_amount  BIGINT       NOT NULL,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_booking_details_service_type UNIQUE (booking_id, service_type),
    CONSTRAINT chk_booking_details_service_type CHECK (
        service_type IN ('BOARDING', 'WALKING', 'GROOMING', 'DROP_IN')
    ),
    CONSTRAINT chk_booking_details_location CHECK (
        (service_type IN ('BOARDING', 'GROOMING') AND service_location = 'SITTER_HOME')
        OR (service_type IN ('WALKING', 'DROP_IN') AND service_location = 'CUSTOMER_HOME')
    ),
    CONSTRAINT chk_booking_details_dates_units CHECK (
        (service_type = 'BOARDING' AND end_date > start_date AND units = end_date - start_date)
        OR (service_type <> 'BOARDING' AND end_date = start_date AND units = 1)
    ),
    CONSTRAINT chk_booking_details_time_range CHECK (service_end_at > service_start_at),
    CONSTRAINT chk_booking_details_amounts    CHECK (units > 0 AND subtotal_amount > 0)
);

CREATE INDEX idx_booking_details_booking ON booking_details (booking_id);

-- 11. booking_pets (Giá riêng theo từng thú cưng cho từng dịch vụ trong booking_details)
CREATE TABLE booking_pets (
    id                          VARCHAR(36)  PRIMARY KEY DEFAULT gen_random_uuid()::text,
    booking_id                  VARCHAR(36)  NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    booking_detail_id           VARCHAR(36)  NOT NULL REFERENCES booking_details(id) ON DELETE CASCADE,
    pet_id                      VARCHAR(36)  NOT NULL,
    animal_category_id          VARCHAR(36)  NOT NULL,
    species_snapshot            VARCHAR(50)  NOT NULL,
    pet_name_snapshot           VARCHAR(100) NOT NULL,
    breed_snapshot              VARCHAR(100),
    weight_kg_snapshot          NUMERIC(5,2),
    vaccination_status_snapshot VARCHAR(20)  NOT NULL,
    medical_notes_snapshot      TEXT,
    special_care_instruction    TEXT,
    sitter_service_id           VARCHAR(36)  NOT NULL,
    unit_price                  BIGINT       NOT NULL,
    units                       INT          NOT NULL,
    line_amount                 BIGINT       NOT NULL,
    CONSTRAINT uq_booking_pets_unique   UNIQUE (booking_detail_id, pet_id),
    CONSTRAINT chk_booking_pets_weight  CHECK (weight_kg_snapshot IS NULL OR weight_kg_snapshot > 0),
    CONSTRAINT chk_booking_pets_vaccine CHECK (
        vaccination_status_snapshot IN ('UNKNOWN', 'NOT_VACCINATED', 'PARTIAL', 'UP_TO_DATE')
    ),
    CONSTRAINT chk_booking_pets_amount  CHECK (
        unit_price > 0 AND units > 0 AND line_amount = unit_price * units
    )
);

CREATE INDEX idx_booking_pets_booking ON booking_pets (booking_id);
CREATE INDEX idx_booking_pets_detail  ON booking_pets (booking_detail_id);

-- 12. sitter_schedules (Tách gọn 2 cột boarding_capacity & visit_capacity trên cùng 1 dòng ngày)
CREATE TABLE sitter_schedules (
    id                VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid()::text,
    sitter_id         VARCHAR(36) NOT NULL,
    work_date         DATE        NOT NULL,
    boarding_capacity INT         NOT NULL DEFAULT 0,
    boarding_booked   INT         NOT NULL DEFAULT 0,
    visit_capacity    INT         NOT NULL DEFAULT 0,
    visit_booked      INT         NOT NULL DEFAULT 0,
    is_available      BOOLEAN     NOT NULL DEFAULT true,
    version           BIGINT      NOT NULL DEFAULT 0,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_sitter_schedules_day     UNIQUE (sitter_id, work_date),
    CONSTRAINT chk_sitter_schedules_cap    CHECK (
        boarding_capacity >= 0 AND visit_capacity >= 0 AND boarding_capacity + visit_capacity > 0
    ),
    CONSTRAINT chk_sitter_schedules_booked CHECK (
        boarding_booked BETWEEN 0 AND boarding_capacity
        AND visit_booked BETWEEN 0 AND visit_capacity
    )
);

-- 13. booking_slots (Giữ/trả chỗ theo từng booking_detail khi Sitter bấm Nhận -> AWAITING_PAYMENT)
CREATE TABLE booking_slots (
    booking_id        VARCHAR(36) NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    booking_detail_id VARCHAR(36) NOT NULL REFERENCES booking_details(id) ON DELETE CASCADE,
    schedule_id       VARCHAR(36) NOT NULL REFERENCES sitter_schedules(id),
    work_date         DATE        NOT NULL,
    slot_type         VARCHAR(10) NOT NULL,
    quantity          INT         NOT NULL,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (booking_detail_id, schedule_id),
    CONSTRAINT chk_booking_slots_type     CHECK (slot_type IN ('BOARDING', 'VISIT')),
    CONSTRAINT chk_booking_slots_quantity CHECK (quantity > 0)
);

CREATE INDEX idx_booking_slots_booking  ON booking_slots (booking_id);
CREATE INDEX idx_booking_slots_schedule ON booking_slots (schedule_id);

-- 14. job_care_logs (Nhật ký chăm sóc kèm ảnh JSONB)
CREATE TABLE job_care_logs (
    id            VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid()::text,
    booking_id    VARCHAR(36) NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    sitter_id     VARCHAR(36) NOT NULL,
    pet_id        VARCHAR(36),
    activity_type VARCHAR(30) NOT NULL,
    description   TEXT        NOT NULL,
    media_urls    JSONB,
    logged_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_care_logs_activity CHECK (
        activity_type IN (
            'CHECK_IN', 'FEED', 'WALK', 'PLAY', 'MEDICATION',
            'HEALTH_NOTE', 'INCIDENT', 'CHECK_OUT'
        )
    )
);

CREATE INDEX idx_job_care_logs_booking_time ON job_care_logs (booking_id, logged_at);

-- 15. reviews (Mỗi đơn COMPLETED đánh giá tối đa 1 lần; Admin có thể ẩn đánh giá vi phạm)
CREATE TABLE reviews (
    id                     VARCHAR(36)  PRIMARY KEY DEFAULT gen_random_uuid()::text,
    booking_id             VARCHAR(36)  NOT NULL UNIQUE REFERENCES bookings(id),
    reviewer_id            VARCHAR(36)  NOT NULL,
    reviewer_name_snapshot VARCHAR(150) NOT NULL,
    sitter_id              VARCHAR(36)  NOT NULL,
    rating                 INT          NOT NULL,
    comment                TEXT,
    sitter_reply           TEXT,
    sitter_replied_at      TIMESTAMPTZ,
    is_hidden              BOOLEAN      NOT NULL DEFAULT false,
    hidden_reason          TEXT,
    hidden_by_admin_id     VARCHAR(36),
    created_at             TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at             TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT chk_reviews_reply  CHECK (sitter_reply IS NULL OR sitter_replied_at IS NOT NULL),
    CONSTRAINT chk_reviews_hidden CHECK (
        is_hidden = false OR (hidden_reason IS NOT NULL AND hidden_by_admin_id IS NOT NULL)
    )
);

CREATE INDEX idx_reviews_sitter_recent
    ON reviews (sitter_id, created_at DESC) WHERE is_hidden = false;
