using Core.Interfaces.Repositories;
using Core_Service.Core.Domain.Entities;
using Core_Service.Core.Domain.Models.Institution;
using Core_Service.Core.Interfaces.Repositories;
using Core_Service.Core.Interfaces.Repositories.Blogging;
using Core_Service.Core.Interfaces.Services;
using Core_Service.Core.Services;
using Moq;

namespace Core_Service.Tests.Core.Services;

public class AcademicProfileSaveTests
{
    [Fact]
    public async Task UpdateProfileSectionAcademic_CreatesProfileForValidInstitutionFacultyAndDepartment()
    {
        var profiles = new Mock<IStudentProfileRepository>();
        var institutions = new Mock<IInstitutionRepository>();
        var programs = new Mock<IProgramRepository>();
        var faculties = new Mock<IFacultyRepository>();
        var account = new Mock<IAccountService>();
        var calculator = new Mock<IStudentProfileCompletionCalculator>();
        var following = new Mock<IFollowingService>();
        var posts = new Mock<IPostRepository>();
        var sut = new StudentProfileService(
            profiles.Object,
            calculator.Object,
            faculties.Object,
            following.Object,
            account.Object,
            posts.Object,
            institutions.Object,
            programs.Object);

        var userId = Guid.NewGuid();
        var institution = new Institution { Id = 10, Name = "University" };
        var faculty = new Faculty { Id = 20, Name = "Faculty of Science", InstitutionId = institution.Id };
        var department = new AcademicProgram { Id = 30, Name = "Computer Science", FacultyId = faculty.Id };
        var request = new AcademicProfileUpdateRequest
        {
            InstitutionId = institution.Id,
            DepartmentOrProgramId = department.Id,
            YearOfStudy = 2,
        };

        institutions.Setup(r => r.Find(It.IsAny<System.Linq.Expressions.Expression<Func<Institution, bool>>>()))
            .ReturnsAsync(institution);
        programs.Setup(r => r.Find(It.IsAny<System.Linq.Expressions.Expression<Func<AcademicProgram, bool>>>()))
            .ReturnsAsync(department);
        account.Setup(a => a.GetUserAsync(userId))
            .ReturnsAsync(new ApplicationUser { Id = userId, Email = "student@example.edu" });
        profiles.Setup(r => r.GetByUserIdAsync(userId)).ReturnsAsync((StudentProfile?)null);
        faculties.Setup(r => r.FindByInstitutionAndProgram(institution.Id, department.Id))
            .ReturnsAsync(faculty);
        profiles.Setup(r => r.AddAsync(It.IsAny<StudentProfile>()))
            .ReturnsAsync((StudentProfile profile) => profile);

        var result = await sut.UpdateProfileSectionAcademic(request, userId);

        Assert.Equal(institution.Id, result.InstitutionId);
        Assert.Equal(faculty.Id, result.FacultyId);
        Assert.Equal(department.Id, result.DepartmentOrProgramId);
        profiles.Verify(r => r.AddAsync(It.Is<StudentProfile>(p =>
            p.UserId == userId &&
            p.InstitutionId == institution.Id &&
            p.FacultyId == faculty.Id &&
            p.DepartmentOrProgrammeId == department.Id)), Times.Once);
    }
}
