-- COD MOD by EnCiK
-- Migracja 002: dziennik transakcji AURA i atomowa, idempotentna operacja portfela.
-- Wymaga migracji 001_initial_schema.sql oraz InnoDB.
-- Kwota pojedynczej operacji jest signed BIGINT; saldo pozostaje BIGINT UNSIGNED.

CREATE TABLE IF NOT EXISTS cod_aura_transactions (
    transaction_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    operation_id VARCHAR(64) NOT NULL,
    player_id BIGINT UNSIGNED NOT NULL,
    amount BIGINT NOT NULL,
    balance_after BIGINT UNSIGNED NOT NULL,
    reason VARCHAR(64) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (transaction_id),
    UNIQUE KEY uq_cod_aura_operation_id (operation_id),
    KEY idx_cod_aura_player_created (player_id, created_at),
    CONSTRAINT fk_cod_aura_transaction_player
        FOREIGN KEY (player_id) REFERENCES cod_players(player_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP PROCEDURE IF EXISTS cod_apply_aura_transaction;

DELIMITER //
CREATE PROCEDURE cod_apply_aura_transaction(
    IN p_operation_id VARCHAR(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
    IN p_player_id BIGINT UNSIGNED,
    IN p_delta BIGINT,
    IN p_reason VARCHAR(64)
)
proc: BEGIN
    DECLARE v_balance BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_new_balance DECIMAL(20,0) DEFAULT 0;

    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SELECT 'DUPLICATE' AS status, balance_after AS balance
        FROM cod_aura_transactions
        WHERE operation_id = p_operation_id COLLATE utf8mb4_unicode_ci;
    END;

    DECLARE EXIT HANDLER FOR NOT FOUND
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'WALLET_NOT_FOUND';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_operation_id IS NULL OR CHAR_LENGTH(p_operation_id) = 0 OR CHAR_LENGTH(p_operation_id) > 64 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_OPERATION_ID';
    END IF;

    IF p_delta = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ZERO_AURA_DELTA';
    END IF;

    START TRANSACTION;

    -- Rezerwacja unikalnego identyfikatora operacji. Duplikat oznacza retry,
    -- a handler zwraca wynik poprzedniej, zatwierdzonej operacji.
    INSERT INTO cod_aura_transactions (operation_id, player_id, amount, balance_after, reason)
    VALUES (p_operation_id, p_player_id, p_delta, 0, p_reason);

    SELECT aura INTO v_balance
    FROM cod_player_wallets
    WHERE player_id = p_player_id
    FOR UPDATE;

    SET v_new_balance = CAST(v_balance AS DECIMAL(20,0)) + CAST(p_delta AS DECIMAL(20,0));

    IF v_new_balance < 0 OR v_new_balance > 18446744073709551615 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AURA_BALANCE_OUT_OF_RANGE';
    END IF;

    UPDATE cod_player_wallets
    SET aura = CAST(v_new_balance AS UNSIGNED)
    WHERE player_id = p_player_id;

    UPDATE cod_aura_transactions
    SET balance_after = CAST(v_new_balance AS UNSIGNED)
    WHERE operation_id = p_operation_id COLLATE utf8mb4_unicode_ci;

    COMMIT;

    SELECT 'APPLIED' AS status, CAST(v_new_balance AS UNSIGNED) AS balance;
END//
DELIMITER ;

INSERT IGNORE INTO cod_schema_migrations (migration_id)
VALUES ('002_aura_transactions');
