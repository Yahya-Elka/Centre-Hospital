USE centre_hospitalier;
-- MODULE 5 : GESTION DES URGENCES & TRIAGE
DROP FUNCTION IF EXISTS PrioriteUrgence;

DELIMITER //

CREATE FUNCTION PrioriteUrgence(v_id INT)
RETURNS VARCHAR(50)
READS SQL DATA
BEGIN
    DECLARE v_gravite VARCHAR(20) DEFAULT NULL;

    SELECT gravite INTO v_gravite
    FROM Urgences
    WHERE id = v_id
    LIMIT 1;

    IF v_gravite = 'Critique' THEN
        RETURN 'Immédiat (0 - 15 min)';
    ELSEIF v_gravite = 'Urgent' THEN
        RETURN '30 min';
    ELSEIF v_gravite = 'Modéré' THEN
        RETURN '1H';
    ELSEIF v_gravite = 'Mineur' THEN
        RETURN '3H - 5H';
    ELSE
        RETURN 'Urgence introuvable';
    END IF;
END //

DELIMITER ;


-- ====== 2. [VUE] v_urgences_24h =====
DROP VIEW IF EXISTS v_urgences_24h;

CREATE VIEW v_urgences_24h AS
SELECT
    u.id AS id_urgence,
    p.id AS id_patient,
    p.nom,
    p.prenom,
    p.telephone,
    u.gravite,
    u.date_arrivee,
    PrioriteUrgence(u.id) AS delai_max
FROM Urgences u
INNER JOIN Patients p ON u.id_patient = p.id
WHERE u.date_arrivee >= NOW() - INTERVAL 24 HOUR;


-- ====== 3. [PROCÉDURE] sp_admission_urgence =====
DROP PROCEDURE IF EXISTS sp_admission_urgence;

DELIMITER //

CREATE PROCEDURE sp_admission_urgence(
    IN p_email_patient VARCHAR(100),
    IN p_gravite VARCHAR(20)
)
BEGIN
    DECLARE v_patient_id INT DEFAULT NULL;
    DECLARE v_nouvelle_urgence_id INT;

    SET v_patient_id = rechercher_patient(p_email_patient);

    IF v_patient_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce patient n''existe pas.';
    END IF;

    IF p_gravite NOT IN ('Critique', 'Urgent', 'Modéré', 'Mineur') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : gravité invalide (autorisé : Critique, Urgent, Modéré, Mineur).';
    END IF;

    INSERT INTO Urgences (id_patient, date_arrivee, gravite)
    VALUES (v_patient_id, NOW(), p_gravite);

    SET v_nouvelle_urgence_id = LAST_INSERT_ID();
    SELECT
        v_nouvelle_urgence_id AS id_urgence,
        'Urgence enregistrée avec succès.' AS Statut,
        p_gravite AS Gravite,
        PrioriteUrgence(v_nouvelle_urgence_id) AS Delai_Max;
END //

DELIMITER ;


-- ====== 4. [PROCÉDURE] sp_file_attente_urgences =====
DROP PROCEDURE IF EXISTS sp_file_attente_urgences;

DELIMITER //

CREATE PROCEDURE sp_file_attente_urgences()
BEGIN
    SELECT *
    FROM v_urgences_24h
    ORDER BY
        CASE gravite
            WHEN 'Critique' THEN 1
            WHEN 'Urgent'   THEN 2
            WHEN 'Modéré'   THEN 3
            WHEN 'Mineur'   THEN 4
            ELSE 5
        END,
        date_arrivee ASC;
END //

DELIMITER ;


-- ====== 5. [PROCÉDURE ] sp_annuler_urgence =====
DROP PROCEDURE IF EXISTS sp_annuler_urgence;

DELIMITER //

CREATE PROCEDURE sp_annuler_urgence(
    IN p_id_urgence INT
)
BEGIN
    DECLARE v_urgence_id INT DEFAULT NULL;

    SELECT id INTO v_urgence_id
    FROM Urgences
    WHERE id = p_id_urgence
    LIMIT 1;

    IF v_urgence_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : cette admission d''urgence n''existe pas.';
    END IF;

    DELETE FROM Urgences
    WHERE id = p_id_urgence;

    SELECT 'Admission d''urgence annulée avec succès.' AS Message, p_id_urgence AS id_supprime;
END //

DELIMITER ;


-- ====== 6. [PROCÉDURE ] sp_rapport_urgences_24h =====
DROP PROCEDURE IF EXISTS sp_rapport_urgences_24h;

DELIMITER //

CREATE PROCEDURE sp_rapport_urgences_24h()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_gravite VARCHAR(20);
    DECLARE v_total INT;
    DECLARE v_priorite VARCHAR(50);

    DECLARE cur_urgences CURSOR FOR
        SELECT gravite, COUNT(*) AS nb_cas
        FROM Urgences
        WHERE date_arrivee >= NOW() - INTERVAL 24 HOUR
        GROUP BY gravite;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_rapport_urgences;
    CREATE TEMPORARY TABLE tmp_rapport_urgences (
        gravite VARCHAR(20),
        nb_patients INT,
        niveau_priorite VARCHAR(50)
    );

    OPEN cur_urgences;

    read_loop: LOOP
        FETCH cur_urgences INTO v_gravite, v_total;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET v_priorite = CASE v_gravite
            WHEN 'Critique' THEN 'Priorité 1 - Immédiat'
            WHEN 'Urgent'   THEN 'Priorité 2 - 30 min'
            WHEN 'Modéré'   THEN 'Priorité 3 - 1H'
            WHEN 'Mineur'   THEN 'Priorité 4 - 3H à 5H'
            ELSE 'Inconnu'
        END;

        INSERT INTO tmp_rapport_urgences (gravite, nb_patients, niveau_priorite)
        VALUES (v_gravite, v_total, v_priorite);
    END LOOP;

    CLOSE cur_urgences;

    SELECT *
    FROM tmp_rapport_urgences
    ORDER BY
        CASE gravite
            WHEN 'Critique' THEN 1
            WHEN 'Urgent'   THEN 2
            WHEN 'Modéré'   THEN 3
            WHEN 'Mineur'   THEN 4
            ELSE 5
        END;

    DROP TEMPORARY TABLE IF EXISTS tmp_rapport_urgences;
END //

DELIMITER ;
--  ===== SELECT * FROM v_urgences_24h WHERE gravite = 'Critique';