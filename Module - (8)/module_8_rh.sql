USE centre_hospitalier;

-- Module 8 : Ressources Humaines & Planning du Personnel

-- 1. sp_affecter_planning
DROP PROCEDURE IF EXISTS sp_affecter_planning;
DELIMITER //
CREATE PROCEDURE sp_affecter_planning(
    IN p_email_personnel VARCHAR(100),
    IN p_date_jour DATE,
    IN p_shift VARCHAR(30)
)
BEGIN
    DECLARE v_id_personnel INT DEFAULT NULL;
    DECLARE v_actif BOOLEAN DEFAULT FALSE;
    DECLARE v_verifier INT DEFAULT 0;

    SET v_id_personnel = rechercher_personnel(p_email_personnel);

    IF v_id_personnel IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : cet employe n''existe pas.';
    END IF;

    SELECT actif INTO v_actif
    FROM Personnel
    WHERE id = v_id_personnel
    LIMIT 1;

    IF v_actif = FALSE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : employe inactif.';
    END IF;

    IF p_shift NOT IN ('Matin', 'Après-midi', 'Nuit') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : shift invalide (Matin, Apres-midi, Nuit).';
    END IF;

    SELECT COUNT(*) INTO v_verifier
    FROM planning_personnel
    WHERE id_personnel = v_id_personnel
      AND date_jour = p_date_jour
      AND shift = p_shift;

    IF v_verifier > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : employe deja affecte a ce shift.';
    END IF;

    INSERT INTO planning_personnel (id_personnel, date_jour, shift, present)
    VALUES (v_id_personnel, p_date_jour, p_shift, FALSE);

    SELECT
        LAST_INSERT_ID() AS id_planning,
        'Employe affecte avec succes.' AS Message,
        p_date_jour AS date_planning,
        p_shift AS shift;
END //
DELIMITER ;


-- 2. sp_pointer_presence
DROP PROCEDURE IF EXISTS sp_pointer_presence;
DELIMITER //
CREATE PROCEDURE sp_pointer_presence(
    IN p_id_planning INT,
    IN p_present BOOLEAN
)
BEGIN
    DECLARE v_existe INT DEFAULT NULL;

    IF p_id_planning IS NULL OR p_present IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : le planning et la presence sont obligatoires.';
    END IF;

    SELECT id INTO v_existe
    FROM planning_personnel
    WHERE id = p_id_planning
    LIMIT 1;

    IF v_existe IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : cette ligne de planning n''existe pas.';
    END IF;

    UPDATE planning_personnel
    SET present = p_present
    WHERE id = p_id_planning;

    SELECT
        p_id_planning AS id_planning,
        'Presence mise a jour avec succes.' AS Message,
        p_present AS present;
END //
DELIMITER ;


-- 3. sp_bilan_absences_service
DROP PROCEDURE IF EXISTS sp_bilan_absences_service;
DELIMITER //
CREATE PROCEDURE sp_bilan_absences_service(
    IN p_service VARCHAR(100),
    IN p_mois INT,
    IN p_annee INT
)
BEGIN
    IF p_service IS NULL OR TRIM(p_service) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : le service est obligatoire.';
    END IF;

    IF p_mois NOT BETWEEN 1 AND 12 OR p_annee < 2000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : mois ou annee invalide.';
    END IF;

    SELECT
        p.id AS id_personnel,
        p.nom,
        p.poste,
        COUNT(*) AS total_shifts,
        SUM(CASE WHEN pl.present = 1 THEN 1 ELSE 0 END) AS nb_presences,
        SUM(CASE WHEN pl.present = 0 THEN 1 ELSE 0 END) AS nb_absences,
        ROUND(SUM(CASE WHEN pl.present = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS taux_absenteisme
    FROM Personnel p
    INNER JOIN planning_personnel pl ON p.id = pl.id_personnel
    WHERE p.service = p_service
      AND MONTH(pl.date_jour) = p_mois
      AND YEAR(pl.date_jour) = p_annee
    GROUP BY p.id, p.nom, p.poste
    ORDER BY taux_absenteisme DESC;
END //
DELIMITER ;


-- 4. [BOUCLE WHILE] sp_generer_planning_semaine
DROP PROCEDURE IF EXISTS sp_generer_planning_semaine;
DELIMITER //
CREATE PROCEDURE sp_generer_planning_semaine(
    IN p_email_personnel VARCHAR(100),
    IN p_date_debut DATE,
    IN p_nb_jours INT,
    IN p_shift VARCHAR(30)
)
BEGIN
    DECLARE v_i INT DEFAULT 0;
    DECLARE v_date_courante DATE;

    IF p_nb_jours IS NULL OR p_nb_jours <= 0 OR p_nb_jours > 31 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : nombre de jours invalide (entre 1 et 31).';
    END IF;

    WHILE v_i < p_nb_jours DO
        SET v_date_courante = DATE_ADD(p_date_debut, INTERVAL v_i DAY);
        CALL sp_affecter_planning(p_email_personnel, v_date_courante, p_shift);
        SET v_i = v_i + 1;
    END WHILE;
END //
DELIMITER ;


-- 5.sp_annuler_planning
DROP PROCEDURE IF EXISTS sp_annuler_planning;
DELIMITER //
CREATE PROCEDURE sp_annuler_planning(
    IN p_id_planning INT
)
BEGIN
    DECLARE v_existe INT DEFAULT NULL;

    SELECT id INTO v_existe
    FROM planning_personnel
    WHERE id = p_id_planning
    LIMIT 1;

    IF v_existe IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : cette ligne de planning n''existe pas.';
    END IF;

    DELETE FROM planning_personnel
    WHERE id = p_id_planning;

    SELECT 'Planning annule avec succes.' AS Message, p_id_planning AS id_supprime;
END //
DELIMITER ;


-- 6. [VUE ] v_planning_jour
DROP VIEW IF EXISTS v_planning_jour;

CREATE VIEW v_planning_jour AS
SELECT
    pl.id AS id_planning,
    p.nom,
    p.poste,
    p.service,
    p.email,
    pl.date_jour,
    pl.shift,
    pl.present
FROM planning_personnel pl
INNER JOIN Personnel p ON pl.id_personnel = p.id
WHERE pl.date_jour = CURDATE()
  AND p.actif = TRUE;
