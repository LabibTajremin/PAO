// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'customer_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class CustomerL10nBn extends CustomerL10n {
  CustomerL10nBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'পাও';

  @override
  String get authPhoneTitle => 'আপনার ফোন নম্বর কত?';

  @override
  String get authPhoneBody => 'বাংলাদেশে আপনার প্রতিদিনের সাহায্যের অ্যাপ';

  @override
  String get authWelcome => 'PAO-তে স্বাগতম';

  @override
  String get authSendOtp => 'OTP পাঠান';

  @override
  String get authPhoneLabel => 'মোবাইল নম্বর';

  @override
  String get authPhoneInvalid => '১১ সংখ্যার বাংলাদেশি মোবাইল নম্বর দিন।';

  @override
  String get authSendCode => 'কোড পাঠান';

  @override
  String get authOtpTitle => '৬ সংখ্যার কোডটি দিন';

  @override
  String authOtpSentTo(String phone) {
    return 'আমরা $phone নম্বরে পাঠিয়েছি।';
  }

  @override
  String authResendIn(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString সেকেন্ড পর আবার কোড পাঠান';
  }

  @override
  String get authResend => 'আবার কোড পাঠান';

  @override
  String get authProfileTitle => 'আপনার প্রোফাইল তৈরি করুন';

  @override
  String get authProfileBody =>
      'প্রথমে একটি লাইভ সেলফি তুলুন, তারপর আপনার এনআইডির ছবি তুলুন। আমরা সেখান থেকে আপনার তথ্য পড়ে নেব।';

  @override
  String get authProfileName => 'পূর্ণ নাম';

  @override
  String get authProfileNameInvalid => '২ থেকে ৮০ অক্ষরের একটি নাম দিন।';

  @override
  String get authVerifyTitle => 'নিশ্চিত করুন এটা আপনিই';

  @override
  String get authStepSelfie => '১ · লাইভ সেলফি';

  @override
  String get authStepCard => '২ · জাতীয় পরিচয়পত্র';

  @override
  String get authStepDetails => '৩ · আপনার তথ্য';

  @override
  String get authRequired => 'আবশ্যক';

  @override
  String get authSelfieTake => 'লাইভ সেলফি তুলুন';

  @override
  String get authSelfieAdded => 'সেলফি যোগ হয়েছে';

  @override
  String get authSelfieAddedBody => 'এইমাত্র ক্যামেরা দিয়ে তোলা।';

  @override
  String get authSelfieRetake => 'আবার সেলফি তুলুন';

  @override
  String get authSelfieCameraOnly =>
      'শুধু ক্যামেরা — গ্যালারির ছবি নেওয়া হয় না।';

  @override
  String get authSelfieMissing => 'এগিয়ে যেতে একটি লাইভ সেলফি তুলুন।';

  @override
  String get authSelfieReviewTitle => 'সেলফিটি দেখে নিন';

  @override
  String get authSelfieReviewBody =>
      'আপনার মুখ কি পরিষ্কার ও যথেষ্ট আলোয় আছে?';

  @override
  String get authRetake => 'আবার তুলুন';

  @override
  String get authSelfieOk => 'ঠিক আছে';

  @override
  String get authCardFront => 'সামনের দিক';

  @override
  String get authCardBack => 'পেছনের দিক';

  @override
  String get authCardFrontAdded => 'সামনের দিক যোগ হয়েছে';

  @override
  String get authCardBackAdded => 'পেছনের দিক যোগ হয়েছে';

  @override
  String get authCardTake => 'ছবি তুলতে চাপ দিন';

  @override
  String get authCardMissing => 'এনআইডির দুই দিকের ছবি তুলুন।';

  @override
  String get authCardReading => 'আপনার এনআইডি পড়া হচ্ছে…';

  @override
  String get authCardScanned =>
      'স্ক্যান হয়েছে — নিচে আপনার তথ্য বসিয়ে দিয়েছি।';

  @override
  String get authCardUnread =>
      'কার্ডটি পড়া যায়নি। অনুগ্রহ করে তথ্য লিখে দিন।';

  @override
  String get authDetailsBody => 'এনআইডি থেকে পড়া। বদলাতে যেকোনো ঘরে চাপ দিন।';

  @override
  String get authFromNid => 'এনআইডি থেকে';

  @override
  String get authBirth => 'জন্ম তারিখ';

  @override
  String get authBirthMissing => 'আপনার জন্ম তারিখ বেছে নিন।';

  @override
  String get authNidNumber => 'এনআইডি নম্বর (ঐচ্ছিক)';

  @override
  String get authNidInvalid => 'এনআইডি নম্বর ১০, ১৩ বা ১৭ অঙ্কের হয়।';

  @override
  String get authGender => 'লিঙ্গ';

  @override
  String get authGenderMale => 'পুরুষ';

  @override
  String get authGenderFemale => 'নারী';

  @override
  String get authGenderHint =>
      'শুধু-নারী সেবা ও অ্যাপটি আপনার মতো সাজাতে ব্যবহার হয়।';

  @override
  String get authGenderMissing => 'আপনার লিঙ্গ বেছে নিন।';

  @override
  String get authEmail => 'ইমেইল (ঐচ্ছিক)';

  @override
  String get authEmailInvalid => 'সঠিক ইমেইল ঠিকানা লিখুন।';

  @override
  String get authEditLater => 'এই তথ্য পরে প্রোফাইল থেকে বদলাতে পারবেন।';

  @override
  String get onbTagline => 'ঘরের কাজে বিশ্বস্ত সাহায্য';

  @override
  String get onbLanguage => 'ভাষা';

  @override
  String get onbSkip => 'এড়িয়ে যান';

  @override
  String get onbNext => 'পরবর্তী';

  @override
  String get onbStart => 'শুরু করুন';

  @override
  String get onbSlide1Title => 'সাহায্য, একদম আপনার দরজায়';

  @override
  String get onbSlide1Body =>
      'ইলেকট্রিশিয়ান, প্লাম্বার, পরিচ্ছন্নতাকর্মী ও আরও অনেকে, ঢাকায় আপনার কাছেই।';

  @override
  String get onbSlide2Title => 'প্রত্যেক সেবাদাতা যাচাইকৃত';

  @override
  String get onbSlide2Body =>
      'কাজ শুরুর আগে প্রত্যেকে জাতীয় পরিচয়পত্র আর, কাজে দরকার হলে, লাইসেন্স দেখান।';

  @override
  String get onbSlide3Title => 'ন্যায্য দাম। নগদে পরিশোধ।';

  @override
  String get onbSlide3Body => 'বুক করার আগেই দাম দেখুন, টাকা দিন কাজ শেষ হলে।';

  @override
  String get bookingsTitle => 'অ্যাক্টিভিটি';

  @override
  String get bookingsUpcoming => 'আসন্ন';

  @override
  String get bookingsPast => 'আগের';

  @override
  String get bookingsEmptyUpcoming => 'কোনো আসন্ন অ্যাক্টিভিটি নেই';

  @override
  String get bookingsEmptyUpcomingBody =>
      'যাচাইকৃত একজন সেবাদাতা বুক করুন, এখানে দেখা যাবে।';

  @override
  String get bookingsEmptyPast => 'এখনো কোনো আগের অ্যাক্টিভিটি নেই';

  @override
  String get bookingsEmptyPastBody =>
      'শেষ হওয়া ও বাতিল অ্যাক্টিভিটি এখানে দেখা যাবে।';

  @override
  String get bookingsBookService => 'সেবা বুক করুন';

  @override
  String get bookingsStatusRequested => 'উত্তরের অপেক্ষায়';

  @override
  String get bookingsStatusAccepted => 'গ্রহণ করা হয়েছে';

  @override
  String get bookingsStatusOnTheWay => 'পথে আছেন';

  @override
  String get bookingsStatusArrived => 'পৌঁছেছেন';

  @override
  String get bookingsStatusInProgress => 'কাজ চলছে';

  @override
  String get bookingsStatusCompleted => 'সম্পন্ন';

  @override
  String get bookingsStatusRejected => 'গ্রহণ করেননি';

  @override
  String get bookingsStatusTimedOut => 'সাড়া মেলেনি';

  @override
  String get bookingsStatusCancelled => 'বাতিল';

  @override
  String get bookingsDetailTitle => 'বুকিংয়ের বিস্তারিত';

  @override
  String get bookingsProvider => 'আপনার সেবাদাতা';

  @override
  String get bookingsCallProvider => 'সেবাদাতাকে কল করুন';

  @override
  String bookingsRatingSummary(String rating, String count) {
    return '$rating রেটিং · $countটি রিভিউ';
  }

  @override
  String get bookingsAddress => 'ঠিকানা';

  @override
  String get bookingsNote => 'আপনার নোট';

  @override
  String get bookingsTimeline => 'সময়রেখা';

  @override
  String get bookingsBill => 'বিল';

  @override
  String get bookingsExtra => 'কাজের সময় যোগ করা';

  @override
  String get bookingsTotal => 'মোট';

  @override
  String get bookingsPayCash => 'কাজ শেষে সেবাদাতাকে নগদে পরিশোধ করুন।';

  @override
  String get bookingsPaidCash => 'নগদে পরিশোধিত';

  @override
  String get bookingsTrack => 'লাইভ দেখুন';

  @override
  String get bookingsWaiting => 'অনুরোধের অবস্থা দেখুন';

  @override
  String get bookingsReceipt => 'রসিদ দেখুন';

  @override
  String get bookingsRate => 'সেবাদাতাকে রেটিং দিন';

  @override
  String get bookingsBookAgain => 'আবার বুক করুন';

  @override
  String get bookingsReport => 'সমস্যা জানান';

  @override
  String get bookingsCancelledTitle => 'বুকিংটি বাতিল হয়েছে';

  @override
  String get bookingsRejectedTitle => 'সেবাদাতা বুকিংটি গ্রহণ করেননি';

  @override
  String get bookingsTimedOutTitle => 'সেবাদাতা সময়মতো সাড়া দেননি';

  @override
  String get bookingsCancelledByYou => 'আপনি এটি বাতিল করেছেন।';

  @override
  String get bookingsCancelledByProvider => 'সেবাদাতা এটি বাতিল করেছেন।';

  @override
  String get bookingsCancelledByPao => 'PAO এটি বাতিল করেছে।';

  @override
  String bookingsEndedReason(String reason) {
    return 'কারণ: $reason';
  }

  @override
  String get bookingsNoCharge => 'আপনার কাছ থেকে কোনো টাকা নেওয়া হয়নি।';

  @override
  String get bookingsReasonChangedMind => 'মত বদলেছি';

  @override
  String get bookingsReasonFoundOther => 'অন্য সেবাদাতা পেয়েছি';

  @override
  String get bookingsReasonProviderLate => 'সেবাদাতা দেরি করেছেন';

  @override
  String get bookingsReasonByMistake => 'ভুল করে বুক করেছি';

  @override
  String get bookingsReasonEmergency => 'সেবাদাতার জরুরি প্রয়োজন';

  @override
  String get bookingsReasonUnreachable => 'আপনার সাথে যোগাযোগ করা যায়নি';

  @override
  String get bookingsReasonUnsafe => 'জায়গাটি নিরাপদ মনে হয়নি';

  @override
  String get bookingsReasonBusy => 'সেবাদাতা ব্যস্ত ছিলেন';

  @override
  String get bookingsReasonTooFar => 'অনেক দূরে';

  @override
  String get bookingsReasonNotMyService => 'এই সেবা তিনি দেন না';

  @override
  String get bookingsReasonOther => 'অন্য কারণ';

  @override
  String get bookingsReceiptTitle => 'রসিদ';

  @override
  String bookingsReceiptNumber(String number) {
    return 'রসিদ $number';
  }

  @override
  String bookingsReceiptCompleted(String date) {
    return 'সম্পন্ন: $date';
  }

  @override
  String get bookingsReceiptService => 'সেবা';

  @override
  String get bookingsReceiptProvider => 'সেবাদাতা';

  @override
  String get bookingsReceiptCustomer => 'গ্রাহক';

  @override
  String get bookingsReceiptArea => 'এলাকা';

  @override
  String get bookingsReceiptThanks => 'PAO বেছে নেওয়ার জন্য ধন্যবাদ।';

  @override
  String get bookingsReceiptShare => 'PDF হিসেবে শেয়ার করুন';

  @override
  String get bookingsReceiptShareFailed =>
      'রসিদ শেয়ার করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get reportTitle => 'সমস্যা জানান';

  @override
  String get reportIntro =>
      'কী সমস্যা হয়েছে জানান। আমাদের সাপোর্ট টিম প্রতিটি অভিযোগ পড়ে।';

  @override
  String get reportReason => 'কী সমস্যা হয়েছে?';

  @override
  String get reportNeedReason => 'একটি কারণ বেছে নিন।';

  @override
  String get reportReasonNoShow => 'সেবাদাতা আসেননি';

  @override
  String get reportReasonLate => 'সেবাদাতা দেরি করেছেন';

  @override
  String get reportReasonPoorQuality => 'কাজের মান খারাপ';

  @override
  String get reportReasonOvercharge => 'নির্ধারিত দামের বেশি নিয়েছেন';

  @override
  String get reportReasonDamage => 'কিছু ক্ষতিগ্রস্ত হয়েছে';

  @override
  String get reportReasonBehaviour => 'অভদ্র বা অপেশাদার আচরণ';

  @override
  String get reportReasonSafety => 'নিরাপদ বোধ করিনি';

  @override
  String get reportReasonPayment => 'পরিশোধে সমস্যা';

  @override
  String get reportReasonOther => 'অন্য কিছু';

  @override
  String get reportDescription => 'সমস্যাটি লিখুন';

  @override
  String get reportDescriptionHint => 'কী হয়েছিল, কখন?';

  @override
  String get reportDescriptionInvalid => '১০ থেকে ১০০০ অক্ষরের মধ্যে লিখুন।';

  @override
  String reportPhotos(String count, String max) {
    return 'ছবি ($maxটির মধ্যে $countটি)';
  }

  @override
  String get reportTakePhoto => 'ছবি তুলুন';

  @override
  String get reportChoosePhoto => 'ছবি বেছে নিন';

  @override
  String get reportRemovePhoto => 'ছবি সরান';

  @override
  String get reportSubmit => 'অভিযোগ পাঠান';

  @override
  String get reportSent => 'অভিযোগ পাঠানো হয়েছে';

  @override
  String reportTicket(String ticket) {
    return 'আপনার টিকিট নম্বর $ticket। আমাদের টিম এটি দেখে আপনার সাথে যোগাযোগ করবে।';
  }

  @override
  String get reportBackToBooking => 'বুকিংয়ে ফিরে যান';

  @override
  String get notifReadAll => 'সব পড়া হয়েছে';

  @override
  String get notifEmpty => 'এখনো কোনো নোটিফিকেশন নেই';

  @override
  String get notifEmptyBody => 'আপনার বুকিংয়ের খবর এখানে আসবে।';

  @override
  String get notifUnread => 'পড়া হয়নি';

  @override
  String get accountEditProfile => 'প্রোফাইল সম্পাদনা';

  @override
  String get accountAddresses => 'সংরক্ষিত ঠিকানা';

  @override
  String get accountLanguage => 'ভাষা';

  @override
  String get accountAppearance => 'থিম';

  @override
  String get accountAppearanceSystem => 'ফোনের মতো';

  @override
  String get accountAppearanceLight => 'লাইট';

  @override
  String get accountAppearanceDark => 'ডার্ক';

  @override
  String get accountHelp => 'সাহায্য ও সহায়তা';

  @override
  String get accountLegal => 'শর্তাবলি ও গোপনীয়তা';

  @override
  String get accountDelete => 'অ্যাকাউন্ট মুছুন';

  @override
  String get accountLogOut => 'লগ আউট';

  @override
  String get accountLogOutTitle => 'PAO থেকে লগ আউট করবেন?';

  @override
  String get accountLogOutBody => 'আবার সাইন ইন করতে ফোন নম্বর ও কোড লাগবে।';

  @override
  String get accountChangePhoto => 'ছবি বদলান';

  @override
  String get accountProfileSaved => 'প্রোফাইল সংরক্ষিত হয়েছে';

  @override
  String get accountAddressesEmpty => 'কোনো সংরক্ষিত ঠিকানা নেই';

  @override
  String get accountAddressesEmptyBody =>
      'দ্রুত বুক করতে বাসা বা অফিসের ঠিকানা সংরক্ষণ করুন।';

  @override
  String get accountAddressAdd => 'ঠিকানা যোগ করুন';

  @override
  String accountAddressLimit(String max) {
    return 'সর্বোচ্চ $maxটি ঠিকানা সংরক্ষণ করা যায়।';
  }

  @override
  String get accountAddressDefault => 'ডিফল্ট';

  @override
  String get accountAddressMakeDefault => 'ডিফল্ট করুন';

  @override
  String get accountAddressEdit => 'সম্পাদনা';

  @override
  String get accountAddressDelete => 'মুছুন';

  @override
  String get accountAddressDeleteTitle => 'ঠিকানাটি মুছবেন?';

  @override
  String get accountAddressDeleteBody =>
      'এটি আপনার সংরক্ষিত ঠিকানা থেকে সরিয়ে দেওয়া হবে।';

  @override
  String get accountAddressActions => 'ঠিকানার অপশন';

  @override
  String get accountAddressHome => 'বাসা';

  @override
  String get accountAddressOffice => 'অফিস';

  @override
  String get accountAddressOther => 'অন্যান্য';

  @override
  String get accountLanguageBody =>
      'অ্যাপ, নোটিফিকেশন ও এসএমএসের ভাষা বেছে নিন।';

  @override
  String accountLanguageNotSynced(String reason) {
    return 'এই ফোনে সংরক্ষিত হয়েছে, তবে প্রোফাইলে এখনো নয়: $reason';
  }

  @override
  String get accountHelpIntro => 'সাধারণ প্রশ্নের উত্তর';

  @override
  String get accountHelpBookQ => 'কীভাবে সেবা বুক করব?';

  @override
  String get accountHelpBookA =>
      'একটি সেবা বেছে নিন, কাছের যাচাইকৃত সেবাদাতা নির্বাচন করুন, তারপর সময় ও ঠিকানা নিশ্চিত করুন। সেবাদাতা কয়েক মিনিটের মধ্যে গ্রহণ করবেন।';

  @override
  String get accountHelpPayQ => 'কীভাবে পরিশোধ করব?';

  @override
  String get accountHelpPayA =>
      'কাজ শেষে সেবাদাতাকে নগদে দিন। বুকিংয়ের সময় দেখানো দাম এবং আপনার অনুমোদিত অতিরিক্ত কাজের দামই দেবেন।';

  @override
  String get accountHelpCodeQ => 'স্টার্ট কোড কী?';

  @override
  String get accountHelpCodeA =>
      'সেবাদাতা পৌঁছালে অ্যাপের ৪ সংখ্যার কোডটি তাঁকে বলুন। কোডটি দেওয়ার পরই কাজ শুরু হয়, তাই আপনি নিশ্চিত থাকেন সঠিক মানুষটি এসেছেন।';

  @override
  String get accountHelpCancelQ => 'বুকিং কি বাতিল করা যায়?';

  @override
  String get accountHelpCancelA =>
      'হ্যাঁ, কাজ শুরুর আগ পর্যন্ত। বুকিংটি খুলে বাতিল চাপুন এবং একটি কারণ বেছে নিন।';

  @override
  String get accountHelpProblemQ => 'কোনো সমস্যা হয়েছে, এখন কী করব?';

  @override
  String get accountHelpProblemA =>
      'বুকিংটি খুলে \"সমস্যা জানান\" চাপুন। আমাদের সাপোর্ট টিম প্রতিটি অভিযোগ দেখে।';

  @override
  String get accountHelpStillStuck =>
      'আরও সাহায্য লাগবে? আমাদের সাপোর্ট টিম আপনার পাশে আছে।';

  @override
  String get accountHelpCall => 'সাপোর্টে কল করুন';

  @override
  String get accountHelpEmail => 'সাপোর্টে ইমেইল করুন';

  @override
  String get accountHelpEmailSubject => 'PAO সহায়তার অনুরোধ';

  @override
  String get accountLegalTermsHeading => 'ব্যবহারের শর্তাবলি';

  @override
  String get accountLegalTermsBody =>
      'PAO আপনাকে স্বাধীন, যাচাইকৃত সেবাদাতাদের সাথে যুক্ত করে। দাম নির্দিষ্ট এবং বুক করার আগেই দেখানো হয়; অতিরিক্ত কাজের জন্য অ্যাপে আপনার অনুমোদন লাগে। কাজ শেষে সেবাদাতাকে নগদে পরিশোধ করবেন। সময়মতো ঠিকানায় থাকুন, সেবাদাতাদের সাথে সম্মানজনক আচরণ করুন এবং পরিকল্পনা বদলালে আগেভাগে বাতিল করুন। PAO-এর অপব্যবহার করলে অ্যাকাউন্ট স্থগিত হতে পারে।';

  @override
  String get accountLegalPrivacyHeading => 'গোপনীয়তা';

  @override
  String get accountLegalPrivacyBody =>
      'বুকিং পরিচালনার জন্য আমরা আপনার নাম, ফোন নম্বর, ছবি ও সংরক্ষিত ঠিকানা রাখি। সেবাদাতা বুকিং গ্রহণ করার পরেই কেবল আপনার সঠিক ঠিকানা ও ফোন নম্বর দেখতে পান। আপনি চাইলে তবেই আমরা আপনার অবস্থান ব্যবহার করি। আমরা কখনো আপনার তথ্য বিক্রি করি না।';

  @override
  String get accountLegalChoicesHeading => 'আপনার পছন্দ';

  @override
  String get accountLegalChoicesBody =>
      'যেকোনো সময় প্রোফাইল ও ভাষা বদলাতে পারেন, এবং অ্যাকাউন্ট ট্যাব থেকে অ্যাকাউন্ট মুছতে পারেন। মুছে ফেললে আপনার ব্যক্তিগত তথ্য সরিয়ে দেওয়া হয়; আগের বুকিংয়ের রেকর্ড সেগুলো ছাড়াই রাখা হয়।';

  @override
  String get accountDeleteHeading => 'যাওয়ার আগে জেনে নিন';

  @override
  String get accountDeleteBody =>
      'অ্যাকাউন্ট মুছলে আপনার নাম, ছবি, ফোন নম্বর ও সংরক্ষিত ঠিকানা মুছে যাবে এবং সব ডিভাইস থেকে সাইন আউট হবে। এটি আর ফেরানো যাবে না।';

  @override
  String get accountDeleteRecords =>
      'আগের বুকিংয়ের রেকর্ড আপনার ব্যক্তিগত তথ্য ছাড়া রাখা হবে।';

  @override
  String get accountDeleteSendCode => 'নিশ্চিতকরণ কোড পাঠান';

  @override
  String get accountDeleteCodeTitle => 'কোডটি লিখুন';

  @override
  String accountDeleteCodeBody(String phone) {
    return '$phone নম্বরে ৬ সংখ্যার একটি কোড পাঠানো হয়েছে। অ্যাকাউন্ট মুছতে কোডটি লিখুন।';
  }

  @override
  String get accountDeleteResend => 'নতুন কোড পাঠান';

  @override
  String get accountDeleteConfirm => 'আমার অ্যাকাউন্ট মুছুন';

  @override
  String get accountDeletedTitle => 'আপনার অ্যাকাউন্ট মুছে ফেলা হয়েছে';

  @override
  String get accountDeletedBody =>
      'PAO ব্যবহারের জন্য ধন্যবাদ। যেকোনো সময় ফোন নম্বর দিয়ে নতুন অ্যাকাউন্ট খুলতে পারবেন।';

  @override
  String get bookingSetupTitle => 'বুকিং নিশ্চিত করুন';

  @override
  String get bookingNothingTitle => 'এখনও বুক করার কিছু নেই';

  @override
  String get bookingNothingBody => 'আগে একটি সেবা ও সেবাদাতা বেছে নিন।';

  @override
  String get bookingBrowse => 'সেবাগুলো দেখুন';

  @override
  String get bookingTotal => 'মোট';

  @override
  String bookingLine(String name, String count) {
    return '$name × $count';
  }

  @override
  String get bookingExtra => 'অতিরিক্ত';

  @override
  String bookingRating(String rating, String count) {
    return '★ $rating ($count)';
  }

  @override
  String get bookingBadgeVerified => 'যাচাইকৃত';

  @override
  String get bookingBadgePro => 'যাচাইকৃত প্রো';

  @override
  String get bookingWhenTitle => 'কখন';

  @override
  String get bookingAsap => 'যত দ্রুত সম্ভব';

  @override
  String get bookingScheduled => 'সময় ঠিক করুন';

  @override
  String get bookingPickTime => 'তারিখ ও সময় বেছে নিন';

  @override
  String get bookingTimeInvalid =>
      'এখন থেকে অন্তত ১ ঘণ্টা পরের এবং ৩০ দিনের মধ্যের একটি সময় বেছে নিন।';

  @override
  String get bookingWhereTitle => 'কোথায়';

  @override
  String get bookingChange => 'পরিবর্তন';

  @override
  String get bookingNoAddress =>
      'সেবাদাতা যেন আপনাকে খুঁজে পান, তাই একটি ঠিকানা যোগ করুন।';

  @override
  String get bookingAddAddress => 'ঠিকানা যোগ করুন';

  @override
  String get bookingAddressTitle => 'ঠিকানা বেছে নিন';

  @override
  String get bookingDefault => 'ডিফল্ট';

  @override
  String get bookingLabelHome => 'বাসা';

  @override
  String get bookingLabelOffice => 'অফিস';

  @override
  String get bookingLabelOther => 'অন্যান্য';

  @override
  String get bookingNoteLabel => 'সেবাদাতার জন্য নোট (ঐচ্ছিক)';

  @override
  String get bookingNoteHint => 'গেট কোড, তলা, কাছের চিহ্ন…';

  @override
  String get bookingPaymentTitle => 'পেমেন্ট';

  @override
  String get bookingCash => 'ক্যাশ অন ডেলিভারি';

  @override
  String get bookingCashBody => 'কাজ শেষে সেবাদাতাকে নগদে টাকা দিন।';

  @override
  String bookingConfirm(String amount) {
    return 'বুকিং নিশ্চিত করুন · $amount';
  }

  @override
  String get bookingBackHome => 'হোমে ফিরুন';

  @override
  String get bookingWaitingTitle => 'বুকিং অনুরোধ';

  @override
  String bookingWaitingHeading(String name) {
    return '$name-এর সম্মতির অপেক্ষায়';
  }

  @override
  String get bookingWaitingBody => 'সেবাদাতা উত্তর দিলেই আমরা আপনাকে জানাব।';

  @override
  String get bookingWaitingCancel => 'অনুরোধ বাতিল করুন';

  @override
  String bookingWaitingDeclinedTitle(String name) {
    return '$name এই কাজটি নিতে পারছেন না';
  }

  @override
  String get bookingWaitingTimedOutTitle => 'সময়মতো কোনো উত্তর আসেনি';

  @override
  String get bookingWaitingMissedBody =>
      'কাছের অন্য একজন সেবাদাতা বেছে নিন। আপনার বাছাই করা আইটেম রাখা আছে।';

  @override
  String get bookingWaitingChooseAnother => 'অন্য সেবাদাতা বেছে নিন';

  @override
  String get bookingConfirmedTitle => 'বুকিং নিশ্চিত হয়েছে';

  @override
  String get bookingConfirmedHeading =>
      'আপনার সেবাদাতা রাজি হয়েছেন। নির্ধারিত সময়ে দেখা হবে!';

  @override
  String get bookingConfirmedView => 'বুকিং দেখুন';

  @override
  String get liveTitle => 'আপনার বুকিং';

  @override
  String get liveCall => 'সেবাদাতাকে কল করুন';

  @override
  String get liveStepAccepted => 'গ্রহণ করেছেন';

  @override
  String get liveStepOnTheWay => 'পথে আছেন';

  @override
  String get liveStepArrived => 'পৌঁছেছেন';

  @override
  String get liveStepInProgress => 'কাজ চলছে';

  @override
  String get liveStepCompleted => 'সম্পন্ন';

  @override
  String liveAcceptedTitle(String name) {
    return '$name আপনার বুকিং গ্রহণ করেছেন';
  }

  @override
  String get liveAcceptedHint =>
      'তিনি শিগগিরই রওনা দেবেন। স্টার্ট কোড হাতের কাছে রাখুন।';

  @override
  String liveOnTheWayTitle(String name) {
    return '$name পথে আছেন';
  }

  @override
  String liveArrivedTitle(String name) {
    return '$name পৌঁছে গেছেন';
  }

  @override
  String get liveArrivedHint => 'কাজ শুরু করতে স্টার্ট কোডটি বলে দিন।';

  @override
  String get liveInProgressTitle => 'কাজ চলছে';

  @override
  String get liveInProgressHint =>
      'অতিরিক্ত আইটেম যোগ করার আগে আপনার অনুমোদন লাগবে।';

  @override
  String liveScheduledFor(String when) {
    return 'নির্ধারিত সময়: $when';
  }

  @override
  String get liveCodeTitle => 'স্টার্ট কোড';

  @override
  String get liveCodeHint => 'সেবাদাতা আপনার সামনে থাকলেই কেবল কোডটি জানান।';

  @override
  String liveCodeSemantics(String digits) {
    return 'স্টার্ট কোড $digits';
  }

  @override
  String get liveExtrasNoticeTitle => 'অনুমোদনের জন্য অতিরিক্ত আইটেম';

  @override
  String liveExtrasNoticeBody(String amount) {
    return 'আপনার সেবাদাতা $amount-এর আইটেম যোগ করেছেন।';
  }

  @override
  String get liveExtrasNoticeReview => 'দেখুন';

  @override
  String get liveCancel => 'বুকিং বাতিল করুন';

  @override
  String get liveReport => 'সমস্যা জানান';

  @override
  String get liveApprovalTitle => 'অতিরিক্ত আইটেম';

  @override
  String get liveApprovalHeading => 'আপনার সেবাদাতা আইটেম যোগ করেছেন';

  @override
  String get liveApprovalBody =>
      'দাম PAO নির্ধারিত। আপনার অনুমোদন ছাড়া কিছুই যোগ হবে না।';

  @override
  String get liveApprovalAdded => 'যোগ হবে';

  @override
  String get liveApprovalNewTotal => 'নতুন মোট';

  @override
  String get liveApprovalApprove => 'অনুমোদন দিন';

  @override
  String get liveApprovalDecline => 'প্রত্যাখ্যান করুন';

  @override
  String get liveApprovalNone => 'অনুমোদনের অপেক্ষায় কোনো অতিরিক্ত আইটেম নেই।';

  @override
  String get liveCompletedTitle => 'কাজ সম্পন্ন';

  @override
  String get liveCompletedHeading => 'সব কাজ শেষ!';

  @override
  String liveCompletedPay(String amount) {
    return 'নগদে $amount পরিশোধ করুন';
  }

  @override
  String liveCompletedPayBody(String name) {
    return '$name-কে নগদ টাকা দিন।';
  }

  @override
  String liveCompletedPaid(String amount) {
    return 'নগদে $amount পরিশোধ হয়েছে';
  }

  @override
  String liveCompletedRate(String name) {
    return '$name-কে রেটিং দিন';
  }

  @override
  String get liveCompletedReceipt => 'রসিদ দেখুন';

  @override
  String get cancelTitle => 'বুকিং বাতিল';

  @override
  String get cancelQuestion => 'কেন বাতিল করছেন?';

  @override
  String get cancelFree => 'কাজ শুরুর আগ পর্যন্ত বাতিল করা বিনামূল্যে।';

  @override
  String get cancelReasonChangedMind => 'আমি মত বদলেছি';

  @override
  String get cancelReasonOtherProvider => 'আমি অন্য সেবাদাতা পেয়েছি';

  @override
  String get cancelReasonLate => 'সেবাদাতা দেরি করছেন';

  @override
  String get cancelReasonMistake => 'ভুল করে বুক করেছি';

  @override
  String get cancelReasonOther => 'অন্য কারণ';

  @override
  String get cancelNote => 'আর কিছু বলবেন? (ঐচ্ছিক)';

  @override
  String get cancelConfirm => 'বুকিং বাতিল করুন';

  @override
  String get cancelKeep => 'বুকিং রাখুন';

  @override
  String get cancelDoneTitle => 'বুকিং বাতিল হয়েছে';

  @override
  String get cancelDoneBody =>
      'কোনো চার্জ নেই। যেকোনো সময় অন্য সেবাদাতা বুক করতে পারবেন।';

  @override
  String get cancelBookAgain => 'অন্য সেবাদাতা বুক করুন';

  @override
  String get cancelBlockedTitle => 'কাজ ইতিমধ্যে শুরু হয়ে গেছে';

  @override
  String get cancelBlockedBody =>
      'স্টার্ট কোড দেওয়ার পর বুকিং বাতিল করা যায় না। কোনো সমস্যা হলে জানান।';

  @override
  String get cancelClosedTitle => 'এই বুকিংটি আর সক্রিয় নেই';

  @override
  String get ratingTitle => 'সেবাদাতাকে রেটিং দিন';

  @override
  String ratingQuestion(String name) {
    return '$name-এর কাজ কেমন ছিল?';
  }

  @override
  String get ratingComment => 'অন্যদের আরও জানান (ঐচ্ছিক)';

  @override
  String get ratingSubmit => 'রেটিং জমা দিন';

  @override
  String get ratingSkip => 'এখন নয়';

  @override
  String get ratingTagOnTime => 'সময়মতো';

  @override
  String get ratingTagProfessional => 'পেশাদার';

  @override
  String get ratingTagQuality => 'মানসম্মত কাজ';

  @override
  String get ratingTagClean => 'পরিচ্ছন্ন';

  @override
  String get ratingTagFriendly => 'বন্ধুসুলভ';

  @override
  String get ratingTagFairPrice => 'ন্যায্য দাম';

  @override
  String get ratingTagLate => 'দেরি করেছেন';

  @override
  String get ratingTagRude => 'অভদ্র';

  @override
  String get ratingTagPoorQuality => 'নিম্নমানের কাজ';

  @override
  String get ratingTagMessy => 'অগোছালো';

  @override
  String get ratingThanksTitle => 'রেটিং দেওয়ার জন্য ধন্যবাদ!';

  @override
  String get ratingThanksBody =>
      'আপনার মতামত PAO-কে নিরাপদ ও নির্ভরযোগ্য রাখে।';

  @override
  String get ratingMyBookings => 'আমার অ্যাক্টিভিটি';

  @override
  String get connectivityStale =>
      'সর্বশেষ জানা অবস্থা দেখানো হচ্ছে। অনলাইনে ফিরলে আপডেট হবে।';

  @override
  String get connectivityCodeSaved =>
      'আপনি অফলাইনে আছেন। আপনার স্টার্ট কোড এই ফোনে সংরক্ষিত আছে।';

  @override
  String get locPermTitle => 'আপনার কাছের সেবা খুঁজুন';

  @override
  String get locPermBody =>
      'ঠিকানা ঠিক করতে ও কাছের সেবাদাতা দেখাতে পাও একবার আপনার লোকেশন নেয়। আমরা কখনো আপনাকে পেছন থেকে ট্র্যাক করি না।';

  @override
  String get locPermAllow => 'লোকেশন ব্যবহারের অনুমতি দিন';

  @override
  String get locPermManual => 'নিজে ঠিকানা লিখুন';

  @override
  String get locTitleSet => 'আপনার লোকেশন ঠিক করুন';

  @override
  String get locTitleNew => 'ঠিকানা যোগ করুন';

  @override
  String get locTitleEdit => 'ঠিকানা সম্পাদনা';

  @override
  String get locUseCurrent => 'আমার বর্তমান লোকেশন ব্যবহার করুন';

  @override
  String get locLocateFailed =>
      'আপনার লোকেশন পাওয়া যায়নি। ঠিকানা খুঁজুন বা পিন সরান।';

  @override
  String get locDragHint => 'পিন সরাতে ম্যাপ টেনে নিন';

  @override
  String get locPinHere => 'আপনার পিন';

  @override
  String get locSearch => 'ঠিকানা খুঁজুন';

  @override
  String get locSearchHint => 'রাস্তা, এলাকা বা পরিচিত স্থান';

  @override
  String get locLabel => 'যে নামে সংরক্ষণ করবেন';

  @override
  String get locLabelHome => 'বাসা';

  @override
  String get locLabelOffice => 'অফিস';

  @override
  String get locLabelOther => 'অন্যান্য';

  @override
  String get locLine1 => 'বাড়ি ও রাস্তা';

  @override
  String get locLine1Hint => 'বাড়ি ১২, রোড ৫, ব্লক সি';

  @override
  String get locLine1Invalid => '৩ থেকে ২০০ অক্ষর লিখুন।';

  @override
  String get locLine2 => 'তলা, ফ্ল্যাট বা পরিচিত স্থান (ঐচ্ছিক)';

  @override
  String get locArea => 'এলাকা';

  @override
  String get locSave => 'ঠিকানা সংরক্ষণ করুন';

  @override
  String locCovered(String area) {
    return '$area এলাকায় পাও সেবা দেয়';
  }

  @override
  String get locNotCoveredTitle => 'আমরা এখনো এখানে পৌঁছাইনি';

  @override
  String get locNotCoveredBody =>
      'এই জায়গায় এখনো পাও চালু হয়নি। ঠিকানাটি সংরক্ষণ করে রাখতে পারেন, আমরা এলে বুক করতে পারবেন।';

  @override
  String get homeAddressTitle => 'আপনার ঠিকানা';

  @override
  String homeGreeting(String name) {
    return 'হ্যালো, $name';
  }

  @override
  String get homeGreetingNoName => 'হ্যালো!';

  @override
  String get homeGreetingAsk => 'আজ কোন কাজে সাহায্য লাগবে?';

  @override
  String get homeBannerOpen => 'এখনই বুক করুন';

  @override
  String get homeNoAddress => 'ঠিকানা ঠিক করুন';

  @override
  String get homeNoAddressBody => 'কাছের সেবা দেখতে আপনার ঠিকানা যোগ করুন।';

  @override
  String get homeSearchHint => 'সেবা খুঁজুন';

  @override
  String get homeCategories => 'সেবাসমূহ';

  @override
  String get homeAllServices => 'সব সেবা';

  @override
  String get homeNoServices => 'এখনো কোনো সেবা নেই';

  @override
  String get homeAddressSheet => 'ঠিকানা বেছে নিন';

  @override
  String get homeAddAddress => 'নতুন ঠিকানা যোগ করুন';

  @override
  String get homeNotCoveredBody =>
      'এই ঠিকানায় এখনো পাও চালু হয়নি। সেবা দেখতে অন্য ঠিকানা বেছে নিন।';

  @override
  String get homeChangeAddress => 'ঠিকানা বদলান';

  @override
  String get homeActiveOpen => 'দেখুন';

  @override
  String get homeStatusRequested => 'সেবাদাতার সম্মতির অপেক্ষায়';

  @override
  String get homeStatusAccepted => 'সেবাদাতা সম্মতি দিয়েছেন';

  @override
  String get homeStatusOnTheWay => 'সেবাদাতা পথে আছেন';

  @override
  String get homeStatusArrived => 'সেবাদাতা পৌঁছে গেছেন';

  @override
  String get homeStatusInProgress => 'কাজ চলছে';

  @override
  String get searchHint => 'সেবা খুঁজুন, যেমন ফ্যান মেরামত';

  @override
  String get searchPrompt => 'কী ধরনের সাহায্য দরকার?';

  @override
  String get searchServices => 'সেবা';

  @override
  String get searchSubServices => 'নির্দিষ্ট কাজ';

  @override
  String searchNoResults(String query) {
    return '\"$query\"-এর কোনো ফলাফল নেই';
  }

  @override
  String get searchNoResultsBody =>
      'বানান দেখে নিন বা অন্য শব্দে খুঁজুন। সব সেবাও দেখতে পারেন।';

  @override
  String get svcPerJob => 'প্রতি কাজ';

  @override
  String get svcPerUnit => 'প্রতি ইউনিট';

  @override
  String get svcPerHour => 'প্রতি ঘণ্টা';

  @override
  String get svcPerDay => 'প্রতি দিন';

  @override
  String get svcIncluded => 'যা অন্তর্ভুক্ত';

  @override
  String get svcExcluded => 'যা অন্তর্ভুক্ত নয়';

  @override
  String get svcTotal => 'মোট';

  @override
  String get svcChooseHint => 'এগোতে অন্তত একটি কাজ বেছে নিন।';

  @override
  String get svcWomenOnly => 'এই সেবা শুধু নারী সেবাদাতারা দেন।';

  @override
  String get svcSeeProviders => 'সেবাদাতা দেখুন';

  @override
  String get svcFixedPrice => 'দাম পাও নির্ধারিত। কাজ শেষে নগদে পরিশোধ করুন।';

  @override
  String get svcNoItems => 'এই সেবায় এখনো বুক করার মতো কিছু নেই।';

  @override
  String get svcHireStart => 'শুরু';

  @override
  String get svcHireDate => 'তারিখ বেছে নিন';

  @override
  String get svcHireTime => 'সময় বেছে নিন';

  @override
  String get svcHireDuty => 'ডিউটি';

  @override
  String get svcHireStartPast => 'ভবিষ্যতের কোনো সময় বেছে নিন।';

  @override
  String get svcHireNeedStart => 'ড্রাইভার কখন শুরু করবেন তা বেছে নিন।';

  @override
  String svcHours(int count, String n) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ঘণ্টা',
    );
    return '$_temp0';
  }

  @override
  String svcDays(int count, String n) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n দিন',
    );
    return '$_temp0';
  }

  @override
  String get provTitle => 'আপনার কাছের সেবাদাতা';

  @override
  String get provSortFilter => 'সাজান ও ফিল্টার';

  @override
  String get provSort => 'যেভাবে সাজাবেন';

  @override
  String get provSortDistance => 'সবচেয়ে কাছে';

  @override
  String get provSortRating => 'সেরা রেটিং';

  @override
  String get provFilter => 'শুধু দেখান';

  @override
  String get provFilterTopRated => '৪ তারকা ও তার বেশি';

  @override
  String get provFilterPro => 'পাও ভেরিফায়েড প্রো';

  @override
  String get provApply => 'প্রয়োগ করুন';

  @override
  String get provEmptyTitle => 'এই মুহূর্তে কাছে কোনো সেবাদাতা নেই';

  @override
  String get provEmptyBody =>
      'সারা দিনই সেবাদাতারা অনলাইনে আসেন। কিছুক্ষণ পর আবার দেখুন বা ফিল্টার বদলান।';

  @override
  String get provNoAddressTitle => 'আগে আপনার ঠিকানা যোগ করুন';

  @override
  String get provNoAddressBody => 'কাছের সেবাদাতা খুঁজতে আপনার ঠিকানা দরকার।';

  @override
  String get provNoDraft => 'আগে সেবার পাতায় কী দরকার তা বেছে নিন।';

  @override
  String get provChooseItems => 'কাজ বেছে নিন';

  @override
  String get provPriceFor => 'আপনার বাছাইয়ের দাম';

  @override
  String provJobs(int count, String n) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$nটি কাজ সম্পন্ন',
    );
    return '$_temp0';
  }

  @override
  String provKmAway(String km) {
    return '$km কিমি দূরে';
  }

  @override
  String provMAway(String m) {
    return '$m মিটার দূরে';
  }

  @override
  String get provBadgeNone => 'যাচাই হয়নি';

  @override
  String get provBadgeVerified => 'যাচাইকৃত';

  @override
  String get provBadgeVerifiedPro => 'পাও ভেরিফায়েড প্রো';

  @override
  String get provBadgeWhat => 'ব্যাজের মানে কী?';

  @override
  String get provBadgeSheet => 'ব্যাজ সম্পর্কে';

  @override
  String get provBadgeVerifiedBody =>
      'পাও-এর যাচাইকারী তাদের এনআইডি, সেলফি, পুলিশ ক্লিয়ারেন্স, ঠিকানা ও জরুরি যোগাযোগ যাচাই করেছেন।';

  @override
  String get provBadgeProBody =>
      'যাচাইকৃত, এবং পাও সরাসরি দক্ষতা পরীক্ষা বা তত্ত্বাবধানে কাজের মাধ্যমে তাদের কাজও যাচাই করেছে। প্রো সেবাদাতারা তালিকায় ওপরে থাকেন।';

  @override
  String provExperience(int count, String n) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n বছরের অভিজ্ঞতা',
    );
    return '$_temp0';
  }

  @override
  String provMemberSince(String date) {
    return '$date থেকে পাও-তে';
  }

  @override
  String get provServices => 'সেবাসমূহ';

  @override
  String get provRatings => 'রেটিং';

  @override
  String provRatingCount(int count, String n) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$nটি রেটিং',
      zero: 'এখনো কোনো রেটিং নেই',
    );
    return '$_temp0';
  }

  @override
  String get provReviews => 'সাম্প্রতিক রিভিউ';

  @override
  String get provAllReviews => 'সব রিভিউ';

  @override
  String get provNoReviews => 'এখনো কোনো রিভিউ নেই';

  @override
  String get provNoReviewsBody => 'কাজ শেষ হলে এখানে রিভিউ দেখা যাবে।';

  @override
  String provBook(String name) {
    return '$name-কে বুক করুন';
  }

  @override
  String get provAbout => 'পরিচিতি';

  @override
  String get provTagOnTime => 'সময়মতো';

  @override
  String get provTagProfessional => 'পেশাদার';

  @override
  String get provTagQualityWork => 'মানসম্মত কাজ';

  @override
  String get provTagClean => 'পরিচ্ছন্ন';

  @override
  String get provTagFriendly => 'বন্ধুসুলভ';

  @override
  String get provTagFairPrice => 'ন্যায্য দাম';

  @override
  String get provTagLate => 'দেরিতে এসেছেন';

  @override
  String get provTagRude => 'অভদ্র';

  @override
  String get provTagPoorQuality => 'নিম্নমানের কাজ';

  @override
  String get provTagMessy => 'অগোছালো';

  @override
  String get provTagPolite => 'ভদ্র';

  @override
  String get provTagClearInstructions => 'স্পষ্ট নির্দেশনা';

  @override
  String get provTagPaidPromptly => 'সময়মতো পরিশোধ';

  @override
  String get provTagSafePlace => 'নিরাপদ জায়গা';

  @override
  String get provTagUnclearInstructions => 'অস্পষ্ট নির্দেশনা';

  @override
  String get provTagUnsafePlace => 'অনিরাপদ জায়গা';

  @override
  String get bookingsPaymentCod => 'পেমেন্ট: ক্যাশ অন ডেলিভারি';

  @override
  String get bookingsReceiptPayment => 'পেমেন্ট';

  @override
  String get orderTitle => 'ডেলিভারির সময়সূচি';

  @override
  String get orderRepeat => 'কতবার';

  @override
  String get orderPatternOnce => 'একবার';

  @override
  String get orderPatternDaily => 'প্রতিদিন';

  @override
  String get orderPatternWeekdays => 'নির্বাচিত দিনে';

  @override
  String get orderPatternWeekly => 'সপ্তাহে একবার';

  @override
  String get orderPatternMonthly => 'মাসে একবার';

  @override
  String get orderDays => 'দিন';

  @override
  String get orderDayOfMonth => 'মাসের তারিখ';

  @override
  String get orderWindow => 'ডেলিভারির সময়';

  @override
  String get orderStart => 'প্রথম ডেলিভারি';

  @override
  String get orderCount => 'ডেলিভারির সংখ্যা';

  @override
  String get orderPerDelivery => 'প্রতি ডেলিভারি';

  @override
  String get orderNote => 'সেবাদাতার জন্য নোট';

  @override
  String get orderConfirm => 'অর্ডার করুন';

  @override
  String get orderCash => 'প্রতিটি ডেলিভারিতে নগদে পরিশোধ করুন।';

  @override
  String get ordersTitle => 'নির্ধারিত অর্ডার';

  @override
  String get ordersEmpty => 'এখনো কোনো নির্ধারিত অর্ডার নেই';

  @override
  String get orderUpcoming => 'আসন্ন ডেলিভারি';

  @override
  String get orderSkip => 'বাদ দিন';

  @override
  String get orderUnskip => 'ফিরিয়ে আনুন';

  @override
  String get orderPause => 'বিরতি দিন';

  @override
  String get orderResume => 'আবার চালু করুন';

  @override
  String get orderCancel => 'অর্ডার বাতিল করুন';

  @override
  String get subRequested => 'সেবাদাতার অপেক্ষায়';

  @override
  String get subActive => 'চালু';

  @override
  String get subPaused => 'বিরতিতে';

  @override
  String get subFinished => 'শেষ';

  @override
  String get subDeclined => 'গৃহীত হয়নি';

  @override
  String get subCancelled => 'বাতিল';

  @override
  String get deliveryScheduled => 'নির্ধারিত';

  @override
  String get deliveryPreparing => 'প্রস্তুত হচ্ছে';

  @override
  String get deliveryOut => 'পথে';

  @override
  String get deliveryDelivered => 'পৌঁছে গেছে';

  @override
  String get deliverySkipped => 'বাদ';

  @override
  String get deliveryDeclined => 'হবে না';

  @override
  String get deliveryCancelled => 'বাতিল';

  @override
  String get authPresentAddress => 'বর্তমান ঠিকানা (ঐচ্ছিক)';

  @override
  String get authPermanentAddress => 'স্থায়ী ঠিকানা (ঐচ্ছিক)';

  @override
  String get activitiesAll => 'সব';

  @override
  String get activitiesOther => 'অন্যান্য সেবা';

  @override
  String get inboxAll => 'সব';

  @override
  String get inboxOffers => 'অফার';

  @override
  String get inboxMessages => 'মেসেজ';

  @override
  String get inboxEmpty => 'এখনো কিছু নেই';

  @override
  String get inboxEmptyBody => 'PAO-র অফার আর মেসেজ এখানে আসবে।';

  @override
  String inboxOff(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString% ছাড়';
  }

  @override
  String inboxUpTo(String amount) {
    return 'সর্বোচ্চ $amount';
  }

  @override
  String inboxValidUntil(String date) {
    return '$date পর্যন্ত';
  }

  @override
  String get inboxExpired => 'মেয়াদ শেষ';

  @override
  String get inboxUseOffer => 'অফার নিন';

  @override
  String inboxCodeCopied(String code) {
    return 'কোড $code কপি হয়েছে। বুকিংয়ের সময় দিন।';
  }

  @override
  String get inboxUnread => 'পড়া হয়নি';

  @override
  String get homeNotifications => 'নোটিফিকেশন';

  @override
  String get provLicenceExpired => 'লাইসেন্সের মেয়াদ শেষ';

  @override
  String get provLicenceWarnTitle => 'এই পার্টনারের লাইসেন্সের মেয়াদ শেষ';

  @override
  String get provLicenceWarnBody =>
      'এই সেবার জন্য তাঁর লাইসেন্সের মেয়াদ শেষ অথবা লাইসেন্স নেই। আপনি চাইলে তবুও বুক করতে পারেন, অথবা অন্য পার্টনার বেছে নিন।';

  @override
  String get provLicenceWarnGo => 'তবুও বুক করুন';

  @override
  String get provLicenceWarnBack => 'অন্য পার্টনার বেছে নিন';

  @override
  String get bazarListTitle => 'আপনার বাজারের তালিকা';

  @override
  String get bazarListHint =>
      'শপার এগুলো কিনে দোকানে টাকা দেবেন। আপনি দেবেন শপার ফি আর রসিদের টাকা, বাজেটের বেশি কখনো নয়।';

  @override
  String get bazarItemLabel => 'জিনিস';

  @override
  String get bazarItemHint => 'রুই মাছ';

  @override
  String get bazarQtyLabel => 'পরিমাণ';

  @override
  String get bazarQtyHint => '১ কেজি';

  @override
  String get bazarAdd => 'যোগ করুন';

  @override
  String bazarRemove(String item) {
    return '$item বাদ দিন';
  }

  @override
  String bazarCount(String count, String max) {
    return '$maxটির মধ্যে $countটি জিনিস';
  }

  @override
  String get bazarEmpty => 'অন্তত একটি জিনিস যোগ করুন।';

  @override
  String get bazarBudgetLabel => 'বাজেট';

  @override
  String bazarBudgetHelp(String min, String max) {
    return '$min থেকে $max। শপার এর বেশি খরচ করবেন না।';
  }

  @override
  String bazarBudgetInvalid(String min, String max) {
    return '$min থেকে $max এর মধ্যে বাজেট দিন।';
  }

  @override
  String get bazarPhotoTitle => 'হাতে লেখা তালিকার ছবি (ঐচ্ছিক)';

  @override
  String get bazarPhotoFailed => 'আপলোড হয়নি। আবার চেষ্টা করতে চাপুন।';

  @override
  String get bazarPhotoRemove => 'ছবি সরান';

  @override
  String bazarBillNote(String budget) {
    return 'সাথে রসিদের টাকা, সর্বোচ্চ $budget। শপার পৌঁছে দিলে নগদে দিন।';
  }

  @override
  String get bazarCardTitle => 'বাজারের তালিকা';

  @override
  String bazarCardBudget(String amount) {
    return 'বাজেট $amount';
  }

  @override
  String bazarCardReceipt(String amount) {
    return 'রসিদ $amount';
  }

  @override
  String get bazarCardNoReceipt => 'কেনার পর শপার রসিদ যোগ করবেন।';

  @override
  String get bazarCardListPhoto => 'আপনার তালিকার ছবি';

  @override
  String get bazarCardReceiptPhotos => 'রসিদের ছবি';

  @override
  String get cateringTitle => 'ক্যাটারার খুঁজুন';

  @override
  String get cateringOffice => 'অফিস';

  @override
  String get cateringParty => 'পার্টি';

  @override
  String get cateringAnyDay => 'যেকোনো দিন';

  @override
  String get cateringEmptyTitle => 'এখনো কোনো ক্যাটারার আপনার এলাকায় আসেন না';

  @override
  String get cateringEmptyBody =>
      'অন্য দিন দেখুন, অথবা অফিস ও পার্টির মধ্যে বদলান।';

  @override
  String cateringFrom(String price) {
    return '$price থেকে';
  }

  @override
  String cateringDays(String days) {
    return 'রান্না করেন $days';
  }

  @override
  String get cateringEveryDay => 'প্রতিদিন';

  @override
  String cateringRadius(String km) {
    return '$km কিমির মধ্যে ডেলিভারি';
  }

  @override
  String cateringMinBoxes(String count) {
    return 'অফিস অর্ডার কমপক্ষে $count বক্স';
  }

  @override
  String cateringMinGuests(String count) {
    return 'পার্টি কমপক্ষে $count জন অতিথি';
  }

  @override
  String get cateringMenu => 'মেনুর ছবি';

  @override
  String get cateringNoPhotos => 'এখনো মেনুর ছবি নেই।';

  @override
  String get cateringOrder => 'অর্ডার করুন';

  @override
  String get cateringPrices => 'দাম';
}
