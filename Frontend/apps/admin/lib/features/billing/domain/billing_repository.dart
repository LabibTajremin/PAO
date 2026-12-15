import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// Permission that opens the payments queue and merchant ledgers (ADR-0035).
const billingPermission = 'billing:manage';

/// Shortest and longest rejection reason the API accepts.
const ({int min, int max}) rejectReasonLength = (min: 3, max: 500);

/// One page of a merchant's ledger and the due it adds up to.
typedef LedgerSlice = ({DueSummary summary, Paged<LedgerEntry> entries});

/// What the payment list shows: a status, merchants whose phone contains
/// the phone digits, a Dhaka year and one service's section (whose part the
/// status then applies to). Empty or null means any.
typedef PaymentQuery = ({
  PaymentSubmissionStatus? status,
  String phone,
  int? year,
  String? serviceId,
});

/// The list the page opens on: what waits for review.
const PaymentQuery pendingPayments = (
  status: PaymentSubmissionStatus.pending,
  phone: '',
  year: null,
  serviceId: null,
);

/// Merchant payments and dues under cash on delivery (ADR-0035 §4).
abstract interface class BillingRepository {
  /// One page of payment submissions matching [query], newest first.
  Future<Paged<PaymentSubmission>> payments(PaymentQuery query, String? cursor);

  /// One section per service the payments of [phone] and [year] cover.
  Future<List<PaymentSection>> sections(String phone, int? year);

  /// Confirms submission [id], crediting the merchant's ledger.
  Future<PaymentSubmission> confirm(String id);

  /// Confirms the [serviceId] part of submission [id]; the last part
  /// confirms the payment (ADR-0055).
  Future<PaymentSubmission> confirmPart(String id, String serviceId);

  /// Rejects submission [id] with [reason].
  Future<PaymentSubmission> reject(String id, String reason);

  /// The due and one page of the ledger of merchant [providerId].
  Future<LedgerSlice> ledger(String providerId, String? cursor);
}
