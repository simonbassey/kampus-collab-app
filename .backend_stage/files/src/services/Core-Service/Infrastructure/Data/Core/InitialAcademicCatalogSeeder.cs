using Core_Service.Core.Domain.Entities;
using Core_Service.Core.Domain.Models.Common;
using Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Core_Service.Infrastructure.Data.Core;

/// <summary>
/// Adds the initial, intentionally partial academic catalog without duplicating
/// records already present in the database. Additional institutions and programs
/// can be appended to <see cref="Catalog"/> or created through the existing APIs.
/// </summary>
public static class InitialAcademicCatalogSeeder
{
    private static readonly InstitutionSeed[] Catalog =
    [
        new("University of Calabar (UNICAL)", "unical.edu.ng",
        [
            new("Faculty of Science", ["Computer Science", "Mathematics", "Physics", "Chemistry", "Microbiology", "Biochemistry"]),
            new("Faculty of Engineering", ["Civil Engineering", "Electrical/Electronic Engineering", "Mechanical Engineering"]),
            new("Faculty of Social Sciences", ["Economics", "Political Science", "Sociology"]),
            new("Faculty of Arts", ["English and Literary Studies"]),
            new("Faculty of Education", ["English Education", "Mathematics Education"]),
            new("Faculty of Management Sciences", ["Accounting", "Business Administration"]),
            new("Faculty of Law", ["Law"]),
            new("Faculty of Agriculture", ["Agricultural Economics", "Crop Science"]),
            new("Faculty of Basic Medical Sciences", ["Anatomy", "Physiology"]),
        ]),
        new("University of Cross River State (UNICROSS)", "unicross.edu.ng",
        [
            new("Faculty of Science", ["Computer Science", "Mathematics", "Chemistry", "Microbiology"]),
            new("Faculty of Engineering", ["Civil Engineering", "Electrical/Electronic Engineering"]),
            new("Faculty of Social Sciences", ["Economics", "Sociology"]),
            new("Faculty of Arts", ["English and Literary Studies"]),
            new("Faculty of Education", ["English Education", "Mathematics Education"]),
            new("Faculty of Management Sciences", ["Accounting", "Business Administration"]),
            new("Faculty of Agriculture", ["Agricultural Economics", "Crop Science"]),
        ]),
        new("University of Uyo (UNIUYO)", "uniuyo.edu.ng",
        [
            new("Faculty of Science", ["Computer Science", "Mathematics", "Physics", "Chemistry", "Biochemistry"]),
            new("Faculty of Engineering", ["Civil Engineering", "Electrical/Electronic Engineering", "Mechanical Engineering"]),
            new("Faculty of Social Sciences", ["Economics", "Political Science", "Sociology"]),
            new("Faculty of Arts", ["English and Literary Studies"]),
            new("Faculty of Education", ["English Education", "Mathematics Education"]),
            new("Faculty of Management Sciences", ["Accounting", "Business Administration"]),
            new("Faculty of Law", ["Law"]),
            new("Faculty of Basic Medical Sciences", ["Anatomy", "Biochemistry"]),
        ]),
        new("University of Lagos (UNILAG)", "unilag.edu.ng",
        [
            new("Faculty of Science", ["Computer Science", "Mathematics", "Physics", "Chemistry", "Microbiology", "Biochemistry"]),
            new("Faculty of Engineering", ["Civil Engineering", "Electrical/Electronic Engineering", "Mechanical Engineering"]),
            new("Faculty of Social Sciences", ["Economics", "Political Science", "Sociology"]),
            new("Faculty of Arts", ["English and Literary Studies"]),
            new("Faculty of Education", ["English Education", "Mathematics Education"]),
            new("Faculty of Management Sciences", ["Accounting", "Business Administration"]),
            new("Faculty of Law", ["Law"]),
            new("Faculty of Basic Medical Sciences", ["Anatomy", "Physiology"]),
        ]),
        new("University of Port Harcourt (UNIPORT)", "uniport.edu.ng",
        [
            new("Faculty of Science", ["Computer Science", "Mathematics", "Physics", "Chemistry", "Microbiology", "Biochemistry"]),
            new("Faculty of Engineering", ["Civil Engineering", "Electrical/Electronic Engineering", "Mechanical Engineering"]),
            new("Faculty of Social Sciences", ["Economics", "Political Science", "Sociology"]),
            new("Faculty of Arts", ["English and Literary Studies"]),
            new("Faculty of Education", ["English Education", "Mathematics Education"]),
            new("Faculty of Management Sciences", ["Accounting", "Business Administration"]),
            new("Faculty of Law", ["Law"]),
            new("Faculty of Agriculture", ["Agricultural Economics", "Crop Science"]),
            new("Faculty of Basic Medical Sciences", ["Anatomy", "Physiology"]),
        ]),
        new("University of Ibadan (UI)", "ui.edu.ng",
        [
            new("Faculty of Science", ["Computer Science", "Mathematics", "Physics", "Chemistry", "Microbiology", "Biochemistry"]),
            new("Faculty of Engineering", ["Civil Engineering", "Electrical/Electronic Engineering", "Mechanical Engineering"]),
            new("Faculty of Social Sciences", ["Economics", "Political Science", "Sociology"]),
            new("Faculty of Arts", ["English and Literary Studies"]),
            new("Faculty of Education", ["English Education", "Mathematics Education"]),
            new("Faculty of Management Sciences", ["Accounting", "Business Administration"]),
            new("Faculty of Law", ["Law"]),
            new("Faculty of Agriculture", ["Agricultural Economics", "Crop Science"]),
            new("Faculty of Basic Medical Sciences", ["Anatomy", "Physiology"]),
        ]),
        new("Federal University of Technology, Akure (FUTA)", "futa.edu.ng",
        [
            new("Faculty of Science", ["Computer Science", "Mathematics", "Physics", "Chemistry"]),
            new("Faculty of Engineering", ["Civil Engineering", "Electrical/Electronic Engineering", "Mechanical Engineering"]),
            new("Faculty of Agriculture", ["Agricultural Economics", "Crop Science"]),
            new("Faculty of Management Sciences", ["Accounting", "Business Administration"]),
        ]),
        new("Federal University of Technology, Owerri (FUTO)", "futo.edu.ng",
        [
            new("Faculty of Science", ["Computer Science", "Mathematics", "Chemistry", "Microbiology"]),
            new("Faculty of Engineering", ["Civil Engineering", "Electrical/Electronic Engineering", "Mechanical Engineering"]),
            new("Faculty of Agriculture", ["Agricultural Economics", "Crop Science"]),
            new("Faculty of Management Sciences", ["Accounting", "Business Administration"]),
        ]),
    ];

