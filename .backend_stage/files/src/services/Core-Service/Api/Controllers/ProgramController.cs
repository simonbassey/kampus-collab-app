using Core.Interfaces.Services;
using Core_Service.Core.Domain.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Core_Service.API.Controllers;

[ApiController]
[Route("api/programs")]
[Authorize]
public class ProgramController : ControllerBase
{
    private readonly IProgramService _programService;

    public ProgramController(IProgramService programService)
    {
        _programService = programService;
    }

    [HttpPost("create")]
    public async Task<IActionResult> CreateProgram([FromBody] CreateProgramDto dto)
    {
        if (!ModelState.IsValid)
            return BadRequest(ModelState);
        bool programExists = await _programService.CheckProgramExistsByDetails(dto.Name, dto.FacultyId);
        if (programExists)
            return Conflict($"A program with the name '{dto.Name}' already exists in the specified faculty.");

        var program = await _programService.CreateAsync(dto);
        return Ok(program);
    }

    [HttpGet("institution/{institutionId}")]
    public async Task<IActionResult> GetProgramsByInstitutionId(long institutionId)
    {
        var programs = await _programService.GetProgramsByInstitution(institutionId);
        return Ok(programs);
    }

    [HttpGet("programs/institution/{institutionId}/faculty/{facultyId}")]
    public async Task<IActionResult> GetAllProgramsByFacultyAndInstitution(long facultyId, long institutionId)
    {
        var programs = await _programService.GetProgramsByInstitutionAndFaculty(institutionId, facultyId);
        return Ok(programs);
    }

    [HttpGet("{programId}")]
    public async Task<IActionResult> GetProgram([FromRoute] long programId)
    {
        var program = await _programService.GetByIdAsync(programId);
        return program != null ? Ok(program) : NotFound();
    }

    [HttpPut("{programId}")]
    public async Task<IActionResult> UpdateProgram(long institutionId, long facultyId, long programId, [FromBody] UpdateProgramDto dto)
    {
        if (!ModelState.IsValid)
            return BadRequest(ModelState);

        dto.Id = programId;
        dto.FacultyId = facultyId;

        var updated = await _programService.UpdateAsync(programId, dto);
        return updated != null ? Ok(updated) : NotFound();
    }

    [HttpDelete("{programId}")]
    public async Task<IActionResult> DeleteProgram(long institutionId, long facultyId, long programId)
    {
        var deleted = await _programService.DeleteAsync(programId);
        return deleted ? NoContent() : NotFound();
    }
}