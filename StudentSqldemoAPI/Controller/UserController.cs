using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudentSqldemoAPI.Data;
using StudentSqldemoAPI.Models;

namespace MyWebApiProject.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class UserController : ControllerBase
    {
        private readonly UserDbContext _context;

        public UserController(UserDbContext context)
        {
            _context = context;
        }

        // ✅ GET ALL
        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            var data = await _context.Users.ToListAsync();
            return Ok(data);
        }

        // ✅ GET BY ID
        [HttpGet("{id}")]
        public async Task<IActionResult> GetById(int id)
        {
            var user = await _context.Users.FindAsync(id);

            if (user == null)
                return NotFound("User not found");

            return Ok(user);
        }

        // ✅ UPDATE
        [HttpPut("{id}")]
        public async Task<IActionResult> Update(int id, UserModel user)
        {
            if (id != user.Id)
                return BadRequest("Id mismatch");

            var existing = await _context.Users.FindAsync(id);

            if (existing == null)
                return NotFound("User not found");

            existing.UserName = user.UserName;
            existing.Password = user.Password;
            await _context.SaveChangesAsync();

            return Ok(existing);
        }

        // ✅ DELETE
        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            var user = await _context.Users.FindAsync(id);

            if (user == null)
                return NotFound("User not found");

            _context.Users.Remove(user);
            await _context.SaveChangesAsync();

            return Ok("Deleted successfully");
        }

        // ✅ 201 Created
        [HttpPost("create-201")]
        public async Task<IActionResult> Create201(UserModel user)
        {
            var exists = await _context.Users   
                .AnyAsync(p => p.UserName
                !.ToLower().Trim() == user.UserName!.ToLower().Trim());

            if (exists)
                return Conflict("User with this name already exists"); // 409

            await _context.Users.AddAsync(user);
            await _context.SaveChangesAsync();

            return CreatedAtAction(nameof(GetById), new { id = user.Id }, user);
        }

        // ✅ 204 No Content
        [HttpDelete("delete-204/{id}")]
        public async Task<IActionResult> Delete204(int id)
        {
            var user = await _context.Users.FindAsync(id);

            if (user == null)
                return NotFound("User not found");

            _context.Users.Remove(user);
            await _context.SaveChangesAsync();

            return NoContent(); // 204
        }

        // ✅ 206 Partial Content
        [HttpGet("partial")]
        public async Task<IActionResult> GetPartial()
        {
            var data = await _context.Users.Take(2).ToListAsync();
            return StatusCode(206, data);
        }

        
    }
}