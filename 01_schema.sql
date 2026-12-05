USE waddy_le3b;
CREATE TABLE users (
                       user_id INT AUTO_INCREMENT PRIMARY KEY,
                       name VARCHAR(100) NOT NULL,
                       date_of_birth DATE NOT NULL,
                       role ENUM('player', 'referee', 'admin') NOT NULL DEFAULT 'player',
                       phone VARCHAR(20) NOT NULL UNIQUE,
                       tier ENUM('Bronze', 'Silver', 'Gold', 'Platinum', 'Diamond') NOT NULL DEFAULT 'Bronze',
                       level ENUM('mobtade2', 'raye2', 'mo7trf') NOT NULL DEFAULT 'mobtade2'
);

CREATE TABLE user_social_media_links (
                                         user_id INT NOT NULL,
                                         platform ENUM('instagram', 'tiktok', 'youtube', 'facebook', 'x') NOT NULL,
                                         link_url VARCHAR(255) NOT NULL,
                                         PRIMARY KEY (user_id, platform),
                                         CONSTRAINT fk_social_user
                                             FOREIGN KEY (user_id) REFERENCES users(user_id)
                                                 ON DELETE CASCADE
);

CREATE TABLE referees (
                          referee_id INT PRIMARY KEY,
                          fee_per_match DECIMAL(10, 2) NOT NULL CHECK (fee_per_match >= 0),
                          CONSTRAINT fk_referee_user
                              FOREIGN KEY (referee_id) REFERENCES users(user_id)
                                  ON DELETE CASCADE
);
CREATE TABLE governorates (
                              governorate_id INT AUTO_INCREMENT PRIMARY KEY,
                              name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE stadiums (
                          stadium_id INT AUTO_INCREMENT PRIMARY KEY,
                          name VARCHAR(150) NOT NULL,
                          governorate_id INT NOT NULL,
                          location_url VARCHAR(500) NOT NULL,
                          CONSTRAINT fk_stadium_gov
                              FOREIGN KEY (governorate_id) REFERENCES governorates(governorate_id)
                                  ON DELETE RESTRICT
);
CREATE TABLE match_type_price (
                                  match_type ENUM('regular', 'recorded') PRIMARY KEY,
                                  current_price DECIMAL(10, 2) NOT NULL CHECK (current_price > 0)
);
CREATE TABLE matches (
                         match_id INT AUTO_INCREMENT PRIMARY KEY,
                         start_time DATETIME NOT NULL,
                         end_time DATETIME NOT NULL,
                         match_type ENUM('regular', 'recorded') NOT NULL,
                         referee_id INT NOT NULL,
                         stadium_id INT NOT NULL,
                         description TEXT,
                         spots_available INT NOT NULL CHECK (spots_available >= 0),
                         team_size ENUM('5v5', '6v6', '7v7', '8v8', '9v9', '11v11') NOT NULL,
                         status ENUM('scheduled', 'completed', 'cancelled') NOT NULL DEFAULT 'scheduled',
                         rental_cost DECIMAL(10, 2) NOT NULL CHECK (rental_cost >= 0),
                         CONSTRAINT chk_match_times CHECK (end_time > start_time),
                         UNIQUE KEY uq_match_id_type (match_id, match_type),
                         INDEX idx_referee_schedule (referee_id, start_time, end_time),
                         INDEX idx_matches_search(status, start_time, match_type, team_size, spots_available),
                         INDEX idx_matches_stadium_date(stadium_id, status, start_time),
                         CONSTRAINT fk_match_type
                             FOREIGN KEY (match_type) REFERENCES match_type_price(match_type),
                         CONSTRAINT fk_match_referee
                             FOREIGN KEY (referee_id) REFERENCES referees(referee_id),
                         CONSTRAINT fk_match_stadium
                             FOREIGN KEY (stadium_id) REFERENCES stadiums(stadium_id)
);

CREATE TABLE match_recordings (
                                  match_id INT PRIMARY KEY,
                                  match_type ENUM('regular', 'recorded') NOT NULL DEFAULT 'recorded',
                                  url_youtube VARCHAR(500) NOT NULL,
                                  CONSTRAINT chk_only_recorded CHECK (match_type = 'recorded'),
                                  CONSTRAINT fk_recording_match
                                      FOREIGN KEY (match_id, match_type) REFERENCES matches(match_id, match_type)
                                          ON DELETE CASCADE
);

CREATE TABLE booking_match (
                               match_id INT NOT NULL,
                               user_id INT NOT NULL,
                               booked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                               amount_paid DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (amount_paid >= 0),
                               payment_status ENUM('pending', 'paid', 'refunded', 'pack_credit') NOT NULL DEFAULT 'paid',
                               PRIMARY KEY (user_id, match_id),
                               INDEX idx_booking_user_date(user_id, booked_at),
                               CONSTRAINT fk_booking_match
                                   FOREIGN KEY (match_id) REFERENCES matches(match_id)
                                       ON DELETE CASCADE,
                               CONSTRAINT fk_booking_user
                                   FOREIGN KEY (user_id) REFERENCES users(user_id)
                                       ON DELETE CASCADE
);

CREATE TABLE user_match_stats (
                                  user_id INT NOT NULL,
                                  match_id INT NOT NULL,
                                  goals INT NOT NULL DEFAULT 0 CHECK (goals >= 0),
                                  assists INT NOT NULL DEFAULT 0 CHECK (assists >= 0),
                                  PRIMARY KEY (user_id, match_id),
                                  CONSTRAINT fk_stats_user
                                      FOREIGN KEY (user_id) REFERENCES users(user_id)
                                          ON DELETE CASCADE,
                                  CONSTRAINT fk_stats_match
                                      FOREIGN KEY (match_id) REFERENCES matches(match_id)
                                          ON DELETE CASCADE
);

CREATE TABLE packs (
                       pack_id INT AUTO_INCREMENT PRIMARY KEY,
                       name VARCHAR(100) NOT NULL,
                       match_type ENUM('regular', 'recorded') NOT NULL,
                       duration INT NOT NULL CHECK (duration > 0), -- duration in days
                       base_price DECIMAL(10, 2) NOT NULL CHECK (base_price > 0),
                       number_of_matches INT NOT NULL CHECK (number_of_matches > 0),
                       CONSTRAINT fk_pack_match_type
                           FOREIGN KEY (match_type) REFERENCES match_type_price(match_type)
);
CREATE TABLE offers (
                        offer_id INT AUTO_INCREMENT PRIMARY KEY,
                        name VARCHAR(100) NOT NULL,
                        discount_percent DECIMAL(5, 2) NOT NULL DEFAULT 0.00 CHECK (discount_percent >= 0 AND discount_percent <= 100),
                        bonus_matches INT NOT NULL DEFAULT 0 CHECK (bonus_matches >= 0),
                        start_at DATETIME NOT NULL,
                        end_at DATETIME NOT NULL,
                        CONSTRAINT chk_offer_dates CHECK (end_at > start_at)
);
CREATE TABLE user_packs (
                            user_pack_id INT AUTO_INCREMENT PRIMARY KEY,
                            user_id INT NOT NULL,
                            pack_id INT NOT NULL,
                            offer_id INT NULL,
                            purchase_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                            expire_date DATETIME NOT NULL,
                            remaining_matches INT NOT NULL CHECK (remaining_matches >= 0),
                            INDEX idx_user_packs_active(user_id, expire_date, remaining_matches),
                            CONSTRAINT chk_pack_expiry CHECK (expire_date > purchase_date),
                            CONSTRAINT fk_user_pack_user
                                FOREIGN KEY (user_id) REFERENCES users(user_id)
                                    ON DELETE CASCADE,
                            CONSTRAINT fk_user_pack_pack
                                FOREIGN KEY (pack_id) REFERENCES packs(pack_id),
                            CONSTRAINT fk_user_pack_offer
                                FOREIGN KEY (offer_id) REFERENCES offers(offer_id)
                                    ON DELETE SET NULL
);

CREATE TABLE payments (
                          payment_id INT AUTO_INCREMENT PRIMARY KEY,
                          user_id INT NOT NULL,
                          match_id INT NULL,
                          user_pack_id INT NULL,
                          payment_method ENUM('card', 'vodafone_cash', 'instapay') NOT NULL,
                          price_paid DECIMAL(10, 2) NOT NULL CHECK (price_paid > 0),
                          transaction_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                          status ENUM('pending', 'completed', 'refunded') NOT NULL DEFAULT 'completed',
                          INDEX idx_payments_revenue(status, transaction_time),
                          CONSTRAINT chk_payment_target CHECK ((match_id IS NOT NULL) <> (user_pack_id IS NOT NULL)),
                          CONSTRAINT fk_payment_user
                              FOREIGN KEY (user_id) REFERENCES users(user_id),
                          CONSTRAINT fk_payment_booking
                              FOREIGN KEY (user_id, match_id) REFERENCES booking_match(user_id, match_id),
                          CONSTRAINT fk_payment_user_pack
                              FOREIGN KEY (user_pack_id) REFERENCES user_packs(user_pack_id)
);

-- Trigger: Auto-update User Tier and Level when match stats are logged
DELIMITER //
CREATE TRIGGER trg_update_user_tier_level
    AFTER INSERT ON user_match_stats
    FOR EACH ROW
BEGIN
    DECLARE v_games INT;
    DECLARE v_ga INT;
    DECLARE v_ratio DECIMAL(5,2);
    DECLARE v_tier ENUM('Bronze', 'Silver', 'Gold', 'Platinum', 'Diamond');
    DECLARE v_level ENUM('mobtade2', 'raye2', 'mo7trf');

    SELECT COUNT(*), COALESCE(SUM(goals), 0) + COALESCE(SUM(assists), 0)
    INTO v_games, v_ga
    FROM user_match_stats
    WHERE user_id = NEW.user_id;

    SET v_tier = CASE
                     WHEN v_games >= 100 THEN 'Diamond'
                     WHEN v_games >= 50  THEN 'Platinum'
                     WHEN v_games >= 20  THEN 'Gold'
                     WHEN v_games >= 5   THEN 'Silver'
                     ELSE 'Bronze'
        END;

    SET v_ratio = IF(v_games > 0, v_ga / v_games, 0);
    SET v_level = CASE
                      WHEN v_ratio >= 7.0 THEN 'mo7trf'
                      WHEN v_ratio >= 4.0 THEN 'raye2'
                      ELSE 'mobtade2'
        END;

    UPDATE users
    SET tier = v_tier, level = v_level
    WHERE user_id = NEW.user_id;
END//
DELIMITER ;