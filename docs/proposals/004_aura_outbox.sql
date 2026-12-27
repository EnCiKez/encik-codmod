-- PROPOZYCJA migracji 004 (NIE URUCHOMIONA, NIE W data/migrations).
-- Produkcyjny schemat bez zmian do czasu zgody właściciela.
-- Zakres: trwały identyfikator instancji i outbox zdarzeń AURA. Nie zmienia zasad nagród.

CREATE TABLE IF NOT EXISTS cod_server_instances (
    instance_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    started_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (instance_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_aura_outbox (
    outbox_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    death_key VARCHAR(64) NOT NULL,
    steamid VARCHAR(35) NOT NULL,
    amount INT NOT NULL,
    reason VARCHAR(64) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    applied_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (outbox_id),
    UNIQUE KEY uq_cod_aura_outbox_death (death_key),
    KEY idx_cod_aura_outbox_pending (steamid, applied_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Wiersze jednego SteamID są przetwarzane sekwencyjnie w transakcji z blokadą:
--   SELECT outbox_id, death_key, amount, reason FROM cod_aura_outbox
--   WHERE steamid = ? AND applied_at IS NULL ORDER BY outbox_id FOR UPDATE;
-- Dla każdego wiersza: CALL cod_apply_aura_transaction(CONCAT('kill:', death_key, ':', player_id), player_id, amount, reason);
-- Wynik 'OK' lub 'DUPLICATE' -> UPDATE cod_aura_outbox SET applied_at = UTC_TIMESTAMP() WHERE outbox_id = ?.
