% =============================================================================
% Projet IA - Enquête policière (Programmation logique - Prolog)
% SWI-Prolog + XPCE (interface graphique)
% =============================================================================

:- use_module(library(pce)).

% -----------------------------------------------------------------------------
% TYPES DE CRIME
% -----------------------------------------------------------------------------
crime_type(assassinat).
crime_type(vol).
crime_type(escroquerie).

% -----------------------------------------------------------------------------
% SUSPECTS
% -----------------------------------------------------------------------------
suspect(john).
suspect(mary).
suspect(alice).
suspect(bruno).
suspect(sophie).

% -----------------------------------------------------------------------------
% FAITS (preuves et indices)
% -----------------------------------------------------------------------------
has_motive(john, vol).
has_motive(mary, assassinat).
has_motive(alice, escroquerie).

was_near_crime_scene(john, vol).
was_near_crime_scene(mary, assassinat).

has_fingerprint_on_weapon(john, vol).
has_fingerprint_on_weapon(mary, assassinat).

has_bank_transaction(alice, escroquerie).
has_bank_transaction(bruno, escroquerie).

owns_fake_identity(sophie, escroquerie).

% Identification par témoin (assassinat)
eyewitness_identification(mary, assassinat).

% -----------------------------------------------------------------------------
% RÈGLES DE CULPABILITÉ
% -----------------------------------------------------------------------------

% Vol : mobile + sur les lieux + empreinte sur l'arme
is_guilty(Suspect, vol) :-
    has_motive(Suspect, vol),
    was_near_crime_scene(Suspect, vol),
    has_fingerprint_on_weapon(Suspect, vol).

% Assassinat : mobile + sur les lieux + (empreinte OU témoin)
is_guilty(Suspect, assassinat) :-
    has_motive(Suspect, assassinat),
    was_near_crime_scene(Suspect, assassinat),
    (   has_fingerprint_on_weapon(Suspect, assassinat)
    ;   eyewitness_identification(Suspect, assassinat)
    ).

% Escroquerie : au moins une preuve (transaction OU fausse identité)
is_guilty(Suspect, escroquerie) :- has_bank_transaction(Suspect, escroquerie).
is_guilty(Suspect, escroquerie) :- owns_fake_identity(Suspect, escroquerie).

% -----------------------------------------------------------------------------
% PRÉDICATS AUXILIAIRES (requêtes et explications)
% -----------------------------------------------------------------------------

% Liste de tous les coupables pour un crime donné
tous_les_coupables(Crime, Coupables) :-
    findall(S, is_guilty(S, Crime), Coupables).

