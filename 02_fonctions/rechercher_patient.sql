-- ====== Rechercher ID d'un Patient (par email ou téléphone) =====
DROP FUNCTION IF EXISTS rechercher_patient;

DELIMITER //

CREATE FUNCTION rechercher_patient(p_identifiant VARCHAR(100))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_id INT DEFAULT NULL;

    SELECT id INTO v_id
    FROM Patients
    WHERE email = p_identifiant
       OR telephone = p_identifiant
    LIMIT 1;

    RETURN v_id;
END //

DELIMITER ;
