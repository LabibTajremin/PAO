namespace PAO.Infrastructure.Storage;

/// <summary>A bucket could not be found or created at start, so the process must not serve.</summary>
public sealed class StorageSetupException(string message, Exception inner) : Exception(message, inner);