    public static async Task SeedAsync(AppDbContext context)
    {
        ArgumentNullException.ThrowIfNull(context);

        var institutions = await context.Institutions.ToListAsync();
        foreach (var item in Catalog)
        {
            if (institutions.Any(i => SameName(i.Name, item.Name)))
                continue;

            var institution = new Institution
            {
                Name = item.Name,
                Domain = item.Domain,
                Type = CollegeType.University,
                VerificationStatus = VerificationStatus.NotSubmitted,
                Status = InstitutionAccountStatus.Active,
            };
            context.Institutions.Add(institution);
            institutions.Add(institution);
        }

        await context.SaveChangesAsync();

        var faculties = await context.Faculties.ToListAsync();
        foreach (var item in Catalog)
        {
            var institution = institutions.First(i => SameName(i.Name, item.Name));
            foreach (var facultySeed in item.Faculties)
            {
                if (faculties.Any(f => f.InstitutionId == institution.Id && SameName(f.Name, facultySeed.Name)))
                    continue;

                var faculty = new Faculty
                {
                    Name = facultySeed.Name,
                    InstitutionId = institution.Id,
                };
                context.Faculties.Add(faculty);
                faculties.Add(faculty);
            }
        }

        await context.SaveChangesAsync();

        var programs = await context.Programs.ToListAsync();
        foreach (var item in Catalog)
        {
            var institution = institutions.First(i => SameName(i.Name, item.Name));
            foreach (var facultySeed in item.Faculties)
            {
                var faculty = faculties.First(f =>
                    f.InstitutionId == institution.Id && SameName(f.Name, facultySeed.Name));

                foreach (var departmentName in facultySeed.Departments)
                {
                    if (programs.Any(p => p.FacultyId == faculty.Id && SameName(p.Name, departmentName)))
                        continue;

                    var program = new AcademicProgram
                    {
                        Name = departmentName,
                        FacultyId = faculty.Id,
                        IsActive = true,
                    };
                    context.Programs.Add(program);
                    programs.Add(program);
                }
            }
        }

        await context.SaveChangesAsync();
    }

    private static bool SameName(string left, string right) =>
        string.Equals(left.Trim(), right.Trim(), StringComparison.OrdinalIgnoreCase);

    private sealed record InstitutionSeed(string Name, string Domain, FacultySeed[] Faculties);
    private sealed record FacultySeed(string Name, string[] Departments);
}
