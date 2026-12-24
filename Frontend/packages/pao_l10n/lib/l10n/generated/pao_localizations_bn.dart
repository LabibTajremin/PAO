// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'pao_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class PaoL10nBn extends PaoL10n {
  PaoL10nBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'পাও';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageBangla => 'বাংলা';

  @override
  String get actionRetry => 'আবার চেষ্টা করুন';

  @override
  String get actionContinue => 'এগিয়ে যান';

  @override
  String get actionCancel => 'বাতিল';

  @override
  String get actionShowPassword => 'পাসওয়ার্ড দেখান';

  @override
  String get actionHidePassword => 'পাসওয়ার্ড লুকান';

  @override
  String get actionSave => 'সংরক্ষণ করুন';

  @override
  String get actionBack => 'পেছনে';

  @override
  String get actionClose => 'বন্ধ করুন';

  @override
  String get actionSeeAll => 'সব দেখুন';

  @override
  String get actionSignOut => 'লগ আউট';

  @override
  String get offlineBanner =>
      'আপনি অফলাইনে আছেন। নেটওয়ার্ক ফিরলে আবার যুক্ত হব।';

  @override
  String get loading => 'লোড হচ্ছে';

  @override
  String get emptyTitle => 'এখানে এখনও কিছু নেই';

  @override
  String get errorTitle => 'কিছু একটা ভুল হয়েছে';

  @override
  String get accessDenied => 'এই স্ক্রিনে আপনার প্রবেশাধিকার নেই।';

  @override
  String get accessDeniedTitle => 'প্রবেশাধিকার নেই';

  @override
  String get notFoundTitle => 'পাওয়া যায়নি';

  @override
  String get notFoundBody => 'এই তথ্যটি নেই, অথবা লিংকটি ভুল।';

  @override
  String get actionBackHome => 'হোমে ফিরুন';

  @override
  String get sessionExpiredTitle => 'আবার স্বাগতম';

  @override
  String get sessionExpiredBody =>
      'আপনার নিরাপত্তার জন্য আমরা আপনাকে সাইন আউট করেছি। চালিয়ে যেতে আবার সাইন ইন করুন।';

  @override
  String get navHome => 'হোম';

  @override
  String get navBookings => 'বুকিং';

  @override
  String get navJobs => 'কাজ';

  @override
  String get navEarnings => 'আয়';

  @override
  String get navNotifications => 'নোটিফিকেশন';

  @override
  String get navAccount => 'অ্যাকাউন্ট';

  @override
  String ratingLabel(String rating) {
    return '৫-এর মধ্যে $rating তারা';
  }

  @override
  String itemCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি আইটেম',
      zero: 'কোনো আইটেম নেই',
    );
    return '$_temp0';
  }

  @override
  String minutesAway(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString মিনিট দূরে',
    );
    return '$_temp0';
  }

  @override
  String get failureNetwork => 'সংযোগ নেই। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get failureTimeout =>
      'সার্ভার সাড়া দিতে দেরি করছে। এক মিনিট পরে আবার চেষ্টা করুন।';

  @override
  String get failureSessionExpired =>
      'আপনার সেশন শেষ হয়েছে। আবার সাইন ইন করুন।';

  @override
  String get failureUnexpected => 'কিছু একটা ভুল হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get errorValidationFailed => 'চিহ্নিত ঘরগুলো দেখে নিন।';

  @override
  String get errorUnauthenticated => 'আবার সাইন ইন করুন।';

  @override
  String get errorTokenExpired => 'আপনার সেশন শেষ হয়েছে। আবার সাইন ইন করুন।';

  @override
  String get errorForbidden => 'আপনার এটি করার অনুমতি নেই।';

  @override
  String get errorNotFound => 'এটি খুঁজে পাওয়া যায়নি।';

  @override
  String get errorConflict =>
      'এটি আগেই বদলানো হয়েছে। রিফ্রেশ করে আবার চেষ্টা করুন।';

  @override
  String get errorRateLimited => 'অনেকবার চেষ্টা হয়েছে। একটু অপেক্ষা করুন।';

  @override
  String get errorInternal => 'আমাদের সেবায় সমস্যা হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get errorNotImplemented => 'এটি এখনও চালু হয়নি।';

  @override
  String get errorOtpInvalid => 'কোডটি সঠিক নয়।';

  @override
  String get errorOtpExpired => 'কোডটির মেয়াদ শেষ। নতুন কোড নিন।';

  @override
  String get errorOtpLocked => 'অনেকবার ভুল কোড। পরে আবার চেষ্টা করুন।';

  @override
  String get errorAccountBanned => 'এই অ্যাকাউন্টটি বন্ধ করা হয়েছে।';

  @override
  String get errorAccountSuspended =>
      'এই অ্যাকাউন্ট স্থগিত। সাপোর্টে যোগাযোগ করুন।';

  @override
  String get errorInvalidCredentials => 'ইমেইল বা পাসওয়ার্ড ভুল।';

  @override
  String get errorAccountLocked =>
      'অনেকবার চেষ্টা হয়েছে। অ্যাকাউন্ট কিছু সময়ের জন্য লক।';

  @override
  String get errorTotpInvalid => 'অথেনটিকেটর কোডটি সঠিক নয়।';

  @override
  String get errorMfaChallengeExpired =>
      'সাইন ইনে অনেক সময় লেগেছে। আবার শুরু করুন।';

  @override
  String get errorRefreshTokenInvalid =>
      'আপনার সেশন শেষ হয়েছে। আবার সাইন ইন করুন।';

  @override
  String get errorIdempotencyKeyRequired =>
      'কিছু একটা ভুল হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get errorIdempotencyKeyReused => 'এই অনুরোধ আগেই পাঠানো হয়েছে।';

  @override
  String get errorAddressLimitReached =>
      'সর্বোচ্চ সংখ্যক ঠিকানা সংরক্ষণ করা হয়েছে।';

  @override
  String get errorOutsideServiceArea => 'এই এলাকায় এখনও পাও চালু হয়নি।';

  @override
  String get errorServiceUnavailable => 'এই সেবা এখন পাওয়া যাচ্ছে না।';

  @override
  String get errorProviderUnavailable => 'এই সেবাদাতা এখন ব্যস্ত বা অনুপলব্ধ।';

  @override
  String get errorDuplicateBookingRequest =>
      'এই সেবাদাতার কাছে আপনার একটি অনুরোধ আগেই আছে।';

  @override
  String get errorBookingInvalidTransition =>
      'এই বুকিং এখন এভাবে বদলানো যাবে না।';

  @override
  String get errorBookingAlreadyResponded =>
      'এই অনুরোধের উত্তর আগেই দেওয়া হয়েছে।';

  @override
  String get errorActiveJobExists => 'আগে চলমান কাজটি শেষ করুন।';

  @override
  String get errorStartCodeInvalid => 'শুরু করার কোডটি সঠিক নয়।';

  @override
  String get errorStartCodeLocked =>
      'অনেকবার ভুল কোড। কয়েক মিনিট পরে চেষ্টা করুন।';

  @override
  String get errorCancellationNotAllowed => 'এই বুকিং আর বাতিল করা যাবে না।';

  @override
  String get errorExtraItemInvalid => 'একটি অতিরিক্ত আইটেম সঠিক নয়।';

  @override
  String get errorExtrasPending => 'অতিরিক্ত আইটেম গ্রাহকের সম্মতির অপেক্ষায়।';

  @override
  String get errorCashConfirmationRequired =>
      'নগদ টাকা পেয়েছেন তা নিশ্চিত করুন।';

  @override
  String get errorReviewNotAllowed => 'কাজ শেষ হলে তবেই রেটিং দেওয়া যাবে।';

  @override
  String get errorReviewAlreadySubmitted =>
      'এই কাজের রেটিং আগেই দেওয়া হয়েছে।';

  @override
  String get errorUploadInvalid =>
      'এই ফাইলটি ব্যবহার করা যাবে না। অন্য ছবি দিন।';

  @override
  String get errorUploadNotFound => 'আপলোড শেষ হয়নি। আবার চেষ্টা করুন।';

  @override
  String get errorEnrolmentIncomplete => 'আগে নিবন্ধনের সব ধাপ শেষ করুন।';

  @override
  String get errorNotVerified => 'আপনার যাচাই এখনও সম্পন্ন হয়নি।';

  @override
  String get errorAgeRequirement => 'সেবাদাতার বয়স কমপক্ষে ১৮ বছর হতে হবে।';

  @override
  String get errorLevel2CoolingOff =>
      'অপেক্ষার সময় শেষে আবার লেভেল ২-এর জন্য বুক করতে পারবেন।';

  @override
  String get errorComplaintInvalidTransition =>
      'এই অভিযোগের সমাধান আগেই হয়েছে।';

  @override
  String get errorSettingInvalid => 'মানটি এই সেটিংয়ের সাথে মেলে না।';

  @override
  String get errorRoleInvalid => 'এই ভূমিকাটি সঠিক নয়।';

  @override
  String get errorProfileNotFound => 'আগে আপনার প্রোফাইল তৈরি করুন।';

  @override
  String get errorProfileRequired => 'আগে আপনার প্রোফাইল তৈরি করুন।';

  @override
  String get errorEmergencyContactMissing => 'আগে একজন জরুরি যোগাযোগ যোগ করুন।';

  @override
  String get errorServiceAreaMissing => 'আগে আপনার সেবা এলাকা ঠিক করুন।';

  @override
  String get errorOffline => 'অনুরোধ পেতে অনলাইনে যান।';

  @override
  String get errorItemNotPending => 'এই আইটেমটি যাচাইয়ের অপেক্ষায় নেই।';

  @override
  String get errorClearanceTooOld => 'পুলিশ ক্লিয়ারেন্সটি অনেক পুরোনো।';

  @override
  String get errorNidBlocked => 'এই এনআইডি পাও-তে ব্যবহার করা যাবে না।';

  @override
  String get errorLevel2NotEligible => 'আপনি এখনও লেভেল ২-এর যোগ্য নন।';

  @override
  String get errorSessionClosed => 'এই লেভেল ২ সেশনটি বন্ধ।';

  @override
  String get errorAcceptDeadlinePassed => 'গ্রহণ করার সময় পার হয়ে গেছে।';

  @override
  String get errorNoPendingExtras =>
      'সিদ্ধান্ত নেওয়ার মতো কোনো অতিরিক্ত আইটেম নেই।';

  @override
  String get errorMerchantDueLimit =>
      'আপনার PAO বকেয়া সীমার বেশি। নতুন কাজ নিতে বকেয়া পরিশোধ করুন।';

  @override
  String get errorPaymentNotPending =>
      'এই পেমেন্টের সিদ্ধান্ত আগেই নেওয়া হয়েছে।';

  @override
  String get actionLoadMore => 'আরও দেখুন';

  @override
  String get pushReasonTitle => 'নোটিফিকেশন চালু করুন';

  @override
  String get pushReasonBody =>
      'বুকিংয়ে কিছু বদলালেই সঙ্গে সঙ্গে জানবেন: নতুন অনুরোধ, সেবাদাতা রওনা হয়েছেন, পেমেন্ট।';

  @override
  String get pushReasonContinue => 'চালিয়ে যান';

  @override
  String get pushOffBody => 'নোটিফিকেশন বন্ধ, তাই বুকিংয়ের খবর ভেসে উঠবে না।';

  @override
  String get pushOffAction => 'চালু করুন';

  @override
  String termsAgree(String terms, String privacy) {
    return 'এগিয়ে গেলে আপনি আমাদের $terms ও $privacy-তে সম্মত হচ্ছেন';
  }

  @override
  String get termsLink => 'শর্তাবলি';

  @override
  String get privacyLink => 'গোপনীয়তা নীতি';

  @override
  String get homeBadgePromo => 'অফার';

  @override
  String get homeBadgeMostBooked => 'সবচেয়ে জনপ্রিয়';

  @override
  String get homeBadgeNew => 'নতুন';

  @override
  String get homeAll => 'সব';

  @override
  String get navActivities => 'অ্যাক্টিভিটি';

  @override
  String get navInbox => 'ইনবক্স';

  @override
  String get errorReceiptRequired => 'কাজ শেষ করার আগে বাজারের রসিদ যোগ করুন।';

  @override
  String get errorAlreadyDecided => 'এই ছবিটি আগেই যাচাই করা হয়েছে।';

  @override
  String callStart(String name) {
    return '$name-কে ফ্রি কল করুন';
  }

  @override
  String get callPrivacy => 'অ্যাপের ভেতরে ফ্রি কল। আপনার নম্বর গোপন থাকে।';

  @override
  String get callConnecting => 'সংযোগ হচ্ছে…';

  @override
  String get callRinging => 'রিং হচ্ছে…';

  @override
  String get callIncoming => 'PAO-তে কল আসছে';

  @override
  String get callMute => 'মিউট';

  @override
  String get callSpeaker => 'স্পিকার';

  @override
  String get callHangUp => 'কাটুন';

  @override
  String get callAnswer => 'ধরুন';

  @override
  String get callDecline => 'ফিরিয়ে দিন';

  @override
  String get callEndedHungUp => 'কল শেষ';

  @override
  String get callEndedUnanswered => 'কেউ ধরেননি';

  @override
  String get callEndedDeclined => 'কলটি ধরা হয়নি';

  @override
  String get callEndedFailed => 'কল সংযোগ করা যায়নি। ইন্টারনেট দেখুন।';

  @override
  String get callLogTitle => 'কল';

  @override
  String get callLogMine => 'আপনি কল করেছেন';

  @override
  String get callLogTheirs => 'ওনারা কল করেছেন';

  @override
  String get callLogMissed => 'মিসড';

  @override
  String get callLogDeclined => 'ধরা হয়নি';

  @override
  String callLogDuration(int minutes, int seconds) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$minutesString মিনিট $secondsString সেকেন্ড';
  }

  @override
  String get headsUpTitle => 'পপ-আপ সতর্কতা চালু করুন';

  @override
  String get headsUpBody =>
      'কল আর বুকিংয়ের খবর স্ক্রিনের ওপরে ভেসে ওঠা দরকার, যাতে কিছু মিস না হয়। এখন সেগুলো চুপচাপ আসছে।';

  @override
  String get headsUpStep1 => '১. সেটিংস খুলুন চাপুন';

  @override
  String get headsUpStep2 => '২. নোটিফিকেশন চালু করুন';

  @override
  String get headsUpStep3 => '৩. কল আর বুকিং-এ পপ অন স্ক্রিন বেছে নিন';

  @override
  String get headsUpOpen => 'সেটিংস খুলুন';

  @override
  String get headsUpLater => 'এখন না';
}
