-- ====== Enregistrer Urgence =====
DROP PROCEDURE IF EXISTS EnregistrerUrgence;

DELIMITER \\

CREATE PROCEDURE EnregistrerUrgence(
    IN p_id_patient INT,
    IN p_date_arrivee DATETIME,
    IN p_gravite VARCHAR(50)
)
BEGIN
    DECLARE v_patient_id INT DEFAULT NULL;
    DECLARE v_nouvelle_urgence_id INT;

    -- 1. Vérifier si le patient existe dans la table Patients
    SELECT id INTO v_patient_id
    FROM Patients
    WHERE id = p_id_patient
    LIMIT 1;

    IF v_patient_id IS NULL THEN
        SELECT 'Erreur : ce patient n''existe pas.' AS Message;
    ELSE
        -- 2. Inserer
        INSERT INTO Urgences (id_patient, date_arrivee, gravite)
        VALUES (p_id_patient, p_date_arrivee, p_gravite);

        -- 3. Récupérer l'ID
        SET v_nouvelle_urgence_id = LAST_INSERT_ID();
        SELECT 'Urgence enregistrée' AS Statut, PrioriteUrgence(v_nouvelle_urgence_id) AS Delai_Max;
    END IF;
END \\

DELIMITER ;
