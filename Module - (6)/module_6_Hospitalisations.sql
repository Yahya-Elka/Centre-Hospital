USE centre_hospitalier;

-- MODULE 6 : GESTION DES HOSPITALISATI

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


DROP PROCEDURE IF EXISTS sp_admettre_hospitalisation ;
CREATE FUNCTION sp_admettre_hospitalisation(
  p_id_patient INT,
  p_id_medecin INT,
  p_service VARCHAR(100),
  p_chambre VARCHAR(20))
BEGIN 
    DECLARE v_patient_id INT DEFAULT NULL ;

    SELECT id INTO v_patient_id
    FROM Patients
    WHERE id = p_id_patient
    LIMIT 1;

    IF v_patient_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce patient n''existe pas.';
    END IF;

