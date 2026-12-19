using Core_Service.Core.Domain.Models.Common.Exceptions;
using Core_Service.Core.Domain.Models.Common;
using Core_Service.Core.Domain.Common.Exceptions;
using Core_Service.Core.Domain.Entities;
using Core_Service.Core.Domain.Models.Institution;
using Core_Service.Core.Interfaces.Repositories;
using Core_Service.Core.Interfaces.Repositories.Blogging;
using Core_Service.Core.Interfaces.Services;
using Core.Interfaces.Repositories;
using System.Text;

namespace Core_Service.Core.Services
{
    public class StudentProfileService : IStudentProfileService
    {
        private readonly IStudentProfileRepository _studentProfileRepository;
        private readonly IStudentProfileCompletionCalculator _completionCalculator;
        private readonly IAccountService _accountService;
        private readonly IFacultyRepository _facultyRepository;
        private readonly IFollowingService _followingService;
        private readonly IPostRepository _postRepository;
        private readonly IInstitutionRepository _institutionRepository;
        private readonly IProgramRepository _departmentOrProgramRepository;

        public StudentProfileService(
            IStudentProfileRepository studentProfileRepository,
            IStudentProfileCompletionCalculator completionCalculator,
            IFacultyRepository facultyRepository,
            IFollowingService followingService,
            IAccountService accountService,
            IPostRepository postRepository,
            IInstitutionRepository institutionRepository,
            IProgramRepository departmentOrProgramRepository
            )
        {
            _studentProfileRepository = studentProfileRepository ?? throw new ArgumentNullException(nameof(studentProfileRepository));
            _completionCalculator = completionCalculator ?? throw new ArgumentNullException(nameof(completionCalculator));
            _facultyRepository = facultyRepository ?? throw new ArgumentNullException(nameof(facultyRepository));
            _followingService = followingService ?? throw new ArgumentNullException(nameof(followingService));
            _accountService = accountService ?? throw new ArgumentNullException(nameof(accountService));
            _postRepository = postRepository ?? throw new ArgumentNullException(nameof(postRepository));
            _institutionRepository = institutionRepository;
            _departmentOrProgramRepository = departmentOrProgramRepository;
        }

        public async Task<StudentProfileResponseDto> CreateAsync(CreateStudentProfileDto dto, Guid userId)
        {
            if (dto == null) throw new ArgumentNullException(nameof(dto));

            var existing = await _studentProfileRepository.GetByUserIdAsync(userId);

            if (existing != null)
            {

                UpdateEntityFromDto(existing, new UpdateStudentProfileDto
                {
                    ProfilePhotoUrl = dto.ProfilePhotoUrl,
                    ShortBio = dto.ShortBio,
                    AcademicEmail = string.Empty,
                    Skills = dto.Skills,
                    ExtraCurricularActivities = dto.ExtraCurricularActivities,
                    Hobbies = dto.Hobbies,
                    AreasOfInterest = dto.AreasOfInterest
                });

                existing.LastUpdatedAt = DateTime.UtcNow;

                await _studentProfileRepository.UpdateAsync(existing, existing.Id);

                return MapToResponseDto(existing);
            }

            var entity = MapToEntity(dto);
            entity.UserId = userId;
            entity.CreatedAt = DateTime.UtcNow;
            entity.LastUpdatedAt = DateTime.UtcNow;

            await _studentProfileRepository.AddAsync(entity);

            return MapToResponseDto(entity);
        }

        public async Task<StudentProfileResponseDto?> GetByIdAsync(long id)
        {
            var entity = await _studentProfileRepository.GetByIdAsync(id);
            if (entity == null) return null;
            return MapToResponseDto(entity);
        }

