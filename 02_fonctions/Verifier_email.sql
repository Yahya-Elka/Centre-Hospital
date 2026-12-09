
DROP FUNCTION IF EXISTS Verifier_email;

DELIMITER //

CREATE FUNCTION Verifier_email(
    p_email VARCHAR(100),
    p_table VARCHAR(30)
)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_id INT DEFAULT NULL;

    IF p_table = 'Patients' THEN
        SELECT id INTO v_id FROM Patients WHERE email = p_email LIMIT 1;
    ELSEIF p_table = 'Medecins' THEN
        SELECT id INTO v_id FROM Medecins WHERE email = p_email LIMIT 1;
    ELSEIF p_table = 'Personnel' THEN
        SELECT id INTO v_id FROM Personnel WHERE email = p_email LIMIT 1;
    END IF;

    IF v_id IS NOT NULL THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END //

DELIMITER ;
