import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Instant Feedback'**
  String get appTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Type a company or place name'**
  String get searchHint;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @noCompanies.
  ///
  /// In en, this message translates to:
  /// **'No place found'**
  String get noCompanies;

  /// No description provided for @addCompany.
  ///
  /// In en, this message translates to:
  /// **'Add this place'**
  String get addCompany;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get companyName;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @street.
  ///
  /// In en, this message translates to:
  /// **'Street and number'**
  String get street;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get postalCode;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @mapAttribution.
  ///
  /// In en, this message translates to:
  /// **'The address is checked with OpenStreetMap. © OpenStreetMap contributors'**
  String get mapAttribution;

  /// No description provided for @addressNotFound.
  ///
  /// In en, this message translates to:
  /// **'This address was not found on the map'**
  String get addressNotFound;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @giveFeedback.
  ///
  /// In en, this message translates to:
  /// **'Give feedback'**
  String get giveFeedback;

  /// No description provided for @noFeedback.
  ///
  /// In en, this message translates to:
  /// **'Nobody has said anything yet'**
  String get noFeedback;

  /// No description provided for @overallRating.
  ///
  /// In en, this message translates to:
  /// **'Overall rating'**
  String get overallRating;

  /// No description provided for @commentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get commentLabel;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Submit feedback'**
  String get send;

  /// No description provided for @ratingRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose a star rating'**
  String get ratingRequired;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get thankYou;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get done;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your connection.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @companyNotFound.
  ///
  /// In en, this message translates to:
  /// **'This company does not exist'**
  String get companyNotFound;

  /// No description provided for @stars.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 stars'**
  String stars(int count);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @browseByCategory.
  ///
  /// In en, this message translates to:
  /// **'OR BROWSE BY CATEGORY'**
  String get browseByCategory;

  /// No description provided for @noCompaniesHint.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or add the place yourself.'**
  String get noCompaniesHint;

  /// No description provided for @noFeedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Be the first to say how it went.'**
  String get noFeedbackHint;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @ratingWord1.
  ///
  /// In en, this message translates to:
  /// **'Bad.'**
  String get ratingWord1;

  /// No description provided for @ratingWord2.
  ///
  /// In en, this message translates to:
  /// **'Poor.'**
  String get ratingWord2;

  /// No description provided for @ratingWord3.
  ///
  /// In en, this message translates to:
  /// **'Okay.'**
  String get ratingWord3;

  /// No description provided for @ratingWord4.
  ///
  /// In en, this message translates to:
  /// **'Good.'**
  String get ratingWord4;

  /// No description provided for @ratingWord5.
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get ratingWord5;

  /// No description provided for @ratingQuestion.
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get ratingQuestion;

  /// No description provided for @starsOnly.
  ///
  /// In en, this message translates to:
  /// **'Stars only'**
  String get starsOnly;

  /// No description provided for @ratingHint.
  ///
  /// In en, this message translates to:
  /// **'Drag or tap'**
  String get ratingHint;

  /// No description provided for @veryBad.
  ///
  /// In en, this message translates to:
  /// **'Very bad'**
  String get veryBad;

  /// No description provided for @bad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get bad;

  /// No description provided for @okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get okay;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @excellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get excellent;

  /// No description provided for @commentTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you want to tell us something more?'**
  String get commentTitle;

  /// No description provided for @reached.
  ///
  /// In en, this message translates to:
  /// **'Your feedback reached {name}.'**
  String reached(String name);

  /// No description provided for @anonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get anonymous;

  /// No description provided for @ratings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rating} other{{count} ratings}} · most recent first'**
  String ratings(int count);

  /// No description provided for @nearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearby;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @scanTag.
  ///
  /// In en, this message translates to:
  /// **'Scan NFC tag'**
  String get scanTag;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Hold your phone near the tag'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'The feedback form of the place opens by itself.'**
  String get scanHint;

  /// No description provided for @nfcUnavailable.
  ///
  /// In en, this message translates to:
  /// **'NFC is not available or is switched off on this device.'**
  String get nfcUnavailable;

  /// No description provided for @nfcUnknownTag.
  ///
  /// In en, this message translates to:
  /// **'This tag does not belong to Instant Feedback.'**
  String get nfcUnknownTag;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountText.
  ///
  /// In en, this message translates to:
  /// **'Your name, email and points are deleted for good. Reviews you already sent stay, without your name.'**
  String get deleteAccountText;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteForever;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;

  /// No description provided for @scanCardHint.
  ///
  /// In en, this message translates to:
  /// **'Tap your phone on the tag at the counter'**
  String get scanCardHint;

  /// No description provided for @findPlace.
  ///
  /// In en, this message translates to:
  /// **'Find a place'**
  String get findPlace;

  /// No description provided for @newFeedback.
  ///
  /// In en, this message translates to:
  /// **'Give feedback'**
  String get newFeedback;

  /// No description provided for @places.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String places(int count);

  /// No description provided for @noPlacesYet.
  ///
  /// In en, this message translates to:
  /// **'No places here yet. Add one from Search.'**
  String get noPlacesYet;

  /// No description provided for @noRatingYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingYet;

  /// No description provided for @tapToRate.
  ///
  /// In en, this message translates to:
  /// **'Tap a star to rate'**
  String get tapToRate;

  /// No description provided for @allowLocation.
  ///
  /// In en, this message translates to:
  /// **'Show my location'**
  String get allowLocation;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is not available. The map stays where it is.'**
  String get locationDenied;

  /// No description provided for @rewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewards;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get noAccount;

  /// No description provided for @accountHint.
  ///
  /// In en, this message translates to:
  /// **'An account is optional. It is needed to keep your points and to show your name.'**
  String get accountHint;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get displayName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @wrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get wrongLogin;

  /// No description provided for @emailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered'**
  String get emailTaken;

  /// No description provided for @checkFields.
  ///
  /// In en, this message translates to:
  /// **'Please check what you typed'**
  String get checkFields;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get points;

  /// No description provided for @pointsRule.
  ///
  /// In en, this message translates to:
  /// **'10 points per approved feedback, once per place within 24 hours'**
  String get pointsRule;

  /// No description provided for @demoNotice.
  ///
  /// In en, this message translates to:
  /// **'Prototype: points are fictional, have no value and cannot be redeemed.'**
  String get demoNotice;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String memberSince(String date);

  /// No description provided for @feedbackLabel.
  ///
  /// In en, this message translates to:
  /// **'feedback'**
  String get feedbackLabel;

  /// No description provided for @myRewards.
  ///
  /// In en, this message translates to:
  /// **'My points'**
  String get myRewards;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get privacy;

  /// No description provided for @privacyText.
  ///
  /// In en, this message translates to:
  /// **'Your name and email are stored for your account. Feedback sent while signed in is linked to it to count points. Your name is public only on reviews where you chose to show it; this choice sets the default for new reviews. You can show or hide your name on each sent review in My feedback. Your location is used to sort places and is not saved.'**
  String get privacyText;

  /// No description provided for @showName.
  ///
  /// In en, this message translates to:
  /// **'Show my name'**
  String get showName;

  /// No description provided for @nameShown.
  ///
  /// In en, this message translates to:
  /// **'New reviews show your name'**
  String get nameShown;

  /// No description provided for @nameHidden.
  ///
  /// In en, this message translates to:
  /// **'You stay anonymous'**
  String get nameHidden;

  /// No description provided for @noNewPoints.
  ///
  /// In en, this message translates to:
  /// **'No new points: this place already counted recently.'**
  String get noNewPoints;

  /// No description provided for @notApproved.
  ///
  /// In en, this message translates to:
  /// **'Your comment did not pass the automatic check, so it is not published and earns no points.'**
  String get notApproved;

  /// No description provided for @reviewNameShown.
  ///
  /// In en, this message translates to:
  /// **'Name shown'**
  String get reviewNameShown;

  /// No description provided for @reviewNameHidden.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get reviewNameHidden;

  /// No description provided for @optionalStep.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalStep;

  /// No description provided for @guestPointsHint.
  ///
  /// In en, this message translates to:
  /// **'Points of a guest are saved only on this phone. Create an account to keep them safe.'**
  String get guestPointsHint;

  /// No description provided for @myFeedback.
  ///
  /// In en, this message translates to:
  /// **'My feedback'**
  String get myFeedback;

  /// No description provided for @noMyFeedback.
  ///
  /// In en, this message translates to:
  /// **'You have not sent any feedback yet'**
  String get noMyFeedback;

  /// No description provided for @noMyFeedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Feedback you send appears here.'**
  String get noMyFeedbackHint;

  /// No description provided for @historyOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Without an account this history is saved only on this phone.'**
  String get historyOnPhone;

  /// No description provided for @nameOnThis.
  ///
  /// In en, this message translates to:
  /// **'Your name is shown. Tap to hide it.'**
  String get nameOnThis;

  /// No description provided for @anonymousOnThis.
  ///
  /// In en, this message translates to:
  /// **'Anonymous. Tap to show your name.'**
  String get anonymousOnThis;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Not published: did not pass the automatic check'**
  String get statusRejected;

  /// No description provided for @statusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Hidden: reported by other users, under review'**
  String get statusUnderReview;

  /// No description provided for @pointsOnThis.
  ///
  /// In en, this message translates to:
  /// **'+{points} points'**
  String pointsOnThis(int points);

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Why do you report this review?'**
  String get reportTitle;

  /// No description provided for @reportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or advertising'**
  String get reportSpam;

  /// No description provided for @reportOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive or abusive'**
  String get reportOffensive;

  /// No description provided for @reportFalse.
  ///
  /// In en, this message translates to:
  /// **'False or not about this place'**
  String get reportFalse;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get reportOther;

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your report was received.'**
  String get reportThanks;

  /// No description provided for @reportOwn.
  ///
  /// In en, this message translates to:
  /// **'You cannot report your own review.'**
  String get reportOwn;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell places how it went'**
  String get welcomeTitle;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Review places. Be yourself.'**
  String get welcomeTagline;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue without account'**
  String get continueAsGuest;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @reviewsTab.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTab;

  /// No description provided for @voiceTab.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voiceTab;

  /// No description provided for @saveReview.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveReview;

  /// No description provided for @savedReview.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedReview;

  /// No description provided for @savedReviews.
  ///
  /// In en, this message translates to:
  /// **'Saved reviews'**
  String get savedReviews;

  /// No description provided for @noSavedReviews.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get noSavedReviews;

  /// No description provided for @noSavedReviewsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Save on a review to find it here.'**
  String get noSavedReviewsHint;

  /// No description provided for @mapYou.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get mapYou;

  /// No description provided for @nameVisible.
  ///
  /// In en, this message translates to:
  /// **'Name shown on this review'**
  String get nameVisible;

  /// No description provided for @nameNotVisible.
  ///
  /// In en, this message translates to:
  /// **'Anonymous review'**
  String get nameNotVisible;

  /// No description provided for @profileSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account to keep your points and show your name.'**
  String get profileSignedOut;

  /// No description provided for @commentOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional.'**
  String get commentOptional;

  /// No description provided for @voiceBrief.
  ///
  /// In en, this message translates to:
  /// **'Tell us briefly. Up to 30 seconds.'**
  String get voiceBrief;

  /// No description provided for @giveVoice.
  ///
  /// In en, this message translates to:
  /// **'Give voice feedback'**
  String get giveVoice;

  /// No description provided for @skipAndSend.
  ///
  /// In en, this message translates to:
  /// **'Skip and send'**
  String get skipAndSend;

  /// No description provided for @preferType.
  ///
  /// In en, this message translates to:
  /// **'Prefer to type?'**
  String get preferType;

  /// No description provided for @speakTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us how it went.'**
  String get speakTitle;

  /// No description provided for @tapToTalk.
  ///
  /// In en, this message translates to:
  /// **'Tap to talk'**
  String get tapToTalk;

  /// No description provided for @tapToStop.
  ///
  /// In en, this message translates to:
  /// **'Tap to stop'**
  String get tapToStop;

  /// No description provided for @voiceBecomesText.
  ///
  /// In en, this message translates to:
  /// **'Your voice becomes text. The audio is deleted right after.'**
  String get voiceBecomesText;

  /// No description provided for @checkWords.
  ///
  /// In en, this message translates to:
  /// **'Check your words.'**
  String get checkWords;

  /// No description provided for @checkWordsHint.
  ///
  /// In en, this message translates to:
  /// **'Is this what you said? Change anything we got wrong.'**
  String get checkWordsHint;

  /// No description provided for @writeTitle.
  ///
  /// In en, this message translates to:
  /// **'Write your comment.'**
  String get writeTitle;

  /// No description provided for @writeHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Up to 500 characters.'**
  String get writeHint;

  /// No description provided for @transcriptHint.
  ///
  /// In en, this message translates to:
  /// **'Type your comment here.'**
  String get transcriptHint;

  /// No description provided for @recordAgain.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get recordAgain;

  /// No description provided for @companyReadsText.
  ///
  /// In en, this message translates to:
  /// **'The company reads this text, never the recording. The audio is deleted right after it becomes text.'**
  String get companyReadsText;

  /// No description provided for @sendIt.
  ///
  /// In en, this message translates to:
  /// **'Send it'**
  String get sendIt;

  /// No description provided for @micDenied.
  ///
  /// In en, this message translates to:
  /// **'We cannot use the microphone. Allow it in the phone settings, or type your comment.'**
  String get micDenied;

  /// No description provided for @transcribing.
  ///
  /// In en, this message translates to:
  /// **'Turning your voice into text…'**
  String get transcribing;

  /// No description provided for @transcriptionError.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Please record again or type your comment.'**
  String get transcriptionError;

  /// No description provided for @nothingHeard.
  ///
  /// In en, this message translates to:
  /// **'We did not hear anything. Please record again or type your comment.'**
  String get nothingHeard;

  /// No description provided for @alreadySent.
  ///
  /// In en, this message translates to:
  /// **'You already gave feedback to this place. You can do it again after 24 hours.'**
  String get alreadySent;

  /// No description provided for @fromVoice.
  ///
  /// In en, this message translates to:
  /// **'Spoken'**
  String get fromVoice;

  /// No description provided for @noVoice.
  ///
  /// In en, this message translates to:
  /// **'No voice feedback yet'**
  String get noVoice;

  /// No description provided for @noVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Spoken comments appear here as text.'**
  String get noVoiceHint;

  /// No description provided for @voiceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spoken comment} other{{count} spoken comments}} · most recent first'**
  String voiceCount(int count);

  /// No description provided for @youEarned.
  ///
  /// In en, this message translates to:
  /// **'YOU EARNED'**
  String get youEarned;

  /// No description provided for @pointsWord.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get pointsWord;

  /// No description provided for @pointsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String pointsTotal(int count);

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @seeProfile.
  ///
  /// In en, this message translates to:
  /// **'See my profile'**
  String get seeProfile;

  /// No description provided for @keepPoints.
  ///
  /// In en, this message translates to:
  /// **'Create an account to keep your points'**
  String get keepPoints;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
