ALTER TABLE reviews
    ADD COLUMN user_updated_at   TIMESTAMPTZ,
    ADD COLUMN sitter_updated_at TIMESTAMPTZ;
