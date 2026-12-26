-- COD MOD by EnCiK
-- Migracja 001: trwałe dane profilu, portfela i statystyk.
-- Wymaga MySQL 8.0+ lub MariaDB 10.5+ oraz InnoDB.
-- Model EXP i przydział statystyk celowo nie są tu definiowane.

CREATE TABLE IF NOT EXISTS cod_schema_migrations (
    migration_id VARCHAR(64) NOT NULL,
    applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (migration_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_players (
    player_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    steamid VARCHAR(35) NOT NULL,
    nickname VARCHAR(32) NOT NULL DEFAULT '',
    first_seen DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_seen DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    playtime_seconds BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (player_id),
    UNIQUE KEY uq_cod_players_steamid (steamid),
    KEY idx_cod_players_last_seen (last_seen)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_player_wallets (
    player_id BIGINT UNSIGNED NOT NULL,
    aura BIGINT UNSIGNED NOT NULL DEFAULT 0,
    premium_currency BIGINT UNSIGNED NOT NULL DEFAULT 0,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (player_id),
    CONSTRAINT fk_cod_wallet_player
        FOREIGN KEY (player_id) REFERENCES cod_players(player_id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_player_stats (
    player_id BIGINT UNSIGNED NOT NULL,
    kills BIGINT UNSIGNED NOT NULL DEFAULT 0,
    deaths BIGINT UNSIGNED NOT NULL DEFAULT 0,
    headshots BIGINT UNSIGNED NOT NULL DEFAULT 0,
    boss_kills BIGINT UNSIGNED NOT NULL DEFAULT 0,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (player_id),
    CONSTRAINT fk_cod_stats_player
        FOREIGN KEY (player_id) REFERENCES cod_players(player_id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO cod_schema_migrations (migration_id)
VALUES ('001_initial_player_data');
