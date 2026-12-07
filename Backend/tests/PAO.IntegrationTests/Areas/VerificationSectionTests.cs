using System.Net;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

namespace PAO.IntegrationTests.Areas;

/// <summary>Verification by section, "Claim next" and search (A17, ADR-0047).</summary>
public sealed class VerificationSectionTests(MigratedDatabase database) : VerificationHarness(database), IClassFixture<MigratedDatabase>
{
    private const string Root = "/v1/admin/verifications";

    private static string[] Types(JsonElement items, string property) =>
        [.. items.EnumerateArray().Select(i => i.GetProperty(property).GetString()!)];

    // A role holding only `sections`, as a super admin builds one in the role editor.
    private async Task<string> SectionRole(string name, params string[] sections)
    {
        await Sql(db => db.Database.ExecuteSqlAsync($"INSERT INTO identity.roles (name, description, is_admin) VALUES ({name}, {name}, true)"));
        foreach (var permission in sections.Select(s => $"verification:review:{s}").Append("verification:review"))
        {
            await Sql(db => db.Database.ExecuteSqlAsync($"INSERT INTO identity.role_permissions (role, permission) VALUES ({name}, {permission})"));
        }
        return name;
    }

    private async Task<Guid> Named(string name, string phone)
    {
        var p = await Enrolled();
        Merchants.Profiles[p.Id] = Merchants.Profiles[p.Id] with { FullName = name, Phone = phone };
        return p.Id;
    }

    [Fact]
    public async Task A_section_reviewer_sees_and_decides_only_their_section()
    {
        var id = await Named("Selina Akter", "+8801911000001");
        var nid = Api.Token(await SectionRole("nid_checker", "nid"));
        var sections = await Api.Call(HttpMethod.Get, $"{Root}/sections", nid);
        var only = Assert.Single(sections.Body.GetProperty("items").EnumerateArray());
        Assert.Equal(("nid", true), (only.GetProperty("itemType").GetString(), only.GetProperty("pending").GetInt32() >= 1));
        var found = await Api.Call(HttpMethod.Get, $"{Root}?q=selina", nid);
        var row = Assert.Single(found.Body.GetProperty("items").EnumerateArray());
        Assert.Equal((id, "+8801911000001", 1), (row.GetProperty("providerId").GetGuid(), row.GetProperty("phone").GetString(), row.GetProperty("pendingItems").GetArrayLength()));
        Assert.Equal("OUT_OF_SECTION", Code(await Api.Call(HttpMethod.Get, $"{Root}?itemType=selfie", nid)));
        var review = await Api.Call(HttpMethod.Get, $"{Root}/{id}", nid);
        Assert.Equal(["nid"], Types(review.Body.GetProperty("items"), "type"));
        Assert.Equal("1712345678", review.Body.GetProperty("profile").GetProperty("nidNumber").GetString());
        Assert.Equal("OUT_OF_SECTION", Code(await Api.Call(HttpMethod.Post, $"{Root}/{id}/items/selfie/approve", nid)));
        Assert.Equal(HttpStatusCode.OK, (await Api.Call(HttpMethod.Post, $"{Root}/{id}/items/nid/approve", nid)).Status);
        var address = Api.Token(await SectionRole("address_checker", "address"));
        var hidden = await Api.Call(HttpMethod.Get, $"{Root}/{id}", address);
        Assert.False(hidden.Body.GetProperty("profile").TryGetProperty("nidNumber", out _));
        Assert.Empty((await Api.Call(HttpMethod.Get, $"{Root}?q=nobody-by-this-name", address)).Body.GetProperty("items").EnumerateArray());
        Assert.Empty((await Api.Call(HttpMethod.Get, $"{Root}/sections", Api.Token(await SectionRole("no_sections")))).Body.GetProperty("items").EnumerateArray());
    }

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
