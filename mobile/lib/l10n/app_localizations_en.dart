// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Instant Feedback';

  @override
  String get language => 'Language';

  @override
  String get searchHint => 'Type a company or place name';

  @override
  String get allCategories => 'All';

  @override
  String get noCompanies => 'No place found';

  @override
  String get addCompany => 'Add this place';

  @override
  String get companyName => 'Company name';

  @override
  String get category => 'Category';

  @override
  String get street => 'Street and number';

  @override
  String get postalCode => 'Postal code';

  @override
  String get city => 'City';

  @override
  String get requiredField => 'Required';

  @override
  String get mapAttribution =>
      'The address is checked with OpenStreetMap. © OpenStreetMap contributors';

  @override
  String get addressNotFound => 'This address was not found on the map';

  @override
  String get save => 'Save';

  @override
  String get giveFeedback => 'Give feedback';

  @override
  String get noFeedback => 'Nobody has said anything yet';

  @override
  String get overallRating => 'Overall rating';

  @override
  String get commentLabel => 'Comment (optional)';

  @override
  String get send => 'Submit feedback';

  @override
  String get ratingRequired => 'Please choose a star rating';

  @override
  String get thankYou => 'Thank you!';

  @override
  String get done => 'Back';

  @override
  String get loadError => 'Something went wrong. Check your connection.';

  @override
  String get retry => 'Retry';

  @override
  String get companyNotFound => 'This company does not exist';

  @override
  String stars(int count) {
    return '$count of 5 stars';
  }

  @override
  String get search => 'Search';

  @override
  String get browseByCategory => 'OR BROWSE BY CATEGORY';

  @override
  String get noCompaniesHint =>
      'Check the spelling, or add the place yourself.';

  @override
  String get noFeedbackHint => 'Be the first to say how it went.';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String stepOf(int step, int total) {
    return '$step of $total';
  }

  @override
  String get ratingWord1 => 'Bad.';

  @override
  String get ratingWord2 => 'Poor.';

  @override
  String get ratingWord3 => 'Okay.';

  @override
  String get ratingWord4 => 'Good.';

  @override
  String get ratingWord5 => 'Great!';

  @override
  String get ratingQuestion => 'How was it?';

  @override
  String get starsOnly => 'Stars only';

  @override
  String get ratingHint => 'Drag or tap';

  @override
  String get veryBad => 'Very bad';

  @override
  String get bad => 'Bad';

  @override
  String get okay => 'Okay';

  @override
  String get good => 'Good';

  @override
  String get excellent => 'Excellent';

  @override
  String get commentTitle => 'Do you want to tell us something more?';

  @override
  String reached(String name) {
    return 'Your feedback reached $name.';
  }

  @override
  String get anonymous => 'Anonymous';

  @override
  String ratings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '1 rating',
    );
    return '$_temp0 · most recent first';
  }

  @override
  String get nearby => 'Nearby';

  @override
  String get all => 'All';

  @override
  String get scanTag => 'Scan NFC tag';

  @override
  String get scanTitle => 'Hold your phone near the tag';

  @override
  String get scanHint => 'The feedback form of the place opens by itself.';

  @override
  String get nfcUnavailable =>
      'NFC is not available or is switched off on this device.';

  @override
  String get nfcUnknownTag => 'This tag does not belong to Instant Feedback.';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountText =>
      'Your name, email and points are deleted for good. Reviews you already sent stay, without your name.';

  @override
  String get deleteForever => 'Delete';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get scanCardHint => 'Tap your phone on the tag at the counter';

  @override
  String get findPlace => 'Find a place';

  @override
  String get newFeedback => 'Give feedback';

  @override
  String places(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get noPlacesYet => 'No places here yet. Add one from Search.';

  @override
  String get noRatingYet => 'No ratings yet';

  @override
  String get tapToRate => 'Tap a star to rate';

  @override
  String get allowLocation => 'Show my location';

  @override
  String get locationDenied =>
      'Location is not available. The map stays where it is.';

  @override
  String get rewards => 'Rewards';

  @override
  String get profile => 'Profile';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get createAccount => 'Create account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get noAccount => 'Create a new account';

  @override
  String get accountHint =>
      'An account is optional. It is needed to keep your points and to show your name.';

  @override
  String get displayName => 'Name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get wrongLogin => 'Wrong email or password';

  @override
  String get emailTaken => 'This email is already registered';

  @override
  String get checkFields => 'Please check what you typed';

  @override
  String get points => 'points';

  @override
  String get pointsRule =>
      '10 points per approved feedback, once per place within 24 hours';

  @override
  String get demoNotice =>
      'Prototype: points are fictional, have no value and cannot be redeemed.';

  @override
  String get map => 'Map';

  @override
  String memberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get feedbackLabel => 'feedback';

  @override
  String get myRewards => 'My points';

  @override
  String get privacy => 'Privacy & data';

  @override
  String get privacyText =>
      'Your name and email are stored for your account. Feedback sent while signed in is linked to it to count points. Your name is public only on reviews where you chose to show it; this choice sets the default for new reviews. You can show or hide your name on each sent review in My feedback. Your location is used to sort places and is not saved.';

  @override
  String get showName => 'Show my name';

  @override
  String get nameShown => 'New reviews show your name';

  @override
  String get nameHidden => 'You stay anonymous';

  @override
  String get noNewPoints =>
      'No new points: this place already counted recently.';

  @override
  String get notApproved =>
      'Your comment did not pass the automatic check, so it is not published and earns no points.';

  @override
  String get reviewNameShown => 'Name shown';

  @override
  String get reviewNameHidden => 'Anonymous';

  @override
  String get optionalStep => 'Optional';

  @override
  String get guestPointsHint =>
      'Points of a guest are saved only on this phone. Create an account to keep them safe.';

  @override
  String get myFeedback => 'My feedback';

  @override
  String get noMyFeedback => 'You have not sent any feedback yet';

  @override
  String get noMyFeedbackHint => 'Feedback you send appears here.';

  @override
  String get historyOnPhone =>
      'Without an account this history is saved only on this phone.';

  @override
  String get nameOnThis => 'Your name is shown. Tap to hide it.';

  @override
  String get anonymousOnThis => 'Anonymous. Tap to show your name.';

  @override
  String get statusRejected =>
      'Not published: did not pass the automatic check';

  @override
  String get statusUnderReview =>
      'Hidden: reported by other users, under review';

  @override
  String pointsOnThis(int points) {
    return '+$points points';
  }

  @override
  String get report => 'Report';

  @override
  String get reportTitle => 'Why do you report this review?';

  @override
  String get reportSpam => 'Spam or advertising';

  @override
  String get reportOffensive => 'Offensive or abusive';

  @override
  String get reportFalse => 'False or not about this place';

  @override
  String get reportOther => 'Other reason';

  @override
  String get reportThanks => 'Thank you. Your report was received.';

  @override
  String get reportOwn => 'You cannot report your own review.';

  @override
  String get welcomeTitle => 'Tell places how it went';

  @override
  String get welcomeTagline => 'Review places. Be yourself.';

  @override
  String get getStarted => 'Get started';

  @override
  String get continueAsGuest => 'Continue without account';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get reviewsTab => 'Reviews';

  @override
  String get voiceTab => 'Voice';

  @override
  String get saveReview => 'Save';

  @override
  String get savedReview => 'Saved';

  @override
  String get savedReviews => 'Saved reviews';

  @override
  String get noSavedReviews => 'Nothing saved yet';

  @override
  String get noSavedReviewsHint => 'Tap Save on a review to find it here.';

  @override
  String get mapYou => 'You are here';

  @override
  String get nameVisible => 'Name shown on this review';

  @override
  String get nameNotVisible => 'Anonymous review';

  @override
  String get profileSignedOut =>
      'Sign in or create an account to keep your points and show your name.';

  @override
  String get commentOptional => 'Optional.';

  @override
  String get voiceBrief => 'Tell us briefly. Up to 30 seconds.';

  @override
  String get giveVoice => 'Give voice feedback';

  @override
  String get skipAndSend => 'Skip and send';

  @override
  String get preferType => 'Prefer to type?';

  @override
  String get speakTitle => 'Tell us how it went.';

  @override
  String get tapToTalk => 'Tap to talk';

  @override
  String get tapToStop => 'Tap to stop';

  @override
  String get voiceBecomesText =>
      'Your voice becomes text. The audio is deleted right after.';

  @override
  String get checkWords => 'Check your words.';

  @override
  String get checkWordsHint =>
      'Is this what you said? Change anything we got wrong.';

  @override
  String get writeTitle => 'Write your comment.';

  @override
  String get writeHint => 'Optional. Up to 500 characters.';

  @override
  String get transcriptHint => 'Type your comment here.';

  @override
  String get recordAgain => 'Record again';

  @override
  String get companyReadsText =>
      'The company reads this text, never the recording. The audio is deleted right after it becomes text.';

  @override
  String get sendIt => 'Send it';

  @override
  String get micDenied =>
      'We cannot use the microphone. Allow it in the phone settings, or type your comment.';

  @override
  String get transcribing => 'Turning your voice into text…';

  @override
  String get transcriptionError =>
      'That did not work. Please record again or type your comment.';

  @override
  String get nothingHeard =>
      'We did not hear anything. Please record again or type your comment.';

  @override
  String get alreadySent =>
      'You already gave feedback to this place. You can do it again after 24 hours.';

  @override
  String get fromVoice => 'Spoken';

  @override
  String get noVoice => 'No voice feedback yet';

  @override
  String get noVoiceHint => 'Spoken comments appear here as text.';

  @override
  String voiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spoken comments',
      one: '1 spoken comment',
    );
    return '$_temp0 · most recent first';
  }

  @override
  String get youEarned => 'YOU EARNED';

  @override
  String get pointsWord => 'points';

  @override
  String pointsTotal(int count) {
    return '$count total';
  }

  @override
  String get backToHome => 'Back to home';

  @override
  String get seeProfile => 'See my profile';

  @override
  String get keepPoints => 'Create an account to keep your points';
}
