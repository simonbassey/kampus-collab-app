using Core_Service.Core.Domain.Models;

namespace Core.Interfaces.Services;

public interface IProgramService
{
    Task<ProgramResponseDto> CreateAsync(CreateProgramDto dto);
    Task<ProgramResponseDto?> GetByIdAsync(long id);
    Task<List<ProgramResponseDto>> GetAllAsync();
    Task<ProgramResponseDto?> UpdateAsync(long id, UpdateProgramDto dto);
    Task<bool> DeleteAsync(long id);
    Task<IEnumerable<ProgramResponseDto>> GetProgramsByInstitution(long institutionId);
    Task<List<ProgramResponseDto>> GetProgramsByInstitutionAndFaculty(long institutionId, long facultyId);
    Task<bool> CheckProgramExistsByDetails(string name, long facultyId);
}
