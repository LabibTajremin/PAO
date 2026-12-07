using System.Net;

namespace PAO.IntegrationTests.Areas;

/// <summary>
/// "Claim next" (A17, ADR-0047). Its own class, so its own database: a claim takes the oldest
/// waiting partner of the whole section, which other tests would otherwise leave behind.
/// </summary>
public sealed class VerificationClaimTests(MigratedDatabase database) : VerificationHarness(database), IClassFixture<MigratedDatabase>
{
    private const string Root = "/v1/admin/verifications";

    [Fact]
    public async Task Claim_next_hands_each_reviewer_a_different_partner_until_the_section_is_clear()
    {
        await Named("Claim One", "+8801911000002");
        await Named("Claim Two", "+8801911000003");
        var role = await SectionRole("skill_free_checker", "code_of_conduct");
        Guid first = Guid.NewGuid(), second = Guid.NewGuid();
        var mine = await Claimed(first, role);
        Assert.Equal(mine, await Claimed(first, role));
        var theirs = await Claimed(second, role);
        Assert.NotEqual(mine, theirs);
        var free = await Free(first, role);
        Assert.Equal(HttpStatusCode.OK, (await Api.Call(HttpMethod.Post, $"{Root}/{mine}/items/code_of_conduct/approve", Api.Token(first, role))).Status);
        Assert.Equal(free - 1, await Free(first, role));
        Clock.Advance(TimeSpan.FromMinutes(31));
        Assert.Equal(theirs, await Claimed(first, role));
        while (await Api.Call(HttpMethod.Post, $"{Root}/sections/code_of_conduct/claim", Api.Token(first, role)) is var next
            && next.Body.GetProperty("items").GetArrayLength() == 1)
        {
            var id = next.Body.GetProperty("items")[0].GetProperty("providerId").GetGuid();
            Assert.Equal(HttpStatusCode.OK, (await Api.Call(HttpMethod.Post, $"{Root}/{id}/items/code_of_conduct/approve", Api.Token(first, role))).Status);
        }
        var clear = Assert.Single((await Api.Call(HttpMethod.Get, $"{Root}/sections", Api.Token(first, role))).Body.GetProperty("items").EnumerateArray());
        Assert.Equal((0, false), (clear.GetProperty("pending").GetInt32(), clear.TryGetProperty("oldestSubmittedAt", out _)));
    }

    private async Task<Guid> Claimed(Guid admin, string role)
    {
        var r = await Api.Call(HttpMethod.Post, $"{Root}/sections/code_of_conduct/claim", Api.Token(admin, role));
        return Assert.Single(r.Body.GetProperty("items").EnumerateArray()).GetProperty("providerId").GetGuid();
    }

    private async Task<int> Free(Guid admin, string role) =>
        Assert.Single((await Api.Call(HttpMethod.Get, $"{Root}/sections", Api.Token(admin, role))).Body.GetProperty("items").EnumerateArray()).GetProperty("unclaimed").GetInt32();
}
