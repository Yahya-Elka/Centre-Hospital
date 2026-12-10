USE centre_hospitalier;

-- MODULE 6 : GESTION DES HOSPITALISATIONS & CHAMBRES

DROP FUNCTION IF EXISTS fn_chambre_est_libre;
DELIMITER //
CREATE FUNCTION fn_chambre_est_libre(
    p_service VARCHAR(100),
    p_chambre VARCHAR(20)
)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_nb INT DEFAULT 0;


    SELECT COUNT(*) INTO v_nb
    FROM Hospitalisations
    WHERE service = p_service
      AND chambre = p_chambre
      AND date_sortie IS NULL;

    IF v_nb > 0 THEN
        RETURN FALSE;
    ELSE
        RETURN TRUE;
    END IF;
END //
DELIMITER ;


DROP PROCEDURE IF EXISTS sp_admettre_hospitalisation;
DELIMITER //
CREATE PROCEDURE sp_admettre_hospitalisation(
    IN p_email_patient VARCHAR(100),
    IN p_email_medecin VARCHAR(100),
    IN p_service VARCHAR(100),
    IN p_chambre VARCHAR(20)
)
BEGIN
    DECLARE v_patient_id INT DEFAULT NULL;
    DECLARE v_medecin_id INT DEFAULT NULL;
    DECLARE v_deja_hosp INT DEFAULT 0;

    

    SET v_patient_id = rechercher_patient(p_email_patient);
    SET v_medecin_id = rechercher_medecin(p_email_medecin);

    IF v_patient_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce patient n''existe pas.';
    END IF;

    IF v_medecin_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce médecin n''existe pas.';
    END IF;

   
    SELECT COUNT(*) INTO v_deja_hosp
    FROM Hospitalisations
    WHERE id_patient = v_patient_id
      AND date_sortie IS NULL;

    IF v_deja_hosp > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce patient est déjà hospitalisé.';
    END IF;

    IF fn_chambre_est_libre(p_service, p_chambre) = FALSE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : cette chambre est déjà occupée.';
    END IF;

    INSERT INTO Hospitalisations (id_patient, id_medecin, date_entree, date_sortie, service, chambre)
    VALUES (v_patient_id, v_medecin_id, NOW(), NULL, p_service, p_chambre);

    SELECT
        LAST_INSERT_ID() AS id_hospitalisation,
        'Hospitalisation enregistrée avec succès.' AS Message,
        p_service AS Service,
        p_chambre AS Chambre;
END //
DELIMITER ;



DROP PROCEDURE IF EXISTS sp_sortie_hospitalisation;
DELIMITER //
CREATE PROCEDURE sp_sortie_hospitalisation(
    IN p_email_patient VARCHAR(100),
    IN p_date_sortie DATETIME
)
BEGIN
    DECLARE v_patient_id INT DEFAULT NULL;
    DECLARE v_id_hospitalisation INT DEFAULT NULL;
    DECLARE v_date_entree DATETIME DEFAULT NULL;
    DECLARE v_duree_jours INT DEFAULT 1;
\
    SET v_patient_id = rechercher_patient(p_email_patient);

    IF v_patient_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce patient n''existe pas.';
    END IF;

    SELECT id, date_entree
    INTO v_id_hospitalisation, v_date_entree
    FROM Hospitalisations
    WHERE id_patient = v_patient_id
      AND date_sortie IS NULL
    LIMIT 1;

    IF v_id_hospitalisation IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce patient n''est pas hospitalisé actuellement.';
    END IF;

    IF p_date_sortie IS NULL OR p_date_sortie < v_date_entree THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : la date de sortie doit être supérieure ou égale à la date d''entrée.';
    END IF;

    UPDATE Hospitalisations
    SET date_sortie = p_date_sortie
    WHERE id = v_id_hospitalisation;

    SET v_duree_jours = GREATEST(1, DATEDIFF(p_date_sortie, v_date_entree));

    SELECT
        v_id_hospitalisation AS id_hospitalisation,
        'Sortie enregistrée, chambre libérée.' AS Message,
        v_date_entree AS date_entree,
        p_date_sortie AS date_sortie,
        v_duree_jours AS duree_jours;
END //
DELIMITER ;


DROP TRIGGER IF EXISTS trg_check_dates_hospitalisation;
DELIMITER //
CREATE TRIGGER trg_check_dates_hospitalisation
BEFORE UPDATE ON Hospitalisations
FOR EACH ROW
BEGIN
    IF NEW.date_sortie IS NOT NULL AND NEW.date_sortie < NEW.date_entree THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur (Trigger) : la date de sortie ne peut pas etre anterieure a la date d''entree.';
    END IF;
END //
DELIMITER ;


-- ====== 5. [VUE ] v_hospitalisations_en_cours =====
DROP VIEW IF EXISTS v_hospitalisations_en_cours;

CREATE VIEW v_hospitalisations_en_cours AS
SELECT
    h.id AS id_hospitalisation,
    p.nom AS nom_patient,
    p.prenom AS prenom_patient,
    p.email AS email_patient,
    m.nom AS nom_medecin,
    h.service,
    h.chambre,
    h.date_entree
FROM Hospitalisations h
INNER JOIN Patients p ON h.id_patient = p.id
INNER JOIN Medecins m ON h.id_medecin = m.id
WHERE h.date_sortie IS NULL;
