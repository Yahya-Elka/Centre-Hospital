-- 2. INSERTION D'UN Persoonnel
DROP PROCEDURE IF EXISTS AjouterPresoonel;

DELIMITER $$

CREATE PROCEDURE AjouterPresoonel(
    IN p_nom VARCHAR(100),
    IN p_poste VARCHAR(100),
    IN p_service VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_actif VARCHAR(100)
)
BEGIN
    DECLARE verification BOOLEAN DEFAULT FALSE;

    SET verification = Verifier_email(p_email, 'Personnel');

    IF verification = FALSE THEN
        INSERT INTO Personnel (nom, poste, service, email, actif)
        VALUES (p_nom, p_poste, p_service, p_email, p_actif);

        SELECT 'Personnel ajouté avec succès.' AS Message;
    ELSE
        SELECT 'Ce Personnel existe déjà :' AS Message, nom
        FROM Personnel
        WHERE email = p_email;
    END IF;
END $$

DELIMITER ;
