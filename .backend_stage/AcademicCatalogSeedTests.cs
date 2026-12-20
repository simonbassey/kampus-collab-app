using Core_Service.Core.Services;
using Core_Service.Infrastructure.Data.Core;
using Core_Service.Infrastructure.Data.Repositories;
using Infrastructure.Persistence;
using Infrastructure.Repositories;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;

namespace Core_Service.Tests.Infrastructure.Data;

public sealed class AcademicCatalogSeedTests : IAsyncLifetime
{
    private readonly SqliteConnection _connection = new("Data Source=:memory:");
    private AppDbContext _context = null!;

    public async Task InitializeAsync()
    {
        await _connection.OpenAsync();
        var options = new DbContextOptionsBuilder<AppDbContext>()
            .UseSqlite(_connection)
            .UseSnakeCaseNamingConvention()
            .Options;
        _context = new AppDbContext(options);
        await _context.Database.EnsureCreatedAsync();
    }

    public async Task DisposeAsync()
    {
        await _context.DisposeAsync();
        await _connection.DisposeAsync();
    }

    [Fact]
    public async Task SeedAsync_PersistsCatalogIdempotentlyAndSupportsScopedRetrieval()
    {
        await InitialAcademicCatalogSeeder.SeedAsync(_context);
        await InitialAcademicCatalogSeeder.SeedAsync(_context);

        var institutionService = new InstitutionService(new InstitutionRepository(_context));
        var facultyService = new FacultyService(
            new FacultyRepository(_context),
            new InstitutionRepository(_context));
        var programService = new ProgramService(
            new ProgramRepository(_context),
            new FacultyRepository(_context));

        var institutions = await institutionService.GetAllAsync();
        Assert.Equal(8, institutions.Count);

        var calabar = Assert.Single(institutions.Where(i => i.Name.Contains("UNICAL")));
        var calabarFaculties = await facultyService.GetAllAsync(calabar.Id);
        var science = Assert.Single(calabarFaculties.Where(f => f.Name == "Faculty of Science"));
        Assert.All(calabarFaculties, faculty => Assert.Equal(calabar.Id, faculty.InstitutionId));

        var scienceDepartments = await programService.GetProgramsByInstitutionAndFaculty(
            calabar.Id,
            science.Id);
        Assert.Contains(scienceDepartments, p => p.Name == "Computer Science");
        Assert.DoesNotContain(scienceDepartments, p => p.Name == "Civil Engineering");

        var unilag = Assert.Single(institutions.Where(i => i.Name.Contains("UNILAG")));
        var unilagFaculties = await facultyService.GetAllAsync(unilag.Id);
        Assert.DoesNotContain(unilagFaculties, f => f.Name == "Faculty of Agriculture");

        Assert.Equal(
            await _context.Programs.CountAsync(),
            await _context.Programs.Select(p => new { p.FacultyId, p.Name }).Distinct().CountAsync());
    }
}
