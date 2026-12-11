-- 2. INSERTION D'UN MÉDECIN
DROP PROCEDURE IF EXISTS AjouterMedecin;

DELIMITER $$

CREATE PROCEDURE AjouterMedecin(
    IN p_nom VARCHAR(100),
    IN p_telephone VARCHAR(100),
    IN p_specialite VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_statut VARCHAR(100)
)
BEGIN
    DECLARE verification BOOLEAN DEFAULT FALSE;

    SET verification = Verifier_email(p_email, 'Medecins');

    IF verification = FALSE THEN
        INSERT INTO Medecins (nom, specialite, telephone, email, statut)
        VALUES (p_nom, p_specialite, p_telephone, p_email, p_statut);

        SELECT 'Médecin ajouté avec succès.' AS Message;
    ELSE
        SELECT 'Ce médecin existe déjà :' AS Message, nom
        FROM Medecins
        WHERE email = p_email;
    END IF;
END $$

DELIMITER ;

CALL AjouterMedecin('Dr. Alami', '0661223344', 'Pediatrie', 'alami@hopital.ma', 'Actif');
