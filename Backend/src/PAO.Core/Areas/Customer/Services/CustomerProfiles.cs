using System.Text;
using PAO.Core.Areas.Customer.Repositories;
using PAO.Infrastructure.Crypto;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Customer;
using PAO.Lib.Areas.Media;
using PAO.Lib.Areas.Verification;

namespace PAO.Core.Areas.Customer.Services;

/// <summary>Customer profiles (C-01, C05): the stored profile with the phone and a signed photo URL.</summary>
public sealed class CustomerProfiles(CustomerRepository repository, CustomerPeers peers, DataCipher cipher, IClock clock)
{
    /// <summary>The profile with the account phone and, with a photo, its URL.</summary>
    public async Task<CustomerProfileDetails> Details(Guid id, CancellationToken cancellationToken)
    {
        var profile = await repository.Get(id, cancellationToken);
        var (phone, _) = await peers.Account(id, cancellationToken);
        var url = profile.PhotoMediaId is { } photo ? await peers.PhotoUrl(id, photo, cancellationToken) : null;
        return new CustomerProfileDetails(profile, phone, url);
    }

    /// <summary>Creates or updates the profile; every photo must be the customer's own confirmed upload.</summary>
    public async Task<CustomerProfileDetails> Save(Guid id, CustomerProfileInput sent, CancellationToken cancellationToken)
    {
        var input = sent with
        {
            Email = sent.Email?.Trim(),
            PresentAddress = sent.PresentAddress?.Trim(),
            PermanentAddress = sent.PermanentAddress?.Trim(),
        };
        var name = input.Name.Trim();
        var problem = CustomerRules.ProfileProblem(name, input.Language)
            ?? CustomerRules.IdentityProblem(input, DhakaDates.Today(clock.Now));
        CustomerRules.Check(problem);
        await Attach(id, input, cancellationToken);
        var (phone, status) = await peers.Account(id, cancellationToken);
        var stored = new StoredCustomer(id, name, input.PhotoMediaId, input.Language, clock.Now, phone, status);
        await repository.Save(stored, Identity(input), new CustomerProfileSaved { CustomerId = id, CustomerName = name }, cancellationToken);
        return await Details(id, cancellationToken);
    }

    private async Task Attach(Guid id, CustomerProfileInput input, CancellationToken cancellationToken)
    {
        (Guid? Media, string Purpose)[] photos =
        [
            (input.PhotoMediaId, MediaPurpose.Avatar),
            (input.SelfieMediaId, MediaPurpose.Selfie),
            (input.NidFrontMediaId, MediaPurpose.NidFront),
            (input.NidBackMediaId, MediaPurpose.NidBack),
        ];
        foreach (var (media, purpose) in photos)
        {
            if (media is { } mediaId)
            {
                await peers.Attach(id, mediaId, purpose, cancellationToken);
            }
        }
    }

    private StoredIdentity Identity(CustomerProfileInput input)
    {
        // An empty array tells the repository to clear the stored number.
        var nid = input.NidNumber switch
        {
            null => null,
            "" => [],
            var number => cipher.Encrypt(Encoding.UTF8.GetBytes(number)),
        };
        return new StoredIdentity(input.Gender, input.DateOfBirth, input.Email, nid,
            input.SelfieMediaId, input.NidFrontMediaId, input.NidBackMediaId)
        {
            PresentAddress = input.PresentAddress,
            PermanentAddress = input.PermanentAddress,
        };
    }
}
