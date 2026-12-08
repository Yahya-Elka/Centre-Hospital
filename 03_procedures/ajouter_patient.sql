DROP PROCEDURE IF EXISTS ajouter_patient;

DELIMITER //

CREATE PROCEDURE ajouter_patient(
    IN Pnom VARCHAR(50),
    IN Pprenom VARCHAR(50),
    IN Pdate_naissance DATE,
    IN Pgenre VARCHAR(1),
    IN Padresse VARCHAR(150),
    IN Ptelephone VARCHAR(20),
    IN Pemail VARCHAR(100),
    IN Pdate_enregistrement DATE,
    OUT etat_insertion VARCHAR(30)
)
BEGIN
    DECLARE patient_exists BOOLEAN;

    SELECT Verifier_email(Pemail, 'Patients') INTO patient_exists;

    IF patient_exists THEN
        SET etat_insertion = 'Patient inscrie';
    ELSE
        INSERT INTO Patients(nom, prenom, date_naissance, genre, adresse, telephone, email, date_enregistrement)
        VALUES(Pnom, Pprenom, Pdate_naissance, Pgenre, Padresse, Ptelephone, Pemail, Pdate_enregistrement);

        SET etat_insertion = 'inscription valide';
    END IF;
END //

DELIMITER ;

CALL ajouter_patient('yahya', 'elkasmi', '2007-04-13', 'H', 'fnideq', '0714494648', 'elkasmi@gmail.com', CURDATE(), @etat);
SELECT @etat;
