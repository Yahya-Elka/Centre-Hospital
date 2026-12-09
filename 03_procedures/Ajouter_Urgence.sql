-- ====== Module 5 : Admission Urgence =====
DROP PROCEDURE IF EXISTS EnregistrerUrgence;
DROP PROCEDURE IF EXISTS sp_admission_urgence;

DELIMITER //

CREATE PROCEDURE sp_admission_urgence(
    IN p_email_patient VARCHAR(100),
    IN p_gravite VARCHAR(20)
)
BEGIN
    DECLARE v_patient_id INT DEFAULT NULL;
    DECLARE v_nouvelle_urgence_id INT;

    -- 1. Récupérer l'ID du patient via son email (ou téléphone)
    SET v_patient_id = rechercher_patient(p_email_patient);

    IF v_patient_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce patient n''existe pas.';
    END IF;

    -- 2. Valider que p_gravite appartient aux niveaux autorisés
    IF p_gravite NOT IN ('Critique', 'Urgent', 'Modéré', 'Mineur') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : gravité invalide (autorisé : Critique, Urgent, Modéré, Mineur).';
    END IF;

    -- 3. Insérer l'admission aux urgences avec la date/heure actuelle
    INSERT INTO Urgences (id_patient, date_arrivee, gravite)
    VALUES (v_patient_id, NOW(), p_gravite);

    -- 4. Récupérer l'ID généré et afficher la confirmation avec le délai max
    SET v_nouvelle_urgence_id = LAST_INSERT_ID();
    SELECT
        v_nouvelle_urgence_id AS id_urgence,
        'Urgence enregistrée avec succès.' AS Statut,
        p_gravite AS Gravite,
        PrioriteUrgence(v_nouvelle_urgence_id) AS Delai_Max;
END //

DELIMITER ;
