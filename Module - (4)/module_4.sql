-- Enregistrer traitement

delimiter //
create procedure sp_enregistrer_traitement(
    in p_id_rdv int,
    in p_description text,
    in p_medicaments text
)
begin
    declare v_statut varchar(20);

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    select statut into v_statut
    from rendez_vous
    where id = p_id_rdv;

    if v_statut is null then
        signal sqlstate '45000'
        set message_text = 'Erreur : rendez-vous introuvable';
    elseif v_statut = 'Annulé' then
        signal sqlstate '45000'
        set message_text = 'Erreur : impossible d enregistrer un traitement pour un rendez-vous annule';
    elseif v_statut = 'Terminé' then
        signal sqlstate '45000'
        set message_text = 'Erreur : ce rendez-vous a deja un traitement enregistre';
    end if;

    start transaction;

        insert into Traitements (
            id_rdv, 
            description, 
            medicaments_prescrits, 
            date_traitement
        )
        values (
            p_id_rdv, 
            p_description, 
            p_medicaments, 
            curdate()
        );

        update rendez_vous
        set statut = 'Terminé'
        where id = p_id_rdv;

    commit;
end //

delimiter ;


-- Historique prescriptions patient

delimiter //

create procedure sp_historique_prescriptions_patient(
    in p_id_patient int
)
begin

    if not exists (select 1 from Patients where id = p_id_patient) then
        signal sqlstate '45000'
        set message_text = 'Erreur : patient introuvable';
    else
        select 
            t.id as id_traitement,
            t.date_traitement,
            r.date_rdv,
            t.description as diagnostic,
            t.medicaments_prescrits,
            concat(m.nom, ' ', m.prenom) as medecin,
            m.specialite
        from Traitements t
        inner join rendez_vous r on t.id_rdv = r.id
        inner join Medecins m on r.id_medecin = m.id
        where r.id_patient = p_id_patient
        order by t.date_traitement desc, r.date_rdv desc;
    end if;
end //

delimiter ;