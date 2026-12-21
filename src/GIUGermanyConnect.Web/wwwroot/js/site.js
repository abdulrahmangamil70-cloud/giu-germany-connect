// Please see documentation at https://learn.microsoft.com/aspnet/core/client-side/bundling-and-minification
// for details on configuring this project to bundle and minify static web assets.

// Write your JavaScript code.
/* =====================================================================
   GIU Germany Connect - front-end extras (no libraries needed)
   1. Language switch  EN <-> DE  (flags in the navbar, choice is remembered)
   2. Count-up animation for numbers, GPA (grade) and fill-rate bars
   3. Page-load bar, scroll reveal, confetti on success, back-to-top button
   4. Cookie notice
   Everything is optional: if this file fails, the website still works in English.
   ===================================================================== */
(function () {
    'use strict';

    /* ------------------------------------------------------------------
       1. TRANSLATIONS  (English text on the page  ->  German text)
       The server renders English; this dictionary swaps the visible text.
       Data that comes from the database (names, titles ...) is NOT changed.
       ------------------------------------------------------------------ */
    var DICT = {
        // ---- navigation ----
        'Home': 'Startseite', 'Administration': 'Verwaltung', 'Admin dashboard': 'Admin-Dashboard',
        'People & accounts': 'Personen & Konten', 'Add account': 'Konto hinzufügen', 'Student': 'Student/in',
        'GIU academic': 'GIU-Akademiker/in', 'Partner professor': 'Partnerprofessor/in', 'Company representative': 'Firmenvertreter/in',
        'Catalogue (Component 1)': 'Katalog (Komponente 1)', 'Programs, courses & partners': 'Programme, Kurse & Partner',
        'Add program': 'Programm hinzufügen', 'Add course': 'Kurs hinzufügen', 'Add partner university': 'Partneruniversität hinzufügen',
        'Send notification (Component 5)': 'Benachrichtigung senden (Komponente 5)', 'My student profile': 'Mein Studierendenprofil',
        'Browse opportunities': 'Angebote durchsuchen', 'Eligible for me': 'Für mich geeignet', 'My applications': 'Meine Bewerbungen',
        'My interviews': 'Meine Vorstellungsgespräche', 'My participations': 'Meine Teilnahmen', 'Cooperation': 'Kooperation',
        'Agreements': 'Vereinbarungen', 'New mobility agreement': 'Neue Mobilitätsvereinbarung', 'Expiring agreements': 'Auslaufende Vereinbarungen',
        'Partner history': 'Partnerhistorie', 'My coordinated visits': 'Meine koordinierten Besuche', 'Schedule a visit': 'Besuch planen',
        'Partner dashboard': 'Partner-Dashboard', 'Programs': 'Programme', 'Opportunities & applications': 'Angebote & Bewerbungen',
        'New short program': 'Neues Kurzprogramm', 'Fill rates': 'Auslastung', 'Research': 'Forschung', 'My research projects': 'Meine Forschungsprojekte',
        'New research project': 'Neues Forschungsprojekt', 'Partner': 'Partner', 'My visits': 'Meine Besuche', 'Request a visit': 'Besuch anfragen',
        'Research projects': 'Forschungsprojekte', 'Thesis topics': 'Abschlussarbeitsthemen', 'My thesis topics': 'Meine Abschlussarbeitsthemen',
        'Submit a thesis topic': 'Thema für eine Abschlussarbeit einreichen', 'My profile': 'Mein Profil', 'Log out': 'Abmelden', 'Log in': 'Anmelden',
        'Register as admin': 'Als Admin registrieren', 'Notifications': 'Benachrichtigungen', 'Toggle navigation': 'Navigation umschalten',
        'Notification sound on / off': 'Benachrichtigungston an / aus', 'Back to top': 'Nach oben',
        // ---- roles ----
        'System Admin': 'Systemadministrator/in', 'GIU Academic': 'GIU-Akademiker/in', 'Cooperation Coordinator': 'Kooperationskoordinator/in',
        'Program Coordinator': 'Programmkoordinator/in', 'Partner Professor': 'Partnerprofessor/in', 'Company Representative': 'Firmenvertreter/in',
        'Topic Provider': 'Themengeber/in', 'Interviewer': 'Interviewer/in', 'Company rep': 'Firmenvertreter/in',
        // ---- footer / legal / cookies ----
        '· Academic Opportunities & Cooperation Portal': '· Akademische Möglichkeiten & Kooperationsportal',
        '© 2026 German International University · Winter 2026 project': '© 2026 German International University · Projekt Wintersemester 2026',
        'Terms of Use': 'Nutzungsbedingungen', 'Privacy Policy': 'Datenschutzerklärung', 'Close': 'Schließen',
        'We use one essential cookie to keep you logged in, and your browser remembers your language and sound settings. No tracking, no ads.':
            'Wir verwenden ein notwendiges Cookie, damit Sie angemeldet bleiben, und Ihr Browser speichert Ihre Sprach- und Toneinstellungen. Kein Tracking, keine Werbung.',
        'Got it': 'Verstanden',
        // ---- alerts ----
        '✔ Done.': '✔ Erledigt.', '✖ That did not work.': '✖ Das hat nicht funktioniert.', 'How to fix it:': 'So beheben Sie es:',
        // ---- home / account ----
        'My account': 'Mein Konto', 'My profile & picture': 'Mein Profil & Bild', 'View people & manage accounts': 'Personen ansehen & Konten verwalten',
        'Add a student': 'Student/in hinzufügen', 'Add a GIU academic': 'GIU-Akademiker/in hinzufügen', 'Add a partner professor': 'Partnerprofessor/in hinzufügen',
        'Add a company representative': 'Firmenvertreter/in hinzufügen', 'Academic catalogue (programs, courses, partners)': 'Akademischer Katalog (Programme, Kurse, Partner)',
        'Send a notification': 'Benachrichtigung senden', 'My student profile, courses & skills': 'Mein Studierendenprofil, Kurse & Fähigkeiten',
        'Browse & apply to opportunities': 'Angebote durchsuchen & bewerben', 'My notifications': 'Meine Benachrichtigungen',
        'Cooperation agreements': 'Kooperationsvereinbarungen', 'Professor visits': 'Professorenbesuche',
        'Opportunities, applications & decisions': 'Angebote, Bewerbungen & Entscheidungen', 'Opportunity fill rates': 'Auslastung der Angebote',
        'My visits & agendas': 'Meine Besuche & Programme', 'GIU Germany Connect': 'GIU Germany Connect',
        'My grades': 'Meine Noten', 'Full charts': 'Alle Diagramme', 'GIU doctors': 'GIU-Dozierende',
        'Partner universities & maps': 'Partneruniversitäten & Karten', 'My courses (rate & report)': 'Meine Kurse (bewerten & melden)',
        'My grades & progress': 'Meine Noten & Fortschritt', 'Universities': 'Universitäten', 'Doctors': 'Dozierende',
        'Search...': 'Suchen...', 'Know more': 'Mehr erfahren', 'Location': 'Standort', 'Location on map': 'Standort auf Karte',
        'Open in Google Maps': 'In Google Maps öffnen', 'Campus Locations Map': 'Standortkarte der Universitäten',
        'About this university': 'Über diese Universität', 'Departments & faculties': 'Fachbereiche & Fakultäten',
        'Location on Maps': 'Standort auf der Karte', 'Home university': 'Heimatuniversität',
        // ---- login / register / profile ----
        'Students, GIU academics, partner professors, company representatives and admins.': 'Studierende, GIU-Akademiker/innen, Partnerprofessor/innen, Firmenvertreter/innen und Admins.',
        'Are you a System Admin without an account?': 'Sind Sie Systemadministrator/in ohne Konto?', 'Register here': 'Hier registrieren',
        'Email': 'E-Mail', 'Password': 'Passwort', 'Confirm password': 'Passwort bestätigen', 'New password': 'Neues Passwort', 'Full name': 'Vollständiger Name',
        'Register as System Admin': 'Als Systemadministrator/in registrieren', 'Create your personal admin account. Fields marked * are required.': 'Erstellen Sie Ihr persönliches Admin-Konto. Mit * markierte Felder sind Pflichtfelder.',
        'Create admin account': 'Admin-Konto erstellen', 'Already registered?': 'Bereits registriert?', 'At least 8 characters.': 'Mindestens 8 Zeichen.',
        'Profile': 'Profil', 'Profile picture': 'Profilbild', 'JPG, PNG, GIF or WEBP, at most 2 MB.': 'JPG, PNG, GIF oder WEBP, höchstens 2 MB.', 'Upload': 'Hochladen',
        'Access denied': 'Zugriff verweigert', 'This page belongs to a role you do not have.': 'Diese Seite gehört zu einer Rolle, die Sie nicht haben.',
        'If you think you should have access, ask a System Admin to check your account roles.': 'Wenn Sie glauben, Zugriff haben zu sollen, bitten Sie einen Systemadministrator, Ihre Rollen zu prüfen.',
        'Back to my home page': 'Zurück zu meiner Startseite', 'General information': 'Allgemeine Informationen', 'Person ID': 'Personen-ID', 'Phone': 'Telefon',
        'No password yet': 'Noch kein Passwort', 'Error.': 'Fehler.', 'An error occurred while processing your request.': 'Bei der Verarbeitung Ihrer Anfrage ist ein Fehler aufgetreten.',
        // ---- admin ----
        'Accounts per role (Milestone 2 function': 'Konten pro Rolle (Milestone-2-Funktion', 'Manage people': 'Personen verwalten', 'Accounts without a password': 'Konten ohne Passwort',
        'Set password': 'Passwort setzen', 'Add an account': 'Konto hinzufügen', 'Find a person, then open them to see all their details or change their account status.': 'Suchen Sie eine Person und öffnen Sie sie, um alle Details zu sehen oder den Kontostatus zu ändern.',
        'Name, email or ID': 'Name, E-Mail oder ID', 'Role': 'Rolle', 'All roles': 'Alle Rollen', 'Status': 'Status', 'All': 'Alle', 'Filter': 'Filtern',
        'No person matches these filters. Clear the filters or try a shorter search text.': 'Keine Person entspricht diesen Filtern. Filter löschen oder kürzeren Suchtext verwenden.',
        'ID': 'ID', 'Name': 'Name', 'Login': 'Login', 'Clear filters': 'Filter löschen', 'People': 'Personen', 'Send notification': 'Benachrichtigung senden',
        'Account status': 'Kontostatus', 'This is your own account. Another admin must change its status.': 'Dies ist Ihr eigenes Konto. Ein anderer Admin muss den Status ändern.',
        'Inactive and Suspended accounts cannot log in. A logged-in user is signed out on their next click.': 'Inaktive und gesperrte Konten können sich nicht anmelden. Angemeldete Nutzer werden beim nächsten Klick abgemeldet.',
        'Save': 'Speichern', 'New password (min. 8 characters)': 'Neues Passwort (mind. 8 Zeichen)', 'Academic details': 'Akademische Angaben', 'Company details': 'Firmenangaben',
        'Partner professor details': 'Angaben zum Partnerprofessor', 'Student details': 'Angaben zum Studenten', 'Academic rank': 'Akademischer Grad', 'Partner department': 'Partnerfachbereich',
        'Company': 'Firma', 'Sector': 'Branche', 'Position': 'Position', 'Create academic': 'Akademiker/in anlegen', 'Create company representative': 'Firmenvertreter/in anlegen',
        'Create partner professor': 'Partnerprofessor/in anlegen', 'Create student': 'Student/in anlegen', 'Add a GIU academic ': 'GIU-Akademiker/in hinzufügen',
        'GIU academics also act as cooperation and program coordinators.': 'GIU-Akademiker/innen fungieren auch als Kooperations- und Programmkoordinator/innen.',
        'Add a company representative ': 'Firmenvertreter/in hinzufügen', 'Industry partners who offer placements and thesis topics.': 'Industriepartner, die Praktika und Abschlussarbeitsthemen anbieten.',
        'A professor from one of our German partner universities.': 'Ein Professor einer unserer deutschen Partneruniversitäten.',
        'Creates the person, the student record and the login. Fields marked * are required.': 'Legt die Person, den Studierendendatensatz und den Login an. Mit * markierte Felder sind Pflichtfelder.',
        '— choose a department —': '— Fachbereich wählen —', '— choose a partner department —': '— Partnerfachbereich wählen —', '— choose a program —': '— Programm wählen —',
        '— choose a course —': '— Kurs wählen —', '— choose a skill —': '— Fähigkeit wählen —', '— choose —': '— wählen —', '— none —': '— keine —', '(keep)': '(beibehalten)',
        'Cancel': 'Abbrechen',
        // ---- catalogue ----
        'Add a course': 'Kurs hinzufügen', 'Add a partner university': 'Partneruniversität hinzufügen', 'Add an academic program': 'Studiengang hinzufügen', 'Add program ': 'Programm hinzufügen',
        'Academic catalogue': 'Akademischer Katalog', 'Programs, courses and partner universities.': 'Programme, Kurse und Partneruniversitäten.', 'Degree': 'Abschluss',
        'Credit hours': 'Kreditstunden', 'Department': 'Fachbereich', 'Faculty': 'Fakultät', 'Courses': 'Kurse', '+ course': '+ Kurs', 'Code': 'Code', 'Title': 'Titel', 'CH': 'KS',
        'Level': 'Stufe', 'Program': 'Programm', 'Country': 'Land', 'City': 'Stadt', 'Prospective': 'Geplant', 'Active': 'Aktiv', 'Suspended': 'Gesperrt', 'Terminated': 'Beendet',
        'Bachelor': 'Bachelor', 'Master': 'Master', 'PhD': 'Promotion', 'Inactive': 'Inaktiv', 'Course code': 'Kurscode', 'Course title': 'Kurstitel', 'Program name': 'Programmname',
        'Degree level': 'Abschlussniveau', 'University name': 'Name der Universität', 'Partnership status': 'Partnerschaftsstatus', 'Level (1-10)': 'Stufe (1-10)', 'Total credit hours': 'Kreditstunden gesamt',
        // ---- cooperation / visits ----
        'Back to visits': 'Zurück zu den Besuchen', 'Agenda': 'Programm', 'Add agenda item': 'Programmpunkt hinzufügen', 'Add item': 'Punkt hinzufügen', 'Expiring soon': 'Läuft bald aus',
        'All agreements': 'Alle Vereinbarungen', 'Only mine': 'Nur meine', 'No agreements to show.': 'Keine Vereinbarungen vorhanden.', 'Type': 'Typ', 'Start': 'Start', 'End': 'Ende',
        'Coordinator': 'Koordinator/in', 'me': 'ich', 'Update': 'Aktualisieren', 'You will be the coordinator. Calls': 'Sie werden Koordinator/in. Ruft auf',
        '— choose — ': '— wählen —', 'Fill in at least one of the two terms below.': 'Füllen Sie mindestens eine der beiden Bedingungen unten aus.', 'Create agreement': 'Vereinbarung erstellen',
        'Agreements expiring soon': 'Bald auslaufende Vereinbarungen', 'From': 'Von', 'Expiring within (days)': 'Läuft ab innerhalb von (Tagen)', 'Show': 'Anzeigen', 'Back to agreements': 'Zurück zu den Vereinbarungen',
        'Partner university history': 'Historie der Partneruniversität', 'Partner university': 'Partneruniversität', 'Show history': 'Historie anzeigen',
        'Schedule a professor visit': 'Professorenbesuch planen', "Must be an agreement with the professor's own university.": 'Muss eine Vereinbarung mit der Universität des Professors sein.',
        'Schedule visit': 'Besuch planen', 'My coordinated visits ': 'Meine koordinierten Besuche', 'You do not coordinate any visits yet.': 'Sie koordinieren noch keine Besuche.', 'Visit': 'Besuch',
        'Visiting professor': 'Gastprofessor/in', 'Agenda items': 'Programmpunkte', 'Exchange terms': 'Austauschbedingungen', 'Double-degree terms': 'Doppelabschluss-Bedingungen',
        'Agreement title': 'Titel der Vereinbarung', 'Cooperation agreement': 'Kooperationsvereinbarung', 'Host faculty': 'Gastfakultät', 'Host university': 'Gastuniversität',
        'Date and time': 'Datum und Uhrzeit', 'Activity type': 'Aktivitätsart', 'Purpose': 'Zweck', 'Dates': 'Zeitraum', 'Agreement': 'Vereinbarung', 'Request a visit to GIU': 'Besuch an der GIU anfragen',
        "The agreement's coordinator is notified. Calls": 'Der/die Koordinator/in der Vereinbarung wird benachrichtigt. Ruft auf', 'Send request': 'Anfrage senden', 'My visits to GIU': 'Meine Besuche an der GIU',
        'Open a visit to see its agenda.': 'Öffnen Sie einen Besuch, um sein Programm zu sehen.', 'You have no visits yet. Use "Request a visit" to ask for one.': 'Sie haben noch keine Besuche. Nutzen Sie „Besuch anfragen“.',
        'Hosting arrangements': 'Unterbringung', 'Travel arrangements': 'Reiseorganisation', 'Tuition arrangement': 'Studiengebühren-Regelung', 'Accommodation': 'Unterkunft', 'Travel': 'Reise', 'Funding': 'Finanzierung',
        // ---- opportunities / applications ----
        'Create short program': 'Kurzprogramm erstellen', 'Eligible programs': 'Zugelassene Programme', 'Back to opportunities': 'Zurück zu den Angeboten', 'Add': 'Hinzufügen',
        'No program is eligible yet, so no student can apply. Add at least one.': 'Noch kein Programm ist zugelassen, daher kann sich niemand bewerben. Fügen Sie mindestens eines hinzu.',
        'Opportunities': 'Angebote', 'Set eligible programs (Component 3) and review applications (Component 4).': 'Zugelassene Programme festlegen (Komponente 3) und Bewerbungen prüfen (Komponente 4).',
        'All types': 'Alle Typen', 'Window': 'Zeitfenster', 'Capacity': 'Kapazität', 'Applications': 'Bewerbungen', 'Seat quota': 'Platzkontingent', 'Applications open': 'Bewerbung ab', 'Applications close': 'Bewerbung bis',
        'Upcoming': 'Bevorstehend', 'Past': 'Vergangen', 'You have': 'Sie haben', 'Mark all as read': 'Alle als gelesen markieren', 'Unread only': 'Nur ungelesene', 'No notifications to show.': 'Keine Benachrichtigungen vorhanden.',
        'Mark read': 'Als gelesen markieren', 'read': 'gelesen', 'Send': 'Senden', 'Recipient': 'Empfänger/in', 'Only opportunities whose application window is open today are shown.': 'Es werden nur Angebote angezeigt, deren Bewerbungsfenster heute geöffnet ist.',
        'All open': 'Alle offenen', 'Opportunity': 'Angebot', 'Location': 'Ort', 'Closes': 'Schließt', 'Seats left': 'Freie Plätze', 'Details': 'Details', 'Apply': 'Bewerben',
        'Applications are not open for this opportunity right now.': 'Für dieses Angebot sind derzeit keine Bewerbungen möglich.', 'Message / motivation (optional)': 'Nachricht / Motivation (optional)',
        'Submit application': 'Bewerbung absenden', 'What you are still missing': 'Was Ihnen noch fehlt', '✔ You have every required course and skill.': '✔ Sie haben alle erforderlichen Kurse und Fähigkeiten.',
        'Add these in': 'Ergänzen Sie diese unter', '. Your program must also be eligible.': '. Ihr Programm muss außerdem zugelassen sein.', '. Only pending applications can be withdrawn.': '. Nur ausstehende Bewerbungen können zurückgezogen werden.',
        'Find opportunities': 'Angebote finden', 'You have not applied to anything yet.': 'Sie haben sich noch nirgends beworben.', 'Applied': 'Beworben am', 'Decision': 'Entscheidung', 'Next interview': 'Nächstes Gespräch', 'Withdraw': 'Zurückziehen',
        'No applications for this opportunity yet.': 'Noch keine Bewerbungen für dieses Angebot.', 'Accept': 'Annehmen', 'Reject': 'Ablehnen', 'Interview date': 'Gesprächsdatum', 'Time': 'Uhrzeit', 'Mode': 'Modus',
        'Schedule interview': 'Gespräch planen', 'Participation start': 'Teilnahmebeginn', 'Create participation': 'Teilnahme anlegen', 'Programs you were accepted to (': 'Programme, für die Sie angenommen wurden (',
        'Submit topic': 'Thema einreichen', 'You are the topic provider. Calls': 'Sie sind der/die Themengeber/in. Ruft auf', 'Submit a thesis topic ': 'Thema einreichen',
        // ---- reports / research ----
        'Fill rates of open opportunities': 'Auslastung der offenen Angebote', 'Accepted applications compared with capacity (': 'Angenommene Bewerbungen im Vergleich zur Kapazität (',
        'There are no open opportunities.': 'Es gibt keine offenen Angebote.', 'Accepted / capacity': 'Angenommen / Kapazität', 'Fill rate': 'Auslastung', 'Activity per partner university (': 'Aktivität je Partneruniversität (',
        'You become the Principal Investigator. Calls': 'Sie werden Projektleiter/in (PI). Ruft auf', 'Create project': 'Projekt erstellen', 'Projects you take part in as a GIU academic.': 'Projekte, an denen Sie als GIU-Akademiker/in teilnehmen.',
        'You are not part of any research project yet.': 'Sie nehmen noch an keinem Forschungsprojekt teil.', 'My role': 'Meine Rolle', 'Partner professors': 'Partnerprofessor/innen', 'Join a project': 'Projekt beitreten',
        'Join project': 'Beitreten', 'My projects': 'Meine Projekte', 'Research project': 'Forschungsprojekt', 'Research agreement (optional)': 'Forschungsvereinbarung (optional)',
        // ---- student profile ----
        'No student profile was found for your account. Ask the System Admin to check your student record.': 'Für Ihr Konto wurde kein Studierendenprofil gefunden. Bitten Sie den Systemadministrator, Ihren Datensatz zu prüfen.',
        'Academic record': 'Studienleistungen', 'Update my profile': 'Mein Profil aktualisieren', 'Fill only what you want to change; empty fields keep their current value.': 'Füllen Sie nur aus, was Sie ändern möchten; leere Felder behalten ihren Wert.',
        'Save changes': 'Änderungen speichern', 'None recorded yet.': 'Noch nichts erfasst.', 'No skills added yet.': 'Noch keine Fähigkeiten hinzugefügt.', 'Add skill': 'Fähigkeit hinzufügen',
        'Student number': 'Matrikelnummer', 'Current semester': 'Aktuelles Semester', 'GPA': 'Notendurchschnitt (GPA)', 'GPA (German scale)': 'Notendurchschnitt (deutsche Skala)', 'Language level': 'Sprachniveau', 'CV': 'Lebenslauf',
        'Grade meter': 'Noten-Meter', 'German scale: lower is better (0.7 = best)': 'Deutsche Skala: niedriger ist besser (0,7 = beste Note)', 'Skills': 'Fähigkeiten',
        // ---- values that come from the database ----
        'Pending': 'Ausstehend', 'Accepted': 'Angenommen', 'Rejected': 'Abgelehnt', 'Approved': 'Genehmigt', 'Completed': 'Abgeschlossen', 'Scheduled': 'Geplant', 'Closed': 'Geschlossen', 'Planned': 'Geplant',
        'Online': 'Online', 'Yes': 'Ja', 'No': 'Nein', 'Open': 'Offen', 'Unread': 'Ungelesen', 'Read': 'Gelesen', 'Workshop': 'Workshop', 'Short Program': 'Kurzprogramm', 'Thesis Topic': 'Abschlussarbeitsthema',
        'Mobility Program': 'Mobilitätsprogramm', 'Researcher': 'Forscher/in', 'Principal Investigator': 'Projektleiter/in (PI)', 'Normal': 'Normal', 'Winter': 'Winter', 'Summer': 'Sommer', 'Exchange': 'Austausch',
        'Assistant Professor': 'Juniorprofessor/in', 'Associate Professor': 'Außerplanmäßige/r Professor/in', 'Lecture': 'Vorlesung', 'Technical': 'Technisch', 'Academic': 'Akademisch', 'Scholarship': 'Stipendium',
        'Status Change': 'Statusänderung', 'Deadline': 'Frist', 'Offer': 'Angebot', 'Approval': 'Genehmigung', 'Visit Agenda': 'Besuchsprogramm', 'General': 'Allgemein'
    };

    // word-by-word fallback for table headers (column names come straight from SQL)
    var WORDS = {
        id: 'ID', name: 'Name', full: 'Vollständiger', date: 'Datum', time: 'Uhrzeit', start: 'Beginn', end: 'Ende', status: 'Status', type: 'Typ', title: 'Titel', email: 'E-Mail', phone: 'Telefon',
        student: 'Student/in', students: 'Studierende', no: 'Nr.', number: 'Anzahl', of: 'von', app: 'Bewerbung', application: 'Bewerbung', applications: 'Bewerbungen', opportunity: 'Angebot', opportunities: 'Angebote',
        program: 'Programm', programs: 'Programme', department: 'Fachbereich', faculty: 'Fakultät', university: 'Universität', partner: 'Partner', professor: 'Professor/in', visiting: 'Gast-', visit: 'Besuch', visits: 'Besuche',
        agreement: 'Vereinbarung', agreements: 'Vereinbarungen', agenda: 'Programm', activity: 'Aktivität', activities: 'Aktivitäten', total: 'Gesamt', role: 'Rolle', my: 'Meine', current: 'Aktuelles', semester: 'Semester',
        language: 'Sprach-', level: 'Niveau', cv: 'Lebenslauf', gpa: 'GPA', course: 'Kurs', courses: 'Kurse', skill: 'Fähigkeit', skills: 'Fähigkeiten', required: 'Erforderliche', description: 'Beschreibung', location: 'Ort',
        mode: 'Modus', capacity: 'Kapazität', remaining: 'Verbleibende', seats: 'Plätze', days: 'Tage', deadline: 'Frist', closing: 'Ende', open: 'Beginn', close: 'Ende', decision: 'Entscheidung', interview: 'Gespräch',
        next: 'Nächstes', research: 'Forschung', project: 'Projekt', projects: 'Projekte', supervisor: 'Betreuer/in', provider: 'Anbieter', topic: 'Thema', thesis: 'Abschlussarbeit', category: 'Kategorie', message: 'Nachricht',
        read: 'Gelesen', unread: 'Ungelesen', notif: 'Benachr.', timestamp: 'Zeitpunkt', sender: 'Absender', fill: 'Auslastung', percentage: 'Prozent', accepted: 'Angenommen', rejected: 'Abgelehnt', pending: 'Ausstehend',
        active: 'Aktive', accounts: 'Konten', persons: 'Personen', agency: 'Agentur', amount: 'Betrag', country: 'Land', city: 'Stadt', year: 'Jahr', mobility: 'Mobilität', host: 'Gast-', sending: 'Entsendende',
        credits: 'Credits', transferred: 'Angerechnete', outcome: 'Ergebnis', outcomes: 'Ergebnisse', expected: 'Erwartete', funding: 'Finanzierung', info: 'Info', rank: 'Rang', score: 'Punktzahl', match: 'Übereinstimmung',
        matched: 'Übereinstimmende', change: 'Änderung', previous: 'Vorjahr', from: 'von', co: 'Co-', giu: 'GIU', academic: 'Akademiker/in', accommodation: 'Unterkunft', travel: 'Reise', hosting: 'Unterbringung',
        arrangements: 'Regelungen', conditions: 'Bedingungen', eligibility: 'Zulassung', eligible: 'Zugelassene', requirement: 'Anforderung', missing: 'Fehlende', prerequisite: 'Voraussetzung', audience: 'Zielgruppe', urgency: 'Dringlichkeit',
        reference: 'Referenz', relevant: 'Relevante', dates: 'Termine', timing: 'Zeitplan', duration: 'Dauer', uploaded: 'Hochgeladene', documents: 'Dokumente', has: 'Hat', login: 'Login', seq: 'Nr.', field: 'Fachgebiet',
        fields: 'Fachgebiete', areas: 'Bereiche', shared: 'Gemeinsame', output: 'Ergebnis', outputs: 'Ergebnisse', rate: 'Quote', per: 'je', by: 'nach', is: 'ist', provider_: 'Anbieter', company: 'Firma', offered: 'Angeboten',
        contact: 'Kontakt', account: 'Konto', picture: 'Bild', created: 'Erstellt', updated: 'Aktualisiert', first: 'Vorname', last: 'Nachname', address: 'Adresse', rankings: 'Rangliste'
    };

    // sentences with changing parts (names, numbers)
    function roleList(s) { return s.split(/\s*,\s*/).map(function (r) { return DICT[r] || r; }).join(', '); }
    var PATTERNS = [
        [/^Hello, (.+)$/, function (m) { return 'Hallo, ' + m[1]; }],
        [/^You are signed in as: (.+?)\. Pick a card below to get started\.$/, function (m) { return 'Sie sind angemeldet als: ' + roleList(m[1]) + '. Wählen Sie unten eine Karte, um loszulegen.'; }],
        [/^(.+?) · (.+)$/, function (m) { return (DICT[m[1]] && DICT[m[2]]) ? DICT[m[1]] + ' · ' + DICT[m[2]] : null; }],
        [/^unread notification\(s\)\.$/, function () { return 'ungelesene Benachrichtigung(en).'; }],
        [/^(\d+) of (\d+) people cannot log in yet\.$/, function (m) { return m[1] + ' von ' + m[2] + ' Personen können sich noch nicht anmelden.'; }],
        [/^of (\d+) people cannot log in yet\.$/, function (m) { return 'von ' + m[1] + ' Personen können sich noch nicht anmelden.'; }],
        [/^Showing (\d+) (.+)$/, function (m) { return m[1] + ' ' + m[2] + ' angezeigt'; }]
    ];

    var lang = 'en';
    try { lang = localStorage.getItem('giu.lang') || 'en'; } catch (e) { }
    if (lang !== 'de') lang = 'en';

    function norm(s) { return s.replace(/\s+/g, ' ').trim(); }
    function translate(text) {
        var key = norm(text);
        if (!key) return null;
        var hit = DICT[key];
        if (hit == null) {
            for (var i = 0; i < PATTERNS.length; i++) {
                var m = key.match(PATTERNS[i][0]);
                if (m) { var r = PATTERNS[i][1](m); if (r) { hit = r; break; } }
            }
        }
        if (hit == null) return null;
        var lead = text.match(/^\s*/)[0], trail = text.match(/\s*$/)[0];
        return lead + hit + trail;
    }
    function translateHeader(text) {         // "App date" -> "Bewerbung Datum"
        var parts = norm(text).split(' ');
        var out = parts.map(function (w) { var k = w.toLowerCase(); return WORDS[k] || null; });
        if (out.some(function (x) { return x === null; })) return null;
        return out.join(' ');
    }

    var SKIP = { SCRIPT: 1, STYLE: 1, TEXTAREA: 1, CODE: 1, PRE: 1 };
    function eachText(root, fn) {
        var w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {
            acceptNode: function (n) {
                var p = n.parentNode;
                if (!p || SKIP[p.nodeName] || (p.closest && p.closest('[data-no-i18n]'))) return NodeFilter.FILTER_REJECT;
                return NodeFilter.FILTER_ACCEPT;
            }
        });
        var list = [], n; while ((n = w.nextNode())) list.push(n);
        list.forEach(fn);
    }
    var ATTRS = ['placeholder', 'title', 'aria-label'];
    function apply(root) {
        root = root || document.body;
        eachText(root, function (node) {
            if (node.__en === undefined) node.__en = node.nodeValue;
            if (lang === 'de') {
                var r = translate(node.__en);
                if (norm(node.__en) === 'Open' && /^(A|BUTTON)$/.test(node.parentNode.nodeName)) r = node.__en.replace('Open', 'Öffnen');
                if (r == null && node.parentNode && node.parentNode.nodeName === 'TH') {
                    var h = translateHeader(node.__en); if (h) r = h;
                }
                node.nodeValue = r != null ? r : node.__en;
            } else { node.nodeValue = node.__en; }
        });
        root.querySelectorAll('[placeholder],[title],[aria-label]').forEach(function (el) {
            ATTRS.forEach(function (a) {
                if (!el.hasAttribute(a)) return;
                var store = 'data-en-' + a;
                if (!el.hasAttribute(store)) el.setAttribute(store, el.getAttribute(a));
                var en = el.getAttribute(store);
                var r = lang === 'de' ? translate(en) : null;
                el.setAttribute(a, r != null ? r.trim() : en);
            });
        });
    }
    function setLang(l) {
        lang = l === 'de' ? 'de' : 'en';
        try { localStorage.setItem('giu.lang', lang); } catch (e) { }
        document.documentElement.lang = lang;
        apply(document.body);
        document.title = lang === 'de' ? translateTitle(document.__enTitle) : document.__enTitle;
        markFlags();
    }
    function translateTitle(t) {
        var i = t.lastIndexOf(' - ');
        if (i < 0) return t;
        var left = t.slice(0, i), r = translate(left);
        return (r != null ? r.trim() : left) + t.slice(i);
    }
    function markFlags() {
        document.querySelectorAll('[data-lang-set]').forEach(function (b) {
            var on = b.getAttribute('data-lang-set') === lang;
            b.classList.toggle('active', on); b.setAttribute('aria-pressed', on);
        });
    }

    /* ------------------------------------------------------------------
       2. COUNT-UP (numbers, GPA / grades, fill-rate bars)
       ------------------------------------------------------------------ */
    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    function ease(t) { return 1 - Math.pow(1 - t, 3); }
    function countUp(el, to, decimals, suffix, ms, done) {
        if (reduce) { if (done) done(); return; }
        var start = null, final = el.textContent;
        function step(ts) {
            if (start === null) start = ts;
            var p = Math.min((ts - start) / ms, 1);
            el.textContent = (to * ease(p)).toFixed(decimals) + (suffix || '');
            if (p < 1) requestAnimationFrame(step);
            else { el.textContent = final; if (done) done(); }
        }
        el.textContent = (0).toFixed(decimals) + (suffix || '');
        requestAnimationFrame(step);
    }
    function whenVisible(el, fn) {
        if (!('IntersectionObserver' in window)) { fn(); return; }
        var io = new IntersectionObserver(function (es) {
            es.forEach(function (e) { if (e.isIntersecting) { io.disconnect(); fn(); } });
        }, { threshold: 0.35 });
        io.observe(el);
    }
    function initCounters() {
        // 2a) dashboard numbers
        document.querySelectorAll('.stat-value, .stat-value-sm').forEach(function (el) {
            var txt = el.textContent.trim();
            if (!/^\d+(\.\d+)?$/.test(txt)) return;
            var dec = (txt.split('.')[1] || '').length;
            whenVisible(el, function () { countUp(el, parseFloat(txt), dec, '', 1300); });
        });
        // 2b) GPA / grade  (German scale: 0.7 = best ... 5.0 = worst)
        document.querySelectorAll('dt').forEach(function (dt) {
            var label = (dt.__en !== undefined ? dt.__en : dt.textContent).trim();
            if (label !== 'GPA') return;
            var dd = dt.nextElementSibling; if (!dd || dd.nodeName !== 'DD') return;
            var txt = dd.textContent.trim();
            if (!/^\d+(\.\d+)?$/.test(txt)) return;
            var gpa = parseFloat(txt);
            dd.classList.add('gpa-value');
            var meter = document.createElement('div');
            meter.className = 'grade-meter';
            meter.innerHTML = '<div class="grade-meter-bar"><span></span></div><small class="text-muted">German scale: lower is better (0.7 = best)</small>';
            dd.appendChild(meter);
            var pct = Math.max(4, Math.min(100, ((5 - gpa) / (5 - 0.7)) * 100));
            whenVisible(dd, function () {
                var span = meter.querySelector('span');
                requestAnimationFrame(function () { span.style.width = pct + '%'; });
                // count the number up: replace only the first text node so the meter stays
                var first = dd.firstChild; var holder = document.createElement('span'); holder.className = 'gpa-number';
                holder.textContent = txt; dd.replaceChild(holder, first);
                countUp(holder, gpa, (txt.split('.')[1] || '').length, '', 1700, function () {
                    dd.classList.add('gpa-done');
                    if (gpa <= 1.7) confetti(dd);      // 1.7 or better = a great grade: small celebration
                });
            });
        });
        apply(document.body);   // translate the meter caption just added
        // 2c) fill-rate progress bars
        document.querySelectorAll('.progress-bar').forEach(function (bar) {
            var w = bar.style.width, txt = bar.textContent.trim(), m = txt.match(/^(\d+(\.\d+)?)%$/);
            bar.style.width = '0%'; bar.style.transition = reduce ? 'none' : 'width 1.3s cubic-bezier(.2,.8,.2,1)';
            whenVisible(bar, function () {
                requestAnimationFrame(function () { bar.style.width = w; });
                if (m) countUp(bar, parseFloat(m[1]), (m[1].split('.')[1] || '').length, '%', 1300);
            });
        });
    }

    /* ------------------------------------------------------------------
       3. EXTRAS: confetti, loading bar, reveal, back-to-top
       ------------------------------------------------------------------ */
    var COLORS = ['#111111', '#dd0000', '#ffce00', '#ffffff'];
    function confetti(origin) {
        if (reduce) return;
        var cv = document.createElement('canvas');
        cv.className = 'confetti-canvas';
        cv.width = window.innerWidth; cv.height = window.innerHeight;
        document.body.appendChild(cv);
        var ctx = cv.getContext('2d'), r = origin && origin.getBoundingClientRect ? origin.getBoundingClientRect() : null;
        var ox = r ? r.left + r.width / 2 : cv.width / 2, oy = r ? r.top + r.height / 2 : cv.height / 3;
        var parts = [];
        for (var i = 0; i < 110; i++) {
            var a = Math.random() * Math.PI * 2, s = 4 + Math.random() * 9;
            parts.push({
                x: ox, y: oy, vx: Math.cos(a) * s, vy: Math.sin(a) * s - 5, w: 6 + Math.random() * 7, h: 4 + Math.random() * 6,
                c: COLORS[i % COLORS.length], rot: Math.random() * 6, vr: (Math.random() - .5) * .4
            });
        }
        var t0 = performance.now();
        (function frame(now) {
            ctx.clearRect(0, 0, cv.width, cv.height);
            parts.forEach(function (p) {
                p.vy += .28; p.vx *= .992; p.x += p.vx; p.y += p.vy; p.rot += p.vr;
                ctx.save(); ctx.translate(p.x, p.y); ctx.rotate(p.rot); ctx.fillStyle = p.c;
                ctx.fillRect(-p.w / 2, -p.h / 2, p.w, p.h);
                if (p.c === '#ffffff') { ctx.strokeStyle = '#111'; ctx.lineWidth = 1; ctx.strokeRect(-p.w / 2, -p.h / 2, p.w, p.h); }
                ctx.restore();
            });
            if (now - t0 < 2600) requestAnimationFrame(frame); else cv.remove();
        })(t0);
    }
    window.GIU = { confetti: confetti, lang: function () { return lang; }, apply: apply };

    function initLoadingBar() {
        var bar = document.createElement('div'); bar.className = 'page-loader'; document.body.appendChild(bar);
        document.addEventListener('click', function (e) {
            var a = e.target.closest && e.target.closest('a[href]');
            if (!a || a.target === '_blank' || e.ctrlKey || e.metaKey || e.shiftKey) return;
            var h = a.getAttribute('href');
            if (!h || h.charAt(0) === '#' || /^(mailto|tel|javascript):/.test(h) || a.hasAttribute('data-bs-toggle')) return;
            bar.classList.remove('done'); bar.classList.add('run');
        });
        document.addEventListener('submit', function () { bar.classList.remove('done'); bar.classList.add('run'); });
        window.addEventListener('pageshow', function () { bar.classList.remove('run'); });
    }
    function initReveal() {
        if (!('IntersectionObserver' in window) || reduce) return;
        var els = document.querySelectorAll('.card:not(.role-card):not(.stat-card):not(.auth-card), .section-label');
        var io = new IntersectionObserver(function (es) {
            es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } });
        }, { threshold: 0.08 });
        els.forEach(function (el) { el.classList.add('reveal'); io.observe(el); });
    }
    function initBackToTop() {
        var b = document.createElement('button');
        b.type = 'button'; b.className = 'to-top'; b.title = 'Back to top'; b.setAttribute('aria-label', 'Back to top'); b.textContent = '↑';
        b.addEventListener('click', function () { window.scrollTo({ top: 0, behavior: reduce ? 'auto' : 'smooth' }); });
        document.body.appendChild(b);
        window.addEventListener('scroll', function () { b.classList.toggle('show', window.scrollY > 500); }, { passive: true });
    }
    function initSuccessConfetti() {
        var ok = document.querySelector('.alert-success');
        if (ok) setTimeout(function () { confetti(ok); }, 250);
    }
    function initCookieNotice() {
        try { if (localStorage.getItem('giu.cookies') === 'ok') return; } catch (e) { return; }
        var d = document.createElement('div'); d.className = 'cookie-note'; d.setAttribute('role', 'dialog'); d.setAttribute('aria-label', 'Cookies');
        d.innerHTML = '<span class="ck">🍪</span><span>We use one essential cookie to keep you logged in, and your browser remembers your language and sound settings. No tracking, no ads.</span>' +
            '<span class="cookie-actions"><a href="#" data-bs-toggle="modal" data-bs-target="#privacyModal">Privacy Policy</a><button type="button" class="btn btn-sm btn-primary">Got it</button></span>';
        document.body.appendChild(d);
        apply(d);
        d.querySelector('button').addEventListener('click', function () {
            try { localStorage.setItem('giu.cookies', 'ok'); } catch (e) { }
            d.classList.add('out'); setTimeout(function () { d.remove(); }, 350);
        });
    }

    /* ------------------------------------------------------------------ */
    function init() {
        document.__enTitle = document.title;
        document.documentElement.lang = lang;
        document.querySelectorAll('[data-lang-set]').forEach(function (b) {
            b.addEventListener('click', function () { setLang(b.getAttribute('data-lang-set')); });
        });
        markFlags();
        initCounters();          // (also runs apply)
        apply(document.body);
        if (lang === 'de') document.title = translateTitle(document.__enTitle);
        initLoadingBar(); initReveal(); initBackToTop(); initSuccessConfetti(); initCookieNotice();
        // keep translating things that appear later (toasts, validation messages)
        if ('MutationObserver' in window) {
            var busy = false;
            new MutationObserver(function (ms) {
                if (lang !== 'de' || busy) return;
                busy = true;
                ms.forEach(function (m) { m.addedNodes.forEach(function (n) { if (n.nodeType === 1) apply(n); }); });
                busy = false;
            }).observe(document.body, { childList: true, subtree: true });
        }
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else init();
})();