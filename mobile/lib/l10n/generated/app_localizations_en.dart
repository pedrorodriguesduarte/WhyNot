// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navWins => 'Wins';

  @override
  String get navYou => 'You';

  @override
  String get greetingMorning => 'GOOD MORNING,';

  @override
  String get greetingAfternoon => 'GOOD AFTERNOON,';

  @override
  String get greetingEvening => 'GOOD EVENING,';

  @override
  String level(int value) {
    return 'LEVEL $value';
  }

  @override
  String xpProgress(String current, String total) {
    return '$current / $total XP';
  }

  @override
  String get completed => 'COMPLETED';

  @override
  String get created => 'CREATED';

  @override
  String get ready => 'READY';

  @override
  String get startQuest => 'Request mission';

  @override
  String get openQuest => 'Open mission';

  @override
  String get heroEmptyTitle => 'The world is waiting.';

  @override
  String get heroEmptySubtitle =>
      'Ask for a drop. The app or a mentor picks the rest.';

  @override
  String get requestMission => 'Request mission';

  @override
  String get pickMissionType => 'Where should it come from?';

  @override
  String get sourceAppTitle => 'App mission';

  @override
  String get sourceAppHint =>
      'Generated now. You pick the time, place, and difficulty.';

  @override
  String get sourceMentorTitle => 'Mentor mission';

  @override
  String get sourceMentorHint => 'Challenges written by community mentors.';

  @override
  String get liveMission => 'Mission in play';

  @override
  String get pendingReviewTitle => 'Waiting for validation';

  @override
  String get pendingReviewBody =>
      'Proof sent. XP lands when someone in the community validates it.';

  @override
  String get validateMissions => 'Validate missions';

  @override
  String reviewsToday(int count) {
    return '$count validations today';
  }

  @override
  String get approveProof => 'Validate';

  @override
  String get rejectProof => 'Reject';

  @override
  String get reviewEmpty => 'No proofs waiting right now.';

  @override
  String get mentorDuty =>
      'Anyone can validate a proof. A mentor is not required.';

  @override
  String get noMentorMissions => 'No mentor missions right now.';

  @override
  String get recent => 'RECENT';

  @override
  String get seeAll => 'See all  →';

  @override
  String get recentEmpty => 'Finish a quest to start your log.';

  @override
  String get pickDifficulty => 'How hard?';

  @override
  String get howLong => 'How long do you have?';

  @override
  String get whereAreYou => 'Where are you?';

  @override
  String minutesCount(int count) {
    return '$count min';
  }

  @override
  String get generateQuest => 'Generate mission';

  @override
  String get placeStreet => 'Street';

  @override
  String get placeStore => 'Store';

  @override
  String get placeHome => 'Home';

  @override
  String get placeCafe => 'Cafe';

  @override
  String get placePark => 'Park';

  @override
  String get placeWork => 'Work';

  @override
  String get placeCampus => 'Campus';

  @override
  String get placeMall => 'Mall';

  @override
  String get placeTransit => 'Transit';

  @override
  String get placeRestaurant => 'Eat';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMid => 'Mid';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyBoss => 'Boss';

  @override
  String get proofPhoto => 'Photo';

  @override
  String get proofGps => 'GPS';

  @override
  String get proofCheck => 'Check';

  @override
  String get proofPhotoGps => 'Photo + GPS';

  @override
  String get proofVideo => 'Video';

  @override
  String get sourceQuest => 'Quest';

  @override
  String get sourceCommunity => 'Community';

  @override
  String get sourceMentor => 'Mentor';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get explorePeople => 'Players';

  @override
  String get exploreHard => 'Hardest';

  @override
  String get explorePopular => 'Most played';

  @override
  String get exploreRated => 'Top rated';

  @override
  String playsCount(int count) {
    return '$count plays';
  }

  @override
  String get rateMission => 'Rate this mission';

  @override
  String get rateHint => 'How was this one?';

  @override
  String get rateContinue => 'Send rating';

  @override
  String get needRating => 'Pick a score from 1 to 5.';

  @override
  String get filterAll => 'All';

  @override
  String get offlineBanner => 'Offline. Showing what is saved on this device.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noQuest => 'No quest in play.';

  @override
  String get anywhere => 'ANYWHERE';

  @override
  String timeLeft(String value) {
    return 'TIME LEFT  $value';
  }

  @override
  String get timeUp => 'TIME UP';

  @override
  String get acceptQuest => 'Accept quest';

  @override
  String get sendProof => 'Send photo / video';

  @override
  String get catalogHint =>
      'This quest is in the catalog. Start a new one from Home.';

  @override
  String get openMap => 'Open map';

  @override
  String get skipQuest => 'Skip quest';

  @override
  String get proofTitle => 'Proof';

  @override
  String get proofHint =>
      'Close the quest with a photo or a short video. Works anywhere.';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get gallery => 'Gallery';

  @override
  String get recordVideo => 'Record video';

  @override
  String get photoReady => 'Photo ready.';

  @override
  String get videoReady => 'Video ready.';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locationSaved => 'Location saved';

  @override
  String get iDidThis => 'I did this quest';

  @override
  String get claimXp => 'Claim XP';

  @override
  String get questClear => 'QUEST CLEAR';

  @override
  String get newWins => 'NEW WINS';

  @override
  String get backHome => 'Back home';

  @override
  String get skipTitle => 'Skip quest';

  @override
  String get skipBody => 'Skip this one and get another.';

  @override
  String confirmSkip(String price) {
    return 'Confirm skip · $price';
  }

  @override
  String get skipMock =>
      'Simulated payment. Nothing is charged until a gateway is set up.';

  @override
  String get skipUnavailable => 'Real payments are not available yet.';

  @override
  String get createMission => 'Create quest';

  @override
  String get mentorChallenge => 'Mentor challenge';

  @override
  String get createDisabled => 'Quest creation is turned off.';

  @override
  String get createHint =>
      'No illegal activity, trespassing, violence, or extreme risk. Text is reviewed.';

  @override
  String get createMentorCta => 'Create a mentor challenge';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldDifficulty => 'Difficulty';

  @override
  String fieldTime(int count) {
    return 'Time · $count min';
  }

  @override
  String get fieldProof => 'Proof';

  @override
  String get fieldXpOptional => 'XP (optional)';

  @override
  String get fieldRulesOptional => 'Rules (optional)';

  @override
  String get publish => 'Publish';

  @override
  String missionCreated(String label) {
    return 'Quest created · $label';
  }

  @override
  String get cameraError => 'Could not use the camera. Check the permission.';

  @override
  String get videoError => 'Could not record video. Check the permission.';

  @override
  String get needMedia => 'Send a photo or a short video.';

  @override
  String get needLocation => 'Save your location.';

  @override
  String get needConfirm => 'Confirm you did the quest or send a photo.';

  @override
  String get gpsOff => 'GPS is off.';

  @override
  String get locationDenied =>
      'Location permission denied. Quests without GPS still work.';

  @override
  String get locationFail => 'Could not read your location right now.';

  @override
  String get loginSubtitle => 'Sign in and see what you will say yes to.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get signIn => 'Sign in';

  @override
  String get noAccount => 'No account yet? ';

  @override
  String get createOneNow => 'Create one now';

  @override
  String get createAccount => 'Create account';

  @override
  String get registerHint =>
      'Name, username, and a password. The rest happens outside.';

  @override
  String get name => 'Name';

  @override
  String get username => 'Username';

  @override
  String get birthDate => 'Date of birth';

  @override
  String get continueAction => 'Continue';

  @override
  String get needBirthDate => 'Add your date of birth.';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotHint => 'We will send a code to your email.';

  @override
  String get send => 'Send';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get forgotDev =>
      'Dev mode: the token is shown here because email is not configured.';

  @override
  String get newPassword => 'New password';

  @override
  String get code => 'Code';

  @override
  String get savePassword => 'Save password';

  @override
  String get passwordUpdated => 'Password updated. Sign in with the new one.';

  @override
  String get onboardingTitle => 'What are you up for?';

  @override
  String get onboardingHint =>
      'This changes the quests you see. You can adjust it later.';

  @override
  String availableTime(int count) {
    return 'Available time · $count min';
  }

  @override
  String get useLocation => 'Use location';

  @override
  String get useLocationHint =>
      'Only when a quest asks. The app still works without GPS.';

  @override
  String get letsGo => 'Let\'s go';

  @override
  String get save => 'Save';

  @override
  String get prefsSaved => 'Preferences saved.';

  @override
  String get pickCategory => 'Pick at least one category.';

  @override
  String totalXp(String value) {
    return '$value XP total';
  }

  @override
  String get completedShort => 'completed';

  @override
  String get createdShort => 'created';

  @override
  String get history => 'History';

  @override
  String get mentor => 'Mentor';

  @override
  String get preferences => 'Preferences';

  @override
  String get notifications => 'Notifications';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get signOut => 'Sign out';

  @override
  String get galleryError => 'Could not open the gallery.';

  @override
  String get historyEmpty => 'No completed quests yet.';

  @override
  String get prefsFine => 'Fine tune';

  @override
  String get achievementsTitle => 'Wins';

  @override
  String achievementsCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get seeAllAchievements => 'See all';

  @override
  String get filterDone => 'Completed';

  @override
  String get filterOpen => 'Open';

  @override
  String percentDone(int value) {
    return '$value% complete';
  }

  @override
  String get hallTitle => '500-day wall';

  @override
  String get ranksTitle => 'Ranks';

  @override
  String get leaderboard => 'Ranking';

  @override
  String get yourRank => 'Your rank';

  @override
  String get rankRookie => 'Rookie';

  @override
  String get rankExplorer => 'Explorer';

  @override
  String get rankHunter => 'Hunter';

  @override
  String get rankElite => 'Elite';

  @override
  String get rankLegend => 'Legend';

  @override
  String nextRank(String name, int level) {
    return 'Next: $name at level $level';
  }

  @override
  String get rankMax => 'You reached the top.';

  @override
  String get noWinsYet => 'Finish missions to unlock wins.';

  @override
  String get notificationsEmpty => 'No notifications yet.';

  @override
  String get mapGpsOff => 'GPS is off. The map still shows the quest pin.';

  @override
  String get mapDenied => 'Location permission denied.';

  @override
  String get mapFail => 'Could not read your location.';

  @override
  String missionLabel(String code) {
    return 'QUEST #$code';
  }

  @override
  String get networkError => 'No connection. Check the internet and try again.';

  @override
  String get apiTimeout => 'The API took too long to respond.';

  @override
  String get apiUnavailable => 'The API is unavailable right now.';

  @override
  String get unexpectedError => 'Something unexpected happened.';

  @override
  String get genericError => 'Could not finish this now.';

  @override
  String get mentorNotYet => 'Not yet';

  @override
  String get mentorOnlyCreates => 'Mentors only create challenges.';

  @override
  String get mentorListTitle => 'Mentors';

  @override
  String get mentorListEmpty => 'No active mentors right now.';

  @override
  String get becomeMentorNow => 'Become a mentor right now';

  @override
  String becomeMentorPrice(String price) {
    return '$price a month';
  }

  @override
  String mentorActiveHint(String type) {
    return 'Type $type. You can create challenges for the community.';
  }

  @override
  String mentorInactiveHint(int percent) {
    return 'On the 1st of each month, about $percent% of active users are drawn. You can also unlock Premium.';
  }

  @override
  String get mentorPremiumType => 'Premium';

  @override
  String get mentorLotteryType => 'lottery';

  @override
  String get missionsCreated => 'quests created';

  @override
  String get communityCompletions => 'community completions';

  @override
  String get createChallenge => 'Create challenge';

  @override
  String get buyMock => 'Simulated purchase in this MVP.';

  @override
  String get gatewayMissing => 'Payment gateway is not set up yet.';

  @override
  String becomeMentor(String price) {
    return 'Become a Mentor · $price';
  }

  @override
  String get mentorActive => 'Mentor Premium is on.';

  @override
  String get catExplore => 'Explore';

  @override
  String get catFitness => 'Move';

  @override
  String get catSocial => 'Social';

  @override
  String get catCreative => 'Create';

  @override
  String get catFood => 'Food';

  @override
  String get catCity => 'City';

  @override
  String get catCourage => 'Courage';

  @override
  String get catPhoto => 'Photo';

  @override
  String get catNature => 'Nature';

  @override
  String get catRandom => 'Random';
}
