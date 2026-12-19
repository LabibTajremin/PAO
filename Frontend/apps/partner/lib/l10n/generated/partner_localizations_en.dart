// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'partner_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class PartnerL10nEn extends PartnerL10n {
  PartnerL10nEn([String locale = 'en']) : super(locale);

  @override
  String get partnerTitle => 'PAO Partner';

  @override
  String get authPhoneTitle => 'What is your phone number?';

  @override
  String get authPhoneBody => 'Find work near you and get paid for your skills';

  @override
  String get authWelcome => 'Welcome, partner';

  @override
  String get authSendOtp => 'Send OTP';

  @override
  String get authPhoneLabel => 'Mobile number';

  @override
  String get authPhoneInvalid => 'Enter an 11-digit Bangladeshi mobile number.';

  @override
  String get authSendCode => 'Send code';

  @override
  String get authOtpTitle => 'Enter the 6-digit code';

  @override
  String authOtpSentTo(String phone) {
    return 'We sent it to $phone.';
  }

  @override
  String authResendIn(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return 'Resend code in ${secondsString}s';
  }

  @override
  String get authResend => 'Resend code';

  @override
  String get onbTagline => 'Work on your own terms';

  @override
  String get onbLanguage => 'Language';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbNext => 'Next';

  @override
  String get onbStart => 'Get started';

  @override
  String get onbSlide1Title => 'Jobs near you';

  @override
  String get onbSlide1Body =>
      'Get requests from customers close by, on your own schedule.';

  @override
  String get onbSlide2Title => 'Get verified once';

  @override
  String get onbSlide2Body =>
      'Add your NID, a live selfie and any licence your service needs.';

  @override
  String get onbSlide3Title => 'Watch your earnings grow';

  @override
  String get onbSlide3Body => 'Track every job and every taka in one place.';

  @override
  String get enrolTitle => 'Enrolment';

  @override
  String enrolStepOf(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Step $currentString of $totalString';
  }

  @override
  String get enrolStepPersonal => 'Personal information';

  @override
  String get enrolStepServices => 'Your services';

  @override
  String get enrolStepArea => 'Service area';

  @override
  String get enrolStepNid => 'National ID';

  @override
  String get enrolStepSelfie => 'Live selfie';

  @override
  String get enrolStepPolice => 'Police clearance';

  @override
  String get enrolStepSkill => 'Skill proof';

  @override
  String get enrolStepContact => 'Emergency contact';

  @override
  String get enrolStepConduct => 'Code of conduct';

  @override
  String get enrolReviewTitle => 'Review and submit';

  @override
  String get enrolSaveContinue => 'Save and continue';

  @override
  String get enrolSkip => 'Skip for now';

  @override
  String get enrolPickDate => 'Select a date';

  @override
  String get enrolNameLabel => 'Full name (as on your NID)';

  @override
  String get enrolNameError => 'Enter your full name as written on your NID.';

  @override
  String get enrolDobLabel => 'Date of birth';

  @override
  String get enrolDobError => 'You must be at least 18 years old.';

  @override
  String get enrolGenderLabel => 'Gender';

  @override
  String get enrolGenderFemale => 'Female';

  @override
  String get enrolGenderMale => 'Male';

  @override
  String get enrolGenderOther => 'Other';

  @override
  String get enrolGenderError => 'Choose your gender.';

  @override
  String get enrolPresentAddress => 'Present address';

  @override
  String get enrolPermanentAddress => 'Permanent address';

  @override
  String get enrolAddressError => 'Enter a full address.';

  @override
  String get enrolServicesHint => 'Choose up to 5 services you offer.';

  @override
  String enrolServicesContinue(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Continue · $countString selected';
  }

  @override
  String get enrolServicesError => 'Choose at least one service.';

  @override
  String get enrolServicesEmpty => 'No services are open for enrolment yet.';

  @override
  String get enrolExperience => 'Years of experience';

  @override
  String get enrolAreaHint =>
      'Set your home base. You will get requests within your working radius.';

  @override
  String get enrolAreaLocate => 'Use my current location';

  @override
  String get enrolAreaNoPin => 'No location set yet';

  @override
  String enrolAreaPinned(String lat, String lng) {
    return 'Home base: $lat, $lng';
  }

  @override
  String get enrolAreaOff =>
      'Turn on location and allow PAO Partner to use it.';

  @override
  String get enrolAreaError => 'Set your home base first.';

  @override
  String enrolAreaRadius(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Working radius: $kmString km';
  }

  @override
  String get enrolNidNumber => 'NID number';

  @override
  String get enrolNidError => 'Enter the 10, 13 or 17-digit NID number.';

  @override
  String get enrolNidFront => 'Front of the card';

  @override
  String get enrolNidBack => 'Back of the card';

  @override
  String get enrolPhotoError => 'Add every photo before you continue.';

  @override
  String get enrolTakePhoto => 'Take photo';

  @override
  String get enrolChoosePhoto => 'Choose from gallery';

  @override
  String get enrolRetake => 'Retake';

  @override
  String enrolUploading(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return 'Uploading $percentString%';
  }

  @override
  String get enrolUploaded => 'Uploaded';

  @override
  String get enrolUploadFailed => 'Upload failed.';

  @override
  String get enrolSelfieHint =>
      'Hold the phone at eye level in good light, take off sunglasses or a cap, and look at the camera.';

  @override
  String get enrolPoliceHint =>
      'Add your police clearance certificate. It must be issued within the last 12 months.';

  @override
  String get enrolIssueDate => 'Issue date';

  @override
  String get enrolIssueDateError => 'Enter the issue date.';

  @override
  String get enrolSkillHint =>
      'Optional: add training certificates or photos of your work. They help you reach Level 2.';

  @override
  String enrolSkillPhoto(int number) {
    final intl.NumberFormat numberNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numberString = numberNumberFormat.format(number);

    return 'Photo $numberString';
  }

  @override
  String get enrolContactHint =>
      'Someone we can call in an emergency. We will text them a code to confirm.';

  @override
  String get enrolContactName => 'Name';

  @override
  String get enrolContactRelation => 'Relation';

  @override
  String get enrolContactPhone => 'Mobile number';

  @override
  String get enrolContactNameError => 'Enter their name.';

  @override
  String get enrolContactRelationError => 'Enter how you are related.';

  @override
  String get enrolContactPhoneError =>
      'Enter an 11-digit Bangladeshi mobile number.';

  @override
  String get enrolContactSendCode => 'Send code';

  @override
  String enrolContactCodeSent(String phone) {
    return 'Enter the code we sent to $phone.';
  }

  @override
  String get enrolContactResend => 'Send the code again';

  @override
  String get enrolContactChange => 'Change contact';

  @override
  String get enrolConductIntro => 'As a PAO partner, I will:';

  @override
  String get enrolConductRule1 =>
      'Treat every customer with respect and keep their home and belongings safe.';

  @override
  String get enrolConductRule2 =>
      'Arrive on time and tell the customer if I am delayed.';

  @override
  String get enrolConductRule3 => 'Charge only the price shown in the app.';

  @override
  String get enrolConductRule4 =>
      'Never ask a customer for favours, extra money or contact outside PAO.';

  @override
  String get enrolConductRule5 =>
      'Never work under the influence of alcohol or drugs.';

  @override
  String get enrolConductAccept =>
      'I have read and accept the code of conduct.';

  @override
  String get enrolReviewBody =>
      'Check that every step is complete, then submit for verification.';

  @override
  String get enrolSubmittedBody => 'Your enrolment has been submitted.';

  @override
  String get enrolSubmit => 'Submit for verification';

  @override
  String get enrolGoVerification => 'See verification status';

  @override
  String get enrolStepDone => 'Done';

  @override
  String get enrolStepTodo => 'To do';

  @override
  String get enrolOptional => 'Optional';

  @override
  String get verifTitle => 'Verification';

  @override
  String verifLevel(int level) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return 'Level $levelString';
  }

  @override
  String get verifBadgeNone => 'Not verified yet';

  @override
  String get verifBadgeVerified => 'Verified';

  @override
  String get verifBadgePro => 'PAO Verified Pro';

  @override
  String get verifCleared => 'You are verified and can receive bookings.';

  @override
  String get verifIncomplete =>
      'Finish your enrolment so we can check your documents.';

  @override
  String get verifAttention =>
      'Some items need your attention. Upload them again below.';

  @override
  String get verifPending =>
      'We are checking your documents. This usually takes up to 48 hours.';

  @override
  String get verifGoHome => 'Go to home';

  @override
  String get verifContinue => 'Continue enrolment';

  @override
  String get verifSubmit => 'Review and submit';

  @override
  String get verifItemsTitle => 'Documents';

  @override
  String get verifNoItems => 'No documents yet.';

  @override
  String get verifItemNid => 'National ID';

  @override
  String get verifItemSelfie => 'Live selfie';

  @override
  String get verifItemPolice => 'Police clearance';

  @override
  String get verifItemAddress => 'Address';

  @override
  String get verifItemContact => 'Emergency contact';

  @override
  String get verifItemSkill => 'Skill proof';

  @override
  String get verifItemArea => 'Services and area';

  @override
  String get verifItemConduct => 'Code of conduct';

  @override
  String get verifStatusMissing => 'Missing';

  @override
  String get verifStatusPending => 'In review';

  @override
  String get verifStatusApproved => 'Approved';

  @override
  String get verifStatusRejected => 'Rejected';

  @override
  String get verifStatusExpired => 'Expired';

  @override
  String verifReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String verifExpires(String date) {
    return 'Valid until $date';
  }

  @override
  String verifExpired(String date) {
    return 'Expired on $date';
  }

  @override
  String get verifReupload => 'Upload again';

  @override
  String get verifLevel2Title => 'Level 2: skill check';

  @override
  String get verifLevel2Eligible =>
      'You can take a skill check to earn PAO Verified Pro. Our team will contact you to schedule it.';

  @override
  String get verifLevel2NotEligible =>
      'Reach Level 1 first, then you can take a skill check.';

  @override
  String verifLevel2Session(String date, String place) {
    return 'Skill check on $date at $place';
  }

  @override
  String verifLevel2Retry(String date) {
    return 'You can try again after $date.';
  }

  @override
  String get jobsTitle => 'Jobs';

  @override
  String get jobsUpcoming => 'Upcoming';

  @override
  String get jobsPast => 'Past';

  @override
  String get jobsEmptyUpcoming => 'No upcoming jobs';

  @override
  String get jobsEmptyPast => 'No past jobs yet';

  @override
  String get jobsEmptyBody => 'Go online on Home to receive job requests.';

  @override
  String get jobsStatusRequested => 'Requested';

  @override
  String get jobsStatusAccepted => 'Accepted';

  @override
  String get jobsStatusOnTheWay => 'On the way';

  @override
  String get jobsStatusArrived => 'Arrived';

  @override
  String get jobsStatusInProgress => 'In progress';

  @override
  String get jobsStatusCompleted => 'Completed';

  @override
  String get jobsStatusRejected => 'Rejected';

  @override
  String get jobsStatusTimedOut => 'Expired';

  @override
  String get jobsStatusCancelled => 'Cancelled';

  @override
  String get jobsDetailTitle => 'Job details';

  @override
  String jobsCustomer(String name) {
    return 'Customer: $name';
  }

  @override
  String jobsArea(String area) {
    return 'Area: $area';
  }

  @override
  String get jobsItems => 'Items';

  @override
  String get jobsExtra => 'Added during the job';

  @override
  String get jobsTotal => 'Total';

  @override
  String get jobsTimeline => 'Timeline';

  @override
  String get jobsOpenLive => 'Continue job';

  @override
  String get jobsReceipt => 'View receipt';

  @override
  String get jobsReceiptTitle => 'Receipt';

  @override
  String get jobsPaidCash => 'Paid in cash';

  @override
  String get jobsReport => 'Report a problem';

  @override
  String get jobsReportTitle => 'Report a problem';

  @override
  String get jobsReportReason => 'What went wrong?';

  @override
  String get jobsReasonCustomerUnavailable => 'Customer not available';

  @override
  String get jobsReasonPayment => 'Payment problem';

  @override
  String get jobsReasonBehaviour => 'Customer behaviour';

  @override
  String get jobsReasonSafety => 'Safety concern';

  @override
  String get jobsReasonDamage => 'Damage';

  @override
  String get jobsReasonOther => 'Something else';

  @override
  String get jobsReportNeedReason => 'Choose a reason.';

  @override
  String get jobsReportDescription => 'Describe the problem';

  @override
  String get jobsReportDescriptionHint => 'What happened, and when?';

  @override
  String get jobsReportDescriptionInvalid =>
      'Write between 10 and 1000 characters.';

  @override
  String jobsReportPhotos(String count, String max) {
    return 'Photos ($count of $max)';
  }

  @override
  String get jobsReportAddPhoto => 'Add photo';

  @override
  String get jobsReportRemovePhoto => 'Remove photo';

  @override
  String get jobsReportSubmit => 'Send report';

  @override
  String get jobsReportSent => 'Report sent';

  @override
  String jobsReportTicket(String ticket) {
    return 'Your ticket number is $ticket. Our team will contact you.';
  }

  @override
  String get jobsBackToJob => 'Back to job';

  @override
  String get earnTitle => 'Earnings';

  @override
  String get earnDay => 'Today';

  @override
  String get earnWeek => 'This week';

  @override
  String get earnMonth => 'This month';

  @override
  String earnJobs(int count, String formatted) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted jobs',
      one: '$formatted job',
    );
    return '$_temp0';
  }

  @override
  String get earnByJob => 'By job';

  @override
  String get earnEmptyTitle => 'No earnings yet';

  @override
  String get earnEmptyBody => 'Completed jobs and what you earned appear here.';

  @override
  String get profChangePhoto => 'Change photo';

  @override
  String profLevelOf(String level, String name) {
    return 'Level $level: $name';
  }

  @override
  String profRatingCount(int count, String formatted) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted ratings',
      one: '$formatted rating',
      zero: 'No ratings yet',
    );
    return '$_temp0';
  }

  @override
  String get profNoBio => 'Tell customers about your work.';

  @override
  String get profEditBio => 'Edit bio';

  @override
  String get profBioLabel => 'About you';

  @override
  String get profBioHint => 'Your skills and experience';

  @override
  String get profBioTooLong => 'Keep it under 500 characters.';

  @override
  String get profBadgeNone => 'No badge yet';

  @override
  String get profBadgeVerified => 'Verified';

  @override
  String get profBadgeVerifiedPro => 'PAO Verified Pro';

  @override
  String get profLevel0 => 'Registered';

  @override
  String get profLevel1 => 'Document verified';

  @override
  String get profLevel2 => 'Skill verified';

  @override
  String get profLevel0How =>
      'Signed up and verified your phone. You cannot receive bookings yet.';

  @override
  String get profLevel1How =>
      'All documents approved by PAO. Customers see \"Verified\" and you receive bookings.';

  @override
  String get profLevel2How =>
      'PAO checked your work in person. Customers see \"PAO Verified Pro\" and you rank higher.';

  @override
  String get profLevel2Title => 'Level 2 skill check';

  @override
  String get profLevel2Done => 'You are a PAO Verified Pro.';

  @override
  String profLevel2Session(String when, String place) {
    return 'Your skill check is on $when at $place.';
  }

  @override
  String profLevel2Retry(String date) {
    return 'You can try the skill check again after $date.';
  }

  @override
  String get profLevel2Eligible =>
      'You can book a skill check. Call PAO support to arrange one.';

  @override
  String get profLevel2NotYet =>
      'Reach Level 1 first; then PAO can check your work in person.';

  @override
  String get profPublicTitle => 'Public profile';

  @override
  String get profPublicHint =>
      'This is how customers see you. They never see your documents or phone number.';

  @override
  String profExperience(int count, String formatted) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted years of experience',
      one: '$formatted year of experience',
      zero: 'New to the trade',
    );
    return '$_temp0';
  }

  @override
  String get profReviewsTitle => 'Reviews';

  @override
  String get profReviewsEmpty => 'No reviews yet';

  @override
  String get profReviewsEmptyBody =>
      'Customers can review you after each completed job.';

  @override
  String get profTagOnTime => 'On time';

  @override
  String get profTagProfessional => 'Professional';

  @override
  String get profTagQualityWork => 'Quality work';

  @override
  String get profTagClean => 'Clean';

  @override
  String get profTagFriendly => 'Friendly';

  @override
  String get profTagFairPrice => 'Fair price';

  @override
  String get profTagLate => 'Late';

  @override
  String get profTagRude => 'Rude';

  @override
  String get profTagPoorQuality => 'Poor quality';

  @override
  String get profTagMessy => 'Messy';

  @override
  String get profTagPolite => 'Polite';

  @override
  String get profTagClearInstructions => 'Clear instructions';

  @override
  String get profTagPaidPromptly => 'Paid promptly';

  @override
  String get profTagSafePlace => 'Safe place';

  @override
  String get profTagUnclearInstructions => 'Unclear instructions';

  @override
  String get profTagUnsafePlace => 'Unsafe place';

  @override
  String get profDocumentsTitle => 'Documents';

  @override
  String get profDocumentsEmpty => 'No documents yet';

  @override
  String get profDocumentsUpdate => 'Update documents';

  @override
  String get profItemNid => 'National ID';

  @override
  String get profItemSelfie => 'Live selfie';

  @override
  String get profItemPoliceClearance => 'Police clearance';

  @override
  String get profItemAddress => 'Address';

  @override
  String get profItemEmergencyContact => 'Emergency contact';

  @override
  String get profItemSkillProof => 'Skill proof';

  @override
  String get profItemServiceArea => 'Services and area';

  @override
  String get profItemCodeOfConduct => 'Code of conduct';

  @override
  String get profStatusMissing => 'Missing';

  @override
  String get profStatusPending => 'In review';

  @override
  String get profStatusApproved => 'Approved';

  @override
  String get profStatusRejected => 'Rejected';

  @override
  String get profStatusExpired => 'Expired';

  @override
  String profValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String profExpiresSoon(String date) {
    return 'Expires on $date. Renew it soon to keep receiving bookings.';
  }

  @override
  String profExpired(String date) {
    return 'Expired on $date. Bookings are paused until you renew it.';
  }

  @override
  String get profLevelTitle => 'Badge and level';

  @override
  String get profServicesTitle => 'Services and area';

  @override
  String profServicesPick(String max) {
    return 'Services you offer (up to $max)';
  }

  @override
  String get profExperienceLabel => 'Years of experience';

  @override
  String get profRadius => 'How far you travel';

  @override
  String profRadiusKm(String km) {
    return '$km km';
  }

  @override
  String get profHomeBase => 'Home base';

  @override
  String get profHomeBaseSet => 'Set';

  @override
  String get profHomeBaseMissing => 'Not set';

  @override
  String get profUseLocation => 'Use my location';

  @override
  String get profLocationOff => 'Turn on location and try again.';

  @override
  String get profSaved => 'Saved';

  @override
  String get profLanguageTitle => 'Language';

  @override
  String get profAppearance => 'Appearance';

  @override
  String get profAppearanceSystem => 'Like the phone';

  @override
  String get profAppearanceLight => 'Light';

  @override
  String get profAppearanceDark => 'Dark';

  @override
  String get profLanguageBody =>
      'Choose the language for the app, notifications and messages from PAO.';

  @override
  String profLanguageNotSynced(String reason) {
    return 'Saved on this phone, but not on your profile: $reason';
  }

  @override
  String get profHelpTitle => 'Help';

  @override
  String get profHelpJobsQ => 'How do I get jobs?';

  @override
  String get profHelpJobsA =>
      'Go online on Home. Requests from nearby customers appear with a countdown; accept them before it ends.';

  @override
  String get profHelpCodeQ => 'What is the start code?';

  @override
  String get profHelpCodeA =>
      'When you arrive, ask the customer for their 4-digit code. The job starts only after you enter it.';

  @override
  String get profHelpCashQ => 'How am I paid?';

  @override
  String get profHelpCashA =>
      'Customers pay you in cash when the job is done. Confirm the cash in the app to complete the job.';

  @override
  String get profHelpDocumentsQ => 'Why did my bookings stop?';

  @override
  String get profHelpDocumentsA =>
      'An expired document, such as the police clearance, pauses bookings. Upload a new one in Documents.';

  @override
  String get profHelpLevelQ => 'How do I become a PAO Verified Pro?';

  @override
  String get profHelpLevelA =>
      'After Level 1, PAO can check your work in person. Passing gives you Level 2 and more bookings.';

  @override
  String get profHelpStillStuck =>
      'Still need help? Our team can help you by phone.';

  @override
  String get profHelpCall => 'Call PAO support';

  @override
  String get profLogOut => 'Log out';

  @override
  String get profLogOutTitle => 'Log out?';

  @override
  String get profLogOutBody =>
      'You will stop receiving job requests on this phone until you sign in again.';

  @override
  String get homeOnline => 'You are online';

  @override
  String get homeOffline => 'You are offline';

  @override
  String get homeOnlineBody => 'Customers nearby can send you requests.';

  @override
  String get homeServiceBody =>
      'PAO Partner is sharing your location so customers nearby can send you requests. Go offline in the app to stop.';

  @override
  String get homeOfflineBody => 'Go online to receive requests.';

  @override
  String get homeLocationOff =>
      'Turn on location to go online. It is shared only while you are online.';

  @override
  String get homePausedTitle => 'Requests paused';

  @override
  String get homePausedBody =>
      'A document has expired. Renew it to receive requests again.';

  @override
  String get homeRenew => 'Renew document';

  @override
  String homeExpiring(String date) {
    return 'A document expires on $date. Renew it to keep receiving requests.';
  }

  @override
  String get homeToday => 'Today\'s earnings';

  @override
  String homeJobsToday(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString jobs today',
      one: '1 job today',
    );
    return '$_temp0';
  }

  @override
  String get homeActiveJob => 'Active job';

  @override
  String get homeRequests => 'New requests';

  @override
  String get homeNoRequests => 'No requests right now';

  @override
  String get homeNoRequestsBody => 'Stay online to receive requests nearby.';

  @override
  String get reqTitle => 'New request';

  @override
  String reqTimeLeft(String time) {
    return '$time left to answer';
  }

  @override
  String get reqAsap => 'As soon as possible';

  @override
  String reqScheduled(String time) {
    return 'Scheduled for $time';
  }

  @override
  String reqDistance(String km) {
    return '$km km away';
  }

  @override
  String get reqNote => 'Customer note';

  @override
  String get reqAccept => 'Accept';

  @override
  String get reqReject => 'Reject';

  @override
  String get reqRejectTitle => 'Why are you rejecting?';

  @override
  String get reqReasonBusy => 'I am busy';

  @override
  String get reqReasonTooFar => 'Too far away';

  @override
  String get reqReasonNotMyService => 'Not my service';

  @override
  String get reqReasonOther => 'Other reason';

  @override
  String get reqExpiredTitle => 'This request is no longer open';

  @override
  String get reqExpiredBody =>
      'The time to answer passed or it was already answered.';

  @override
  String get jobLiveTitle => 'Active job';

  @override
  String get jobStatusRequested => 'Waiting for your answer';

  @override
  String get jobStepAccepted => 'Accepted';

  @override
  String get jobStepOnTheWay => 'On the way';

  @override
  String get jobStepArrived => 'Arrived';

  @override
  String get jobStepStarted => 'Job started';

  @override
  String get jobStepCompleted => 'Completed';

  @override
  String get jobStatusCancelled => 'Cancelled';

  @override
  String get jobStatusClosed => 'Closed';

  @override
  String get jobCustomer => 'Customer';

  @override
  String get jobActionNavigate => 'Directions';

  @override
  String get jobActionCall => 'Call';

  @override
  String get jobActionOnTheWay => 'I\'m on the way';

  @override
  String get jobActionArrived => 'I\'ve arrived';

  @override
  String get jobActionStart => 'Enter start code';

  @override
  String get jobActionExtras => 'Add extra items';

  @override
  String get jobActionComplete => 'Complete job';

  @override
  String get jobActionRate => 'Rate customer';

  @override
  String get jobActionOpenRequest => 'Open request';

  @override
  String get jobActionCancel => 'Cancel job';

  @override
  String get jobBackHome => 'Back to home';

  @override
  String get jobBackToJob => 'Back to job';

  @override
  String get jobTotal => 'Total';

  @override
  String jobQuantity(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Quantity $countString';
  }

  @override
  String jobExtraQuantity(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Extra · quantity $countString';
  }

  @override
  String get jobCancelTitle => 'Why are you cancelling?';

  @override
  String get jobCancelWarning =>
      'Cancelling after accepting lowers your ranking.';

  @override
  String get jobCancelEmergency => 'Emergency';

  @override
  String get jobCancelUnreachable => 'Customer not reachable';

  @override
  String get jobCancelUnsafe => 'Unsafe location';

  @override
  String get jobCancelOther => 'Other reason';

  @override
  String get jobNoteLabel => 'Note (optional)';

  @override
  String get jobCancelledTitle => 'This job was cancelled';

  @override
  String get jobCancelledByCustomer => 'The customer cancelled this job.';

  @override
  String get jobCancelledOther => 'It can no longer be worked on.';

  @override
  String get jobClosedTitle => 'This job is no longer active';

  @override
  String get jobStartTitle => 'Enter start code';

  @override
  String get jobStartBody =>
      'Ask the customer for the 4-digit code in their app.';

  @override
  String get jobExtrasTitle => 'Add extra items';

  @override
  String get jobExtrasEmpty => 'There are no extra items for this service.';

  @override
  String jobExtrasSend(String amount) {
    return 'Send to customer · $amount';
  }

  @override
  String get jobExtrasWaitingTitle => 'Waiting for the customer';

  @override
  String jobExtrasWaiting(String amount) {
    return 'The customer is asked to approve $amount of extra items.';
  }

  @override
  String get jobExtrasApproved => 'The customer approved the last extra items.';

  @override
  String get jobExtrasDeclined => 'The customer declined the last extra items.';

  @override
  String get jobCompleteTitle => 'Complete job';

  @override
  String jobCashReceived(String amount) {
    return 'I received $amount in cash';
  }

  @override
  String get jobRateTitle => 'Rate the customer';

  @override
  String get jobRateQuestion => 'How was this customer?';

  @override
  String jobRateStars(int stars) {
    final intl.NumberFormat starsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String starsString = starsNumberFormat.format(stars);

    return '$starsString out of 5 stars';
  }

  @override
  String get jobRateComment => 'Comment (optional)';

  @override
  String get jobRateSubmit => 'Submit rating';

  @override
  String get jobRateSkip => 'Skip';

  @override
  String get jobTagPolite => 'Polite';

  @override
  String get jobTagClearInstructions => 'Clear instructions';

  @override
  String get jobTagPaidPromptly => 'Paid promptly';

  @override
  String get jobTagSafePlace => 'Safe place';

  @override
  String get jobTagRude => 'Rude';

  @override
  String get jobTagUnclearInstructions => 'Unclear instructions';

  @override
  String get jobTagUnsafePlace => 'Unsafe place';

  @override
  String get notifReadAll => 'Mark all read';

  @override
  String get notifEmpty => 'No notifications yet';

  @override
  String get notifEmptyBody =>
      'Updates about requests, jobs and documents appear here.';

  @override
  String get billTitle => 'PAO dues';

  @override
  String get billDue => 'Due to PAO';

  @override
  String billLimit(String amount) {
    return 'Limit $amount';
  }

  @override
  String billRate(String rate) {
    return 'Commission $rate% of each completed job';
  }

  @override
  String billPendingTotal(String amount) {
    return 'Waiting for confirmation: $amount';
  }

  @override
  String get billBlockedBody =>
      'Your due is over the limit, so you can\'t accept new jobs. Offers and notifications still arrive.';

  @override
  String billBannerBlocked(String due, String limit) {
    return 'Due $due is over the $limit limit. Pay to accept new jobs.';
  }

  @override
  String billBannerNear(String due, String limit) {
    return 'Due $due is close to the $limit limit.';
  }

  @override
  String get billPayNow => 'Pay now';

  @override
  String get billLedger => 'Ledger';

  @override
  String get billPayments => 'Payments';

  @override
  String billCommission(String number) {
    return 'Commission · $number';
  }

  @override
  String billJobTotal(String amount) {
    return 'Job total $amount';
  }

  @override
  String get billCredit => 'Payment received';

  @override
  String get billLedgerEmpty => 'No entries yet';

  @override
  String get billLedgerEmptyBody =>
      'PAO\'s commission on each completed job appears here.';

  @override
  String get billPaymentsEmpty => 'No payments yet';

  @override
  String get billPaymentsEmptyBody =>
      'Payments you report appear here until an admin confirms them.';

  @override
  String get billStatusPending => 'Pending';

  @override
  String get billStatusConfirmed => 'Confirmed';

  @override
  String get billStatusRejected => 'Rejected';

  @override
  String billRejectedReason(String reason) {
    return 'Rejected: $reason';
  }

  @override
  String get payTitle => 'Pay your due';

  @override
  String get payIntro =>
      'Pay PAO first, then report it here. An admin confirms it and your due goes down.';

  @override
  String get payAmount => 'Amount (৳)';

  @override
  String get payAmountInvalid =>
      'Enter an amount between ৳0.01 and ৳10,00,000.';

  @override
  String get payMethod => 'How you paid';

  @override
  String get payMethodMissing => 'Choose how you paid.';

  @override
  String get payCashToAgent => 'Cash to agent';

  @override
  String get payBkash => 'bKash';

  @override
  String get payNagad => 'Nagad';

  @override
  String get payBank => 'Bank transfer';

  @override
  String get payReference => 'Reference';

  @override
  String get payReferenceHint => 'Transaction ID, receipt number or agent name';

  @override
  String get payReferenceInvalid => 'Enter a reference of 1 to 120 characters.';

  @override
  String get paySubmit => 'Submit payment';

  @override
  String get paySent => 'Payment submitted. An admin will confirm it soon.';

  @override
  String get ordersTitle => 'Delivery orders';

  @override
  String get ordersNew => 'New orders';

  @override
  String get ordersDeliveries => 'This week';

  @override
  String get ordersNoNew => 'No new orders';

  @override
  String get ordersNoDeliveries => 'No deliveries this week';

  @override
  String get orderAccept => 'Accept order';

  @override
  String get orderDecline => 'Decline';

  @override
  String get orderDeclineTitle => 'Why can\'t you take it?';

  @override
  String get orderDeclineDate => 'Can\'t deliver';

  @override
  String get orderUpcoming => 'Upcoming deliveries';

  @override
  String get orderPerDelivery => 'Per delivery';

  @override
  String get orderPatternOnce => 'One time';

  @override
  String get orderPatternDaily => 'Every day';

  @override
  String get orderPatternWeekdays => 'Chosen days';

  @override
  String get orderPatternWeekly => 'Once a week';

  @override
  String get orderPatternMonthly => 'Once a month';

  @override
  String get subRequested => 'New';

  @override
  String get subActive => 'Active';

  @override
  String get subPaused => 'Paused';

  @override
  String get subFinished => 'Finished';

  @override
  String get subDeclined => 'Declined';

  @override
  String get subCancelled => 'Cancelled';

  @override
  String get deliveryScheduled => 'Scheduled';

  @override
  String get deliveryPreparing => 'Prepare today';

  @override
  String get deliveryOut => 'On the way';

  @override
  String get deliveryDelivered => 'Delivered';

  @override
  String get deliverySkipped => 'Skipped';

  @override
  String get deliveryDeclined => 'Declined';

  @override
  String get deliveryCancelled => 'Cancelled';

  @override
  String get homeTileEarnings => 'Earnings';

  @override
  String get homeTileJobs => 'Job requests';

  @override
  String get homeTileDocuments => 'Licences';

  @override
  String get homeTileSchedule => 'Schedule';

  @override
  String get homeTileRatings => 'Ratings';

  @override
  String get homeTileTraining => 'Training';

  @override
  String get homeTileHelp => 'Help';

  @override
  String get homeActiveJobOpen => 'Open job';

  @override
  String get licTitle => 'Licence';

  @override
  String get licSectionTitle => 'Licences';

  @override
  String get licIntro =>
      'Add clear photos of your licence. We read the number and expiry date from the first photo; check them before you send.';

  @override
  String get licTakePhoto => 'Take photo';

  @override
  String get licFromGallery => 'From gallery';

  @override
  String get licRemovePhoto => 'Remove photo';

  @override
  String get licUploadFailed => 'Upload failed. Tap to try again.';

  @override
  String get licNumber => 'Licence number';

  @override
  String get licExpiry => 'Expiry date';

  @override
  String get licReadNote =>
      'Filled in from the photo. Correct anything that is wrong.';

  @override
  String get licSend => 'Send for review';

  @override
  String get licGone => 'This service no longer asks for a licence.';

  @override
  String get licStatusMissing => 'Not added';

  @override
  String get licStatusPending => 'In review';

  @override
  String get licStatusApproved => 'Approved';

  @override
  String get licStatusRejected => 'Rejected';

  @override
  String get licStatusExpired => 'Expired';

  @override
  String licRequired(String service) {
    return 'Required for $service';
  }

  @override
  String licOptional(String service) {
    return 'Optional for $service';
  }

  @override
  String licExpiredOn(String date) {
    return 'Expired on $date. You still get jobs, but customers see a warning.';
  }

  @override
  String licExpiresOn(String date) {
    return 'Expires on $date. Renew it soon.';
  }

  @override
  String homeLicenceExpired(String licence) {
    return 'Your $licence has expired. Customers see a warning before booking you. Renew it now.';
  }

  @override
  String homeLicenceExpiring(String licence, String date) {
    return 'Your $licence expires on $date. Renew it so customers see no warning.';
  }

  @override
  String get catSetupTitle => 'Catering';

  @override
  String get catSaved => 'Catering setup saved.';

  @override
  String get catNew =>
      'Set up catering so customers can find you for office lunches and parties.';

  @override
  String get catOffice => 'Office lunch boxes';

  @override
  String get catParty => 'Parties and events';

  @override
  String get catPickType => 'Choose office, party or both.';

  @override
  String get catDays => 'Days you cook';

  @override
  String catRadius(String km) {
    return 'Deliver within $km km';
  }

  @override
  String get catMinBoxes => 'Smallest office order (boxes)';

  @override
  String get catBadBoxes => 'Enter 1 to 1,000 boxes.';

  @override
  String get catMinGuests => 'Smallest party (guests)';

  @override
  String get catBadGuests => 'Enter 1 to 2,000 guests.';

  @override
  String get catSave => 'Save';

  @override
  String get catPhotosTitle => 'Menu photos';

  @override
  String get catPhotosHint =>
      'PAO checks every photo first. Customers see approved photos only.';

  @override
  String get catApproved => 'Approved';

  @override
  String get catRejected => 'Not approved';

  @override
  String get catPending => 'Pending review';

  @override
  String get bazTitle => 'Bazar list';

  @override
  String bazBudget(String amount) {
    return 'Budget $amount';
  }

  @override
  String bazReceiptDone(String amount) {
    return 'Receipt $amount added';
  }

  @override
  String get bazAddReceipt => 'Add receipt';

  @override
  String get bazReceiptTitle => 'Bazar receipt';

  @override
  String get bazAmount => 'Amount paid';

  @override
  String bazBadAmount(String amount) {
    return 'Enter ৳1 up to the budget of $amount.';
  }

  @override
  String get bazPhotos => 'Receipt photos (up to 5)';

  @override
  String get bazSave => 'Save receipt';

  @override
  String homeTileJobsSub(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString requests nearby',
      one: '1 request nearby',
      zero: 'No requests nearby',
    );
    return '$_temp0';
  }
}
