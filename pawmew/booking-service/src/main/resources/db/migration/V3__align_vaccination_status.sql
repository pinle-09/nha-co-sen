-- Đồng bộ với identity-pet-service: UNKNOWN | PARTIAL | UP_TO_DATE
UPDATE booking_pets SET vaccination_status_snapshot = 'UNKNOWN'
    WHERE vaccination_status_snapshot = 'NOT_VACCINATED';

ALTER TABLE booking_pets DROP CONSTRAINT chk_booking_pets_vaccine;
ALTER TABLE booking_pets ADD CONSTRAINT chk_booking_pets_vaccine CHECK (
    vaccination_status_snapshot IN ('UNKNOWN', 'PARTIAL', 'UP_TO_DATE')
);
