
DROP FUNCTION IF EXISTS rechercher_medecin;

DELIMITER //

CREATE FUNCTION rechercher_medecin(p_identifiant VARCHAR(100))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_id INT DEFAULT NULL;

    SELECT id INTO v_id
    FROM Medecins
    WHERE email = p_identifiant
       OR telephone = p_identifiant
    LIMIT 1;

    RETURN v_id;
END //

DELIMITER ;
