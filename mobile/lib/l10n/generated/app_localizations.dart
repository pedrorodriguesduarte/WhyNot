import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navWins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get navWins;

  /// No description provided for @navYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get navYou;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'GOOD MORNING,'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'GOOD AFTERNOON,'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'GOOD EVENING,'**
  String get greetingEvening;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'LEVEL {value}'**
  String level(int value);

  /// No description provided for @xpProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} XP'**
  String xpProgress(String current, String total);

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get completed;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'CREATED'**
  String get created;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'READY'**
  String get ready;

  /// No description provided for @startQuest.
  ///
  /// In en, this message translates to:
  /// **'Request mission'**
  String get startQuest;

  /// No description provided for @openQuest.
  ///
  /// In en, this message translates to:
  /// **'Open mission'**
  String get openQuest;

  /// No description provided for @heroEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The world is waiting.'**
  String get heroEmptyTitle;

  /// No description provided for @heroEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for a drop. The app or a mentor picks the rest.'**
  String get heroEmptySubtitle;

  /// No description provided for @requestMission.
  ///
  /// In en, this message translates to:
  /// **'Request mission'**
  String get requestMission;

  /// No description provided for @pickMissionType.
  ///
  /// In en, this message translates to:
  /// **'Where should it come from?'**
  String get pickMissionType;

  /// No description provided for @sourceAppTitle.
  ///
  /// In en, this message translates to:
  /// **'App mission'**
  String get sourceAppTitle;

  /// No description provided for @sourceAppHint.
  ///
  /// In en, this message translates to:
  /// **'Generated now. You pick the time, place, and difficulty.'**
  String get sourceAppHint;

  /// No description provided for @sourceMentorTitle.
  ///
  /// In en, this message translates to:
  /// **'Mentor mission'**
  String get sourceMentorTitle;

  /// No description provided for @sourceMentorHint.
  ///
  /// In en, this message translates to:
  /// **'Challenges written by community mentors.'**
  String get sourceMentorHint;

  /// No description provided for @liveMission.
  ///
  /// In en, this message translates to:
  /// **'Mission in play'**
  String get liveMission;

  /// No description provided for @pendingReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for validation'**
  String get pendingReviewTitle;

  /// No description provided for @pendingReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Proof sent. XP lands when someone in the community validates it.'**
  String get pendingReviewBody;

  /// No description provided for @validateMissions.
  ///
  /// In en, this message translates to:
  /// **'Validate missions'**
  String get validateMissions;

  /// No description provided for @reviewsToday.
  ///
  /// In en, this message translates to:
  /// **'{count} validations today'**
  String reviewsToday(int count);

  /// No description provided for @approveProof.
  ///
  /// In en, this message translates to:
  /// **'Validate'**
  String get approveProof;

  /// No description provided for @rejectProof.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectProof;

  /// No description provided for @reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No proofs waiting right now.'**
  String get reviewEmpty;

  /// No description provided for @mentorDuty.
  ///
  /// In en, this message translates to:
  /// **'Anyone can validate a proof. A mentor is not required.'**
  String get mentorDuty;

  /// No description provided for @noMentorMissions.
  ///
  /// In en, this message translates to:
  /// **'No mentor missions right now.'**
  String get noMentorMissions;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'RECENT'**
  String get recent;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all  →'**
  String get seeAll;

  /// No description provided for @recentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Finish a quest to start your log.'**
  String get recentEmpty;

  /// No description provided for @pickDifficulty.
  ///
  /// In en, this message translates to:
  /// **'How hard?'**
  String get pickDifficulty;

  /// No description provided for @howLong.
  ///
  /// In en, this message translates to:
  /// **'How long do you have?'**
  String get howLong;

  /// No description provided for @whereAreYou.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get whereAreYou;

  /// No description provided for @minutesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesCount(int count);

  /// No description provided for @generateQuest.
  ///
  /// In en, this message translates to:
  /// **'Generate mission'**
  String get generateQuest;

  /// No description provided for @placeStreet.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get placeStreet;

  /// No description provided for @placeStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get placeStore;

  /// No description provided for @placeHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get placeHome;

  /// No description provided for @placeCafe.
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get placeCafe;

  /// No description provided for @placePark.
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get placePark;

  /// No description provided for @placeWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get placeWork;

  /// No description provided for @placeCampus.
  ///
  /// In en, this message translates to:
  /// **'Campus'**
  String get placeCampus;

  /// No description provided for @placeMall.
  ///
  /// In en, this message translates to:
  /// **'Mall'**
  String get placeMall;

  /// No description provided for @placeTransit.
  ///
  /// In en, this message translates to:
  /// **'Transit'**
  String get placeTransit;

  /// No description provided for @placeRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Eat'**
  String get placeRestaurant;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMid.
  ///
  /// In en, this message translates to:
  /// **'Mid'**
  String get difficultyMid;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyBoss.
  ///
  /// In en, this message translates to:
  /// **'Boss'**
  String get difficultyBoss;

  /// No description provided for @proofPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get proofPhoto;

  /// No description provided for @proofGps.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get proofGps;

  /// No description provided for @proofCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get proofCheck;

  /// No description provided for @proofPhotoGps.
  ///
  /// In en, this message translates to:
  /// **'Photo + GPS'**
  String get proofPhotoGps;

  /// No description provided for @proofVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get proofVideo;

  /// No description provided for @sourceQuest.
  ///
  /// In en, this message translates to:
  /// **'Quest'**
  String get sourceQuest;

  /// No description provided for @sourceCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get sourceCommunity;

  /// No description provided for @sourceMentor.
  ///
  /// In en, this message translates to:
  /// **'Mentor'**
  String get sourceMentor;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @explorePeople.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get explorePeople;

  /// No description provided for @exploreHard.
  ///
  /// In en, this message translates to:
  /// **'Hardest'**
  String get exploreHard;

  /// No description provided for @explorePopular.
  ///
  /// In en, this message translates to:
  /// **'Most played'**
  String get explorePopular;

  /// No description provided for @exploreRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get exploreRated;

  /// No description provided for @playsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} plays'**
  String playsCount(int count);

  /// No description provided for @rateMission.
  ///
  /// In en, this message translates to:
  /// **'Rate this mission'**
  String get rateMission;

  /// No description provided for @rateHint.
  ///
  /// In en, this message translates to:
  /// **'How was this one?'**
  String get rateHint;

  /// No description provided for @rateContinue.
  ///
  /// In en, this message translates to:
  /// **'Send rating'**
  String get rateContinue;

  /// No description provided for @needRating.
  ///
  /// In en, this message translates to:
  /// **'Pick a score from 1 to 5.'**
  String get needRating;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing what is saved on this device.'**
  String get offlineBanner;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @noQuest.
  ///
  /// In en, this message translates to:
  /// **'No quest in play.'**
  String get noQuest;

  /// No description provided for @anywhere.
  ///
  /// In en, this message translates to:
  /// **'ANYWHERE'**
  String get anywhere;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'TIME LEFT  {value}'**
  String timeLeft(String value);

  /// No description provided for @timeUp.
  ///
  /// In en, this message translates to:
  /// **'TIME UP'**
  String get timeUp;

  /// No description provided for @acceptQuest.
  ///
  /// In en, this message translates to:
  /// **'Accept quest'**
  String get acceptQuest;

  /// No description provided for @sendProof.
  ///
  /// In en, this message translates to:
  /// **'Send photo / video'**
  String get sendProof;

  /// No description provided for @catalogHint.
  ///
  /// In en, this message translates to:
  /// **'This quest is in the catalog. Start a new one from Home.'**
  String get catalogHint;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get openMap;

  /// No description provided for @skipQuest.
  ///
  /// In en, this message translates to:
  /// **'Skip quest'**
  String get skipQuest;

  /// No description provided for @proofTitle.
  ///
  /// In en, this message translates to:
  /// **'Proof'**
  String get proofTitle;

  /// No description provided for @proofHint.
  ///
  /// In en, this message translates to:
  /// **'Close the quest with a photo or a short video. Works anywhere.'**
  String get proofHint;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @recordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record video'**
  String get recordVideo;

  /// No description provided for @photoReady.
  ///
  /// In en, this message translates to:
  /// **'Photo ready.'**
  String get photoReady;

  /// No description provided for @videoReady.
  ///
  /// In en, this message translates to:
  /// **'Video ready.'**
  String get videoReady;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @locationSaved.
  ///
  /// In en, this message translates to:
  /// **'Location saved'**
  String get locationSaved;

  /// No description provided for @iDidThis.
  ///
  /// In en, this message translates to:
  /// **'I did this quest'**
  String get iDidThis;

  /// No description provided for @claimXp.
  ///
  /// In en, this message translates to:
  /// **'Claim XP'**
  String get claimXp;

  /// No description provided for @questClear.
  ///
  /// In en, this message translates to:
  /// **'QUEST CLEAR'**
  String get questClear;

  /// No description provided for @newWins.
  ///
  /// In en, this message translates to:
  /// **'NEW WINS'**
  String get newWins;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back home'**
  String get backHome;

  /// No description provided for @skipTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip quest'**
  String get skipTitle;

  /// No description provided for @skipBody.
  ///
  /// In en, this message translates to:
  /// **'Skip this one and get another.'**
  String get skipBody;

  /// No description provided for @confirmSkip.
  ///
  /// In en, this message translates to:
  /// **'Confirm skip · {price}'**
  String confirmSkip(String price);

  /// No description provided for @skipMock.
  ///
  /// In en, this message translates to:
  /// **'Simulated payment. Nothing is charged until a gateway is set up.'**
  String get skipMock;

  /// No description provided for @skipUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Real payments are not available yet.'**
  String get skipUnavailable;

  /// No description provided for @createMission.
  ///
  /// In en, this message translates to:
  /// **'Create quest'**
  String get createMission;

  /// No description provided for @mentorChallenge.
  ///
  /// In en, this message translates to:
  /// **'Mentor challenge'**
  String get mentorChallenge;

  /// No description provided for @createDisabled.
  ///
  /// In en, this message translates to:
  /// **'Quest creation is turned off.'**
  String get createDisabled;

  /// No description provided for @createHint.
  ///
  /// In en, this message translates to:
  /// **'No illegal activity, trespassing, violence, or extreme risk. Text is reviewed.'**
  String get createHint;

  /// No description provided for @createMentorCta.
  ///
  /// In en, this message translates to:
  /// **'Create a mentor challenge'**
  String get createMentorCta;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get fieldDifficulty;

  /// No description provided for @fieldTime.
  ///
  /// In en, this message translates to:
  /// **'Time · {count} min'**
  String fieldTime(int count);

  /// No description provided for @fieldProof.
  ///
  /// In en, this message translates to:
  /// **'Proof'**
  String get fieldProof;

  /// No description provided for @fieldXpOptional.
  ///
  /// In en, this message translates to:
  /// **'XP (optional)'**
  String get fieldXpOptional;

  /// No description provided for @fieldRulesOptional.
  ///
  /// In en, this message translates to:
  /// **'Rules (optional)'**
  String get fieldRulesOptional;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @missionCreated.
  ///
  /// In en, this message translates to:
  /// **'Quest created · {label}'**
  String missionCreated(String label);

  /// No description provided for @cameraError.
  ///
  /// In en, this message translates to:
  /// **'Could not use the camera. Check the permission.'**
  String get cameraError;

  /// No description provided for @videoError.
  ///
  /// In en, this message translates to:
  /// **'Could not record video. Check the permission.'**
  String get videoError;

  /// No description provided for @needMedia.
  ///
  /// In en, this message translates to:
  /// **'Send a photo or a short video.'**
  String get needMedia;

  /// No description provided for @needLocation.
  ///
  /// In en, this message translates to:
  /// **'Save your location.'**
  String get needLocation;

  /// No description provided for @needConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm you did the quest or send a photo.'**
  String get needConfirm;

  /// No description provided for @gpsOff.
  ///
  /// In en, this message translates to:
  /// **'GPS is off.'**
  String get gpsOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Quests without GPS still work.'**
  String get locationDenied;

  /// No description provided for @locationFail.
  ///
  /// In en, this message translates to:
  /// **'Could not read your location right now.'**
  String get locationFail;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in and see what you will say yes to.'**
  String get loginSubtitle;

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

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet? '**
  String get noAccount;

  /// No description provided for @createOneNow.
  ///
  /// In en, this message translates to:
  /// **'Create one now'**
  String get createOneNow;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @registerHint.
  ///
  /// In en, this message translates to:
  /// **'Name, username, and a password. The rest happens outside.'**
  String get registerHint;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthDate;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @needBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth.'**
  String get needBirthDate;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotTitle;

  /// No description provided for @forgotHint.
  ///
  /// In en, this message translates to:
  /// **'We will send a code to your email.'**
  String get forgotHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @forgotDev.
  ///
  /// In en, this message translates to:
  /// **'Dev mode: the token is shown here because email is not configured.'**
  String get forgotDev;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Sign in with the new one.'**
  String get passwordUpdated;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you up for?'**
  String get onboardingTitle;

  /// No description provided for @onboardingHint.
  ///
  /// In en, this message translates to:
  /// **'This changes the quests you see. You can adjust it later.'**
  String get onboardingHint;

  /// No description provided for @availableTime.
  ///
  /// In en, this message translates to:
  /// **'Available time · {count} min'**
  String availableTime(int count);

  /// No description provided for @useLocation.
  ///
  /// In en, this message translates to:
  /// **'Use location'**
  String get useLocation;

  /// No description provided for @useLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Only when a quest asks. The app still works without GPS.'**
  String get useLocationHint;

  /// No description provided for @letsGo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get letsGo;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @prefsSaved.
  ///
  /// In en, this message translates to:
  /// **'Preferences saved.'**
  String get prefsSaved;

  /// No description provided for @pickCategory.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one category.'**
  String get pickCategory;

  /// No description provided for @totalXp.
  ///
  /// In en, this message translates to:
  /// **'{value} XP total'**
  String totalXp(String value);

  /// No description provided for @completedShort.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get completedShort;

  /// No description provided for @createdShort.
  ///
  /// In en, this message translates to:
  /// **'created'**
  String get createdShort;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @mentor.
  ///
  /// In en, this message translates to:
  /// **'Mentor'**
  String get mentor;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @galleryError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the gallery.'**
  String get galleryError;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No completed quests yet.'**
  String get historyEmpty;

  /// No description provided for @prefsFine.
  ///
  /// In en, this message translates to:
  /// **'Fine tune'**
  String get prefsFine;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get achievementsTitle;

  /// No description provided for @achievementsCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String achievementsCount(int done, int total);

  /// No description provided for @seeAllAchievements.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAllAchievements;

  /// No description provided for @filterDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterDone;

  /// No description provided for @filterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get filterOpen;

  /// No description provided for @percentDone.
  ///
  /// In en, this message translates to:
  /// **'{value}% complete'**
  String percentDone(int value);

  /// No description provided for @hallTitle.
  ///
  /// In en, this message translates to:
  /// **'500-day wall'**
  String get hallTitle;

  /// No description provided for @ranksTitle.
  ///
  /// In en, this message translates to:
  /// **'Ranks'**
  String get ranksTitle;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get leaderboard;

  /// No description provided for @yourRank.
  ///
  /// In en, this message translates to:
  /// **'Your rank'**
  String get yourRank;

  /// No description provided for @rankRookie.
  ///
  /// In en, this message translates to:
  /// **'Rookie'**
  String get rankRookie;

  /// No description provided for @rankExplorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get rankExplorer;

  /// No description provided for @rankHunter.
  ///
  /// In en, this message translates to:
  /// **'Hunter'**
  String get rankHunter;

  /// No description provided for @rankElite.
  ///
  /// In en, this message translates to:
  /// **'Elite'**
  String get rankElite;

  /// No description provided for @rankLegend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get rankLegend;

  /// No description provided for @nextRank.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} at level {level}'**
  String nextRank(String name, int level);

  /// No description provided for @rankMax.
  ///
  /// In en, this message translates to:
  /// **'You reached the top.'**
  String get rankMax;

  /// No description provided for @noWinsYet.
  ///
  /// In en, this message translates to:
  /// **'Finish missions to unlock wins.'**
  String get noWinsYet;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get notificationsEmpty;

  /// No description provided for @mapGpsOff.
  ///
  /// In en, this message translates to:
  /// **'GPS is off. The map still shows the quest pin.'**
  String get mapGpsOff;

  /// No description provided for @mapDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get mapDenied;

  /// No description provided for @mapFail.
  ///
  /// In en, this message translates to:
  /// **'Could not read your location.'**
  String get mapFail;

  /// No description provided for @missionLabel.
  ///
  /// In en, this message translates to:
  /// **'QUEST #{code}'**
  String missionLabel(String code);

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check the internet and try again.'**
  String get networkError;

  /// No description provided for @apiTimeout.
  ///
  /// In en, this message translates to:
  /// **'The API took too long to respond.'**
  String get apiTimeout;

  /// No description provided for @apiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The API is unavailable right now.'**
  String get apiUnavailable;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened.'**
  String get unexpectedError;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Could not finish this now.'**
  String get genericError;

  /// No description provided for @mentorNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get mentorNotYet;

  /// No description provided for @mentorOnlyCreates.
  ///
  /// In en, this message translates to:
  /// **'Mentors only create challenges.'**
  String get mentorOnlyCreates;

  /// No description provided for @mentorListTitle.
  ///
  /// In en, this message translates to:
  /// **'Mentors'**
  String get mentorListTitle;

  /// No description provided for @mentorListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active mentors right now.'**
  String get mentorListEmpty;

  /// No description provided for @becomeMentorNow.
  ///
  /// In en, this message translates to:
  /// **'Become a mentor right now'**
  String get becomeMentorNow;

  /// No description provided for @becomeMentorPrice.
  ///
  /// In en, this message translates to:
  /// **'{price} a month'**
  String becomeMentorPrice(String price);

  /// No description provided for @mentorActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Type {type}. You can create challenges for the community.'**
  String mentorActiveHint(String type);

  /// No description provided for @mentorInactiveHint.
  ///
  /// In en, this message translates to:
  /// **'On the 1st of each month, about {percent}% of active users are drawn. You can also unlock Premium.'**
  String mentorInactiveHint(int percent);

  /// No description provided for @mentorPremiumType.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get mentorPremiumType;

  /// No description provided for @mentorLotteryType.
  ///
  /// In en, this message translates to:
  /// **'lottery'**
  String get mentorLotteryType;

  /// No description provided for @missionsCreated.
  ///
  /// In en, this message translates to:
  /// **'quests created'**
  String get missionsCreated;

  /// No description provided for @communityCompletions.
  ///
  /// In en, this message translates to:
  /// **'community completions'**
  String get communityCompletions;

  /// No description provided for @createChallenge.
  ///
  /// In en, this message translates to:
  /// **'Create challenge'**
  String get createChallenge;

  /// No description provided for @buyMock.
  ///
  /// In en, this message translates to:
  /// **'Simulated purchase in this MVP.'**
  String get buyMock;

  /// No description provided for @gatewayMissing.
  ///
  /// In en, this message translates to:
  /// **'Payment gateway is not set up yet.'**
  String get gatewayMissing;

  /// No description provided for @becomeMentor.
  ///
  /// In en, this message translates to:
  /// **'Become a Mentor · {price}'**
  String becomeMentor(String price);

  /// No description provided for @mentorActive.
  ///
  /// In en, this message translates to:
  /// **'Mentor Premium is on.'**
  String get mentorActive;

  /// No description provided for @catExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get catExplore;

  /// No description provided for @catFitness.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get catFitness;

  /// No description provided for @catSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get catSocial;

  /// No description provided for @catCreative.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get catCreative;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catFood;

  /// No description provided for @catCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get catCity;

  /// No description provided for @catCourage.
  ///
  /// In en, this message translates to:
  /// **'Courage'**
  String get catCourage;

  /// No description provided for @catPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get catPhoto;

  /// No description provided for @catNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get catNature;

  /// No description provided for @catRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get catRandom;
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
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
