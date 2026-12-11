-- Verifier disponibilite rdv

delimiter //
create function fn_verifier_disponibilite_rdv(
    v_email varchar(100),
     v_date_rdv datetime)

returns BOOLEAN
reads sql data 
begin  
    
    return exists (
        select 1 
        from Medecins m
        where m.email = v_email and m.statut != 'En congé'
        and not exists (
            select 1 
            from Rendez_vous r
            where r.id_medecin = m.id 
            and r.statut != 'annule' 
            and v_date_rdv > date_sub(r.date_rdv, interval 30 minute) 
            and v_date_rdv < date_add(r.date_rdv, interval 30 minute) 
        )
    );
end //
delimiter ;


-- Planifier rendez-vous

delimiter //

create procedure sp_planifier_rendez_vous(
    in v_email_m varchar(100),
    in v_email_p varchar(100),
    in v_date_rdv datetime,
    in v_motif text
)
begin 

    declare v_id_patient int;
    declare v_id_medecin int;
    
    select id into v_id_patient from Patients where email = v_email_p;
    select id into v_id_medecin from Medecins where email = v_email_m;

    if v_id_medecin is null then
        signal sqlstate '45000'
        set message_text = 'error : medecin introvable';
    elseif v_id_patient is null then
        signal sqlstate '45000'
        set message_text = 'error : patient introvable';
    elseif v_date_rdv < now() then 
        signal sqlstate '45000'
        set message_text = 'error : impossible de planifier dans le passe';
    elseif (select fn_verifier_disponibilite_rdv(v_email_m, v_date_rdv)) = 0 then
        signal sqlstate '45000'
        set message_text = 'error : date plein';
    else 
        insert into Rendez_vous (
            id_patient, 
            id_medecin, 
            date_rdv, 
            motif, 
            statut
        )
        value (
            (select id from Patients where email = v_email_p),
            (select id from Medecins where email = v_email_m),
            v_date_rdv,
            v_motif,
            'Planifie'
        );
    end if;
end //
delimiter ;


-- Cloturer ou annuler rdv

delimiter //

create procedure sp_cloturer_ou_annuler_rdv(
    in v_id_rdv int,
    in new_statut varchar(20)
)
begin 
    declare old_statut varchar(20);

    select statut into old_statut 
    from rendez_vous 
    where id = v_id_rdv;

    if old_statut is null then
        signal sqlstate '45000'
        set message_text = 'Erreur : rendez-vous introuvable';
    elseif new_statut not in ('Terminé', 'Annulé') then
        signal sqlstate '45000'
        set message_text = 'Erreur : statut invalide (Terminé ou Annulé uniquement)';
    elseif new_statut = old_statut then 
        signal sqlstate '45000'
        set message_text = "Erreur : c'est deja le statut actuel";
    elseif old_statut in ('Terminé', 'Annulé') then 
        signal sqlstate '45000'
        set message_text = 'Erreur : impossible de modifier un rendez-vous deja termine ou annule';
    else 
        update rendez_vous 
        set statut = new_statut 
        where id = v_id_rdv;
    end if;
end //

delimiter ;