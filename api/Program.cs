using Npgsql;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddCors();
var app = builder.Build();

// Allow the S3 page (another domain) to call this API
app.UseCors(p => p.AllowAnyOrigin().AllowAnyMethod().AllowAnyHeader());

// Connection string comes from an environment variable (set by deploy.sh)
var connString = builder.Configuration["DB_CONNECTION"]
    ?? throw new InvalidOperationException("DB_CONNECTION is not set");

// On startup: create the table and insert one row (only if empty)
await using (var conn = new NpgsqlConnection(connString))
{
    await conn.OpenAsync();
    await using var cmd = new NpgsqlCommand("""
        CREATE TABLE IF NOT EXISTS greetings (id SERIAL PRIMARY KEY, message TEXT NOT NULL);
        INSERT INTO greetings (message)
        SELECT 'Hello from the Full-Stack database'
        WHERE NOT EXISTS (SELECT 1 FROM greetings);
        """, conn);
    await cmd.ExecuteNonQueryAsync();
}

// Used by deploy.sh to check the app is alive
app.MapGet("/health", () => Results.Ok("ok"));

// Reads one row from PostgreSQL and returns it as JSON
app.MapGet("/hello", async () =>
{
    await using var conn = new NpgsqlConnection(connString);
    await conn.OpenAsync();
    await using var cmd = new NpgsqlCommand("SELECT message FROM greetings LIMIT 1", conn);
    var message = (string?)await cmd.ExecuteScalarAsync();
    return Results.Ok(new { message });
});

app.Run();
