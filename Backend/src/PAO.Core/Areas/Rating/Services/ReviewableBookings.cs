using PAO.Core.Areas.Booking.Services.Shared;
using PAO.Core.Areas.Rating.Repositories;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Areas.Rating;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Rating.Services;

/// <summary>
/// Finds the booking a review is for. The completion event fills `rating.reviewable_bookings`
/// a moment after the job ends, so a review sent in that moment asks the Booking area instead.
/// </summary>
public sealed class ReviewableBookings(RatingRepository repository, IBookingSharedService bookings)
{
    /// <summary>The completed booking; `rating.not_found` when there is no such booking, `rating.not_allowed` when it is not completed.</summary>
    public async Task<Reviewable> Get(Guid bookingId, CancellationToken cancellationToken)
    {
        var known = await repository.Reviewable(bookingId, cancellationToken);
        if (known is not null)
        {
            return known;
        }
        var booking = await Booking(bookingId, cancellationToken);
        if (booking.Status != BookingStatus.Completed)
        {
            throw new DomainException(RatingReasons.NotAllowed);
        }
        var reviewable = new Reviewable(booking.Id, booking.CustomerId, booking.ProviderId, booking.CustomerName, booking.ProviderName,
            booking.ServiceName, booking.CompletedAt ?? booking.CreatedAt);
        await repository.AddReviewable(reviewable, cancellationToken);
        return reviewable;
    }

    private async Task<BookingDetails> Booking(Guid bookingId, CancellationToken cancellationToken)
    {
        try
        {
            return await bookings.GetBooking(bookingId, cancellationToken);
        }
        catch (DomainException e) when (e.Reason == BookingErrors.NotFound)
        {
            throw new DomainException(RatingReasons.NotFound);
        }
    }
}
