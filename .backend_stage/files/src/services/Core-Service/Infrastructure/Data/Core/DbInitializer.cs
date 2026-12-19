using Core_Service.Core.Domain.Entities;
using Core_Service.Core.Domain.Models.Common;
using Core_Service.Core.Domain.Models.Onboarding;
using Microsoft.AspNetCore.Identity;
using Infrastructure.Persistence;

namespace Core_Service.Infrastructure.Data.Core;

public static class DbInitializer
{
    public static async Task SeedAsync(IServiceProvider serviceProvider)
    {
        var roleManager = serviceProvider.GetRequiredService<RoleManager<IdentityRole<Guid>>>();
        var userManager = serviceProvider.GetRequiredService<UserManager<ApplicationUser>>();

        string[] roles = new[] { RoleConstants.Admin, RoleConstants.User };

        foreach (var role in roles)
        {
            if (!await roleManager.RoleExistsAsync(role))
            {
                await roleManager.CreateAsync(new IdentityRole<Guid>(role));
            }
        }

        var defaultAdminEmail = "defualtAdmin@gmail.com";
        var defaultAdminUser = await userManager.FindByEmailAsync(defaultAdminEmail);

        if (defaultAdminUser == null)
        {
            defaultAdminUser = new ApplicationUser
            {
                UserName = defaultAdminEmail,
                Email = defaultAdminEmail,
                EmailConfirmed = true,
                AccountType = AccountType.Admin,
                AccountStatus = AccountStatus.Active,
                FirstName = "Default",
                LastName = "Admin",
            };

            var result = await userManager.CreateAsync(defaultAdminUser, "P@ssw0rd002"); //TODO: read from config

            if (result.Succeeded)
            {
                await userManager.AddToRoleAsync(defaultAdminUser, RoleConstants.Admin);
            }
        }
        var dbContext = serviceProvider.GetRequiredService<AppDbContext>();
        await InitialAcademicCatalogSeeder.SeedAsync(dbContext);
    }
}