using System.Text.RegularExpressions;
using PAO.Lib.Areas.Customer;
using PAO.Lib.Common;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Customer.Services;

/// <summary>The profile and address rules (C-01, C-02).</summary>
public static partial class CustomerRules
{
    /// <summary>Saved addresses per customer.</summary>
    public const int MaxAddresses = 10;

    /// <summary>Address labels the app offers.</summary>
    public static readonly IReadOnlyList<string> AddressLabels = ["home", "office", "other"];

    /// <summary>Counts code points, as Go counted runes, so Bangla text gets the same limits.</summary>
    public static int Length(string s) => s.EnumerateRunes().Count();

    /// <summary>Checks the profile fields; null when they are fine.</summary>
    public static string? ProfileProblem(string name, string language)
    {
        var n = Length(name.Trim());
        return n < 2 || n > 80 || language is not (Language.English or Language.Bangla) ? CustomerReasons.Invalid : null;
    }

    /// <summary>The longest present or permanent address (item 32), as `CustomerProfileUpdate` allows.</summary>
    public const int MaxIdentityAddress = 300;

    /// <summary>
    /// Checks the identity fields of profile setup (ADR-0045); null when they are fine. A
    /// birth date must lie between 1900 and `today`, the Dhaka date.
    /// </summary>
    public static string? IdentityProblem(CustomerProfileInput input, DateOnly today)
    {
        var badGender = input.Gender is not (null or "male" or "female");
        var badBirth = input.DateOfBirth is { } born && (born > today || born.Year < 1900);
        var badEmail = input.Email is { Length: > 0 } email && (email.Length > 254 || !EmailPattern().IsMatch(email));
        var badNid = input.NidNumber is { Length: > 0 } nid && !NidPattern().IsMatch(nid);
        var badAddress = input.PresentAddress?.Length > MaxIdentityAddress || input.PermanentAddress?.Length > MaxIdentityAddress;
        return badGender || badBirth || badEmail || badNid || badAddress ? CustomerReasons.Invalid : null;
    }

    /// <summary>Checks the address fields and that the pin lies in Bangladesh; null when fine.</summary>
    public static string? AddressProblem(string label, string line1, string line2, string area, GeoPoint location)
    {
        var first = Length(line1.Trim());
        if (!AddressLabels.Contains(label) || first < 3 || first > 200 || Length(line2) > 200 || Length(area) > 80)
        {
            return CustomerReasons.Invalid;
        }
        return InBangladesh(location) ? null : CustomerReasons.OutsideCountry;
    }

    /// <summary>
    /// A bounding-box check: it rejects pins dropped far away (a wrong sign or swapped
    /// coordinates) without needing the exact border.
    /// </summary>
    public static bool InBangladesh(GeoPoint p) => p.Lat is >= 20.5 and <= 26.7 && p.Lng is >= 88.0 and <= 92.7;

    // The NID formats of VerificationRules, repeated because areas do not share services.
    [GeneratedRegex("^(?:[0-9]{10}|[0-9]{13}|[0-9]{17})$")]
    private static partial Regex NidPattern();

    // Deliberately loose: strict email patterns reject real addresses.
    [GeneratedRegex(@"^[^@\s]+@[^@\s]+\.[^@\s]+$")]
    private static partial Regex EmailPattern();

    /// <summary>Throws the domain error for `problem`, if any.</summary>
    public static void Check(string? problem)
    {
        if (problem is not null)
        {
            throw new DomainException(problem);
        }
    }
}