        public async Task<UserProfileDto> GetByUserIdAsync(Guid userId)
        {

            var user = await _accountService.GetUserAsync(userId)
                       ?? throw new NotFoundException(nameof(ApplicationUser), userId.ToString());

            var studentProfile = await _studentProfileRepository.GetByUserIdAsync(userId);

            var academic = studentProfile == null
                ? null
                : new AcademicProfileDto
                {
                    InstitutionId = studentProfile.InstitutionId,
                    InstitutionName = studentProfile.Institution?.Name ?? string.Empty,
                    DepartmentOrProgramId = studentProfile.DepartmentOrProgrammeId,
                    DepartmentOrProgramName = studentProfile.DepartmentOrProgrammme?.Name ?? string.Empty,
                    FacultyId = studentProfile.FacultyId,
                    FacultyName = studentProfile.Faculty?.Name ?? string.Empty,
                    YearOfStudy = studentProfile.YearOfStudy
                };

            var postCount = await _postRepository.CountAsync(p => p.CreatorId == userId);
            long posts = Convert.ToInt64(postCount);

            var followerCount = await _followingService.GetFollowersCountAsync(userId);
            var followingCount = await _followingService.GetFollowingCountAsync(userId);

            return new UserProfileDto
            {
                StudentProfileId = studentProfile?.Id,
                UserId = user.Id,
                FullName = $"{user.FirstName} {user.LastName}".Trim(),
                Username = user.UserName,
                Email = studentProfile?.Email ?? user.Email ?? string.Empty,
                ProfilePhotoUrl = studentProfile?.ProfilePhotoUrl,
                ShortBio = studentProfile?.ShortBio ?? string.Empty,
                Skills = MapNames(studentProfile?.Tags, StudentProfileTagType.Skill),
                ExtraCurricularActivities = MapNames(studentProfile?.Tags, StudentProfileTagType.Activity),
                Hobbies = MapNames(studentProfile?.Tags, StudentProfileTagType.Hobby),
                AreasOfInterest = MapNames(studentProfile?.Tags, StudentProfileTagType.Interest),
                AcademicProfile = academic,
                PostCount = posts,
                FollowerCount = followerCount,
                FollowingCount = followingCount
            };
        }

        public async Task<List<StudentProfileResponseDto>> GetAllAsync()
        {
            var entities = await _studentProfileRepository.ListAllAsync();
            return entities.Select(MapToResponseDto).ToList();
        }

        public async Task<StudentProfileResponseDto?> UpdateAsync(long id, UpdateStudentProfileDto dto)
        {
            var entity = await _studentProfileRepository.GetByIdAsync(id);
            if (entity == null) return null;

            UpdateEntityFromDto(entity, dto);
            entity.LastUpdatedAt = DateTime.UtcNow;

            await _studentProfileRepository.UpdateAsync(entity, entity.Id);
            return MapToResponseDto(entity);
        }

        public async Task<StudentProfileResponseDto?> UpdateByUserIdAsync(Guid userId, UpdateStudentProfileDto dto)
        {
            var profile = await _studentProfileRepository.GetByUserIdAsync(userId);
            if (profile == null)
                return MapToResponseDto(await _createProfileFromBioInfoAsync(userId, dto));

            UpdateEntityFromDto(profile, dto);
            await _studentProfileRepository.UpdateAsync(profile, profile.Id);
            return MapToResponseDto(profile);
        }

        private async Task<StudentProfile> _createProfileFromBioInfoAsync(Guid userId, UpdateStudentProfileDto dto)
        {
            var profile = new StudentProfile
            {
                UserId = userId,
                ProfilePhotoUrl = dto.ProfilePhotoUrl,
                Email = dto.AcademicEmail,
                ShortBio = dto.ShortBio,
                Tags = BuildProfileTags(dto.Skills, dto.Hobbies, dto.ExtraCurricularActivities, dto.AreasOfInterest),
                CreatedAt = DateTime.UtcNow,
                LastUpdatedAt = DateTime.UtcNow
            };
            await _studentProfileRepository.AddAsync(profile);
            return profile;
        }

