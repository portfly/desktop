import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uz.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
    Locale('de'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('ru'),
    Locale('tr'),
    Locale('uz'),
    Locale('zh'),
  ];

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out of Portfly on this device?'**
  String get logOutConfirm;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcome;

  /// No description provided for @loginHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your username or phone number'**
  String get loginHint;

  /// No description provided for @loginField.
  ///
  /// In en, this message translates to:
  /// **'Username or phone'**
  String get loginField;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get passwordRepeat;

  /// No description provided for @passwordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsDiffer;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Portfly?'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get verifyTitle;

  /// No description provided for @methodTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get methodTelegram;

  /// No description provided for @methodTotp.
  ///
  /// In en, this message translates to:
  /// **'Authenticator app'**
  String get methodTotp;

  /// No description provided for @verifyTelegramHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to your Telegram'**
  String get verifyTelegramHint;

  /// No description provided for @verifyTotpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from your authenticator app'**
  String get verifyTotpHint;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send the code again'**
  String get resendCode;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent'**
  String get codeSent;

  /// No description provided for @useAnotherLogin.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get useAnotherLogin;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Portfly'**
  String get signupTitle;

  /// No description provided for @signupHint.
  ///
  /// In en, this message translates to:
  /// **'Find work, build a team and show your portfolio'**
  String get signupHint;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get resetTitle;

  /// No description provided for @resetHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a code to the Telegram linked to your account'**
  String get resetHint;

  /// No description provided for @resetCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from Telegram. If you use an authenticator app, enter a recovery code instead: the app will be turned off.'**
  String get resetCodeHint;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @authenticatorCode.
  ///
  /// In en, this message translates to:
  /// **'Authenticator code'**
  String get authenticatorCode;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. You can sign in now.'**
  String get passwordChanged;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errGeneric;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your internet.'**
  String get errNetwork;

  /// No description provided for @errUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errUnauthorized;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get errForbidden;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errNotFound;

  /// No description provided for @errTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait a little.'**
  String get errTooManyRequests;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'The server is having trouble. Please try again soon.'**
  String get errServer;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @minimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get minimize;

  /// No description provided for @maximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get maximize;

  /// No description provided for @restoreDown.
  ///
  /// In en, this message translates to:
  /// **'Restore down'**
  String get restoreDown;

  /// No description provided for @navPorts.
  ///
  /// In en, this message translates to:
  /// **'Ports'**
  String get navPorts;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @phoneRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get phoneRequiredTitle;

  /// No description provided for @phoneRequiredAction.
  ///
  /// In en, this message translates to:
  /// **'Open security settings'**
  String get phoneRequiredAction;

  /// No description provided for @dateClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get dateClear;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @datePreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get datePreviousMonth;

  /// No description provided for @dateNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get dateNextMonth;

  /// No description provided for @commonUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get commonUsername;

  /// No description provided for @commonAgreedAmount.
  ///
  /// In en, this message translates to:
  /// **'Agreed amount'**
  String get commonAgreedAmount;

  /// No description provided for @commonPaymentVerified.
  ///
  /// In en, this message translates to:
  /// **'Payment verified'**
  String get commonPaymentVerified;

  /// No description provided for @commonMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String commonMembersCount(int count);

  /// No description provided for @commonDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String commonDueDate(String date);

  /// No description provided for @commonOpenPort.
  ///
  /// In en, this message translates to:
  /// **'Open port'**
  String get commonOpenPort;

  /// No description provided for @commonRequestToJoin.
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get commonRequestToJoin;

  /// No description provided for @commonRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get commonRole;

  /// No description provided for @commonEGFrontendEngineer.
  ///
  /// In en, this message translates to:
  /// **'e.g. Frontend engineer'**
  String get commonEGFrontendEngineer;

  /// No description provided for @commonMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get commonMessage;

  /// No description provided for @commonWhyYouAreA.
  ///
  /// In en, this message translates to:
  /// **'Why you are a good fit: experience, availability, links'**
  String get commonWhyYouAreA;

  /// No description provided for @commonNoPhoneEMail.
  ///
  /// In en, this message translates to:
  /// **'No phone, e-mail or Telegram. You talk in the port chat once accepted.'**
  String get commonNoPhoneEMail;

  /// No description provided for @commonPortPricePrice.
  ///
  /// In en, this message translates to:
  /// **'Port price: {price}'**
  String commonPortPricePrice(String price);

  /// No description provided for @commonDeliveryTime.
  ///
  /// In en, this message translates to:
  /// **'Delivery time'**
  String get commonDeliveryTime;

  /// No description provided for @commonDaysEG14.
  ///
  /// In en, this message translates to:
  /// **'Days, e.g. 14'**
  String get commonDaysEG14;

  /// No description provided for @commonSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get commonSendRequest;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonOpenToWork.
  ///
  /// In en, this message translates to:
  /// **'Open to work'**
  String get commonOpenToWork;

  /// No description provided for @commonPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get commonPort;

  /// No description provided for @commonPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get commonPriority;

  /// No description provided for @commonStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get commonStatus;

  /// No description provided for @commonToDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get commonToDo;

  /// No description provided for @commonInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get commonInProgress;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonAddToCandidates.
  ///
  /// In en, this message translates to:
  /// **'Add to candidates'**
  String get commonAddToCandidates;

  /// No description provided for @commonAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get commonAccept;

  /// No description provided for @commonDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get commonDecline;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get commonManage;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get commonMembers;

  /// No description provided for @commonOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get commonOwner;

  /// No description provided for @commonMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get commonMember;

  /// No description provided for @commonNoDescriptionYet.
  ///
  /// In en, this message translates to:
  /// **'No description yet.'**
  String get commonNoDescriptionYet;

  /// No description provided for @commonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get commonCompleted;

  /// No description provided for @commonAll2.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll2;

  /// No description provided for @commonNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get commonNotSet;

  /// No description provided for @commonUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get commonUpload;

  /// No description provided for @commonOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get commonOverview;

  /// No description provided for @commonAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get commonAnalytics;

  /// No description provided for @commonType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get commonType;

  /// No description provided for @commonImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get commonImage;

  /// No description provided for @commonTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get commonTitle;

  /// No description provided for @commonDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get commonDescription;

  /// No description provided for @commonDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get commonDocument;

  /// No description provided for @commonPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String commonPeopleCount(int count);

  /// No description provided for @commonTrafficSources.
  ///
  /// In en, this message translates to:
  /// **'Traffic sources'**
  String get commonTrafficSources;

  /// No description provided for @commonNewPort.
  ///
  /// In en, this message translates to:
  /// **'New port'**
  String get commonNewPort;

  /// No description provided for @commonInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get commonInReview;

  /// No description provided for @commonDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String commonDaysCount(int count);

  /// No description provided for @commonDueDate2.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get commonDueDate2;

  /// No description provided for @commonNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get commonNoDueDate;

  /// No description provided for @commonTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get commonTeam;

  /// No description provided for @commonProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get commonProgress;

  /// No description provided for @commonYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get commonYou;

  /// No description provided for @commonInviteMember.
  ///
  /// In en, this message translates to:
  /// **'Invite member'**
  String get commonInviteMember;

  /// No description provided for @commonStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get commonStart;

  /// No description provided for @commonDeleteName.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String commonDeleteName(String name);

  /// No description provided for @commonCloseAndPayOut.
  ///
  /// In en, this message translates to:
  /// **'Close and pay out'**
  String get commonCloseAndPayOut;

  /// No description provided for @commonSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get commonSignIn;

  /// No description provided for @commonNewTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get commonNewTask;

  /// No description provided for @commonBacklog.
  ///
  /// In en, this message translates to:
  /// **'Backlog'**
  String get commonBacklog;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullScreen;

  /// No description provided for @exitFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFullScreen;

  /// No description provided for @portfolioBadgeVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified with documents'**
  String get portfolioBadgeVerified;

  /// No description provided for @portfolioBadgePremium.
  ///
  /// In en, this message translates to:
  /// **'Premium member'**
  String get portfolioBadgePremium;

  /// No description provided for @homePlanPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get homePlanPremium;

  /// No description provided for @homePremiumUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String homePremiumUntil(String date);

  /// No description provided for @confirmSolve.
  ///
  /// In en, this message translates to:
  /// **'Solve to confirm: {problem}'**
  String confirmSolve(String problem);

  /// No description provided for @confirmAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get confirmAnswer;

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Portfly'**
  String get trayOpen;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayQuit;

  /// No description provided for @desktopStillRunning.
  ///
  /// In en, this message translates to:
  /// **'Portfly is still running'**
  String get desktopStillRunning;

  /// No description provided for @desktopStillRunningHint.
  ///
  /// In en, this message translates to:
  /// **'New messages will show up here. To close it completely, use the icon near the clock.'**
  String get desktopStillRunningHint;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Portfly {version} is available'**
  String updateAvailable(String version);

  /// No description provided for @updateInstall.
  ///
  /// In en, this message translates to:
  /// **'Install {version}'**
  String updateInstall(String version);

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {percent}%'**
  String updateDownloading(String percent);

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get updateInstalling;

  /// No description provided for @updateDownloadingPlain.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get updateDownloadingPlain;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t install the update. Try again or download it from portfly.me/download.'**
  String get updateFailed;

  /// No description provided for @chatSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search ports and members'**
  String get chatSearchHint;

  /// No description provided for @chatNoConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get chatNoConversations;

  /// No description provided for @chatNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No conversations match “{query}”.'**
  String chatNoMatches(String query);

  /// No description provided for @chatNoConversationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get chatNoConversationsTitle;

  /// No description provided for @chatNoConversationsHint.
  ///
  /// In en, this message translates to:
  /// **'Every port has a team chat. Create a port or join one to start talking with the team.'**
  String get chatNoConversationsHint;

  /// No description provided for @chatPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a conversation'**
  String get chatPickTitle;

  /// No description provided for @chatPickHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a port on the left to open its chat.'**
  String get chatPickHint;

  /// No description provided for @chatCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get chatCompleted;

  /// No description provided for @chatNoMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatNoMessagesYet;

  /// No description provided for @chatDeletedUser.
  ///
  /// In en, this message translates to:
  /// **'Deleted user'**
  String get chatDeletedUser;

  /// No description provided for @chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @chatPhotoFrom.
  ///
  /// In en, this message translates to:
  /// **'Photo from {name}'**
  String chatPhotoFrom(String name);

  /// No description provided for @chatPhotoFromYou.
  ///
  /// In en, this message translates to:
  /// **'Photo from you'**
  String get chatPhotoFromYou;

  /// No description provided for @chatImageFailed.
  ///
  /// In en, this message translates to:
  /// **'The image could not be loaded.'**
  String get chatImageFailed;

  /// No description provided for @chatEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get chatEdited;

  /// No description provided for @chatEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing message'**
  String get chatEditing;

  /// No description provided for @chatReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get chatReply;

  /// No description provided for @chatReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String chatReplyingTo(String name);

  /// No description provided for @chatCancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get chatCancelReply;

  /// No description provided for @chatWriteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get chatWriteHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatAttachImage.
  ///
  /// In en, this message translates to:
  /// **'Attach image'**
  String get chatAttachImage;

  /// No description provided for @chatRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get chatRemoveImage;

  /// No description provided for @chatImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get chatImages;

  /// No description provided for @chatLoadOlder.
  ///
  /// In en, this message translates to:
  /// **'Load older messages'**
  String get chatLoadOlder;

  /// No description provided for @chatNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages.'**
  String get chatNoMessages;

  /// No description provided for @chatSayHello.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hello!'**
  String get chatSayHello;

  /// No description provided for @chatClosedNote.
  ///
  /// In en, this message translates to:
  /// **'This port is closed. The chat history is read-only.'**
  String get chatClosedNote;

  /// No description provided for @chatDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get chatDeleteTitle;

  /// No description provided for @chatDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The message will be removed for everyone in the port.'**
  String get chatDeleteMessage;

  /// No description provided for @chatMessageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get chatMessageDeleted;

  /// No description provided for @chatTaskNoAccess.
  ///
  /// In en, this message translates to:
  /// **'This task is not assigned to you. Only the port owner, admins and assignees can open it.'**
  String get chatTaskNoAccess;

  /// No description provided for @chatMemberYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String chatMemberYou(String name);

  /// No description provided for @chatPortDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String chatPortDue(String date);

  /// No description provided for @chatOpenInPort.
  ///
  /// In en, this message translates to:
  /// **'Open in port'**
  String get chatOpenInPort;

  /// No description provided for @chatUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread message} other{{count} unread messages}}'**
  String chatUnread(int count);

  /// No description provided for @chatSizeBytes.
  ///
  /// In en, this message translates to:
  /// **'{value} B'**
  String chatSizeBytes(String value);

  /// No description provided for @chatSizeKb.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String chatSizeKb(String value);

  /// No description provided for @chatSizeMb.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String chatSizeMb(String value);

  /// No description provided for @chatSizeGb.
  ///
  /// In en, this message translates to:
  /// **'{value} GB'**
  String chatSizeGb(String value);

  /// No description provided for @chatAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get chatAttach;

  /// No description provided for @chatAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get chatAttachFile;

  /// No description provided for @chatPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get chatPaste;

  /// No description provided for @chatCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get chatCopied;

  /// No description provided for @chatCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy'**
  String get chatCopyFailed;

  /// No description provided for @chatCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get chatCopyText;

  /// No description provided for @chatCopyImage.
  ///
  /// In en, this message translates to:
  /// **'Copy image'**
  String get chatCopyImage;

  /// No description provided for @chatCopyFile.
  ///
  /// In en, this message translates to:
  /// **'Copy {name}'**
  String chatCopyFile(String name);

  /// No description provided for @notifUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notifUnread;

  /// No description provided for @notifMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notifMarkAllRead;

  /// No description provided for @notifShowOlder.
  ///
  /// In en, this message translates to:
  /// **'Show older'**
  String get notifShowOlder;

  /// No description provided for @notifCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notifCaughtUp;

  /// No description provided for @notifCaughtUpHint.
  ///
  /// In en, this message translates to:
  /// **'No unread notifications.'**
  String get notifCaughtUpHint;

  /// No description provided for @notifEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notifEmpty;

  /// No description provided for @notifEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Invitations, requests, offers and task updates will show up here.'**
  String get notifEmptyHint;

  /// No description provided for @portsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search ports'**
  String get portsSearchHint;

  /// No description provided for @portsRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get portsRoleOwner;

  /// No description provided for @portsRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get portsRoleMember;

  /// No description provided for @portsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No ports here'**
  String get portsEmptyTitle;

  /// No description provided for @portsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Try another filter, or start a new port.'**
  String get portsEmptyHint;

  /// No description provided for @portStatusTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get portStatusTrack;

  /// No description provided for @portStatusRisk.
  ///
  /// In en, this message translates to:
  /// **'At risk'**
  String get portStatusRisk;

  /// No description provided for @portVisibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get portVisibilityPublic;

  /// No description provided for @portVisibilityLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get portVisibilityLink;

  /// No description provided for @portVisibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get portVisibilityPrivate;

  /// No description provided for @portVisibilityPublicHint.
  ///
  /// In en, this message translates to:
  /// **'Listed in Explore, anyone can request to join'**
  String get portVisibilityPublicHint;

  /// No description provided for @portVisibilityLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Not listed, anyone with the link can view and request'**
  String get portVisibilityLinkHint;

  /// No description provided for @portVisibilityPrivateHint.
  ///
  /// In en, this message translates to:
  /// **'Only your team'**
  String get portVisibilityPrivateHint;

  /// No description provided for @portRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get portRoleAdmin;

  /// No description provided for @portOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open task} other{{count} open tasks}}'**
  String portOpenTasks(int count);

  /// No description provided for @portNoOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'No open tasks'**
  String get portNoOpenTasks;

  /// No description provided for @portCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create port'**
  String get portCreateAction;

  /// No description provided for @portName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get portName;

  /// No description provided for @portNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mobile app redesign'**
  String get portNameHint;

  /// No description provided for @portPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price, {currency}'**
  String portPriceLabel(String currency);

  /// No description provided for @portPriceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1500'**
  String get portPriceHint;

  /// No description provided for @portOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get portOptional;

  /// No description provided for @portDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Goal, scope, links…'**
  String get portDescriptionHint;

  /// No description provided for @portVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get portVisibility;

  /// No description provided for @portChat.
  ///
  /// In en, this message translates to:
  /// **'Port chat'**
  String get portChat;

  /// No description provided for @portTabTimers.
  ///
  /// In en, this message translates to:
  /// **'Timers'**
  String get portTabTimers;

  /// No description provided for @portTabHiring.
  ///
  /// In en, this message translates to:
  /// **'Hiring'**
  String get portTabHiring;

  /// No description provided for @portTabDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get portTabDocuments;

  /// No description provided for @portOwnerLine.
  ///
  /// In en, this message translates to:
  /// **'Owner: {name}'**
  String portOwnerLine(String name);

  /// No description provided for @portClosedNote.
  ///
  /// In en, this message translates to:
  /// **'This port is closed. Its history stays read-only.'**
  String get portClosedNote;

  /// No description provided for @portAbout.
  ///
  /// In en, this message translates to:
  /// **'About this port'**
  String get portAbout;

  /// No description provided for @portPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get portPrice;

  /// No description provided for @portNoFixedPrice.
  ///
  /// In en, this message translates to:
  /// **'No fixed price'**
  String get portNoFixedPrice;

  /// No description provided for @portHiringOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get portHiringOpen;

  /// No description provided for @portHiringPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get portHiringPaused;

  /// No description provided for @portHiringPausedButton.
  ///
  /// In en, this message translates to:
  /// **'Hiring is paused'**
  String get portHiringPausedButton;

  /// No description provided for @portOpenRoles.
  ///
  /// In en, this message translates to:
  /// **'Open roles'**
  String get portOpenRoles;

  /// No description provided for @portAnyRole.
  ///
  /// In en, this message translates to:
  /// **'Any role. Tell the owner how you can help.'**
  String get portAnyRole;

  /// No description provided for @portMyStatusRequest.
  ///
  /// In en, this message translates to:
  /// **'Request sent, waiting for the owner'**
  String get portMyStatusRequest;

  /// No description provided for @portMyStatusCandidate.
  ///
  /// In en, this message translates to:
  /// **'You are a candidate'**
  String get portMyStatusCandidate;

  /// No description provided for @portMyStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Your request was declined'**
  String get portMyStatusRejected;

  /// No description provided for @portMyStatusInvited.
  ///
  /// In en, this message translates to:
  /// **'You are invited to this port'**
  String get portMyStatusInvited;

  /// No description provided for @portInvitationAccepted.
  ///
  /// In en, this message translates to:
  /// **'You joined the port'**
  String get portInvitationAccepted;

  /// No description provided for @portViewOffer.
  ///
  /// In en, this message translates to:
  /// **'View offer'**
  String get portViewOffer;

  /// No description provided for @portRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get portRequestSent;

  /// No description provided for @portJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get portJoinTitle;

  /// No description provided for @portJoinHint.
  ///
  /// In en, this message translates to:
  /// **'The owner of {name} reviews your request.'**
  String portJoinHint(String name);

  /// No description provided for @portJoinPrice.
  ///
  /// In en, this message translates to:
  /// **'Your price, {currency}'**
  String portJoinPrice(String currency);

  /// No description provided for @portStatProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Weighted by task level'**
  String get portStatProgressHint;

  /// No description provided for @portStatOpen.
  ///
  /// In en, this message translates to:
  /// **'Open tasks'**
  String get portStatOpen;

  /// No description provided for @portStatOpenHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None in backlog} other{{count} in backlog}}'**
  String portStatOpenHint(int count);

  /// No description provided for @portStatReview.
  ///
  /// In en, this message translates to:
  /// **'Waiting for review'**
  String get portStatReview;

  /// No description provided for @portStatNothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get portStatNothingWaiting;

  /// No description provided for @portPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get portPaid;

  /// No description provided for @portPaidOf.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total}'**
  String portPaidOf(String paid, String total);

  /// No description provided for @portUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get portUpdated;

  /// No description provided for @portView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get portView;

  /// No description provided for @portOpenTasksAction.
  ///
  /// In en, this message translates to:
  /// **'Open tasks'**
  String get portOpenTasksAction;

  /// No description provided for @portOnlyOwnerManages.
  ///
  /// In en, this message translates to:
  /// **'only the owner can add or remove members'**
  String get portOnlyOwnerManages;

  /// No description provided for @portInviteHint.
  ///
  /// In en, this message translates to:
  /// **'They get a notification and join after they accept.'**
  String get portInviteHint;

  /// No description provided for @portInviteSend.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get portInviteSend;

  /// No description provided for @portInviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {name}'**
  String portInviteSent(String name);

  /// No description provided for @portUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. omar_haddad'**
  String get portUsernameHint;

  /// No description provided for @portMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get portMemberTitle;

  /// No description provided for @portAgreed.
  ///
  /// In en, this message translates to:
  /// **'agreed {amount}'**
  String portAgreed(String amount);

  /// No description provided for @portLockedUntilClose.
  ///
  /// In en, this message translates to:
  /// **'locked until the port closes'**
  String get portLockedUntilClose;

  /// No description provided for @portAdminOn.
  ///
  /// In en, this message translates to:
  /// **'{name} is now an admin'**
  String portAdminOn(String name);

  /// No description provided for @portAdminOff.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer an admin'**
  String portAdminOff(String name);

  /// No description provided for @portRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get portRemove;

  /// No description provided for @portRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String portRemoveTitle(String name);

  /// No description provided for @portRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'They will lose access to this port.'**
  String get portRemoveMessage;

  /// No description provided for @portRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String portRemoved(String name);

  /// No description provided for @portPendingInvites.
  ///
  /// In en, this message translates to:
  /// **'Pending invitations'**
  String get portPendingInvites;

  /// No description provided for @portInvitedAgo.
  ///
  /// In en, this message translates to:
  /// **'invited {time}'**
  String portInvitedAgo(String time);

  /// No description provided for @portWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get portWaiting;

  /// No description provided for @portKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get portKeep;

  /// No description provided for @portInviteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get portInviteCancel;

  /// No description provided for @portInviteCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation for {name}?'**
  String portInviteCancelTitle(String name);

  /// No description provided for @portInviteCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'The invitation will stop working. You can invite them again later.'**
  String get portInviteCancelMessage;

  /// No description provided for @portInviteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Invitation cancelled'**
  String get portInviteCancelled;

  /// No description provided for @portStageRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get portStageRequested;

  /// No description provided for @portStageCandidates.
  ///
  /// In en, this message translates to:
  /// **'Candidates'**
  String get portStageCandidates;

  /// No description provided for @portStageAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get portStageAccepted;

  /// No description provided for @portStageRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get portStageRejected;

  /// No description provided for @portStageRequestedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No new requests.'**
  String get portStageRequestedEmpty;

  /// No description provided for @portStageCandidatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No candidates yet. Add people from Requested.'**
  String get portStageCandidatesEmpty;

  /// No description provided for @portStageAcceptedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody accepted yet.'**
  String get portStageAcceptedEmpty;

  /// No description provided for @portStageRejectedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rejected requests.'**
  String get portStageRejectedEmpty;

  /// No description provided for @portHiringStateClosed.
  ///
  /// In en, this message translates to:
  /// **'This port is closed, hiring is over'**
  String get portHiringStateClosed;

  /// No description provided for @portHiringStateOpen.
  ///
  /// In en, this message translates to:
  /// **'Hiring is open, people can request to join'**
  String get portHiringStateOpen;

  /// No description provided for @portHiringStatePaused.
  ///
  /// In en, this message translates to:
  /// **'Hiring is paused, no new requests'**
  String get portHiringStatePaused;

  /// No description provided for @portPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get portPause;

  /// No description provided for @portPauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause hiring?'**
  String get portPauseTitle;

  /// No description provided for @portPauseMessage.
  ///
  /// In en, this message translates to:
  /// **'People will not be able to send new requests. Current requests stay here.'**
  String get portPauseMessage;

  /// No description provided for @portPauseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Pause hiring'**
  String get portPauseConfirm;

  /// No description provided for @portHiringStartedToast.
  ///
  /// In en, this message translates to:
  /// **'Hiring started'**
  String get portHiringStartedToast;

  /// No description provided for @portHiringPausedToast.
  ///
  /// In en, this message translates to:
  /// **'Hiring paused'**
  String get portHiringPausedToast;

  /// No description provided for @portApplicant.
  ///
  /// In en, this message translates to:
  /// **'Applicant'**
  String get portApplicant;

  /// No description provided for @portRequestedOn.
  ///
  /// In en, this message translates to:
  /// **'Requested {date}'**
  String portRequestedOn(String date);

  /// No description provided for @portAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked {amount}'**
  String portAsked(String amount);

  /// No description provided for @portOfferBadge.
  ///
  /// In en, this message translates to:
  /// **'Offer {amount}, waiting'**
  String portOfferBadge(String amount);

  /// No description provided for @portReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get portReject;

  /// No description provided for @portRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject {name}?'**
  String portRejectTitle(String name);

  /// No description provided for @portRejectMessage.
  ///
  /// In en, this message translates to:
  /// **'The request will move to Rejected.'**
  String get portRejectMessage;

  /// No description provided for @portRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} rejected'**
  String portRejected(String name);

  /// No description provided for @portReconsiderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reconsider'**
  String get portReconsiderConfirm;

  /// No description provided for @portReconsiderTitle.
  ///
  /// In en, this message translates to:
  /// **'Reconsider {name}?'**
  String portReconsiderTitle(String name);

  /// No description provided for @portReconsiderMessage.
  ///
  /// In en, this message translates to:
  /// **'The request will go back to Requested.'**
  String get portReconsiderMessage;

  /// No description provided for @portMovedToRequested.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to Requested'**
  String portMovedToRequested(String name);

  /// No description provided for @portCandidateTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to candidates?'**
  String portCandidateTitle(String name);

  /// No description provided for @portCandidateMessage.
  ///
  /// In en, this message translates to:
  /// **'Applied as {role}.'**
  String portCandidateMessage(String role);

  /// No description provided for @portCandidateMessageOffer.
  ///
  /// In en, this message translates to:
  /// **'Applied as {role}. You can then send an offer.'**
  String portCandidateMessageOffer(String role);

  /// No description provided for @portAddedCandidate.
  ///
  /// In en, this message translates to:
  /// **'{name} added to candidates'**
  String portAddedCandidate(String name);

  /// No description provided for @portAcceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept {name}?'**
  String portAcceptTitle(String name);

  /// No description provided for @portAcceptMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will join {port} as {role}.'**
  String portAcceptMessage(String name, String port, String role);

  /// No description provided for @portJoinedPort.
  ///
  /// In en, this message translates to:
  /// **'{name} joined {port}'**
  String portJoinedPort(String name, String port);

  /// No description provided for @portJoinedBadge.
  ///
  /// In en, this message translates to:
  /// **'Joined the port'**
  String get portJoinedBadge;

  /// No description provided for @portOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get portOffer;

  /// No description provided for @portOfferTitleOwner.
  ///
  /// In en, this message translates to:
  /// **'Offer for {name}'**
  String portOfferTitleOwner(String name);

  /// No description provided for @portOfferTitleCandidate.
  ///
  /// In en, this message translates to:
  /// **'Offer from {name}'**
  String portOfferTitleCandidate(String name);

  /// No description provided for @portOfferForRole.
  ///
  /// In en, this message translates to:
  /// **'{applicant} for {port}'**
  String portOfferForRole(String applicant, String port);

  /// No description provided for @portOfferFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String portOfferFrom(String name);

  /// No description provided for @portOfferMake.
  ///
  /// In en, this message translates to:
  /// **'Make offer'**
  String get portOfferMake;

  /// No description provided for @portOfferChange.
  ///
  /// In en, this message translates to:
  /// **'Change offer'**
  String get portOfferChange;

  /// No description provided for @portOfferSend.
  ///
  /// In en, this message translates to:
  /// **'Send offer'**
  String get portOfferSend;

  /// No description provided for @portOfferSent.
  ///
  /// In en, this message translates to:
  /// **'Offer sent'**
  String get portOfferSent;

  /// No description provided for @portOfferAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked'**
  String get portOfferAsked;

  /// No description provided for @portOfferYourBid.
  ///
  /// In en, this message translates to:
  /// **'Your bid'**
  String get portOfferYourBid;

  /// No description provided for @portOfferAgreed.
  ///
  /// In en, this message translates to:
  /// **'Agreed'**
  String get portOfferAgreed;

  /// No description provided for @portOfferPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending offer'**
  String get portOfferPendingTitle;

  /// No description provided for @portOfferWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for answer'**
  String get portOfferWaiting;

  /// No description provided for @portOfferWaitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to answer.'**
  String portOfferWaitingFor(String name);

  /// No description provided for @portOfferClosedHint.
  ///
  /// In en, this message translates to:
  /// **'This port is closed, so the offer can only be declined.'**
  String get portOfferClosedHint;

  /// No description provided for @portOfferAcceptHint.
  ///
  /// In en, this message translates to:
  /// **'Accept to join {port}. The amount is paid out when the port is closed.'**
  String portOfferAcceptHint(String port);

  /// No description provided for @portOfferAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept offer'**
  String get portOfferAccept;

  /// No description provided for @portOfferJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined {port}'**
  String portOfferJoined(String port);

  /// No description provided for @portOfferDeclinedToast.
  ///
  /// In en, this message translates to:
  /// **'Offer declined'**
  String get portOfferDeclinedToast;

  /// No description provided for @portOfferWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get portOfferWithdraw;

  /// No description provided for @portOfferWithdrawnToast.
  ///
  /// In en, this message translates to:
  /// **'Offer withdrawn'**
  String get portOfferWithdrawnToast;

  /// No description provided for @portOfferNone.
  ///
  /// In en, this message translates to:
  /// **'No offer yet. The owner is reviewing candidates.'**
  String get portOfferNone;

  /// No description provided for @portOfferPayFirst.
  ///
  /// In en, this message translates to:
  /// **'Pay the port price first. Offers can be sent once the payment is verified.'**
  String get portOfferPayFirst;

  /// No description provided for @portOfferAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount, {currency}'**
  String portOfferAmount(String currency);

  /// No description provided for @portOfferAvailable.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount} is left of the port price.'**
  String portOfferAvailable(String amount);

  /// No description provided for @portOfferNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get portOfferNote;

  /// No description provided for @portOfferNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Scope, timeline, milestones…'**
  String get portOfferNoteHint;

  /// No description provided for @portOfferHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get portOfferHistory;

  /// No description provided for @portOfferAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get portOfferAccepted;

  /// No description provided for @portOfferDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get portOfferDeclined;

  /// No description provided for @portOfferWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get portOfferWithdrawn;

  /// No description provided for @portOfferPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get portOfferPending;

  /// No description provided for @portOfferAnswered.
  ///
  /// In en, this message translates to:
  /// **'{created}, answered {responded}'**
  String portOfferAnswered(String created, String responded);

  /// No description provided for @portDocSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or key'**
  String get portDocSearch;

  /// No description provided for @portUploading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Uploading {count}…}}'**
  String portUploading(int count);

  /// No description provided for @portUploaded.
  ///
  /// In en, this message translates to:
  /// **'{file} uploaded as {key}'**
  String portUploaded(String file, String key);

  /// No description provided for @portDocCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String portDocCount(int count);

  /// No description provided for @portDocEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get portDocEmptyTitle;

  /// No description provided for @portDocEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Upload specs, spreadsheets, PDFs or images once, then discuss them in chat with their key.'**
  String get portDocEmptyHint;

  /// No description provided for @portDocEmptyClosed.
  ///
  /// In en, this message translates to:
  /// **'This port is closed and has no documents.'**
  String get portDocEmptyClosed;

  /// No description provided for @portDocNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No documents match “{query}”.'**
  String portDocNoMatch(String query);

  /// No description provided for @portDocKindSheet.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet'**
  String get portDocKindSheet;

  /// No description provided for @portDocKindPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get portDocKindPdf;

  /// No description provided for @portCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy {key}'**
  String portCopyKey(String key);

  /// No description provided for @portKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'{key} copied, paste it in chat'**
  String portKeyCopied(String key);

  /// No description provided for @portDownload.
  ///
  /// In en, this message translates to:
  /// **'Download {name}'**
  String portDownload(String name);

  /// No description provided for @portDocOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this file.'**
  String get portDocOpenFailed;

  /// No description provided for @portDocDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Chat messages that mention this document will show it as removed.'**
  String get portDocDeleteMessage;

  /// No description provided for @portDocDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String portDocDeleted(String name);

  /// No description provided for @portSettingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get portSettingsGeneral;

  /// No description provided for @portSettingsJobPost.
  ///
  /// In en, this message translates to:
  /// **'Job post'**
  String get portSettingsJobPost;

  /// No description provided for @portSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get portSettingsSaved;

  /// No description provided for @portPriceVerifiedHint.
  ///
  /// In en, this message translates to:
  /// **'Fixed price. The post gets Payment verified once it is paid.'**
  String get portPriceVerifiedHint;

  /// No description provided for @portRolesHint.
  ///
  /// In en, this message translates to:
  /// **'Comma separated. People pick one when they request to join.'**
  String get portRolesHint;

  /// No description provided for @portRolesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Frontend engineer, Designer'**
  String get portRolesPlaceholder;

  /// No description provided for @portPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get portPayment;

  /// No description provided for @portPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String portPay(String amount);

  /// No description provided for @portPayStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get portPayStarting;

  /// No description provided for @portPayHintVerified.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid. The post shows Payment verified.'**
  String portPayHintVerified(String amount);

  /// No description provided for @portPayHintNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing was paid for this port.'**
  String get portPayHintNothing;

  /// No description provided for @portPayHintNoPrice.
  ///
  /// In en, this message translates to:
  /// **'Set a price first, then pay it to get Payment verified.'**
  String get portPayHintNoPrice;

  /// No description provided for @portPayHintSave.
  ///
  /// In en, this message translates to:
  /// **'Save the new price before paying.'**
  String get portPayHintSave;

  /// No description provided for @portPayHintPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} to get Payment verified on the post.'**
  String portPayHintPay(String amount);

  /// No description provided for @portPaymentWaiting.
  ///
  /// In en, this message translates to:
  /// **'Payment of {amount} started {time}, waiting for confirmation from the payment system.'**
  String portPaymentWaiting(String amount, String time);

  /// No description provided for @portPaymentPaidOn.
  ///
  /// In en, this message translates to:
  /// **'{created}, paid {paid}'**
  String portPaymentPaidOn(String created, String paid);

  /// No description provided for @portPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get portPaymentPending;

  /// No description provided for @portPaymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get portPaymentPaid;

  /// No description provided for @portPaymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get portPaymentCancelled;

  /// No description provided for @portPaymentRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get portPaymentRefunded;

  /// No description provided for @portCloseHint.
  ///
  /// In en, this message translates to:
  /// **'Marks the port Completed, pays every member the agreed amount and returns the unspent part of the price to you. This can\'t be undone.'**
  String get portCloseHint;

  /// No description provided for @portCloseReview.
  ///
  /// In en, this message translates to:
  /// **'Review and close'**
  String get portCloseReview;

  /// No description provided for @portClosedPaid.
  ///
  /// In en, this message translates to:
  /// **'The team was paid. The money is on their Earnings balance.'**
  String get portClosedPaid;

  /// No description provided for @portTransferRefund.
  ///
  /// In en, this message translates to:
  /// **'Unspent price'**
  String get portTransferRefund;

  /// No description provided for @portFeeLine.
  ///
  /// In en, this message translates to:
  /// **'{amount}, fee {fee}'**
  String portFeeLine(String amount, String fee);

  /// No description provided for @portFee.
  ///
  /// In en, this message translates to:
  /// **'fee {amount}'**
  String portFee(String amount);

  /// No description provided for @portCloseModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Close {name}?'**
  String portCloseModalTitle(String name);

  /// No description provided for @portCloseModalHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone below gets paid from the port price. This can\'t be undone.'**
  String get portCloseModalHint;

  /// No description provided for @portCloseRefund.
  ///
  /// In en, this message translates to:
  /// **'Unspent part of the price'**
  String get portCloseRefund;

  /// No description provided for @portCloseNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing was paid for this port, it is only marked Completed.'**
  String get portCloseNothing;

  /// No description provided for @portClosePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String portClosePaid(String amount);

  /// No description provided for @portClosePaidFee.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid}, Portfly fee {percent}% = {total}'**
  String portClosePaidFee(String paid, String percent, String total);

  /// No description provided for @portClosedToast.
  ///
  /// In en, this message translates to:
  /// **'Port closed, the team was paid'**
  String get portClosedToast;

  /// No description provided for @portDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get portDangerZone;

  /// No description provided for @portDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Removes all tasks, documents, chat, members and hiring data. A port that holds paid money has to be closed first.'**
  String get portDeleteHint;

  /// No description provided for @portDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'All tasks, documents, chat, members and hiring data will be removed. This cannot be undone.'**
  String get portDeleteMessage;

  /// No description provided for @portDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete port'**
  String get portDeleteConfirm;

  /// No description provided for @portUnsaved.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes'**
  String get portUnsaved;

  /// No description provided for @portDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get portDiscard;

  /// No description provided for @portAnalyticsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get portAnalyticsCompleted;

  /// No description provided for @portAnalyticsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task in total} other{{count} tasks in total}}'**
  String portAnalyticsTotal(int count);

  /// No description provided for @portAnalyticsBugs.
  ///
  /// In en, this message translates to:
  /// **'Open bugs'**
  String get portAnalyticsBugs;

  /// No description provided for @portAnalyticsNoBugs.
  ///
  /// In en, this message translates to:
  /// **'No open bugs'**
  String get portAnalyticsNoBugs;

  /// No description provided for @portAnalyticsFixBugs.
  ///
  /// In en, this message translates to:
  /// **'Fix before the next release'**
  String get portAnalyticsFixBugs;

  /// No description provided for @portNoPriceSet.
  ///
  /// In en, this message translates to:
  /// **'No price set'**
  String get portNoPriceSet;

  /// No description provided for @portAnalyticsByStatus.
  ///
  /// In en, this message translates to:
  /// **'Tasks by status'**
  String get portAnalyticsByStatus;

  /// No description provided for @portAnalyticsByStatusHint.
  ///
  /// In en, this message translates to:
  /// **'Board and backlog together'**
  String get portAnalyticsByStatusHint;

  /// No description provided for @portAnalyticsWorkload.
  ///
  /// In en, this message translates to:
  /// **'Workload'**
  String get portAnalyticsWorkload;

  /// No description provided for @portAnalyticsWorkloadHint.
  ///
  /// In en, this message translates to:
  /// **'Open tasks per member, weighted by level'**
  String get portAnalyticsWorkloadHint;

  /// No description provided for @portAnalyticsOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} open}}'**
  String portAnalyticsOpenCount(int count);

  /// No description provided for @portAnalyticsByType.
  ///
  /// In en, this message translates to:
  /// **'Tasks by type'**
  String get portAnalyticsByType;

  /// No description provided for @portAnalyticsByTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Stories, tasks and bugs'**
  String get portAnalyticsByTypeHint;

  /// No description provided for @portAnalyticsFunnel.
  ///
  /// In en, this message translates to:
  /// **'Hiring funnel'**
  String get portAnalyticsFunnel;

  /// No description provided for @portAnalyticsFunnelHint.
  ///
  /// In en, this message translates to:
  /// **'Applicants by stage'**
  String get portAnalyticsFunnelHint;

  /// No description provided for @portStatusReviewTask.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get portStatusReviewTask;

  /// No description provided for @portTypeStories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get portTypeStories;

  /// No description provided for @portTypeBugs.
  ///
  /// In en, this message translates to:
  /// **'Bugs'**
  String get portTypeBugs;

  /// No description provided for @portCreateDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this port?'**
  String get portCreateDiscardTitle;

  /// No description provided for @portCreateDiscardHint.
  ///
  /// In en, this message translates to:
  /// **'What you entered will not be saved.'**
  String get portCreateDiscardHint;

  /// No description provided for @portCreateDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get portCreateDiscard;

  /// No description provided for @portStepBasicsTitle.
  ///
  /// In en, this message translates to:
  /// **'What is the port about?'**
  String get portStepBasicsTitle;

  /// No description provided for @portStepBasicsHint.
  ///
  /// In en, this message translates to:
  /// **'Give it a clear name and describe the goal.'**
  String get portStepBasicsHint;

  /// No description provided for @portStepTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Price and deadline'**
  String get portStepTermsTitle;

  /// No description provided for @portStepTermsHint.
  ///
  /// In en, this message translates to:
  /// **'You can change both later.'**
  String get portStepTermsHint;

  /// No description provided for @portStepTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can see it?'**
  String get portStepTeamTitle;

  /// No description provided for @portStepTeamHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the visibility and the roles you need.'**
  String get portStepTeamHint;

  /// No description provided for @portStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String portStepOf(String step, String total);

  /// No description provided for @portNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get portNext;

  /// No description provided for @portPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get portPreview;

  /// No description provided for @portInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 day} other{In {count} days}}'**
  String portInDays(int count);

  /// No description provided for @portRolesLabel.
  ///
  /// In en, this message translates to:
  /// **'Roles you need'**
  String get portRolesLabel;

  /// No description provided for @portRoleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add role'**
  String get portRoleAdd;

  /// No description provided for @portRoleRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove role'**
  String get portRoleRemove;

  /// No description provided for @portInvitedTo.
  ///
  /// In en, this message translates to:
  /// **'You are invited to {port}'**
  String portInvitedTo(String port);

  /// No description provided for @portsAssignedToMe.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me'**
  String get portsAssignedToMe;

  /// No description provided for @portsDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get portsDueSoon;

  /// No description provided for @portsNoMyTasks.
  ///
  /// In en, this message translates to:
  /// **'No open tasks assigned to you.'**
  String get portsNoMyTasks;

  /// No description provided for @portsSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select a port to see its summary and open it.'**
  String get portsSelectHint;

  /// No description provided for @portYourRole.
  ///
  /// In en, this message translates to:
  /// **'Your role'**
  String get portYourRole;

  /// No description provided for @portProfessions.
  ///
  /// In en, this message translates to:
  /// **'Professions'**
  String get portProfessions;

  /// No description provided for @portSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get portSkills;

  /// No description provided for @portProfessionsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search professions…'**
  String get portProfessionsSearch;

  /// No description provided for @portSkillsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search skills…'**
  String get portSkillsSearch;

  /// No description provided for @portTagsAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add more…'**
  String get portTagsAddMore;

  /// No description provided for @portProfessionsLimit.
  ///
  /// In en, this message translates to:
  /// **'At most {max} professions'**
  String portProfessionsLimit(String max);

  /// No description provided for @portSkillsLimit.
  ///
  /// In en, this message translates to:
  /// **'At most {max} skills'**
  String portSkillsLimit(String max);

  /// No description provided for @portProfessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No professions match “{query}”'**
  String portProfessionsEmpty(String query);

  /// No description provided for @portSkillsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No skills match “{query}”'**
  String portSkillsEmpty(String query);

  /// No description provided for @portTagRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String portTagRemove(String name);

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Photo, name, bio and work preferences.'**
  String get settingsProfileHint;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsSecurityHint.
  ///
  /// In en, this message translates to:
  /// **'Password, two-step sign-in, phone and devices.'**
  String get settingsSecurityHint;

  /// No description provided for @settingsBilling.
  ///
  /// In en, this message translates to:
  /// **'Plan and limits'**
  String get settingsBilling;

  /// No description provided for @settingsBillingHint.
  ///
  /// In en, this message translates to:
  /// **'Your plan, what you have used and what Premium adds.'**
  String get settingsBillingHint;

  /// No description provided for @settingsPlanFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get settingsPlanFree;

  /// No description provided for @settingsPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get settingsPlanTitle;

  /// No description provided for @settingsCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get settingsCurrentPlan;

  /// No description provided for @settingsPlanFreeHint.
  ///
  /// In en, this message translates to:
  /// **'Premium gives you more requests and ports a day, a bigger team and a top spot in search.'**
  String get settingsPlanFreeHint;

  /// No description provided for @settingsPaymentSoon.
  ///
  /// In en, this message translates to:
  /// **'Online payment is coming soon.'**
  String get settingsPaymentSoon;

  /// No description provided for @settingsCompare.
  ///
  /// In en, this message translates to:
  /// **'Free vs Premium'**
  String get settingsCompare;

  /// No description provided for @settingsCompareHint.
  ///
  /// In en, this message translates to:
  /// **'Daily limits count the last 24 hours. Nothing is deleted when Premium ends — you just can\'t add more over the free limits.'**
  String get settingsCompareHint;

  /// No description provided for @settingsUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get settingsUnlimited;

  /// No description provided for @settingsLimitActivePorts.
  ///
  /// In en, this message translates to:
  /// **'Active ports'**
  String get settingsLimitActivePorts;

  /// No description provided for @settingsStorageByPort.
  ///
  /// In en, this message translates to:
  /// **'Storage by port'**
  String get settingsStorageByPort;

  /// No description provided for @settingsStorageHint.
  ///
  /// In en, this message translates to:
  /// **'How much space your ports take, port by port.'**
  String get settingsStorageHint;

  /// No description provided for @settingsStorageOf.
  ///
  /// In en, this message translates to:
  /// **'of {size}'**
  String settingsStorageOf(String size);

  /// No description provided for @settingsStorageChatImagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat images'**
  String get settingsStorageChatImagesTitle;

  /// No description provided for @settingsStorageUpsell.
  ///
  /// In en, this message translates to:
  /// **'Premium gives you {size}.'**
  String settingsStorageUpsell(String size);

  /// No description provided for @settingsStorageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No files yet'**
  String get settingsStorageEmpty;

  /// No description provided for @settingsStorageEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Documents and chat images in your ports show up here, whoever uploaded them.'**
  String get settingsStorageEmptyHint;

  /// No description provided for @settingsSeePremium.
  ///
  /// In en, this message translates to:
  /// **'See Premium'**
  String get settingsSeePremium;

  /// No description provided for @settingsStorageByPortHint.
  ///
  /// In en, this message translates to:
  /// **'Files in all your ports count toward your storage, whoever uploaded them. Completed ports count too — delete files you no longer need.'**
  String get settingsStorageByPortHint;

  /// No description provided for @settingsStorageChatImages.
  ///
  /// In en, this message translates to:
  /// **'chat images {size}'**
  String settingsStorageChatImages(String size);

  /// No description provided for @settingsLimitDailyPorts.
  ///
  /// In en, this message translates to:
  /// **'New ports per day'**
  String get settingsLimitDailyPorts;

  /// No description provided for @settingsLimitMembers.
  ///
  /// In en, this message translates to:
  /// **'Members per port'**
  String get settingsLimitMembers;

  /// No description provided for @settingsLimitStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get settingsLimitStorage;

  /// No description provided for @settingsLimitInvites.
  ///
  /// In en, this message translates to:
  /// **'Invitations per day'**
  String get settingsLimitInvites;

  /// No description provided for @settingsLimitRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests per day'**
  String get settingsLimitRequests;

  /// No description provided for @settingsLimitOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests waiting at once'**
  String get settingsLimitOpenRequests;

  /// No description provided for @settingsLimitProjects.
  ///
  /// In en, this message translates to:
  /// **'Showcase items'**
  String get settingsLimitProjects;

  /// No description provided for @settingsLimitPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos per item'**
  String get settingsLimitPhotos;

  /// No description provided for @settingsLimitFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured items'**
  String get settingsLimitFeatured;

  /// No description provided for @settingsLimitSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get settingsLimitSkills;

  /// No description provided for @settingsLimitAnalyticsDays.
  ///
  /// In en, this message translates to:
  /// **'Profile analytics history'**
  String get settingsLimitAnalyticsDays;

  /// No description provided for @settingsPerkTop.
  ///
  /// In en, this message translates to:
  /// **'Top of applicant lists'**
  String get settingsPerkTop;

  /// No description provided for @settingsPerkSearch.
  ///
  /// In en, this message translates to:
  /// **'Higher in Specialists search'**
  String get settingsPerkSearch;

  /// No description provided for @settingsUsagePorts.
  ///
  /// In en, this message translates to:
  /// **'New ports, 24 h'**
  String get settingsUsagePorts;

  /// No description provided for @settingsUsageRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests, 24 h'**
  String get settingsUsageRequests;

  /// No description provided for @settingsUsageOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests waiting'**
  String get settingsUsageOpenRequests;

  /// No description provided for @settingsUsageInvites.
  ///
  /// In en, this message translates to:
  /// **'Invitations, 24 h'**
  String get settingsUsageInvites;

  /// No description provided for @settingsUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload photo'**
  String get settingsUploadPhoto;

  /// No description provided for @settingsRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get settingsRemovePhoto;

  /// No description provided for @settingsRemovePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove profile photo?'**
  String get settingsRemovePhotoTitle;

  /// No description provided for @settingsRemovePhotoMessage.
  ///
  /// In en, this message translates to:
  /// **'Your initials will show instead.'**
  String get settingsRemovePhotoMessage;

  /// No description provided for @settingsPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Square crop, at least 400×400 px. JPEG, PNG or WebP.'**
  String get settingsPhotoHint;

  /// No description provided for @settingsPhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Photo updated'**
  String get settingsPhotoUpdated;

  /// No description provided for @settingsPhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get settingsPhotoRemoved;

  /// No description provided for @settingsVerifiedName.
  ///
  /// In en, this message translates to:
  /// **'Verified with your documents — contact support to change your name.'**
  String get settingsVerifiedName;

  /// No description provided for @settingsBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get settingsBio;

  /// No description provided for @settingsBioHint.
  ///
  /// In en, this message translates to:
  /// **'Skills, experience and education live in your portfolio.'**
  String get settingsBioHint;

  /// No description provided for @settingsBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get settingsBirthday;

  /// No description provided for @settingsTimezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get settingsTimezone;

  /// No description provided for @settingsNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get settingsNothingFound;

  /// No description provided for @settingsOpenToWorkHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on your public profile — clients and port owners can see you take new work.'**
  String get settingsOpenToWorkHint;

  /// No description provided for @settingsPasswordHintNever.
  ///
  /// In en, this message translates to:
  /// **'Use a strong password you don\'t use elsewhere.'**
  String get settingsPasswordHintNever;

  /// No description provided for @settingsPasswordChangedAgo.
  ///
  /// In en, this message translates to:
  /// **'Last changed {ago}.'**
  String settingsPasswordChangedAgo(String ago);

  /// No description provided for @settingsCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get settingsCurrentPassword;

  /// No description provided for @settingsOtherDevicesSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Other devices will be signed out.'**
  String get settingsOtherDevicesSignedOut;

  /// No description provided for @settingsPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Other devices were signed out.'**
  String get settingsPasswordChanged;

  /// No description provided for @settingsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get settingsEnabled;

  /// No description provided for @settingsConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get settingsConnected;

  /// No description provided for @settingsSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get settingsSetUp;

  /// No description provided for @settingsDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get settingsDisable;

  /// No description provided for @settingsChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get settingsChange;

  /// No description provided for @settingsConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get settingsConnect;

  /// No description provided for @settingsDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get settingsDisconnect;

  /// No description provided for @settingsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get settingsConfirm;

  /// No description provided for @settingsTotpOnHint.
  ///
  /// In en, this message translates to:
  /// **'On — sign-in asks for a code from your app.'**
  String get settingsTotpOnHint;

  /// No description provided for @settingsTotpOffHint.
  ///
  /// In en, this message translates to:
  /// **'Codes from Google Authenticator, 1Password, Aegis…'**
  String get settingsTotpOffHint;

  /// No description provided for @settingsTotpSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up authenticator app'**
  String get settingsTotpSetupTitle;

  /// No description provided for @settingsTotpDisableTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable authenticator app?'**
  String get settingsTotpDisableTitle;

  /// No description provided for @settingsTotpScan.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code with your authenticator app, then enter the 6-digit code it shows.'**
  String get settingsTotpScan;

  /// No description provided for @settingsOpenAuthenticator.
  ///
  /// In en, this message translates to:
  /// **'Open authenticator app'**
  String get settingsOpenAuthenticator;

  /// No description provided for @settingsManualKey.
  ///
  /// In en, this message translates to:
  /// **'Can\'t scan? Enter this key manually'**
  String get settingsManualKey;

  /// No description provided for @settingsKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Key copied'**
  String get settingsKeyCopied;

  /// No description provided for @settingsAppCode.
  ///
  /// In en, this message translates to:
  /// **'Code from the app'**
  String get settingsAppCode;

  /// No description provided for @settingsConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get settingsConfirmPassword;

  /// No description provided for @settingsTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get settingsTurnOn;

  /// No description provided for @settingsTotpOff.
  ///
  /// In en, this message translates to:
  /// **'Authenticator app is off.'**
  String get settingsTotpOff;

  /// No description provided for @settingsRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your recovery codes'**
  String get settingsRecoveryTitle;

  /// No description provided for @settingsRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Each code works once. Keep them somewhere safe: if you forget your password, one code resets it and turns the authenticator off.'**
  String get settingsRecoveryHint;

  /// No description provided for @settingsCodesCopied.
  ///
  /// In en, this message translates to:
  /// **'Codes copied'**
  String get settingsCodesCopied;

  /// No description provided for @settingsSavedThem.
  ///
  /// In en, this message translates to:
  /// **'I saved them'**
  String get settingsSavedThem;

  /// No description provided for @settingsPhoneTelegram.
  ///
  /// In en, this message translates to:
  /// **'Phone & Telegram'**
  String get settingsPhoneTelegram;

  /// No description provided for @settingsPhoneOnHint.
  ///
  /// In en, this message translates to:
  /// **'{phone} — sign in with it; codes and password reset come to Telegram.'**
  String settingsPhoneOnHint(String phone);

  /// No description provided for @settingsPhoneOffHint.
  ///
  /// In en, this message translates to:
  /// **'Link your phone through our Telegram bot to sign in with it and reset your password.'**
  String get settingsPhoneOffHint;

  /// No description provided for @settingsLinkPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Link phone number'**
  String get settingsLinkPhoneTitle;

  /// No description provided for @settingsPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get settingsPhoneNumber;

  /// No description provided for @settingsPhoneCodeWaiting.
  ///
  /// In en, this message translates to:
  /// **'If {phone} is confirmed in our Telegram bot, the code is waiting in that Telegram.'**
  String settingsPhoneCodeWaiting(String phone);

  /// No description provided for @settingsBotStep.
  ///
  /// In en, this message translates to:
  /// **'No code? Confirm your number in the bot: open it and tap “Send my number”, then resend the code.'**
  String get settingsBotStep;

  /// No description provided for @settingsOpenBot.
  ///
  /// In en, this message translates to:
  /// **'Open Telegram bot'**
  String get settingsOpenBot;

  /// No description provided for @settingsChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get settingsChangeNumber;

  /// No description provided for @settingsResendIn.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Resend in 1 second} other{Resend in {seconds} seconds}}'**
  String settingsResendIn(int seconds);

  /// No description provided for @settingsPhoneLinked.
  ///
  /// In en, this message translates to:
  /// **'Phone and Telegram connected.'**
  String get settingsPhoneLinked;

  /// No description provided for @settingsPhoneUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Phone and Telegram disconnected.'**
  String get settingsPhoneUnlinked;

  /// No description provided for @settingsUnlinkPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect phone and Telegram?'**
  String get settingsUnlinkPhoneTitle;

  /// No description provided for @settingsUnlinkPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be able to sign in with this number, and sign-in codes and password reset will no longer go to Telegram.'**
  String get settingsUnlinkPhoneHint;

  /// No description provided for @settingsProofConfirmWith.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you with'**
  String get settingsProofConfirmWith;

  /// No description provided for @settingsProofTelegramOption.
  ///
  /// In en, this message translates to:
  /// **'Current Telegram'**
  String get settingsProofTelegramOption;

  /// No description provided for @settingsProofTelegramLabel.
  ///
  /// In en, this message translates to:
  /// **'Code from your current Telegram'**
  String get settingsProofTelegramLabel;

  /// No description provided for @settingsProofTelegramHint.
  ///
  /// In en, this message translates to:
  /// **'We sent it to the Telegram linked to this account.'**
  String get settingsProofTelegramHint;

  /// No description provided for @settingsProofTotpHint.
  ///
  /// In en, this message translates to:
  /// **'Open your authenticator app and enter the 6-digit code.'**
  String get settingsProofTotpHint;

  /// No description provided for @settingsProofSessionOption.
  ///
  /// In en, this message translates to:
  /// **'I lost my Telegram'**
  String get settingsProofSessionOption;

  /// No description provided for @settingsProofSessionHint.
  ///
  /// In en, this message translates to:
  /// **'No code needed. This works only on a device that has been signed in for a while.'**
  String get settingsProofSessionHint;

  /// No description provided for @settingsSessions.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get settingsSessions;

  /// No description provided for @settingsSessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Signed in on 1 device} other{Signed in on {count} devices}}'**
  String settingsSessionsCount(int count);

  /// No description provided for @settingsSessionTooNew.
  ///
  /// In en, this message translates to:
  /// **'For your safety, this device can sign out other devices from {date}. You can always sign out of this one.'**
  String settingsSessionTooNew(String date);

  /// No description provided for @settingsThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get settingsThisDevice;

  /// No description provided for @settingsThisDeviceName.
  ///
  /// In en, this message translates to:
  /// **'this device'**
  String get settingsThisDeviceName;

  /// No description provided for @settingsUnknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get settingsUnknownDevice;

  /// No description provided for @settingsUnknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Unknown location'**
  String get settingsUnknownLocation;

  /// No description provided for @settingsActiveNow.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get settingsActiveNow;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out {device}?'**
  String settingsSignOutDeviceTitle(String device);

  /// No description provided for @settingsSignOutDeviceMessage.
  ///
  /// In en, this message translates to:
  /// **'That device will need to sign in again.'**
  String get settingsSignOutDeviceMessage;

  /// No description provided for @settingsDeviceSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Device signed out.'**
  String get settingsDeviceSignedOut;

  /// No description provided for @settingsSignOutOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out others'**
  String get settingsSignOutOthers;

  /// No description provided for @settingsSignOutOthersTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out other devices?'**
  String get settingsSignOutOthersTitle;

  /// No description provided for @settingsSignOutOthersMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other device will need to sign in again. You stay signed in here.} other{{count} other devices will need to sign in again. You stay signed in here.}}'**
  String settingsSignOutOthersMessage(int count);

  /// No description provided for @settingsOthersSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Other devices signed out.'**
  String get settingsOthersSignedOut;

  /// No description provided for @settingsSignOutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere'**
  String get settingsSignOutEverywhere;

  /// No description provided for @settingsSignOutEverywhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere?'**
  String get settingsSignOutEverywhereTitle;

  /// No description provided for @settingsSignOutEverywhereMessage.
  ///
  /// In en, this message translates to:
  /// **'All devices will be signed out, including this one. You will need to sign in again.'**
  String get settingsSignOutEverywhereMessage;

  /// No description provided for @settingsActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent sign-in activity'**
  String get settingsActivity;

  /// No description provided for @settingsNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get settingsNoActivity;

  /// No description provided for @settingsEventReset.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get settingsEventReset;

  /// No description provided for @settingsResultSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get settingsResultSuccess;

  /// No description provided for @settingsResultFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get settingsResultFailed;

  /// No description provided for @settingsResultIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Not finished'**
  String get settingsResultIncomplete;

  /// No description provided for @settingsUsernameChange.
  ///
  /// In en, this message translates to:
  /// **'Change username'**
  String get settingsUsernameChange;

  /// No description provided for @settingsUsernameNew.
  ///
  /// In en, this message translates to:
  /// **'New username'**
  String get settingsUsernameNew;

  /// No description provided for @settingsUsernameRule.
  ///
  /// In en, this message translates to:
  /// **'You can change it once a month.'**
  String get settingsUsernameRule;

  /// No description provided for @settingsUsernameWarning.
  ///
  /// In en, this message translates to:
  /// **'You can change it once a month. Links with your old username will stop working.'**
  String get settingsUsernameWarning;

  /// No description provided for @settingsUsernameNext.
  ///
  /// In en, this message translates to:
  /// **'You can change it again on {date}.'**
  String settingsUsernameNext(String date);

  /// No description provided for @settingsUsernameVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified accounts can\'t change their username.'**
  String get settingsUsernameVerified;

  /// No description provided for @settingsUsernameChanged.
  ///
  /// In en, this message translates to:
  /// **'Username changed.'**
  String get settingsUsernameChanged;

  /// No description provided for @settingsUsernameConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Change username to @{username}?'**
  String settingsUsernameConfirmTitle(String username);

  /// No description provided for @settingsUsernameConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be able to change it again for 30 days.'**
  String get settingsUsernameConfirmHint;

  /// No description provided for @settingsDesktop.
  ///
  /// In en, this message translates to:
  /// **'On this computer'**
  String get settingsDesktop;

  /// No description provided for @settingsDesktopAlerts.
  ///
  /// In en, this message translates to:
  /// **'Show notifications on the screen'**
  String get settingsDesktopAlerts;

  /// No description provided for @settingsDesktopAlertsHint.
  ///
  /// In en, this message translates to:
  /// **'New messages, tasks and requests. The chat you have open stays quiet.'**
  String get settingsDesktopAlertsHint;

  /// No description provided for @settingsDesktopTray.
  ///
  /// In en, this message translates to:
  /// **'Keep running after closing'**
  String get settingsDesktopTray;

  /// No description provided for @settingsDesktopTrayHint.
  ///
  /// In en, this message translates to:
  /// **'The window closes, the icon near the clock stays.'**
  String get settingsDesktopTrayHint;

  /// No description provided for @settingsDesktopAutostart.
  ///
  /// In en, this message translates to:
  /// **'Open when the computer starts'**
  String get settingsDesktopAutostart;

  /// No description provided for @settingsDesktopVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsDesktopVersion(String version);

  /// No description provided for @settingsDesktopTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer on top of other windows'**
  String get settingsDesktopTimer;

  /// No description provided for @settingsDesktopTimerHint.
  ///
  /// In en, this message translates to:
  /// **'While your timer runs, a small clock stays on the screen. Move it anywhere, switch tasks from it.'**
  String get settingsDesktopTimerHint;

  /// No description provided for @taskScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get taskScreenTitle;

  /// No description provided for @taskScopeMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get taskScopeMine;

  /// No description provided for @taskEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get taskEditTitle;

  /// No description provided for @taskCreate.
  ///
  /// In en, this message translates to:
  /// **'Create task'**
  String get taskCreate;

  /// No description provided for @taskDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskDone;

  /// No description provided for @taskProgressHint.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total, plural, =1{1 task} other{{total} tasks}} completed'**
  String taskProgressHint(String done, int total);

  /// No description provided for @taskPriorityOf.
  ///
  /// In en, this message translates to:
  /// **'{name} priority'**
  String taskPriorityOf(String name);

  /// No description provided for @taskLevelOf.
  ///
  /// In en, this message translates to:
  /// **'{name} level'**
  String taskLevelOf(String name);

  /// No description provided for @taskTabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get taskTabActive;

  /// No description provided for @taskTabDoing.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get taskTabDoing;

  /// No description provided for @taskTabDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskTabDone;

  /// No description provided for @taskAllPorts.
  ///
  /// In en, this message translates to:
  /// **'All ports'**
  String get taskAllPorts;

  /// No description provided for @taskFilterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {count}'**
  String taskFilterOverdue(String count);

  /// No description provided for @taskFilterHigh.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get taskFilterHigh;

  /// No description provided for @taskClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get taskClearFilters;

  /// No description provided for @taskQuickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add a task… press Enter'**
  String get taskQuickAddHint;

  /// No description provided for @taskAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {key}'**
  String taskAdded(String key);

  /// No description provided for @taskDragToReorder.
  ///
  /// In en, this message translates to:
  /// **'Move {key}: drag'**
  String taskDragToReorder(String key);

  /// No description provided for @taskEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get taskEmptyTitle;

  /// No description provided for @taskEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No tasks match these filters.'**
  String get taskEmptyFiltered;

  /// No description provided for @taskEmptyCalm.
  ///
  /// In en, this message translates to:
  /// **'No tasks in this view. Enjoy the calm.'**
  String get taskEmptyCalm;

  /// No description provided for @taskEmptyTeam.
  ///
  /// In en, this message translates to:
  /// **'Tasks of the ports you own or manage will show up here.'**
  String get taskEmptyTeam;

  /// No description provided for @taskEmptyMine.
  ///
  /// In en, this message translates to:
  /// **'Tasks assigned to you in your ports will show up here.'**
  String get taskEmptyMine;

  /// No description provided for @taskUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get taskUpdated;

  /// No description provided for @taskUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get taskUnassigned;

  /// No description provided for @taskFieldLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get taskFieldLevel;

  /// No description provided for @taskFieldAssignees.
  ///
  /// In en, this message translates to:
  /// **'Assignees'**
  String get taskFieldAssignees;

  /// No description provided for @taskFieldPlace.
  ///
  /// In en, this message translates to:
  /// **'Add to'**
  String get taskFieldPlace;

  /// No description provided for @taskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Add retry button to failed payments'**
  String get taskTitleHint;

  /// No description provided for @taskDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Details, links, acceptance criteria…'**
  String get taskDescriptionHint;

  /// No description provided for @taskPlaceBoardHint.
  ///
  /// In en, this message translates to:
  /// **'On the board right away'**
  String get taskPlaceBoardHint;

  /// No description provided for @taskPlaceBacklogHint.
  ///
  /// In en, this message translates to:
  /// **'Plan it for later'**
  String get taskPlaceBacklogHint;

  /// No description provided for @taskNoPorts.
  ///
  /// In en, this message translates to:
  /// **'No ports yet'**
  String get taskNoPorts;

  /// No description provided for @taskNoPortsHint.
  ///
  /// In en, this message translates to:
  /// **'Tasks live in ports you own or manage. Create a port first.'**
  String get taskNoPortsHint;

  /// No description provided for @taskDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {key}?'**
  String taskDeleteTitle(String key);

  /// No description provided for @taskDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The task will be removed from the port for the whole team. This cannot be undone.'**
  String get taskDeleteMessage;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeleted;

  /// No description provided for @taskPortClosedNote.
  ///
  /// In en, this message translates to:
  /// **'This port is closed, so its tasks are read-only.'**
  String get taskPortClosedNote;

  /// No description provided for @taskReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Only the port owner, an admin or an assignee can change this task.'**
  String get taskReadOnlyNote;

  /// No description provided for @taskResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get taskResume;

  /// No description provided for @taskPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get taskPause;

  /// No description provided for @taskReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get taskReopen;

  /// No description provided for @taskYourTimer.
  ///
  /// In en, this message translates to:
  /// **'Your timer'**
  String get taskYourTimer;

  /// No description provided for @taskTimeSpent.
  ///
  /// In en, this message translates to:
  /// **'Time spent'**
  String get taskTimeSpent;

  /// No description provided for @taskTotalSpent.
  ///
  /// In en, this message translates to:
  /// **'{time} total'**
  String taskTotalSpent(String time);

  /// No description provided for @taskNoTimeTracked.
  ///
  /// In en, this message translates to:
  /// **'No time tracked yet.'**
  String get taskNoTimeTracked;

  /// No description provided for @taskTimerDoneHint.
  ///
  /// In en, this message translates to:
  /// **'This task is done. Reopen it to track time.'**
  String get taskTimerDoneHint;

  /// No description provided for @taskTimerReviewHint.
  ///
  /// In en, this message translates to:
  /// **'This task is in review. Time is tracked again once it is back in progress.'**
  String get taskTimerReviewHint;

  /// No description provided for @taskSpentMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String taskSpentMinutes(String minutes);

  /// No description provided for @taskSpentHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String taskSpentHours(String hours);

  /// No description provided for @taskBoardSummary.
  ///
  /// In en, this message translates to:
  /// **'{open} open · {done} done'**
  String taskBoardSummary(String done, String open);

  /// No description provided for @taskBacklogSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open task not in Tasks yet} other{{count} open tasks not in Tasks yet}}'**
  String taskBacklogSummary(int count);

  /// No description provided for @taskBacklogPlanHint.
  ///
  /// In en, this message translates to:
  /// **'the port owner and admins plan what moves to Tasks'**
  String get taskBacklogPlanHint;

  /// No description provided for @taskBacklogEmpty.
  ///
  /// In en, this message translates to:
  /// **'The backlog is empty. Every task is in Tasks.'**
  String get taskBacklogEmpty;

  /// No description provided for @taskMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get taskMoveTo;

  /// No description provided for @taskMoveToBoard.
  ///
  /// In en, this message translates to:
  /// **'Move to Tasks'**
  String get taskMoveToBoard;

  /// No description provided for @taskMovedToBoard.
  ///
  /// In en, this message translates to:
  /// **'{key} moved to Tasks'**
  String taskMovedToBoard(String key);

  /// No description provided for @taskEmptyTodo.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do. Move tasks from the backlog or add a new one.'**
  String get taskEmptyTodo;

  /// No description provided for @taskEmptyProgress.
  ///
  /// In en, this message translates to:
  /// **'Nothing in progress.'**
  String get taskEmptyProgress;

  /// No description provided for @taskEmptyReview.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting for review.'**
  String get taskEmptyReview;

  /// No description provided for @taskEmptyDone.
  ///
  /// In en, this message translates to:
  /// **'Nothing done yet.'**
  String get taskEmptyDone;

  /// No description provided for @taskPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get taskPeriodWeek;

  /// No description provided for @taskPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get taskPeriodMonth;

  /// No description provided for @taskPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get taskPeriodAll;

  /// No description provided for @taskPeriodTodayHint.
  ///
  /// In en, this message translates to:
  /// **'Since midnight'**
  String get taskPeriodTodayHint;

  /// No description provided for @taskPeriodWeekHint.
  ///
  /// In en, this message translates to:
  /// **'Since Monday'**
  String get taskPeriodWeekHint;

  /// No description provided for @taskPeriodMonthHint.
  ///
  /// In en, this message translates to:
  /// **'Since the 1st'**
  String get taskPeriodMonthHint;

  /// No description provided for @taskPeriodAllHint.
  ///
  /// In en, this message translates to:
  /// **'Since the port started'**
  String get taskPeriodAllHint;

  /// No description provided for @taskTimersMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get taskTimersMember;

  /// No description provided for @taskTimersEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get taskTimersEveryone;

  /// No description provided for @taskTimersOnlyYours.
  ///
  /// In en, this message translates to:
  /// **'Only your own time is shown here'**
  String get taskTimersOnlyYours;

  /// No description provided for @taskTimersTracked.
  ///
  /// In en, this message translates to:
  /// **'Time tracked'**
  String get taskTimersTracked;

  /// No description provided for @taskTimersRunning.
  ///
  /// In en, this message translates to:
  /// **'Running now'**
  String get taskTimersRunning;

  /// No description provided for @taskTimersRunningHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{timer is running} other{timers are running}}'**
  String taskTimersRunningHint(int count);

  /// No description provided for @taskTimersNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody is tracking'**
  String get taskTimersNobody;

  /// No description provided for @taskTimersTasksHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{task with time} other{tasks with time}}'**
  String taskTimersTasksHint(int count);

  /// No description provided for @taskTimersPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get taskTimersPeople;

  /// No description provided for @taskTimersPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'tracked time'**
  String get taskTimersPeopleHint;

  /// No description provided for @taskTimersEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get taskTimersEntries;

  /// No description provided for @taskTimersEntriesHint.
  ///
  /// In en, this message translates to:
  /// **'work sessions'**
  String get taskTimersEntriesHint;

  /// No description provided for @taskTimersLive.
  ///
  /// In en, this message translates to:
  /// **'Live, updates every second'**
  String get taskTimersLive;

  /// No description provided for @taskTimersNoneRunning.
  ///
  /// In en, this message translates to:
  /// **'No timers running. Open a task and press Start to track time.'**
  String get taskTimersNoneRunning;

  /// No description provided for @taskTimersByMember.
  ///
  /// In en, this message translates to:
  /// **'By member'**
  String get taskTimersByMember;

  /// No description provided for @taskTimersByTask.
  ///
  /// In en, this message translates to:
  /// **'By task'**
  String get taskTimersByTask;

  /// No description provided for @taskTimersNothing.
  ///
  /// In en, this message translates to:
  /// **'No time tracked in this period.'**
  String get taskTimersNothing;

  /// No description provided for @taskTimersLog.
  ///
  /// In en, this message translates to:
  /// **'Time log'**
  String get taskTimersLog;

  /// No description provided for @taskTimersLogHint.
  ///
  /// In en, this message translates to:
  /// **'Every start and pause, newest first'**
  String get taskTimersLogHint;

  /// No description provided for @taskTimersLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No time tracked yet'**
  String get taskTimersLogEmpty;

  /// No description provided for @taskTimersLogEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Open a task on the board and press Start. Every work session shows up here.'**
  String get taskTimersLogEmptyHint;

  /// No description provided for @taskTimersNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get taskTimersNow;

  /// No description provided for @commonHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get commonHigh;

  /// No description provided for @commonMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get commonMedium;

  /// No description provided for @commonLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get commonLow;

  /// No description provided for @taskLevelEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get taskLevelEasy;

  /// No description provided for @taskLevelNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get taskLevelNormal;

  /// No description provided for @taskLevelHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get taskLevelHard;

  /// No description provided for @taskTypeStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get taskTypeStory;

  /// No description provided for @commonTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get commonTask;

  /// No description provided for @taskTypeBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get taskTypeBug;

  /// No description provided for @taskFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get taskFilters;

  /// No description provided for @taskViewTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get taskViewTable;

  /// No description provided for @taskViewBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get taskViewBoard;

  /// No description provided for @taskTimerRunning.
  ///
  /// In en, this message translates to:
  /// **'Your timer is running'**
  String get taskTimerRunning;

  /// No description provided for @taskTimerLong.
  ///
  /// In en, this message translates to:
  /// **'Your timer is still running — pause it if you stopped working'**
  String get taskTimerLong;

  /// No description provided for @taskTeamWorking.
  ///
  /// In en, this message translates to:
  /// **'Team working now'**
  String get taskTeamWorking;

  /// No description provided for @taskSortByPriority.
  ///
  /// In en, this message translates to:
  /// **'Sort by priority'**
  String get taskSortByPriority;

  /// No description provided for @taskSortConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort by priority?'**
  String get taskSortConfirmTitle;

  /// No description provided for @taskSortConfirmText.
  ///
  /// In en, this message translates to:
  /// **'Tasks in this list go High → Medium → Low. Your manual order is replaced — you can drag them again after.'**
  String get taskSortConfirmText;

  /// No description provided for @taskSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get taskSort;

  /// No description provided for @taskSorted.
  ///
  /// In en, this message translates to:
  /// **'Sorted by priority'**
  String get taskSorted;

  /// No description provided for @taskSpentYears.
  ///
  /// In en, this message translates to:
  /// **'{years}y'**
  String taskSpentYears(String years);

  /// No description provided for @taskSpentMonths.
  ///
  /// In en, this message translates to:
  /// **'{months}mo'**
  String taskSpentMonths(String months);

  /// No description provided for @taskSpentDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String taskSpentDays(String days);

  /// No description provided for @taskSpentSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String taskSpentSeconds(String seconds);

  /// No description provided for @taskByStatus.
  ///
  /// In en, this message translates to:
  /// **'By status'**
  String get taskByStatus;

  /// No description provided for @taskByPriority.
  ///
  /// In en, this message translates to:
  /// **'By priority'**
  String get taskByPriority;

  /// No description provided for @taskByPort.
  ///
  /// In en, this message translates to:
  /// **'By port'**
  String get taskByPort;

  /// No description provided for @taskSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select a task to see its details.'**
  String get taskSelectHint;

  /// No description provided for @taskByPerson.
  ///
  /// In en, this message translates to:
  /// **'By person'**
  String get taskByPerson;

  /// No description provided for @taskPersonStat.
  ///
  /// In en, this message translates to:
  /// **'{open} open · {percent}% done'**
  String taskPersonStat(String open, String percent);

  /// No description provided for @taskBoardNoPorts.
  ///
  /// In en, this message translates to:
  /// **'Boards show the open ports where you are the owner or an admin.'**
  String get taskBoardNoPorts;

  /// No description provided for @taskAddImages.
  ///
  /// In en, this message translates to:
  /// **'Add images'**
  String get taskAddImages;

  /// No description provided for @taskImageNumber.
  ///
  /// In en, this message translates to:
  /// **'Image {number}'**
  String taskImageNumber(String number);

  /// No description provided for @taskImagesHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} images.'**
  String taskImagesHint(String count);

  /// No description provided for @taskImagesLimit.
  ///
  /// In en, this message translates to:
  /// **'A task can have up to {count} images.'**
  String taskImagesLimit(String count);

  /// No description provided for @taskCreatedImagesFailed.
  ///
  /// In en, this message translates to:
  /// **'{key} created, but some images were not uploaded: {reason}'**
  String taskCreatedImagesFailed(String key, String reason);

  /// No description provided for @taskSavedImagesFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved, but some images were not updated: {reason}'**
  String taskSavedImagesFailed(String reason);

  /// No description provided for @taskImagesOnly.
  ///
  /// In en, this message translates to:
  /// **'Only images can be attached — upload other files in Documents.'**
  String get taskImagesOnly;

  /// No description provided for @timerPanelPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get timerPanelPaused;

  /// No description provided for @timerPanelMyTasks.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get timerPanelMyTasks;

  /// No description provided for @timerPanelNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No other open tasks'**
  String get timerPanelNoTasks;

  /// No description provided for @timerPanelOpen.
  ///
  /// In en, this message translates to:
  /// **'Open task'**
  String get timerPanelOpen;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'de', 'en', 'fr', 'ja', 'ko', 'ru', 'tr', 'uz', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'uz':
      return AppLocalizationsUz();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
