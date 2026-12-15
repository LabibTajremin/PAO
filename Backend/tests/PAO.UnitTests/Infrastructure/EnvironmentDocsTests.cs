using PAO.Infrastructure.Configuration;
using PAO.Infrastructure.Hosting;

namespace PAO.UnitTests.Infrastructure;

/// <summary>
/// A deploy only sets what the guide and the example file name; a variable the code reads but
/// neither lists is one an operator cannot know to set.
/// </summary>
public sealed class EnvironmentDocsTests
{
    private static readonly string Root = Path.GetDirectoryName(PaoPaths.Resolve(AppContext.BaseDirectory, null).Home)!;

    public static TheoryData<string> Variables() => new(EnvironmentVariables.Keys.Keys);

    [Theory]
    [MemberData(nameof(Variables))]
    public void Every_variable_is_in_the_deployment_guide(string variable) =>
        Assert.Contains($"`{variable}`", File.ReadAllText(Path.Combine(Root, "docs", "guides", "deployment.md")), StringComparison.Ordinal);

    [Theory]
    [MemberData(nameof(Variables))]
    public void Every_variable_is_in_the_example_env_file(string variable) =>
        Assert.Contains(File.ReadLines(Path.Combine(Root, ".env.example")), line => line.TrimStart('#', ' ').StartsWith($"{variable}=", StringComparison.Ordinal));
}
