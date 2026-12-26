-- COD MOD by EnCiK
-- Migracja 003: profile klas, ekwipunek perkow, aktywne sloty i rynek.
-- Wymaga 001 i 002. InnoDB + utf8mb4.
-- Definicje klas/perkow pochodza z configs/classes.json i configs/perks.json.
-- Ta migracja tworzy struktury danych; nie wdraza jeszcze pluginu AMXX obslugujacego UI i logike gry.

CREATE TABLE IF NOT EXISTS cod_player_loadouts (
    player_id BIGINT UNSIGNED NOT NULL,
    active_class_id VARCHAR(40) NOT NULL DEFAULT 'rizzler',
    pending_class_id VARCHAR(40) NULL,
    active_perk_1 VARCHAR(48) NULL,
    active_perk_2 VARCHAR(48) NULL,
    active_perk_3 VARCHAR(48) NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (player_id),
    CONSTRAINT fk_cod_loadout_player FOREIGN KEY (player_id)
        REFERENCES cod_players(player_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_player_perks (
    inventory_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    player_id BIGINT UNSIGNED NOT NULL,
    perk_id VARCHAR(48) NOT NULL,
    acquired_from VARCHAR(24) NOT NULL,
    acquired_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    locked_by_listing BIGINT UNSIGNED NULL,
    PRIMARY KEY (inventory_id),
    UNIQUE KEY uq_cod_player_perk (player_id, perk_id),
    KEY idx_cod_perks_player (player_id),
    KEY idx_cod_perks_listing (locked_by_listing),
    CONSTRAINT fk_cod_perk_player FOREIGN KEY (player_id)
        REFERENCES cod_players(player_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_perk_trade_log (
    trade_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    operation_id VARCHAR(64) NOT NULL,
    from_player_id BIGINT UNSIGNED NOT NULL,
    to_player_id BIGINT UNSIGNED NOT NULL,
    perk_id VARCHAR(48) NOT NULL,
    trade_type ENUM('direct','market') NOT NULL,
    aura_price BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (trade_id),
    UNIQUE KEY uq_cod_perk_trade_operation (operation_id),
    KEY idx_cod_perk_trade_from (from_player_id, created_at),
    KEY idx_cod_perk_trade_to (to_player_id, created_at),
    CONSTRAINT fk_cod_perk_trade_from FOREIGN KEY (from_player_id)
        REFERENCES cod_players(player_id) ON DELETE RESTRICT,
    CONSTRAINT fk_cod_perk_trade_to FOREIGN KEY (to_player_id)
        REFERENCES cod_players(player_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_perk_market (
    listing_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    seller_player_id BIGINT UNSIGNED NOT NULL,
    inventory_id BIGINT UNSIGNED NOT NULL,
    perk_id VARCHAR(48) NOT NULL,
    price_aura BIGINT UNSIGNED NOT NULL,
    status ENUM('active','sold','cancelled') NOT NULL DEFAULT 'active',
    buyer_player_id BIGINT UNSIGNED NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMP NULL,
    PRIMARY KEY (listing_id),
    UNIQUE KEY uq_cod_market_inventory (inventory_id),
    KEY idx_cod_market_search (status, perk_id, price_aura, created_at),
    KEY idx_cod_market_seller (seller_player_id, status),
    CONSTRAINT fk_cod_market_seller FOREIGN KEY (seller_player_id)
        REFERENCES cod_players(player_id) ON DELETE RESTRICT,
    CONSTRAINT fk_cod_market_buyer FOREIGN KEY (buyer_player_id)
        REFERENCES cod_players(player_id) ON DELETE RESTRICT,
    CONSTRAINT fk_cod_market_inventory FOREIGN KEY (inventory_id)
        REFERENCES cod_player_perks(inventory_id) ON DELETE RESTRICT,
    CONSTRAINT chk_cod_market_price CHECK (price_aura > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO cod_schema_migrations (migration_id)
VALUES ('003_classes_perks_inventory');
