// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'customer_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class CustomerL10nEn extends CustomerL10n {
  CustomerL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PAO';

  @override
  String get authPhoneTitle => 'What is your phone number?';

  @override
  String get authPhoneBody => 'Your everyday helping app in Bangladesh';

  @override
  String get authWelcome => 'Welcome to PAO';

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
  String get authProfileTitle => 'Set up your profile';

  @override
  String get authProfileBody =>
      'Start with a live selfie, then photograph your NID. We’ll read your details from it.';

  @override
  String get authProfileName => 'Full name';

  @override
  String get authProfileNameInvalid => 'Enter a name of 2 to 80 characters.';

  @override
  String get authVerifyTitle => 'Verify it’s really you';

  @override
  String get authStepSelfie => '1 · Live selfie';

  @override
  String get authStepCard => '2 · National ID card';

  @override
  String get authStepDetails => '3 · Your details';

  @override
  String get authRequired => 'Required';

  @override
  String get authSelfieTake => 'Take a live selfie';

  @override
  String get authSelfieAdded => 'Selfie added';

  @override
  String get authSelfieAddedBody => 'Taken with the camera just now.';

  @override
  String get authSelfieRetake => 'Retake selfie';

  @override
  String get authSelfieCameraOnly =>
      'Camera only — gallery photos are not accepted.';

  @override
  String get authSelfieMissing => 'Take a live selfie to continue.';

  @override
  String get authSelfieReviewTitle => 'Check your selfie';

  @override
  String get authSelfieReviewBody => 'Is your face clear and well lit?';

  @override
  String get authRetake => 'Retake';

  @override
  String get authSelfieOk => 'OK';

  @override
  String get authCardFront => 'Front side';

  @override
  String get authCardBack => 'Back side';

  @override
  String get authCardFrontAdded => 'Front side added';

  @override
  String get authCardBackAdded => 'Back side added';

  @override
  String get authCardTake => 'Tap to take a photo';

  @override
  String get authCardMissing => 'Photograph both sides of your NID.';

  @override
  String get authCardReading => 'Reading your NID…';

  @override
  String get authCardScanned => 'Scanned — we filled in your details below.';

  @override
  String get authCardUnread =>
      'We couldn’t read the card. Please type your details.';

  @override
  String get authDetailsBody =>
      'Read from your NID. Tap any field to change it.';

  @override
  String get authFromNid => 'From NID';

  @override
  String get authBirth => 'Date of birth';

  @override
  String get authBirthMissing => 'Choose your date of birth.';

  @override
  String get authNidNumber => 'NID number (optional)';

  @override
  String get authNidInvalid => 'An NID number has 10, 13 or 17 digits.';

  @override
  String get authGender => 'Gender';

  @override
  String get authGenderMale => 'Male';

  @override
  String get authGenderFemale => 'Female';

  @override
  String get authGenderHint =>
      'Used for women-only services and to personalise the app.';

  @override
  String get authGenderMissing => 'Choose your gender.';

  @override
  String get authEmail => 'Email (optional)';

  @override
  String get authEmailInvalid => 'Enter a valid email address.';

  @override
  String get authEditLater =>
      'You can edit these details later in your profile.';

  @override
  String get onbTagline => 'Trusted help at home';

  @override
  String get onbLanguage => 'Language';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbNext => 'Next';

  @override
  String get onbStart => 'Get started';

  @override
  String get onbSlide1Title => 'Help, right at your door';

  @override
  String get onbSlide1Body =>
      'Electricians, plumbers, cleaners and more, close to you in Dhaka.';

  @override
  String get onbSlide2Title => 'Every provider is verified';

  @override
  String get onbSlide2Body =>
      'Each one shows a national ID and, where the job needs it, a licence before they can work.';

  @override
  String get onbSlide3Title => 'Fair price. Pay in cash.';

  @override
  String get onbSlide3Body =>
      'See the price before you book, and pay only after the job is done.';

  @override
  String get bookingsTitle => 'Activities';

  @override
  String get bookingsUpcoming => 'Upcoming';

  @override
  String get bookingsPast => 'Past';

  @override
  String get bookingsEmptyUpcoming => 'No upcoming activities';

  @override
  String get bookingsEmptyUpcomingBody =>
      'Book a verified provider and it will show up here.';

  @override
  String get bookingsEmptyPast => 'No past activities yet';

  @override
  String get bookingsEmptyPastBody =>
      'Finished and cancelled activities will appear here.';

  @override
  String get bookingsBookService => 'Book a service';

  @override
  String get bookingsStatusRequested => 'Waiting for reply';

  @override
  String get bookingsStatusAccepted => 'Accepted';

  @override
  String get bookingsStatusOnTheWay => 'On the way';

  @override
  String get bookingsStatusArrived => 'Arrived';

  @override
  String get bookingsStatusInProgress => 'In progress';

  @override
  String get bookingsStatusCompleted => 'Completed';

  @override
  String get bookingsStatusRejected => 'Declined';

  @override
  String get bookingsStatusTimedOut => 'No response';

  @override
  String get bookingsStatusCancelled => 'Cancelled';

  @override
  String get bookingsDetailTitle => 'Booking details';

  @override
  String get bookingsProvider => 'Your provider';

  @override
  String get bookingsCallProvider => 'Call provider';

  @override
  String bookingsRatingSummary(String rating, String count) {
    return '$rating rating · $count reviews';
  }

  @override
  String get bookingsAddress => 'Address';

  @override
  String get bookingsNote => 'Your note';

  @override
  String get bookingsTimeline => 'Timeline';

  @override
  String get bookingsBill => 'Bill';

  @override
  String get bookingsExtra => 'Added during the job';

  @override
  String get bookingsTotal => 'Total';

  @override
  String get bookingsPayCash =>
      'Pay the provider in cash when the job is done.';

  @override
  String get bookingsPaidCash => 'Paid in cash';

  @override
  String get bookingsTrack => 'Track live';

  @override
  String get bookingsWaiting => 'See request status';

  @override
  String get bookingsReceipt => 'View receipt';

  @override
  String get bookingsRate => 'Rate provider';

  @override
  String get bookingsBookAgain => 'Book again';

  @override
  String get bookingsReport => 'Report a problem';

  @override
  String get bookingsCancelledTitle => 'This booking was cancelled';

  @override
  String get bookingsRejectedTitle => 'The provider declined this booking';

  @override
  String get bookingsTimedOutTitle => 'The provider did not answer in time';

  @override
  String get bookingsCancelledByYou => 'You cancelled it.';

  @override
  String get bookingsCancelledByProvider => 'The provider cancelled it.';

  @override
  String get bookingsCancelledByPao => 'PAO cancelled it.';

  @override
  String bookingsEndedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get bookingsNoCharge => 'You were not charged.';

  @override
  String get bookingsReasonChangedMind => 'Changed my mind';

  @override
  String get bookingsReasonFoundOther => 'Found another provider';

  @override
  String get bookingsReasonProviderLate => 'Provider was late';

  @override
  String get bookingsReasonByMistake => 'Booked by mistake';

  @override
  String get bookingsReasonEmergency => 'Provider had an emergency';

  @override
  String get bookingsReasonUnreachable => 'Could not reach you';

  @override
  String get bookingsReasonUnsafe => 'Location felt unsafe';

  @override
  String get bookingsReasonBusy => 'Provider was busy';

  @override
  String get bookingsReasonTooFar => 'Too far away';

  @override
  String get bookingsReasonNotMyService => 'Not a service they offer';

  @override
  String get bookingsReasonOther => 'Other reason';

  @override
  String get bookingsReceiptTitle => 'Receipt';

  @override
  String bookingsReceiptNumber(String number) {
    return 'Receipt $number';
  }

  @override
  String bookingsReceiptCompleted(String date) {
    return 'Completed $date';
  }

  @override
  String get bookingsReceiptService => 'Service';

  @override
  String get bookingsReceiptProvider => 'Provider';

  @override
  String get bookingsReceiptCustomer => 'Customer';

  @override
  String get bookingsReceiptArea => 'Area';

  @override
  String get bookingsReceiptThanks => 'Thank you for choosing PAO.';

  @override
  String get bookingsReceiptShare => 'Share as PDF';

  @override
  String get bookingsReceiptShareFailed =>
      'Could not share the receipt. Please try again.';

  @override
  String get reportTitle => 'Report a problem';

  @override
  String get reportIntro =>
      'Tell us what went wrong. Our support team reads every report.';

  @override
  String get reportReason => 'What went wrong?';

  @override
  String get reportNeedReason => 'Choose a reason.';

  @override
  String get reportReasonNoShow => 'Provider did not come';

  @override
  String get reportReasonLate => 'Provider was late';

  @override
  String get reportReasonPoorQuality => 'Poor quality work';

  @override
  String get reportReasonOvercharge => 'Charged more than the price';

  @override
  String get reportReasonDamage => 'Something was damaged';

  @override
  String get reportReasonBehaviour => 'Rude or unprofessional';

  @override
  String get reportReasonSafety => 'I felt unsafe';

  @override
  String get reportReasonPayment => 'Payment problem';

  @override
  String get reportReasonOther => 'Something else';

  @override
  String get reportDescription => 'Describe the problem';

  @override
  String get reportDescriptionHint => 'What happened, and when?';

  @override
  String get reportDescriptionInvalid => 'Write 10 to 1000 characters.';

  @override
  String reportPhotos(String count, String max) {
    return 'Photos ($count of $max)';
  }

  @override
  String get reportTakePhoto => 'Take photo';

  @override
  String get reportChoosePhoto => 'Choose photo';

  @override
  String get reportRemovePhoto => 'Remove photo';

  @override
  String get reportSubmit => 'Send report';

  @override
  String get reportSent => 'Report sent';

  @override
  String reportTicket(String ticket) {
    return 'Your ticket number is $ticket. Our team will review it and contact you.';
  }

  @override
  String get reportBackToBooking => 'Back to booking';

  @override
  String get notifReadAll => 'Mark all read';

  @override
  String get notifEmpty => 'No notifications yet';

  @override
  String get notifEmptyBody => 'Updates about your bookings will appear here.';

  @override
  String get notifUnread => 'Unread';

  @override
  String get accountEditProfile => 'Edit profile';

  @override
  String get accountAddresses => 'Saved addresses';

  @override
  String get accountLanguage => 'Language';

  @override
  String get accountAppearance => 'Appearance';

  @override
  String get accountAppearanceSystem => 'Like the phone';

  @override
  String get accountAppearanceLight => 'Light';

  @override
  String get accountAppearanceDark => 'Dark';

  @override
  String get accountHelp => 'Help & support';

  @override
  String get accountLegal => 'Terms & privacy';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountLogOut => 'Log out';

  @override
  String get accountLogOutTitle => 'Log out of PAO?';

  @override
  String get accountLogOutBody =>
      'You will need your phone number and a code to sign in again.';

  @override
  String get accountChangePhoto => 'Change photo';

  @override
  String get accountProfileSaved => 'Profile saved';

  @override
  String get accountAddressesEmpty => 'No saved addresses';

  @override
  String get accountAddressesEmptyBody =>
      'Save your home or office to book faster.';

  @override
  String get accountAddressAdd => 'Add address';

  @override
  String accountAddressLimit(String max) {
    return 'You can save up to $max addresses.';
  }

  @override
  String get accountAddressDefault => 'Default';

  @override
  String get accountAddressMakeDefault => 'Make default';

  @override
  String get accountAddressEdit => 'Edit';

  @override
  String get accountAddressDelete => 'Delete';

  @override
  String get accountAddressDeleteTitle => 'Delete this address?';

  @override
  String get accountAddressDeleteBody =>
      'It will be removed from your saved addresses.';

  @override
  String get accountAddressActions => 'Address actions';

  @override
  String get accountAddressHome => 'Home';

  @override
  String get accountAddressOffice => 'Office';

  @override
  String get accountAddressOther => 'Other';

  @override
  String get accountLanguageBody =>
      'Choose the language for the app, notifications and SMS.';

  @override
  String accountLanguageNotSynced(String reason) {
    return 'Saved on this phone but not on your profile yet: $reason';
  }

  @override
  String get accountHelpIntro => 'Answers to common questions';

  @override
  String get accountHelpBookQ => 'How do I book a service?';

  @override
  String get accountHelpBookA =>
      'Pick a service, choose a nearby verified provider, then confirm the time and address. The provider has a few minutes to accept.';

  @override
  String get accountHelpPayQ => 'How do I pay?';

  @override
  String get accountHelpPayA =>
      'Pay the provider in cash when the job is done. You pay the price shown when booking, plus any extras you approve.';

  @override
  String get accountHelpCodeQ => 'What is the start code?';

  @override
  String get accountHelpCodeA =>
      'When the provider arrives, tell them the 4-digit code from the app. The job starts only after they enter it, so you know the right person is at your door.';

  @override
  String get accountHelpCancelQ => 'Can I cancel a booking?';

  @override
  String get accountHelpCancelA =>
      'Yes, until the job starts. Open the booking, tap Cancel and pick a reason.';

  @override
  String get accountHelpProblemQ => 'Something went wrong. What now?';

  @override
  String get accountHelpProblemA =>
      'Open the booking and tap Report a problem. Our support team reviews every report.';

  @override
  String get accountHelpStillStuck =>
      'Still need help? Our support team is here for you.';

  @override
  String get accountHelpCall => 'Call support';

  @override
  String get accountHelpEmail => 'Email support';

  @override
  String get accountHelpEmailSubject => 'PAO support request';

  @override
  String get accountLegalTermsHeading => 'Terms of use';

  @override
  String get accountLegalTermsBody =>
      'PAO connects you with independent, verified service providers. Prices are fixed and shown before you book; extra work needs your approval in the app. You pay the provider in cash when the job is done. Please be at the address on time, treat providers with respect and cancel early if your plans change. Accounts that misuse PAO may be suspended.';

  @override
  String get accountLegalPrivacyHeading => 'Privacy';

  @override
  String get accountLegalPrivacyBody =>
      'We keep your name, phone number, photo and saved addresses to run your bookings. A provider sees your exact address and phone number only after accepting your booking. We use your location only when you ask us to find it. We never sell your data.';

  @override
  String get accountLegalChoicesHeading => 'Your choices';

  @override
  String get accountLegalChoicesBody =>
      'You can change your profile and language at any time, and delete your account from the Account tab. Deleting removes your personal details; records of past bookings are kept without them.';

  @override
  String get accountDeleteHeading => 'Before you go';

  @override
  String get accountDeleteBody =>
      'Deleting your account removes your name, photo, phone number and saved addresses, and signs you out on every device. This cannot be undone.';

  @override
  String get accountDeleteRecords =>
      'Records of past bookings are kept without your personal details.';

  @override
  String get accountDeleteSendCode => 'Send confirmation code';

  @override
  String get accountDeleteCodeTitle => 'Enter the code';

  @override
  String accountDeleteCodeBody(String phone) {
    return 'We sent a 6-digit code to $phone. Enter it to delete your account.';
  }

  @override
  String get accountDeleteResend => 'Send a new code';

  @override
  String get accountDeleteConfirm => 'Delete my account';

  @override
  String get accountDeletedTitle => 'Your account is deleted';

  @override
  String get accountDeletedBody =>
      'Thank you for using PAO. You can create a new account with your phone number at any time.';

  @override
  String get bookingSetupTitle => 'Confirm booking';

  @override
  String get bookingNothingTitle => 'Nothing to book yet';

  @override
  String get bookingNothingBody => 'Choose a service and a provider first.';

  @override
  String get bookingBrowse => 'Browse services';

  @override
  String get bookingTotal => 'Total';

  @override
  String bookingLine(String name, String count) {
    return '$name × $count';
  }

  @override
  String get bookingExtra => 'Extra';

  @override
  String bookingRating(String rating, String count) {
    return '★ $rating ($count)';
  }

  @override
  String get bookingBadgeVerified => 'Verified';

  @override
  String get bookingBadgePro => 'Verified Pro';

  @override
  String get bookingWhenTitle => 'When';

  @override
  String get bookingAsap => 'As soon as possible';

  @override
  String get bookingScheduled => 'Schedule';

  @override
  String get bookingPickTime => 'Pick a date and time';

  @override
  String get bookingTimeInvalid =>
      'Pick a time at least 1 hour from now and within 30 days.';

  @override
  String get bookingWhereTitle => 'Where';

  @override
  String get bookingChange => 'Change';

  @override
  String get bookingNoAddress => 'Add an address so the provider can find you.';

  @override
  String get bookingAddAddress => 'Add address';

  @override
  String get bookingAddressTitle => 'Choose address';

  @override
  String get bookingDefault => 'Default';

  @override
  String get bookingLabelHome => 'Home';

  @override
  String get bookingLabelOffice => 'Office';

  @override
  String get bookingLabelOther => 'Other';

  @override
  String get bookingNoteLabel => 'Note for the provider (optional)';

  @override
  String get bookingNoteHint => 'Gate code, floor, landmark…';

  @override
  String get bookingPaymentTitle => 'Payment';

  @override
  String get bookingCash => 'Cash on delivery';

  @override
  String get bookingCashBody =>
      'Pay the provider in cash when the job is done.';

  @override
  String bookingConfirm(String amount) {
    return 'Confirm booking · $amount';
  }

  @override
  String get bookingBackHome => 'Back to home';

  @override
  String get bookingWaitingTitle => 'Booking request';

  @override
  String bookingWaitingHeading(String name) {
    return 'Waiting for $name to accept';
  }

  @override
  String get bookingWaitingBody =>
      'We will let you know as soon as the provider answers.';

  @override
  String get bookingWaitingCancel => 'Cancel request';

  @override
  String bookingWaitingDeclinedTitle(String name) {
    return '$name can\'t take this job';
  }

  @override
  String get bookingWaitingTimedOutTitle => 'No answer in time';

  @override
  String get bookingWaitingMissedBody =>
      'Choose another provider nearby. Your items are kept.';

  @override
  String get bookingWaitingChooseAnother => 'Choose another provider';

  @override
  String get bookingConfirmedTitle => 'Booking confirmed';

  @override
  String get bookingConfirmedHeading => 'Your provider accepted. See you then!';

  @override
  String get bookingConfirmedView => 'View booking';

  @override
  String get liveTitle => 'Your booking';

  @override
  String get liveCall => 'Call provider';

  @override
  String get liveStepAccepted => 'Accepted';

  @override
  String get liveStepOnTheWay => 'On the way';

  @override
  String get liveStepArrived => 'Arrived';

  @override
  String get liveStepInProgress => 'In progress';

  @override
  String get liveStepCompleted => 'Completed';

  @override
  String liveAcceptedTitle(String name) {
    return '$name accepted your booking';
  }

  @override
  String get liveAcceptedHint =>
      'They will set off soon. Keep your start code ready.';

  @override
  String liveOnTheWayTitle(String name) {
    return '$name is on the way';
  }

  @override
  String liveArrivedTitle(String name) {
    return '$name has arrived';
  }

  @override
  String get liveArrivedHint => 'Read out the start code so the job can begin.';

  @override
  String get liveInProgressTitle => 'Job in progress';

  @override
  String get liveInProgressHint =>
      'Extra items need your approval before they are added.';

  @override
  String liveScheduledFor(String when) {
    return 'Scheduled for $when';
  }

  @override
  String get liveCodeTitle => 'Start code';

  @override
  String get liveCodeHint =>
      'Share the code only when the provider is with you.';

  @override
  String liveCodeSemantics(String digits) {
    return 'Start code $digits';
  }

  @override
  String get liveExtrasNoticeTitle => 'Extra items to approve';

  @override
  String liveExtrasNoticeBody(String amount) {
    return 'Your provider added $amount of items.';
  }

  @override
  String get liveExtrasNoticeReview => 'Review';

  @override
  String get liveCancel => 'Cancel booking';

  @override
  String get liveReport => 'Report a problem';

  @override
  String get liveApprovalTitle => 'Extra items';

  @override
  String get liveApprovalHeading => 'Your provider added items';

  @override
  String get liveApprovalBody =>
      'Prices are fixed by PAO. Nothing is added without your approval.';

  @override
  String get liveApprovalAdded => 'Added';

  @override
  String get liveApprovalNewTotal => 'New total';

  @override
  String get liveApprovalApprove => 'Approve';

  @override
  String get liveApprovalDecline => 'Decline';

  @override
  String get liveApprovalNone => 'No extra items are waiting for you.';

  @override
  String get liveCompletedTitle => 'Job completed';

  @override
  String get liveCompletedHeading => 'All done!';

  @override
  String liveCompletedPay(String amount) {
    return 'Pay $amount in cash';
  }

  @override
  String liveCompletedPayBody(String name) {
    return 'Hand the cash to $name.';
  }

  @override
  String liveCompletedPaid(String amount) {
    return '$amount paid in cash';
  }

  @override
  String liveCompletedRate(String name) {
    return 'Rate $name';
  }

  @override
  String get liveCompletedReceipt => 'View receipt';

  @override
  String get cancelTitle => 'Cancel booking';

  @override
  String get cancelQuestion => 'Why are you cancelling?';

  @override
  String get cancelFree => 'Cancelling is free until the job starts.';

  @override
  String get cancelReasonChangedMind => 'I changed my mind';

  @override
  String get cancelReasonOtherProvider => 'I found another provider';

  @override
  String get cancelReasonLate => 'The provider is late';

  @override
  String get cancelReasonMistake => 'I booked by mistake';

  @override
  String get cancelReasonOther => 'Something else';

  @override
  String get cancelNote => 'Anything to add? (optional)';

  @override
  String get cancelConfirm => 'Cancel booking';

  @override
  String get cancelKeep => 'Keep booking';

  @override
  String get cancelDoneTitle => 'Booking cancelled';

  @override
  String get cancelDoneBody =>
      'No charge. You can book another provider any time.';

  @override
  String get cancelBookAgain => 'Book another provider';

  @override
  String get cancelBlockedTitle => 'The job has already started';

  @override
  String get cancelBlockedBody =>
      'A booking can\'t be cancelled after the start code is entered. If something is wrong, report a problem.';

  @override
  String get cancelClosedTitle => 'This booking is no longer active';

  @override
  String get ratingTitle => 'Rate provider';

  @override
  String ratingQuestion(String name) {
    return 'How was $name?';
  }

  @override
  String get ratingComment => 'Tell others more (optional)';

  @override
  String get ratingSubmit => 'Submit rating';

  @override
  String get ratingSkip => 'Not now';

  @override
  String get ratingTagOnTime => 'On time';

  @override
  String get ratingTagProfessional => 'Professional';

  @override
  String get ratingTagQuality => 'Quality work';

  @override
  String get ratingTagClean => 'Clean';

  @override
  String get ratingTagFriendly => 'Friendly';

  @override
  String get ratingTagFairPrice => 'Fair price';

  @override
  String get ratingTagLate => 'Late';

  @override
  String get ratingTagRude => 'Rude';

  @override
  String get ratingTagPoorQuality => 'Poor quality';

  @override
  String get ratingTagMessy => 'Messy';

  @override
  String get ratingThanksTitle => 'Thanks for your rating!';

  @override
  String get ratingThanksBody => 'Your feedback keeps PAO safe and reliable.';

  @override
  String get ratingMyBookings => 'My activities';

  @override
  String get connectivityStale =>
      'Showing the last known status. We will update it when you are back online.';

  @override
  String get connectivityCodeSaved =>
      'You are offline. Your start code is saved on this phone.';

  @override
  String get locPermTitle => 'Find services near you';

  @override
  String get locPermBody =>
      'PAO reads your location once to set your address and show providers nearby. We never track you in the background.';

  @override
  String get locPermAllow => 'Allow location access';

  @override
  String get locPermManual => 'Enter address manually';

  @override
  String get locTitleSet => 'Set your location';

  @override
  String get locTitleNew => 'Add address';

  @override
  String get locTitleEdit => 'Edit address';

  @override
  String get locUseCurrent => 'Use my current location';

  @override
  String get locLocateFailed =>
      'We could not find your location. Search for your address or move the pin.';

  @override
  String get locDragHint => 'Drag the map to move the pin';

  @override
  String get locPinHere => 'Your pin';

  @override
  String get locSearch => 'Search for an address';

  @override
  String get locSearchHint => 'Road, area or landmark';

  @override
  String get locLabel => 'Save as';

  @override
  String get locLabelHome => 'Home';

  @override
  String get locLabelOffice => 'Office';

  @override
  String get locLabelOther => 'Other';

  @override
  String get locLine1 => 'House and road';

  @override
  String get locLine1Hint => 'House 12, Road 5, Block C';

  @override
  String get locLine1Invalid => 'Enter 3 to 200 characters.';

  @override
  String get locLine2 => 'Floor, flat or landmark (optional)';

  @override
  String get locArea => 'Area';

  @override
  String get locSave => 'Save address';

  @override
  String locCovered(String area) {
    return 'PAO works in $area';
  }

  @override
  String get locNotCoveredTitle => 'We are not here yet';

  @override
  String get locNotCoveredBody =>
      'PAO is not available at this location yet. You can still save it and book once we arrive.';

  @override
  String get homeAddressTitle => 'Your address';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeGreetingNoName => 'Hello!';

  @override
  String get homeGreetingAsk => 'What do you need help with today?';

  @override
  String get homeBannerOpen => 'Book now';

  @override
  String get homeNoAddress => 'Set your address';

  @override
  String get homeNoAddressBody => 'Add your address to see services near you.';

  @override
  String get homeSearchHint => 'Search for a service';

  @override
  String get homeCategories => 'Services';

  @override
  String get homeAllServices => 'All services';

  @override
  String get homeNoServices => 'No services yet';

  @override
  String get homeAddressSheet => 'Choose address';

  @override
  String get homeAddAddress => 'Add a new address';

  @override
  String get homeNotCoveredBody =>
      'PAO is not available at this address yet. Choose another address to see services.';

  @override
  String get homeChangeAddress => 'Change address';

  @override
  String get homeActiveOpen => 'Track';

  @override
  String get homeStatusRequested => 'Waiting for the provider to accept';

  @override
  String get homeStatusAccepted => 'The provider accepted';

  @override
  String get homeStatusOnTheWay => 'The provider is on the way';

  @override
  String get homeStatusArrived => 'The provider has arrived';

  @override
  String get homeStatusInProgress => 'The job is in progress';

  @override
  String get searchHint => 'Search services, e.g. fan repair';

  @override
  String get searchPrompt => 'What do you need help with?';

  @override
  String get searchServices => 'Services';

  @override
  String get searchSubServices => 'Specific jobs';

  @override
  String searchNoResults(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get searchNoResultsBody =>
      'Check the spelling or try another word. You can also browse all services.';

  @override
  String get svcPerJob => 'per job';

  @override
  String get svcPerUnit => 'per unit';

  @override
  String get svcPerHour => 'per hour';

  @override
  String get svcPerDay => 'per day';

  @override
  String get svcIncluded => 'Included';

  @override
  String get svcExcluded => 'Not included';

  @override
  String get svcTotal => 'Total';

  @override
  String get svcChooseHint => 'Choose at least one item to continue.';

  @override
  String get svcWomenOnly => 'Only women providers do this service.';

  @override
  String get svcSeeProviders => 'See providers';

  @override
  String get svcFixedPrice =>
      'Prices are fixed by PAO. Pay in cash after the job.';

  @override
  String get svcNoItems => 'Nothing can be booked for this service yet.';

  @override
  String get svcHireStart => 'Start';

  @override
  String get svcHireDate => 'Choose a date';

  @override
  String get svcHireTime => 'Choose a time';

  @override
  String get svcHireDuty => 'Duty';

  @override
  String get svcHireStartPast => 'Choose a start time in the future.';

  @override
  String get svcHireNeedStart => 'Choose when the driver should start.';

  @override
  String svcHours(int count, String n) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n hours',
      one: '$n hour',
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
      other: '$n days',
      one: '$n day',
    );
    return '$_temp0';
  }

  @override
  String get provTitle => 'Providers near you';

  @override
  String get provSortFilter => 'Sort & filter';

  @override
  String get provSort => 'Sort by';

  @override
  String get provSortDistance => 'Nearest';

  @override
  String get provSortRating => 'Top rated';

  @override
  String get provFilter => 'Show only';

  @override
  String get provFilterTopRated => '4 stars and above';

  @override
  String get provFilterPro => 'PAO Verified Pro';

  @override
  String get provApply => 'Apply';

  @override
  String get provEmptyTitle => 'No providers nearby right now';

  @override
  String get provEmptyBody =>
      'Providers come online throughout the day. Try again in a few minutes or change the filters.';

  @override
  String get provNoAddressTitle => 'Add your address first';

  @override
  String get provNoAddressBody =>
      'We need your address to find providers near you.';

  @override
  String get provNoDraft => 'Choose what you need on the service page first.';

  @override
  String get provChooseItems => 'Choose items';

  @override
  String get provPriceFor => 'Price for your selection';

  @override
  String provJobs(int count, String n) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n jobs done',
      one: '$n job done',
    );
    return '$_temp0';
  }

  @override
  String provKmAway(String km) {
    return '$km km away';
  }

  @override
  String provMAway(String m) {
    return '$m m away';
  }

  @override
  String get provBadgeNone => 'Not verified';

  @override
  String get provBadgeVerified => 'Verified';

  @override
  String get provBadgeVerifiedPro => 'PAO Verified Pro';

  @override
  String get provBadgeWhat => 'What do badges mean?';

  @override
  String get provBadgeSheet => 'About badges';

  @override
  String get provBadgeVerifiedBody =>
      'A PAO verifier checked their NID, selfie, police clearance, address and emergency contact.';

  @override
  String get provBadgeProBody =>
      'Verified, and PAO also checked their work in person with a skill test or a supervised job. Pros are listed higher.';

  @override
  String provExperience(int count, String n) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n years of experience',
      one: '$n year of experience',
    );
    return '$_temp0';
  }

  @override
  String provMemberSince(String date) {
    return 'On PAO since $date';
  }

  @override
  String get provServices => 'Services';

  @override
  String get provRatings => 'Ratings';

  @override
  String provRatingCount(int count, String n) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ratings',
      one: '$n rating',
      zero: 'No ratings yet',
    );
    return '$_temp0';
  }

  @override
  String get provReviews => 'Recent reviews';

  @override
  String get provAllReviews => 'All reviews';

  @override
  String get provNoReviews => 'No reviews yet';

  @override
  String get provNoReviewsBody => 'Reviews appear here after completed jobs.';

  @override
  String provBook(String name) {
    return 'Book $name';
  }

  @override
  String get provAbout => 'About';

  @override
  String get provTagOnTime => 'On time';

  @override
  String get provTagProfessional => 'Professional';

  @override
  String get provTagQualityWork => 'Quality work';

  @override
  String get provTagClean => 'Clean';

  @override
  String get provTagFriendly => 'Friendly';

  @override
  String get provTagFairPrice => 'Fair price';

  @override
  String get provTagLate => 'Late';

  @override
  String get provTagRude => 'Rude';

  @override
  String get provTagPoorQuality => 'Poor quality';

  @override
  String get provTagMessy => 'Messy';

  @override
  String get provTagPolite => 'Polite';

  @override
  String get provTagClearInstructions => 'Clear instructions';

  @override
  String get provTagPaidPromptly => 'Paid promptly';

  @override
  String get provTagSafePlace => 'Safe place';

  @override
  String get provTagUnclearInstructions => 'Unclear instructions';

  @override
  String get provTagUnsafePlace => 'Unsafe place';

  @override
  String get bookingsPaymentCod => 'Payment: Cash on delivery';

  @override
  String get bookingsReceiptPayment => 'Payment';

  @override
  String get orderTitle => 'Schedule delivery';

  @override
  String get orderRepeat => 'How often';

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
  String get orderDays => 'Days';

  @override
  String get orderDayOfMonth => 'Day of the month';

  @override
  String get orderWindow => 'Delivery time';

  @override
  String get orderStart => 'First delivery';

  @override
  String get orderCount => 'Number of deliveries';

  @override
  String get orderPerDelivery => 'Per delivery';

  @override
  String get orderNote => 'Note for the provider';

  @override
  String get orderConfirm => 'Place order';

  @override
  String get orderCash => 'Pay cash on each delivery.';

  @override
  String get ordersTitle => 'Scheduled orders';

  @override
  String get ordersEmpty => 'No scheduled orders yet';

  @override
  String get orderUpcoming => 'Upcoming deliveries';

  @override
  String get orderSkip => 'Skip';

  @override
  String get orderUnskip => 'Bring back';

  @override
  String get orderPause => 'Pause';

  @override
  String get orderResume => 'Resume';

  @override
  String get orderCancel => 'Cancel order';

  @override
  String get subRequested => 'Waiting for the provider';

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
  String get deliveryPreparing => 'Preparing';

  @override
  String get deliveryOut => 'On the way';

  @override
  String get deliveryDelivered => 'Delivered';

  @override
  String get deliverySkipped => 'Skipped';

  @override
  String get deliveryDeclined => 'Not delivered';

  @override
  String get deliveryCancelled => 'Cancelled';

  @override
  String get authPresentAddress => 'Present address (optional)';

  @override
  String get authPermanentAddress => 'Permanent address (optional)';

  @override
  String get activitiesAll => 'All';

  @override
  String get activitiesOther => 'Other services';

  @override
  String get inboxAll => 'All';

  @override
  String get inboxOffers => 'Offers';

  @override
  String get inboxMessages => 'Messages';

  @override
  String get inboxEmpty => 'Nothing here yet';

  @override
  String get inboxEmptyBody => 'Offers and messages from PAO will appear here.';

  @override
  String inboxOff(int percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString% off';
  }

  @override
  String inboxUpTo(String amount) {
    return 'up to $amount';
  }

  @override
  String inboxValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get inboxExpired => 'Expired';

  @override
  String get inboxUseOffer => 'Use offer';

  @override
  String inboxCodeCopied(String code) {
    return 'Code $code copied. Enter it when you book.';
  }

  @override
  String get inboxUnread => 'Unread';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get provLicenceExpired => 'Licence expired';

  @override
  String get provLicenceWarnTitle => 'This partner\'s licence has expired';

  @override
  String get provLicenceWarnBody =>
      'Their licence for this service is out of date or missing. You can still book them, or choose another partner.';

  @override
  String get provLicenceWarnGo => 'Book anyway';

  @override
  String get provLicenceWarnBack => 'Choose another partner';

  @override
  String get bazarListTitle => 'Your bazar list';

  @override
  String get bazarListHint =>
      'The shopper buys these and pays the shop. You pay the shopper fee plus the receipt, never more than your budget.';

  @override
  String get bazarItemLabel => 'Item';

  @override
  String get bazarItemHint => 'Rui fish';

  @override
  String get bazarQtyLabel => 'Quantity';

  @override
  String get bazarQtyHint => '1 kg';

  @override
  String get bazarAdd => 'Add item';

  @override
  String bazarRemove(String item) {
    return 'Remove $item';
  }

  @override
  String bazarCount(String count, String max) {
    return '$count of $max items';
  }

  @override
  String get bazarEmpty => 'Add at least one item.';

  @override
  String get bazarBudgetLabel => 'Budget';

  @override
  String bazarBudgetHelp(String min, String max) {
    return '$min to $max. The shopper won\'t spend more.';
  }

  @override
  String bazarBudgetInvalid(String min, String max) {
    return 'Enter a budget from $min to $max.';
  }

  @override
  String get bazarPhotoTitle => 'Photo of a handwritten list (optional)';

  @override
  String get bazarPhotoFailed => 'Upload failed. Tap to try again.';

  @override
  String get bazarPhotoRemove => 'Remove photo';

  @override
  String bazarBillNote(String budget) {
    return 'Plus the receipt amount, up to $budget. Pay in cash when the shopper delivers.';
  }

  @override
  String get bazarCardTitle => 'Bazar list';

  @override
  String bazarCardBudget(String amount) {
    return 'Budget $amount';
  }

  @override
  String bazarCardReceipt(String amount) {
    return 'Receipt $amount';
  }

  @override
  String get bazarCardNoReceipt => 'The shopper adds the receipt after buying.';

  @override
  String get bazarCardListPhoto => 'Your list photo';

  @override
  String get bazarCardReceiptPhotos => 'Receipt photos';

  @override
  String get cateringTitle => 'Find a caterer';

  @override
  String get cateringOffice => 'Office';

  @override
  String get cateringParty => 'Party';

  @override
  String get cateringAnyDay => 'Any day';

  @override
  String get cateringEmptyTitle => 'No caterer reaches you yet';

  @override
  String get cateringEmptyBody =>
      'Try another day, or switch between office and party.';

  @override
  String cateringFrom(String price) {
    return 'From $price';
  }

  @override
  String cateringDays(String days) {
    return 'Cooks on $days';
  }

  @override
  String get cateringEveryDay => 'every day';

  @override
  String cateringRadius(String km) {
    return 'Delivers within $km km';
  }

  @override
  String cateringMinBoxes(String count) {
    return 'Office orders from $count boxes';
  }

  @override
  String cateringMinGuests(String count) {
    return 'Parties from $count guests';
  }

  @override
  String get cateringMenu => 'Menu photos';

  @override
  String get cateringNoPhotos => 'No menu photos yet.';

  @override
  String get cateringOrder => 'Order';

  @override
  String get cateringPrices => 'Prices';
}
