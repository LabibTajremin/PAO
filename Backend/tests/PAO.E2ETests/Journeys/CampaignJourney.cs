using PAO.E2ETests.Support;
using static PAO.E2ETests.Support.Actors;
using static PAO.E2ETests.Support.Client;
using static PAO.E2ETests.Support.Json;

namespace PAO.E2ETests.Journeys;

public sealed class CampaignJourney : Journey
{
    private static object Offer(string customerId, bool draft) => new
    {
        kind = "offer",
        title = "{first_name}, 20% off",
        body = "Book a clean this week.",
        discountPercent = 20,
        audience = "one",
        customerId,
        draft,
    };

    // The worker sends due campaigns once a minute, so the inbox is asked every few
    // seconds rather than at Eventually's pace, which the customer rate limit refuses.
    private static async Task<bool> InInbox(Session c, string title)
    {
        await Task.Delay(TimeSpan.FromSeconds(3));
        return List((await Get("/v1/customer/inbox", c)).Expect(200)["items"]).Any(m => Str(m["title"]) == title);
    }

    [Fact]
    public async Task Campaign_a_draft_is_previewed_sent_to_the_inbox_and_then_locked()
    {
        var c = await NewCustomer(PhoneFor("017", 91));
        var admin = await Admins.Admin("super@pao.bd");

        var preview = (await Send("POST", "/v1/admin/campaigns/preview", Offer(c.Id!, draft: true), admin)).Expect(200);
        Has(preview, ("matches", 1));
        Has(Obj(preview["sample"]), ("name", "Nusrat Jahan"), ("title", "Nusrat, 20% off"));

        var draft = (await Send("POST", "/v1/admin/campaigns", Offer(c.Id!, draft: true), admin)).Expect(201);
        var id = Str(draft["id"]);
        Has(draft, ("status", "draft"));
        Has(Obj(draft["input"]), ("draft", true));
        var gone = (await Send("POST", "/v1/admin/campaigns", Offer(c.Id!, draft: true), admin)).Expect(201);
        Assert.Equal(204, (await Send("DELETE", $"/v1/admin/campaigns/{Str(gone["id"])}", null, admin)).Status);

        Has((await Send("PUT", $"/v1/admin/campaigns/{id}", Offer(c.Id!, draft: false), admin)).Expect(200), ("status", "scheduled"));
        await Eventually(Seconds(150), "campaign in the customer's inbox", () => InInbox(c, "Nusrat, 20% off"));

        Assert.Equal("CAMPAIGN_SENT", (await Send("DELETE", $"/v1/admin/campaigns/{id}", null, admin)).Code());
        Assert.Equal("CAMPAIGN_SENT", (await Send("PUT", $"/v1/admin/campaigns/{id}", Offer(c.Id!, draft: true), admin)).Code());
    }
}
