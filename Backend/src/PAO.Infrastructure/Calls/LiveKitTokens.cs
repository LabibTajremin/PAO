using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using PAO.Infrastructure.Configuration;
using PAO.Infrastructure.Data;

namespace PAO.Infrastructure.Calls;

/// <summary>
/// Signs LiveKit access tokens (HS256 JWTs with a `video` grant) so the apps join one call's
/// room and nothing else; the LiveKit server checks them with the same API secret.
/// </summary>
public sealed class LiveKitTokens(PaoSettings settings, IClock clock)
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    /// <summary>The server address the apps connect to.</summary>
    public string Url => settings.Calls.Url;

    /// <summary>A token that lets `identity` speak and listen in `room` until it expires.</summary>
    public string Issue(string identity, string room)
    {
        var now = clock.Now.ToUnixTimeSeconds();
        var claims = new Dictionary<string, object>
        {
            ["iss"] = settings.Calls.ApiKey,
            ["sub"] = identity,
            ["nbf"] = now,
            ["exp"] = now + (settings.Calls.TokenMinutes * 60L),
            ["video"] = new Dictionary<string, object>
            {
                ["room"] = room,
                ["roomJoin"] = true,
                ["canPublish"] = true,
                ["canSubscribe"] = true,
                ["canPublishData"] = false,
            },
        };
        var unsigned = $"{Part(new Dictionary<string, string> { ["alg"] = "HS256", ["typ"] = "JWT" })}.{Part(claims)}";
        var signature = HMACSHA256.HashData(Encoding.UTF8.GetBytes(settings.Calls.ApiSecret), Encoding.ASCII.GetBytes(unsigned));
        return $"{unsigned}.{Base64Url(signature)}";
    }

    private static string Part<T>(T value) => Base64Url(JsonSerializer.SerializeToUtf8Bytes(value, Json));

    private static string Base64Url(byte[] bytes) => Convert.ToBase64String(bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_');
}
