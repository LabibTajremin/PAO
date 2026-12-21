using System.Globalization;

namespace PAO.Core.Areas.Admin.Services;

/// <summary>
/// The licence reminder settings (ADR-0050): the days before the end the admin picks, stored as
/// "30,7,1", and how often an ended licence is mentioned again.
/// </summary>
public static class ReminderDays
{
    /// <summary>The setting key for the days before the end.</summary>
    public const string Key = "verification.licence_reminder_days";

    /// <summary>The setting key for the days between notices after the end.</summary>
    public const string RepeatKey = "verification.licence_expired_repeat_days";

    /// <summary>The setting type that holds a list of days.</summary>
    public const string Type = "days";

    /// <summary>The most days the admin may pick; more would read as nagging.</summary>
    public const int MaxCount = 8;

    /// <summary>The furthest ahead a reminder may go, a year.</summary>
    public const int MaxDay = 365;

    /// <summary>The longest gap between notices after the end.</summary>
    public const int MaxRepeat = 90;

    /// <summary>The seed days, also used when the stored ones cannot be read.</summary>
    public static readonly IReadOnlyList<int> Default = [30, 7, 1];

    /// <summary>The days in `value`, largest first; null unless 1 to 8 distinct whole days from 1 to 365.</summary>
    public static IReadOnlyList<int>? Parse(string value)
    {
        var parts = value.Split(',', StringSplitOptions.TrimEntries);
        var days = new List<int>();
        foreach (var part in parts)
        {
            if (!int.TryParse(part, NumberStyles.None, CultureInfo.InvariantCulture, out var day) || day is < 1 or > MaxDay)
            {
                return null;
            }
            days.Add(day);
        }
        return days.Count is >= 1 and <= MaxCount && days.Distinct().Count() == days.Count ? [.. days.OrderDescending()] : null;
    }

    /// <summary>The stored days, or <see cref="Default"/>.</summary>
    public static IReadOnlyList<int> Read(IReadOnlyDictionary<string, string> settings) =>
        settings.TryGetValue(Key, out var value) && Parse(value) is { } days ? days : Default;
}
