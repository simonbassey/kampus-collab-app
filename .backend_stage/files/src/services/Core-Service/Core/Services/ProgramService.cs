using Core_Service.Core.Domain.Entities;
using Core.Interfaces.Repositories;
using Core.Interfaces.Services;
using Core_Service.Core.Interfaces.Repositories;
using Core_Service.Core.Domain.Common.Exceptions;
using Core_Service.Core.Domain.Models;

namespace Core_Service.Core.Services
{
    public class ProgramService : IProgramService
    {
        private readonly IProgramRepository _programRepository;
        private readonly IFacultyRepository _facultyRepository;

        public ProgramService(IProgramRepository programRepository, IFacultyRepository facultyRepository)
        {
            _programRepository = programRepository;
            _facultyRepository = facultyRepository;
        }

        public async Task<ProgramResponseDto> CreateAsync(CreateProgramDto dto)
        {
            var facultyExists = await _facultyRepository.AnyAsync(f => f.Id == dto.FacultyId);
            if (!facultyExists)
                throw new EntityNotFoundException($"No faculty found with id {dto.FacultyId}");

            var program = new AcademicProgram
            {
                Name = dto.Name,
                Duration = dto.Duration,
                FacultyId = dto.FacultyId,
                CreatedAt = DateTime.UtcNow
            };

            var created = await _programRepository.AddAsync(program);

            return new ProgramResponseDto
            {
                Id = created.Id,
                Name = created.Name,
                Duration = created.Duration,
                FacultyId = created.FacultyId,
                CreatedAt = created.CreatedAt,
                UpdatedAt = created.LastUpdatedAt
            };
        }

        public async Task<ProgramResponseDto?> GetByIdAsync(long id)
        {
            var program = await _programRepository.GetItemAsync(id);
            if (program == null) return null;

            return new ProgramResponseDto
            {
                Id = program.Id,
                Name = program.Name,
                Duration = program.Duration,
                FacultyId = program.FacultyId,
                CreatedAt = program.CreatedAt,
                UpdatedAt = program.LastUpdatedAt
            };
        }

        public async Task<List<ProgramResponseDto>> GetAllAsync()
        {
            var programs = await _programRepository.GetAllAsync();

            return programs.Select(p => new ProgramResponseDto
            {
                Id = p.Id,
                Name = p.Name,
                Duration = p.Duration,
                FacultyId = p.FacultyId,
                CreatedAt = p.CreatedAt,
                UpdatedAt = p.LastUpdatedAt
            }).ToList();
        }

        public async Task<ProgramResponseDto?> UpdateAsync(long id, UpdateProgramDto dto)
        {
            var facultyExists = await _facultyRepository.AnyAsync(f => f.Id == dto.FacultyId);
            if (!facultyExists)
                throw new Exception("Faculty not found");

            var existing = await _programRepository.GetItemAsync(id);
            if (existing == null) return null;

            existing.Name = dto.Name;
            existing.Duration = dto.Duration;
            existing.FacultyId = dto.FacultyId;
            existing.LastUpdatedAt = DateTime.UtcNow;

            var updated = await _programRepository.UpdateAsync(existing, id);

            return new ProgramResponseDto
            {
                Id = updated.Id,
                Name = updated.Name,
                Duration = updated.Duration,
                FacultyId = updated.FacultyId,
                CreatedAt = updated.CreatedAt,
                UpdatedAt = updated.LastUpdatedAt
            };
        }

        public async Task<bool> DeleteAsync(long id)
        {
            return await _programRepository.DeleteAsync(id);
        }

        public async Task<IEnumerable<ProgramResponseDto>> GetProgramsByInstitution(long institutionId)
        {
            return await _programRepository.FilterSelectAsync(
                 p => p.Faculty.InstitutionId == institutionId, p => new ProgramResponseDto
                 {
                     Id = p.Id,
                     Name = p.Name,
                     Duration = p.Duration,
                     FacultyId = p.FacultyId,
                     IsActive = p.IsActive,
                     CreatedAt = p.CreatedAt,
                     UpdatedAt = p.LastUpdatedAt
                 });
        }

        public async Task<List<ProgramResponseDto>> GetProgramsByInstitutionAndFaculty(long institutionId, long facultyId)
        {
            var programs = await _programRepository.FilterSelectAsync(
                p => p.FacultyId == facultyId && p.Faculty.InstitutionId == institutionId,
                p => new ProgramResponseDto
                {
                    Id = p.Id,
                    Name = p.Name,
                    Duration = p.Duration,
                    FacultyId = p.FacultyId,
                    IsActive = p.IsActive,
                    CreatedAt = p.CreatedAt,
                    UpdatedAt = p.LastUpdatedAt
                });

            return programs.ToList();
        }
        public async Task<bool> CheckProgramExistsByDetails(string name, long facultyId)
        {
            string? searchName = name?.Trim()?.ToLower();

            return await _programRepository.AnyAsync(
                p => p.FacultyId == facultyId &&
                    p.Name.ToLower().Equals(searchName));
        }
    }
}
