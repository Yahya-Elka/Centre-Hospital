
DROP FUNCTION IF EXISTS rechercher_personnel;

DELIMITER //

CREATE FUNCTION rechercher_personnel(p_email VARCHAR(100))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_id INT DEFAULT NULL;

    SELECT id INTO v_id
    FROM Personnel
    WHERE email = p_email
    LIMIT 1;

    RETURN v_id;
END //

DELIMITER ;
