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
    public async Task Each_section_names_the_admins_whose_roles_open_just_it()
    {
        var nid = await SectionRole("nid_reviewer", "nid");
        await Admin("Rumana Haque", "rumana@pao.test", nid, active: true);
        await Admin("", "blank@pao.test", nid, active: true);
        await Admin("Gone Admin", "gone@pao.test", nid, active: false);
        await Admin("Every Section", "all@pao.test", await SectionRole("all_reviewer", "all"), active: true);
        var sections = (await Api.Call(HttpMethod.Get, $"{Root}/sections", Verifier)).Body.GetProperty("items").EnumerateArray().ToList();
        string[] Names(string type) =>
            [.. sections.Single(s => s.GetProperty("itemType").GetString() == type).GetProperty("reviewers").EnumerateArray().Select(r => r.GetProperty("name").GetString()!)];
        Assert.Equal(["blank@pao.test", "Rumana Haque"], Names("nid"));
        Assert.Empty(Names("selfie"));
    }

    private async Task Admin(string name, string email, string role, bool active)
    {
        var id = Guid.NewGuid();
        await Sql(db => db.Database.ExecuteSqlAsync($"INSERT INTO identity.accounts (id, email, name) VALUES ({id}, {email}, {name})"));
        await Sql(db => db.Database.ExecuteSqlAsync($"INSERT INTO identity.account_roles (account_id, role) VALUES ({id}, {role})"));
        await Sql(db => db.Database.ExecuteSqlAsync($"INSERT INTO identity.admin_credentials (account_id, password_hash, active) VALUES ({id}, 'x', {active})"));
    }
}