        public async Task<StudentProfileResponseDto> UpdateProfileSectionAcademic(AcademicProfileUpdateRequest request, Guid userId)
        {
            if (request == null) throw new ArgumentNullException(nameof(request));

            Institution? institution = await _institutionRepository.Find(i => i.Id == request.InstitutionId);
            AcademicProgram? program = await _departmentOrProgramRepository.Find(p => p.Id == request.DepartmentOrProgramId);
            ApplicationUser? user = await _accountService.GetUserAsync(userId);
            ValidateAcademicReferences(request, institution, program);

            var profile = await _studentProfileRepository.GetByUserIdAsync(userId);
            Faculty? programFaculty = await _facultyRepository.FindByInstitutionAndProgram(institution!.Id, program!.Id);
            if (programFaculty is null)
                throw new ArgumentException($"Department/Program with ID {request.DepartmentOrProgramId} is not linked to institution {request.InstitutionId}.");

            if (profile == null)
            {
                // Keep the create path isolated so the main method stays as orchestration only.
                profile = BuildAcademicProfile(request, userId, user, institution, program, programFaculty);
                await _studentProfileRepository.AddAsync(profile);
            }
            else
            {
                // Verified profiles have locked academic fields; the guard is kept separate for readability and reuse.
                ValidateVerifiedAcademicFields(profile, request, programFaculty);
                UpdateAcademicFields(profile, request, institution, program, programFaculty);
                await _studentProfileRepository.UpdateAsync(profile, profile.Id);
            }

            return MapToResponseDto(profile);
        }

        public async Task<bool> DeleteAsync(long id)
        {
            var entity = await _studentProfileRepository.GetByIdAsync(id);
            if (entity == null) return false;

            await _studentProfileRepository.DeleteAsync(entity.Id);
            return true;
        }

        public async Task<int> CalculateProfileCompletionAsync(long studentProfileId)
        {
            var entity = await _studentProfileRepository.GetByIdAsync(studentProfileId);
            if (entity == null) throw new NotFoundException(nameof(StudentProfile), studentProfileId.ToString());

            return _completionCalculator.CalculateCompletion(entity);
        }

        #region Mapping Helpers

        private static StudentProfile MapToEntity(CreateStudentProfileDto dto)
        {
            return new StudentProfile
            {
                UserId = dto.UserId,
                InstitutionId = dto.InstitutionId,
                ProfilePhotoUrl = dto.ProfilePhotoUrl,
                ShortBio = dto.ShortBio,
                Tags = BuildProfileTags(dto.Skills, dto.Hobbies, dto.ExtraCurricularActivities, dto.AreasOfInterest),
                DepartmentOrProgrammeId = dto.DepartmentOrProgramId,
                FacultyId = dto.FacultyId,
                YearOfStudy = dto.YearOfStudy,
                CreatedAt = DateTime.UtcNow,
                LastUpdatedAt = DateTime.UtcNow
            };
        }

        private static void UpdateEntityFromDto(StudentProfile entity, UpdateStudentProfileDto dto)
        {
            if (dto == null) return;

            // Identity evidence handled via verification submission; not writable in profile update for v1

            if (dto.ProfilePhotoUrl != null)
                entity.ProfilePhotoUrl = dto.ProfilePhotoUrl;

            if (dto.ShortBio != null)
                entity.ShortBio = dto.ShortBio;

            if (dto.Skills != null || dto.ExtraCurricularActivities != null || dto.Hobbies != null || dto.AreasOfInterest != null)
                entity.Tags = BuildMergedProfileTags(entity.Tags, dto.Skills, dto.Hobbies, dto.ExtraCurricularActivities, dto.AreasOfInterest);

            if (!string.IsNullOrEmpty(dto.AcademicEmail))
                entity.Email = dto.AcademicEmail;

            entity.LastUpdatedAt = DateTime.UtcNow;
            // Note: Username is not part of StudentProfile entity; it's managed separately in the Account service.
        }

