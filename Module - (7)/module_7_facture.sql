USE centre_hospitalier;

MODULE 7 : FACTURATION & ENCAISSEMENT


DROP FUNCTION IF EXISTS fn_calculer_montant_sejour;
DELIMITER //
CREATE FUNCTION fn_calculer_montant_sejour(
    p_id_hospitalisation INT,
    p_tarif_journalier DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_date_entree DATETIME DEFAULT NULL;
    DECLARE v_date_sortie DATETIME DEFAULT NULL;
    DECLARE v_duree_sejour INT DEFAULT 0;

    IF p_tarif_journalier IS NULL OR p_tarif_journalier <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : le tarif journalier doit etre superieur à 0.';
    END IF;

    SELECT date_entree, date_sortie
    INTO v_date_entree, v_date_sortie
    FROM Hospitalisations
    WHERE id = p_id_hospitalisation
    LIMIT 1;

    IF v_date_entree IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : cette hospitalisation n''existe pas.';
    END IF;

    SET v_duree_sejour = GREATEST(1, DATEDIFF(COALESCE(v_date_sortie, NOW()), v_date_entree));

    RETURN v_duree_sejour * p_tarif_journalier;
END //
DELIMITER ;


-- ====== 2. [PROCÉDURE] sp_generer_facture =====
DROP PROCEDURE IF EXISTS sp_generer_facture;
DELIMITER //
CREATE PROCEDURE sp_generer_facture(
    IN p_email_patient VARCHAR(100),
    IN p_montant DECIMAL(10,2)
)
BEGIN
    DECLARE v_patient_id INT DEFAULT NULL;

    SET v_patient_id = rechercher_patient(p_email_patient);

    IF v_patient_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce patient n''existe pas.';
    END IF;

    IF p_montant IS NULL OR p_montant <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : le montant de la facture doit etre superieur a 0.';
    END IF;

    INSERT INTO Factures (id_patient, montant, date_facture, payee, mode_paiement)
    VALUES (v_patient_id, p_montant, NOW(), 0, NULL);

    SELECT
        LAST_INSERT_ID() AS id_facture,
        'Facture generee avec succes.' AS Message,
        p_montant AS Montant,
        'Impayee' AS Statut;
END //
DELIMITER ;


-- ====== 3. [PROCEDURE] sp_encaisser_facture =====
DROP PROCEDURE IF EXISTS sp_encaisser_facture;
DELIMITER //
CREATE PROCEDURE sp_encaisser_facture(
    IN p_id_facture INT,
    IN p_mode_paiement VARCHAR(50)
)
BEGIN
    DECLARE v_payee BOOLEAN DEFAULT NULL;

    SELECT payee INTO v_payee
    FROM Factures
    WHERE id = p_id_facture
    LIMIT 1;

    IF v_payee IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : cette facture n''existe pas.';
    END IF;

    IF v_payee = TRUE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : cette facture est deja payee.';
    END IF;

    IF p_mode_paiement NOT IN ('Especes', 'Carte', 'Cheque', 'Mutuelle') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : mode de paiement invalide (autorise : Especes, Carte, Cheque, Mutuelle).';
    END IF;

    UPDATE Factures
    SET payee = 1,
        mode_paiement = p_mode_paiement
    WHERE id = p_id_facture;

    SELECT
        p_id_facture AS id_facture,
        'Facture encaissée avec succes.' AS Message,
        p_mode_paiement AS mode_paiement;
END //
DELIMITER ;


-- ====== 4. [PROCEDURE BONUS] sp_annuler_facture =====
DROP PROCEDURE IF EXISTS sp_annuler_facture;
DELIMITER //
CREATE PROCEDURE sp_annuler_facture(
    IN p_id_facture INT
)
BEGIN
    DECLARE v_payee BOOLEAN DEFAULT NULL;

    SELECT payee INTO v_payee
    FROM Factures
    WHERE id = p_id_facture
    LIMIT 1;

    IF v_payee IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : cette facture n''existe pas.';
    END IF;

    IF v_payee = TRUE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : impossible d''annuler une facture deja payee.';
    END IF;

    DELETE FROM Factures
    WHERE id = p_id_facture;

    SELECT 'Facture annulee avec succes.' AS Message, p_id_facture AS id_supprime;
END //
DELIMITER ;


-- ====== 5. [VUE ] v_factures_impayees =====
DROP VIEW IF EXISTS v_factures_impayees;

CREATE VIEW v_factures_impayees AS
SELECT
    f.id AS id_facture,
    p.nom,
    p.prenom,
    p.email,
    p.telephone,
    f.montant,
    f.date_facture
FROM Factures f
INNER JOIN Patients p ON f.id_patient = p.id
WHERE f.payee = 0;
