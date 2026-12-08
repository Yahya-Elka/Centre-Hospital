-- ===== Priorité Urgence =====
DROP FUNCTION IF EXISTS PrioriteUrgence;

DELIMITER \\

CREATE FUNCTION PrioriteUrgence(v_id INT)
RETURNS VARCHAR(50)
READS SQL DATA
BEGIN
    DECLARE v_gravite VARCHAR(50) DEFAULT NULL;

    SELECT gravite INTO v_gravite
    FROM Urgences
    WHERE id = v_id;

    IF v_gravite = 'Critique' THEN
        RETURN '15 min';
    ELSEIF v_gravite = 'Elevee' THEN
        RETURN '30 min';
    ELSEIF v_gravite = 'Moyenne' THEN
        RETURN '1H';
    ELSEIF v_gravite = 'Faible' THEN
        RETURN '5H';
    ELSE
        RETURN 'Urgence introuvable';
    END IF;
END \\

DELIMITER ;