% Preuves connues pour un suspect et un crime (pour l'explication)
preuve_libelle(has_motive(_, C), Libelle) :- !,
    format(atom(Libelle), 'Mobile pour ~w', [C]).
preuve_libelle(was_near_crime_scene(_, _), Libelle) :- !,
    Libelle = 'Present sur les lieux'.
preuve_libelle(has_fingerprint_on_weapon(_, _), Libelle) :- !,
    Libelle = 'Empreinte sur arme/objet'.
preuve_libelle(has_bank_transaction(_, _), Libelle) :- !,
    Libelle = 'Transaction bancaire liee'.
preuve_libelle(owns_fake_identity(_, _), Libelle) :- !,
    Libelle = 'Fausse identite'.
preuve_libelle(eyewitness_identification(_, _), Libelle) :- !,
    Libelle = 'Identification par temoin'.

preuve_fact(has_motive(_, _)).
preuve_fact(was_near_crime_scene(_, _)).
preuve_fact(has_fingerprint_on_weapon(_, _)).
preuve_fact(has_bank_transaction(_, _)).
preuve_fact(owns_fake_identity(_, _)).
preuve_fact(eyewitness_identification(_, _)).

% Liste des preuves enregistrées pour ce suspect et ce crime
preuves_pour(Suspect, Crime, Libelles) :-
    findall(L, (
        preuve_fact(Template),
        Template =.. [Pred, _, _],
        F =.. [Pred, Suspect, Crime],
        call(F),
        preuve_libelle(F, L)
    ), Libelles).

% Formatage liste pour affichage
format_liste_coupables([], '').
format_liste_coupables([S], S) :- !.
format_liste_coupables([S|Rest], Texte) :-
    format_liste_coupables(Rest, T2),
    atomic_list_concat([S, ', ', T2], Texte).

format_liste_preuves([], '').
format_liste_preuves([P], P) :- !.
format_liste_preuves([P|Rest], Texte) :-
    format_liste_preuves(Rest, T2),
    atomic_list_concat([P, '\n- ', T2], Texte).

% -----------------------------------------------------------------------------
% INTERFACE GRAPHIQUE - Design professionnel
% -----------------------------------------------------------------------------
% Ouvre la fenetre (evite conflit avec le predicat open/2 de SWI-Prolog)
ouvrir_fenetre(D) :- send(D, open).

% Message pour fermer la fenetre (evite conflit avec destroy/1)
msg_fermer(D, Msg) :- Msg = message(D, destroy).

start_interface :-
    new(D, dialog('Enquete policiere - Prolog IA')),
    send(D, size, size(580, 520)),
    send(D, border, size(28, 28)),
    send(D, gap, size(20, 14)),
    catch(send(D, centre, @on), _, true),

    % ----- EN-TETE -----
    send(D, append, new(Titre, label(titre, 'ENQUETE POLICIERE'))),
    send(Titre, font, font(helvetica, bold, 22)),
    send(Titre, alignment, center),
    send(D, append, new(St, label(subtitle, 'Systeme d aide a la decision')), below),
    send(St, font, font(helvetica, roman, 11)),
    send(St, alignment, center),
    send(D, append, new(Sp1, label(space1, '  ')), below),
    send(Sp1, font, font(helvetica, roman, 6)),

    % ----- SELECTION (carte) -----
    send(D, append, new(GSel, dialog_group(selection))),
    send(GSel, label, '   Selection   '),
    send(GSel, gap, size(14, 12)),
    send(GSel, border, size(12, 12)),
    send(GSel, append, new(SuspectLbl, label(suspect_lbl, 'Suspect'))),
    send(SuspectLbl, font, font(helvetica, bold, 11)),
    send(GSel, append, new(SuspectItem, menu(suspect, cycle)), right),
    send(SuspectItem, width, 30),
    forall(suspect(S), send(SuspectItem, append, S)),

    send(GSel, append, new(CrimeLbl, label(crime_lbl, 'Crime')), below),
    send(CrimeLbl, font, font(helvetica, bold, 11)),
    send(GSel, append, new(CrimeItem, menu(crime, cycle)), right),
    send(CrimeItem, width, 30),
    forall(crime_type(C), send(CrimeItem, append, C)),

    % ----- RESULTAT (zone verdict) -----
    send(D, append, new(GRes, dialog_group(resultat))),
    send(GRes, label, '   Verdict   '),
    send(GRes, gap, size(12, 12)),
    send(GRes, border, size(12, 12)),
    send(GRes, append,
         new(Result, text_item(result, 'Choisir un suspect et un crime, puis cliquer sur Verifier.'))),
    send(Result, editable, @off),
    send(Result, font, font(helvetica, roman, 12)),
    send(Result, length, 50),
    send(Result, show_label, @off),

    % ----- ACTIONS (boutons) -----
    send(D, append, new(GAction, dialog_group(actions))),
    send(GAction, label, '   Actions   '),
    send(GAction, gap, size(14, 14)),
    send(GAction, border, size(12, 12)),
    MsgVerif = message(@prolog, verifier_culpabilite,
                       SuspectItem?selection,
                       CrimeItem?selection,
                       Result),
    send(GAction, append, new(BVerif, button(verifier, MsgVerif))),
    send(BVerif, font, font(helvetica, bold, 11)),
    MsgTous = message(@prolog, afficher_tous_coupables, CrimeItem?selection, Result),
    send(GAction, append, button(tous_coupables, MsgTous), right),
    MsgPourquoi = message(@prolog, expliquer_preuves,
                          SuspectItem?selection,
                          CrimeItem?selection,
                          Result),
    send(GAction, append, button(pourquoi, MsgPourquoi), right),
    msg_fermer(D, MsgQuitter),
    send(GAction, append, button(quitter, MsgQuitter), right),
    ouvrir_fenetre(D).

% Validation des selections (eviter erreurs si nil)
% Textes en ASCII pour affichage XPCE sans probleme d encodage
verifier_culpabilite(Suspect, Crime, ResultLabel) :-
    (   ( Suspect == @nil ; Crime == @nil )
    ->  send(ResultLabel, selection, 'Veuillez selectionner un suspect et un crime.')
    ;   ( is_guilty(Suspect, Crime)
        ->  send(ResultLabel, selection,
                 string('%s est COUPABLE de %s.', Suspect, Crime))
        ;   send(ResultLabel, selection,
                 string('%s nest pas coupable de %s.', Suspect, Crime))
        )
    ).

afficher_tous_coupables(Crime, ResultLabel) :-
    (   Crime == @nil
    ->  send(ResultLabel, selection, 'Veuillez selectionner un crime.')
    ;   tous_les_coupables(Crime, Coupables),
        (   Coupables = []
        ->  send(ResultLabel, selection,
                 string('Aucun coupable identifie pour %s.', Crime))
        ;   format_liste_coupables(Coupables, Texte),
            send(ResultLabel, selection,
                 string('Coupables pour %s : %s', Crime, Texte))
        )
    ).

expliquer_preuves(Suspect, Crime, ResultLabel) :-
    (   ( Suspect == @nil ; Crime == @nil )
    ->  send(ResultLabel, selection, 'Veuillez selectionner un suspect et un crime.')
    ;   preuves_pour(Suspect, Crime, Preuves),
        (   Preuves = []
        ->  send(ResultLabel, selection,
                 string('Aucune preuve enregistree pour %s / %s.', Suspect, Crime))
        ;   format_liste_preuves(Preuves, Texte),
            (   is_guilty(Suspect, Crime)
            ->  send(ResultLabel, selection,
                     string('Preuves retenues (coupable) :\n- %s', Texte))
            ;   send(ResultLabel, selection,
                     string('Preuves connues (insuffisantes) :\n- %s', Texte))
            )
        )
    ).