        private static StudentProfileResponseDto MapToResponseDto(StudentProfile entity)
        {
            return new StudentProfileResponseDto
            {
                Id = entity.Id,
                UserId = entity.UserId,
                InstitutionId = entity.InstitutionId,
                // Identity evidence removed from profile response in v1
                ProfilePhotoUrl = entity.ProfilePhotoUrl,
                ShortBio = entity.ShortBio ?? string.Empty,
                Skills = MapNames(entity.Tags, StudentProfileTagType.Skill),
                ExtraCurricularActivities = MapNames(entity.Tags, StudentProfileTagType.Activity),
                Hobbies = MapNames(entity.Tags, StudentProfileTagType.Hobby),
                AreasOfInterest = MapNames(entity.Tags, StudentProfileTagType.Interest),
                DepartmentOrProgramId = entity.DepartmentOrProgrammeId,
                FacultyId = entity.FacultyId,
                YearOfStudy = entity.YearOfStudy,
                CompletionPercentage = entity.CompletionPercentage,
                CreatedAt = entity.CreatedAt,
                LastUpdatedAt = entity.LastUpdatedAt
            };
        }

        private static void ValidateAcademicReferences(
            AcademicProfileUpdateRequest request,
            Institution? institution,
            AcademicProgram? program)
        {
            StringBuilder errorMessages = new();
            if (institution == null)
                errorMessages.AppendLine($"Institution with ID {request.InstitutionId} does not exist.");
            if (program == null)
                errorMessages.AppendLine($"Department/Program with ID {request.DepartmentOrProgramId} does not exist.");

            if (errorMessages.Length > 0)
                throw new ArgumentException(errorMessages.ToString());
        }

        private static StudentProfile BuildAcademicProfile(
            AcademicProfileUpdateRequest request,
            Guid userId,
            ApplicationUser? user,
            Institution institution,
            AcademicProgram program,
            Faculty programFaculty)
        {
            var profile = request.ToEntity(userId);
            profile.CreatedAt = DateTime.UtcNow;
            profile.LastUpdatedAt = DateTime.UtcNow;
            profile.Email = user?.Email ?? string.Empty;
            profile.User = user;
            profile.InstitutionId = institution.Id;
            profile.DepartmentOrProgrammeId = program.Id;
            profile.FacultyId = programFaculty.Id;
            profile.Institution = institution;
            profile.DepartmentOrProgrammme = program;
            profile.Faculty = programFaculty;
            return profile;
        }

        private static void ValidateVerifiedAcademicFields(
            StudentProfile profile,
            AcademicProfileUpdateRequest request,
            Faculty programFaculty)
        {
            if (profile.VerificationStatus != VerificationStatus.Verified)
                return;

            var requestedFacultyId = programFaculty?.Id ?? 0;
            var institutionChanged = profile.InstitutionId != request.InstitutionId;
            var programChanged = profile.DepartmentOrProgrammeId != request.DepartmentOrProgramId;
            var facultyChanged = profile.FacultyId != requestedFacultyId;
            var yearChanged = profile.YearOfStudy != request.YearOfStudy;

            if (institutionChanged || programChanged || facultyChanged || yearChanged)
            {
                throw new StudentProfileVerificationException(
                    "Verified profiles cannot change institution-scoped academic fields. Re-verification is required.");
            }
        }

        private static void UpdateAcademicFields(
            StudentProfile profile,
            AcademicProfileUpdateRequest request,
            Institution institution,
            AcademicProgram program,
            Faculty programFaculty)
        {
            profile.InstitutionId = institution.Id;
            profile.DepartmentOrProgrammeId = program.Id;
            profile.FacultyId = programFaculty.Id;
            profile.Institution = institution;
            profile.DepartmentOrProgrammme = program;
            profile.Faculty = programFaculty;
            profile.YearOfStudy = request.YearOfStudy;
            profile.LastUpdatedAt = DateTime.UtcNow;
        }

