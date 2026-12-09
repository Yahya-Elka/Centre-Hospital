-- ====== Priorité Urgence (Fonction Bonus - Module 5) =====
DROP FUNCTION IF EXISTS PrioriteUrgence;

DELIMITER //

CREATE FUNCTION PrioriteUrgence(v_id INT)
RETURNS VARCHAR(50)
READS SQL DATA
BEGIN
    DECLARE v_gravite VARCHAR(20) DEFAULT NULL;

    SELECT gravite INTO v_gravite
    FROM Urgences
    WHERE id = v_id
    LIMIT 1;

    IF v_gravite = 'Critique' THEN
        RETURN 'Immédiat (0 - 15 min)';
    ELSEIF v_gravite = 'Urgent' THEN
        RETURN '30 min';
    ELSEIF v_gravite = 'Modéré' THEN
        RETURN '1H';
    ELSEIF v_gravite = 'Mineur' THEN
        RETURN '3H - 5H';
    ELSE
        RETURN 'Urgence introuvable';
    END IF;
END //

DELIMITER ;
