$ErrorActionPreference = 'Stop'
$backend = (Resolve-Path (Join-Path (Get-Location) '..\kampus-collab')).Path
$stage = Join-Path (Get-Location) '.backend_stage\files'
New-Item -ItemType Directory -Force $stage | Out-Null

function Stage-File([string] $relativePath, [scriptblock] $transform = $null) {
    $source = Join-Path $backend $relativePath
    $destination = Join-Path $stage $relativePath
    $parent = Split-Path -Parent $destination
    New-Item -ItemType Directory -Force $parent | Out-Null
    $content = [IO.File]::ReadAllText($source)
    if ($transform) { $content = & $transform $content }
    [IO.File]::WriteAllText($destination, $content, [Text.UTF8Encoding]::new($false))
}

Stage-File 'src/services/Core-Service/Infrastructure/Data/Core/DbInitializer.cs' {
    param($content)
    if ($content -notmatch 'using Infrastructure\.Persistence;') {
        $content = $content.Replace('using Microsoft.AspNetCore.Identity;', "using Microsoft.AspNetCore.Identity;`r`nusing Infrastructure.Persistence;")
    }
    if ($content -match 'InitialAcademicCatalogSeeder\.SeedAsync') { return $content }
    $pattern = '    \}\r?\n\}$'
    $replacement = "        var dbContext = serviceProvider.GetRequiredService<AppDbContext>();`r`n        await InitialAcademicCatalogSeeder.SeedAsync(dbContext);`r`n    }`r`n}"
    $updated = [regex]::Replace($content, $pattern, $replacement)
    if ($updated -eq $content) { throw 'Could not locate DbInitializer.SeedAsync closing block.' }
    return $updated
}

Stage-File 'src/services/Core-Service/Core/Interfaces/Services/IProgramService.cs' {
    param($content)
    if ($content -match 'GetProgramsByInstitutionAndFaculty') { return $content }
    return $content.Replace(
        '    Task<IEnumerable<ProgramResponseDto>> GetProgramsByInstitution(long institutionId);',
        "    Task<IEnumerable<ProgramResponseDto>> GetProgramsByInstitution(long institutionId);`r`n    Task<List<ProgramResponseDto>> GetProgramsByInstitutionAndFaculty(long institutionId, long facultyId);"
    )
}

Stage-File 'src/services/Core-Service/Core/Services/ProgramService.cs' {
    param($content)
    if ($content -match 'GetProgramsByInstitutionAndFaculty') { return $content }
    $anchor = '        public async Task<bool> CheckProgramExistsByDetails(string name, long facultyId)'
    $addition = @'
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

'@
    if (-not $content.Contains($anchor)) { throw 'Could not locate ProgramService filter insertion point.' }
    return $content.Replace($anchor, $addition + $anchor)
}

Stage-File 'src/services/Core-Service/Core/Services/StudentProfileService.cs' {
    param($content)
    $facultyLookup = 'Faculty? programFaculty = await _facultyRepository.FindByInstitutionAndProgram(institution!.Id, program!.Id);'
    $facultyValidation = @'
Faculty? programFaculty = await _facultyRepository.FindByInstitutionAndProgram(institution!.Id, program!.Id);
            if (programFaculty is null)
                throw new ArgumentException($"Department/Program with ID {request.DepartmentOrProgramId} is not linked to institution {request.InstitutionId}.");
'@
    if (-not $content.Contains($facultyLookup)) { throw 'Could not find academic profile faculty lookup.' }
    $content = $content.Replace($facultyLookup, $facultyValidation.TrimEnd())
    $content = $content.Replace('            Faculty? programFaculty)', '            Faculty programFaculty)')
    $relationshipFields = @'
            profile.InstitutionId = institution.Id;
            profile.DepartmentOrProgrammeId = program.Id;
            profile.FacultyId = programFaculty.Id;
            profile.Institution = institution;
            profile.DepartmentOrProgrammme = program;
            profile.Faculty = programFaculty;
'@
    $oldRelationships = @'
            profile.Institution = institution;
            profile.DepartmentOrProgrammme = program;
            profile.Faculty = programFaculty;
'@
    if (-not $content.Contains($oldRelationships)) { throw 'Could not find academic relationship assignment block.' }
    return $content.Replace($oldRelationships, $relationshipFields)
}

Stage-File 'src/services/Core-Service/Api/Controllers/ProgramController.cs' {
    param($content)
    if ($content -match 'GetProgramsByInstitutionAndFaculty\(institutionId, facultyId\)') { return $content }
    $pattern = 'var programs = await _programService\.GetProgramsByInstitution\(institutionId\);\s*return Ok\(programs\.Where\(p => p\.FacultyId == facultyId\)\);'
    $replacement = "var programs = await _programService.GetProgramsByInstitutionAndFaculty(institutionId, facultyId);`r`n        return Ok(programs);"
    $updated = [regex]::Replace($content, $pattern, $replacement)
    if ($updated -eq $content) { throw 'Could not locate faculty-scoped ProgramController action.' }
    return $updated
}

function Copy-IntoStage([string] $sourceName, [string] $relativePath) {
    $destination = Join-Path $stage $relativePath
    New-Item -ItemType Directory -Force (Split-Path -Parent $destination) | Out-Null
    Copy-Item -LiteralPath (Join-Path (Get-Location) ".backend_stage\$sourceName") -Destination $destination
}

Copy-IntoStage 'InitialAcademicCatalogSeeder.cs' 'src/services/Core-Service/Infrastructure/Data/Core/InitialAcademicCatalogSeeder.cs'
Copy-IntoStage 'AcademicCatalogSeedTests.cs' 'tests/Core-Service.Tests/Infrastructure/Data/AcademicCatalogSeedTests.cs'
Copy-IntoStage 'AcademicProfileSaveTests.cs' 'tests/Core-Service.Tests/Core/Services/AcademicProfileSaveTests.cs'

Stage-File 'tests/Core-Service.Tests/Infrastructure/Data/AcademicCatalogSeedTests.cs' {
    param($content)
    $content = $content.Replace('Assert.Single(institutions.Where(i => i.Name.Contains("UNICAL")))', 'Assert.Single(institutions, i => i.Name.Contains("UNICAL"))')
    $content = $content.Replace('Assert.Single(calabarFaculties.Where(f => f.Name == "Faculty of Science"))', 'Assert.Single(calabarFaculties, f => f.Name == "Faculty of Science")')
    $content = $content.Replace('Assert.Single(institutions.Where(i => i.Name.Contains("UNILAG")))', 'Assert.Single(institutions, i => i.Name.Contains("UNILAG"))')
    return $content
}

Write-Output "Staged backend changes under $stage"