        public async Task<List<StudentProfileResponseDto>> GetFollowersAsync(Guid userId)
        {
            var followers = await _followingService.GetFollowersAsync(userId);

            if (followers == null || !followers.Any())
                return new List<StudentProfileResponseDto>();

            var followerProfiles = new List<StudentProfileResponseDto>();

            foreach (var followerUserId in followers)
            {
                var profile = await _studentProfileRepository.GetByUserIdAsync(followerUserId);
                if (profile != null)
                {
                    followerProfiles.Add(MapToResponseDto(profile));
                }
            }

            return followerProfiles;
        }

        public async Task<List<StudentProfileResponseDto>> GetFollowingAsync(Guid userId)
        {
            var following = await _followingService.GetFollowingAsync(userId);

            if (following == null || !following.Any())
                return new List<StudentProfileResponseDto>();

            var followingProfiles = new List<StudentProfileResponseDto>();

            foreach (var followingUserId in following)
            {
                var profile = await _studentProfileRepository.GetByUserIdAsync(followingUserId);
                if (profile != null)
                {
                    followingProfiles.Add(MapToResponseDto(profile));
                }
            }

            return followingProfiles;
        }

        private static List<string> NormalizeNames(IEnumerable<string>? values)
        {
            // Trim and de-duplicate user input before persisting normalized child rows.
            return values?
                .Where(v => !string.IsNullOrWhiteSpace(v))
                .Select(v => v.Trim())
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .ToList() ?? [];
        }

        private static ICollection<StudentProfileTag> BuildProfileTags(
            IEnumerable<string>? skills,
            IEnumerable<string>? hobbies,
            IEnumerable<string>? activities,
            IEnumerable<string>? interests)
        {
            var tags = new List<StudentProfileTag>();
            tags.AddRange(BuildTagsForType(skills, StudentProfileTagType.Skill));
            tags.AddRange(BuildTagsForType(hobbies, StudentProfileTagType.Hobby));
            tags.AddRange(BuildTagsForType(activities, StudentProfileTagType.Activity));
            tags.AddRange(BuildTagsForType(interests, StudentProfileTagType.Interest));
            return tags;
        }

        private static ICollection<StudentProfileTag> BuildMergedProfileTags(
            IEnumerable<StudentProfileTag>? existingTags,
            IEnumerable<string>? skills,
            IEnumerable<string>? hobbies,
            IEnumerable<string>? activities,
            IEnumerable<string>? interests)
        {
            var preserved = existingTags?
                .Where(tag =>
                    (tag.Type != StudentProfileTagType.Skill || skills == null) &&
                    (tag.Type != StudentProfileTagType.Hobby || hobbies == null) &&
                    (tag.Type != StudentProfileTagType.Activity || activities == null) &&
                    (tag.Type != StudentProfileTagType.Interest || interests == null))
                .Select(tag => new StudentProfileTag
                {
                    Name = tag.Name,
                    CanonicalName = tag.CanonicalName,
                    Type = tag.Type
                })
                .ToList() ?? [];

            preserved.AddRange(BuildProfileTags(
                skills ?? [],
                hobbies ?? [],
                activities ?? [],
                interests ?? []));

            return preserved;
        }

        private static IEnumerable<StudentProfileTag> BuildTagsForType(IEnumerable<string>? values, StudentProfileTagType type)
        {
            return NormalizeNames(values)
                .Select(v => new StudentProfileTag
                {
                    Name = v,
                    CanonicalName = v.ToUpperInvariant(),
                    Type = type
                });
        }

        private static List<string> MapNames(IEnumerable<StudentProfileTag>? tags, StudentProfileTagType type) =>
            tags?
                .Where(tag => tag.Type == type)
                .Select(tag => tag.Name)
                .OrderBy(v => v, StringComparer.OrdinalIgnoreCase)
                .ToList() ?? [];



        #endregion
    }
}
