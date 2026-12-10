// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Instant Feedback';

  @override
  String get language => 'Sprache wählen';

  @override
  String get searchHint => 'Firma oder Ort eingeben';

  @override
  String get allCategories => 'Alle';

  @override
  String get noCompanies => 'Kein Ort gefunden';

  @override
  String get addCompany => 'Diesen Ort hinzufügen';

  @override
  String get companyName => 'Firmenname';

  @override
  String get category => 'Kategorie';

  @override
  String get street => 'Strasse und Nummer';

  @override
  String get postalCode => 'Postleitzahl';

  @override
  String get city => 'Ort';

  @override
  String get requiredField => 'Pflichtfeld';

  @override
  String get mapAttribution =>
      'Die Adresse wird mit OpenStreetMap geprüft. © OpenStreetMap-Mitwirkende';

  @override
  String get addressNotFound =>
      'Diese Adresse wurde auf der Karte nicht gefunden';

  @override
  String get save => 'Speichern';

  @override
  String get giveFeedback => 'Feedback geben';

  @override
  String get noFeedback => 'Noch hat niemand etwas gesagt';

  @override
  String get overallRating => 'Gesamtbewertung';

  @override
  String get commentLabel => 'Kommentar (optional)';

  @override
  String get send => 'Feedback senden';

  @override
  String get ratingRequired => 'Bitte wähle eine Sternebewertung';

  @override
  String get thankYou => 'Danke!';

  @override
  String get done => 'Zurück';

  @override
  String get loadError => 'Etwas ist schiefgelaufen. Prüfe deine Verbindung.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get companyNotFound => 'Diese Firma existiert nicht';

  @override
  String stars(int count) {
    return '$count von 5 Sternen';
  }

  @override
  String get search => 'Suchen';

  @override
  String get browseByCategory => 'ODER NACH KATEGORIE STÖBERN';

  @override
  String get noCompaniesHint =>
      'Prüfe die Schreibweise oder füge den Ort selbst hinzu.';

  @override
  String get noFeedbackHint => 'Sei der Erste und sag, wie es war.';

  @override
  String get next => 'Weiter';

  @override
  String get skip => 'Überspringen';

  @override
  String stepOf(int step, int total) {
    return '$step von $total';
  }

  @override
  String get ratingWord1 => 'Schlecht.';

  @override
  String get ratingWord2 => 'Schwach.';

  @override
  String get ratingWord3 => 'Okay.';

  @override
  String get ratingWord4 => 'Gut.';

  @override
  String get ratingWord5 => 'Super!';

  @override
  String get ratingQuestion => 'Wie war es?';

  @override
  String get starsOnly => 'Nur Sterne';

  @override
  String get ratingHint => 'Ziehen oder tippen';

  @override
  String get veryBad => 'Sehr schlecht';

  @override
  String get bad => 'Schlecht';

  @override
  String get okay => 'Okay';

  @override
  String get good => 'Gut';

  @override
  String get excellent => 'Ausgezeichnet';

  @override
  String get commentTitle => 'Möchtest du uns noch etwas sagen?';

  @override
  String reached(String name) {
    return 'Dein Feedback hat $name erreicht.';
  }

  @override
  String get anonymous => 'Anonym';

  @override
  String ratings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bewertungen',
      one: '1 Bewertung',
    );
    return '$_temp0 · neueste zuerst';
  }

  @override
  String get nearby => 'In der Nähe';

  @override
  String get all => 'Alle';

  @override
  String get scanTag => 'NFC-Tag scannen';

  @override
  String get scanTitle => 'Halte dein Handy an den Tag';

  @override
  String get scanHint =>
      'Das Feedback-Formular des Ortes öffnet sich von selbst.';

  @override
  String get nfcUnavailable =>
      'NFC ist auf diesem Gerät nicht verfügbar oder ausgeschaltet.';

  @override
  String get nfcUnknownTag => 'Dieser Tag gehört nicht zu Instant Feedback.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountTitle => 'Konto wirklich löschen?';

  @override
  String get deleteAccountText =>
      'Dein Name, deine E-Mail und deine Punkte werden endgültig gelöscht. Bereits gesendete Bewertungen bleiben, ohne deinen Namen.';

  @override
  String get deleteForever => 'Löschen';

  @override
  String get accountDeleted => 'Dein Konto wurde gelöscht.';

  @override
  String get scanCardHint => 'Halte dein Handy an den Tag an der Kasse';

  @override
  String get findPlace => 'Ort finden';

  @override
  String get newFeedback => 'Feedback geben';

  @override
  String places(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Orte',
      one: '1 Ort',
    );
    return '$_temp0';
  }

  @override
  String get noPlacesYet =>
      'Hier gibt es noch keine Orte. Füge einen über die Suche hinzu.';

  @override
  String get noRatingYet => 'Noch keine Bewertungen';

  @override
  String get tapToRate => 'Tippe auf einen Stern zum Bewerten';

  @override
  String get allowLocation => 'Meinen Standort anzeigen';

  @override
  String get locationDenied =>
      'Der Standort ist nicht verfügbar. Die Karte bleibt, wo sie ist.';

  @override
  String get rewards => 'Prämien';

  @override
  String get profile => 'Profil';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signOut => 'Abmelden';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get haveAccount => 'Ich habe bereits ein Konto';

  @override
  String get noAccount => 'Neues Konto erstellen';

  @override
  String get accountHint =>
      'Ein Konto ist optional. Es wird gebraucht, um deine Punkte zu behalten und deinen Namen zu zeigen.';

  @override
  String get displayName => 'Name';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get passwordTooShort => 'Mindestens 8 Zeichen';

  @override
  String get wrongLogin => 'E-Mail oder Passwort falsch';

  @override
  String get emailTaken => 'Diese E-Mail ist bereits registriert';

  @override
  String get checkFields => 'Bitte prüfe deine Eingaben';

  @override
  String get points => 'Punkte';

  @override
  String get pointsRule =>
      '10 Punkte pro bestätigtem Feedback, einmal pro Ort innerhalb von 24 Stunden';

  @override
  String get demoNotice =>
      'Prototyp: Die Punkte sind fiktiv, haben keinen Wert und können nicht eingelöst werden.';

  @override
  String get map => 'Karte';

  @override
  String memberSince(String date) {
    return 'Mitglied seit $date';
  }

  @override
  String get feedbackLabel => 'Feedback';

  @override
  String get myRewards => 'Meine Punkte';

  @override
  String get privacy => 'Datenschutz & Daten';

  @override
  String get privacyText =>
      'Dein Name und deine E-Mail werden für dein Konto gespeichert. Feedback, das du angemeldet sendest, wird mit dem Konto verknüpft, um Punkte zu zählen. Dein Name ist nur bei Bewertungen öffentlich, bei denen du ihn zeigen wolltest; diese Wahl gilt als Standard für neue Bewertungen. Du kannst deinen Namen bei jeder gesendeten Bewertung unter Mein Feedback zeigen oder verbergen. Dein Standort wird zum Sortieren der Orte verwendet und nicht gespeichert.';

  @override
  String get showName => 'Meinen Namen zeigen';

  @override
  String get nameShown => 'Neue Bewertungen zeigen deinen Namen';

  @override
  String get nameHidden => 'Du bleibst anonym';

  @override
  String get noNewPoints =>
      'Keine neuen Punkte: Dieser Ort wurde kürzlich schon gezählt.';

  @override
  String get notApproved =>
      'Dein Kommentar hat die automatische Prüfung nicht bestanden, deshalb wird er nicht veröffentlicht und bringt keine Punkte.';

  @override
  String get reviewNameShown => 'Name sichtbar';

  @override
  String get reviewNameHidden => 'Anonym';

  @override
  String get optionalStep => 'Optional';

  @override
  String get guestPointsHint =>
      'Als Gast werden deine Punkte nur auf diesem Handy gespeichert. Erstelle ein Konto, um sie zu sichern.';

  @override
  String get myFeedback => 'Mein Feedback';

  @override
  String get noMyFeedback => 'Du hast noch kein Feedback gesendet';

  @override
  String get noMyFeedbackHint => 'Dein gesendetes Feedback erscheint hier.';

  @override
  String get historyOnPhone =>
      'Ohne Konto wird dieser Verlauf nur auf diesem Handy gespeichert.';

  @override
  String get nameOnThis =>
      'Dein Name wird gezeigt. Tippe, um ihn zu verbergen.';

  @override
  String get anonymousOnThis => 'Anonym. Tippe, um deinen Namen zu zeigen.';

  @override
  String get statusRejected =>
      'Nicht veröffentlicht: automatische Prüfung nicht bestanden';

  @override
  String get statusUnderReview =>
      'Verborgen: von anderen Nutzern gemeldet, in Prüfung';

  @override
  String pointsOnThis(int points) {
    return '+$points Punkte';
  }

  @override
  String get report => 'Melden';

  @override
  String get reportTitle => 'Warum meldest du diese Bewertung?';

  @override
  String get reportSpam => 'Spam oder Werbung';

  @override
  String get reportOffensive => 'Beleidigend oder missbräuchlich';

  @override
  String get reportFalse => 'Falsch oder nicht über diesen Ort';

  @override
  String get reportOther => 'Anderer Grund';

  @override
  String get reportThanks => 'Danke. Deine Meldung ist eingegangen.';

  @override
  String get reportOwn => 'Du kannst deine eigene Bewertung nicht melden.';

  @override
  String get welcomeTitle => 'Sag Orten, wie es war';

  @override
  String get welcomeTagline => 'Bewerte Orte. Sei du selbst.';

  @override
  String get getStarted => 'Los geht\'s';

  @override
  String get continueAsGuest => 'Ohne Konto weiter';

  @override
  String get welcomeBack => 'Willkommen zurück';

  @override
  String get reviewsTab => 'Bewertungen';

  @override
  String get voiceTab => 'Stimme';

  @override
  String get saveReview => 'Speichern';

  @override
  String get savedReview => 'Gespeichert';

  @override
  String get savedReviews => 'Gespeicherte Bewertungen';

  @override
  String get noSavedReviews => 'Noch nichts gespeichert';

  @override
  String get noSavedReviewsHint =>
      'Tippe bei einer Bewertung auf Speichern, um sie hier zu finden.';

  @override
  String get mapYou => 'Du bist hier';

  @override
  String get nameVisible => 'Name bei dieser Bewertung gezeigt';

  @override
  String get nameNotVisible => 'Anonyme Bewertung';

  @override
  String get profileSignedOut =>
      'Melde dich an oder erstelle ein Konto, um deine Punkte zu behalten und deinen Namen zu zeigen.';

  @override
  String get commentOptional => 'Optional.';

  @override
  String get voiceBrief => 'Sag es uns kurz. Bis zu 30 Sekunden.';

  @override
  String get giveVoice => 'Sprachfeedback geben';

  @override
  String get skipAndSend => 'Überspringen und senden';

  @override
  String get preferType => 'Lieber tippen?';

  @override
  String get speakTitle => 'Sag uns, wie es war.';

  @override
  String get tapToTalk => 'Zum Sprechen tippen';

  @override
  String get tapToStop => 'Zum Stoppen tippen';

  @override
  String get voiceBecomesText =>
      'Deine Stimme wird zu Text. Die Aufnahme wird gleich danach gelöscht.';

  @override
  String get checkWords => 'Prüfe deine Worte.';

  @override
  String get checkWordsHint =>
      'Hast du das gesagt? Ändere, was wir falsch verstanden haben.';

  @override
  String get writeTitle => 'Schreibe deinen Kommentar.';

  @override
  String get writeHint => 'Optional. Bis zu 500 Zeichen.';

  @override
  String get transcriptHint => 'Schreib deinen Kommentar hier.';

  @override
  String get recordAgain => 'Erneut aufnehmen';

  @override
  String get companyReadsText =>
      'Das Unternehmen liest diesen Text, nie die Aufnahme. Das Audio wird gleich nach der Umwandlung in Text gelöscht.';

  @override
  String get sendIt => 'Absenden';

  @override
  String get micDenied =>
      'Wir können das Mikrofon nicht verwenden. Erlaube es in den Einstellungen oder schreib deinen Kommentar.';

  @override
  String get transcribing => 'Deine Stimme wird zu Text…';

  @override
  String get transcriptionError =>
      'Das hat nicht geklappt. Nimm nochmals auf oder schreib deinen Kommentar.';

  @override
  String get nothingHeard =>
      'Wir haben nichts gehört. Nimm nochmals auf oder schreib deinen Kommentar.';

  @override
  String get alreadySent =>
      'Du hast diesen Ort bereits bewertet. Nach 24 Stunden kannst du es wieder tun.';

  @override
  String get fromVoice => 'Gesprochen';

  @override
  String get noVoice => 'Noch kein Sprachfeedback';

  @override
  String get noVoiceHint => 'Gesprochene Kommentare erscheinen hier als Text.';

  @override
  String voiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gesprochene Kommentare',
      one: '1 gesprochener Kommentar',
    );
    return '$_temp0 · neueste zuerst';
  }

  @override
  String get youEarned => 'VERDIENT';

  @override
  String get pointsWord => 'Punkte';

  @override
  String pointsTotal(int count) {
    return '$count insgesamt';
  }

  @override
  String get backToHome => 'Zur Startseite';

  @override
  String get seeProfile => 'Mein Profil ansehen';

  @override
  String get keepPoints => 'Konto erstellen und Punkte behalten';
}
