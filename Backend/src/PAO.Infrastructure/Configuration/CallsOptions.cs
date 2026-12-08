namespace PAO.Infrastructure.Configuration;

/// <summary>Free in-app calls through LiveKit (`config/calls.json`; ADR-0053).</summary>
public sealed class CallsOptions
{
    /// <summary>The `"Calls"` value.</summary>
    public const string Section = "Calls";

    /// <summary>The LiveKit server the apps join, `wss://` outside development.</summary>
    public string Url { get; set; } = string.Empty;
    /// <summary>The LiveKit API key, the issuer of call tokens.</summary>
    public string ApiKey { get; set; } = string.Empty;
    /// <summary>The LiveKit API secret that signs call tokens.</summary>
    public string ApiSecret { get; set; } = string.Empty;
    /// <summary>How long a call token lets its holder join.</summary>
    public int TokenMinutes { get; set; } = 120;
}
