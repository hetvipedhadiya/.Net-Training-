using Microsoft.AspNetCore.Mvc;
using MyWebApiProject.Data;
using MyWebApiProject.Models;
using Microsoft.EntityFrameworkCore;

namespace MyWebApiProject.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class ProductController : ControllerBase
    {
        private readonly ProductDbContext _context;

        public ProductController(ProductDbContext context)
        {
            _context = context;
        }

        // ✅ GET ALL
        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            var data = await _context.Products.ToListAsync();
            return Ok(data);
        }

        // ✅ GET BY ID
        [HttpGet("{id}")]
        public async Task<IActionResult> GetById(int id)
        {
            var product = await _context.Products.FindAsync(id);

            if (product == null)
                return NotFound("Product not found");

            return Ok(product);
        }

        // ✅ UPDATE
        [HttpPut("{id}")]
        public async Task<IActionResult> Update(int id, Product product)
        {
            if (id != product.Id)
                return BadRequest("Id mismatch");

            var existing = await _context.Products.FindAsync(id);

            if (existing == null)
                return NotFound("Product not found");

            existing.Name = product.Name;
            existing.Price = product.Price;
            existing.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return Ok(existing);
        }

        // ✅ DELETE
        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            var product = await _context.Products.FindAsync(id);

            if (product == null)
                return NotFound("Product not found");

            _context.Products.Remove(product);
            await _context.SaveChangesAsync();

            return Ok("Deleted successfully");
        }

        // ✅ 201 Created
        [HttpPost("create-201")]
        public async Task<IActionResult> Create201(Product product)
        {
            var exists = await _context.Products
                .AnyAsync(p => p.Name!.ToLower().Trim() == product.Name!.ToLower().Trim());

            if (exists)
                return Conflict("Product with this name already exists"); // 409

            await _context.Products.AddAsync(product);
            await _context.SaveChangesAsync();

            return CreatedAtAction(nameof(GetById), new { id = product.Id }, product);
        }

        // ✅ 202 Accepted
        [HttpPost("process")]
        public IActionResult Process()
        {
            return Accepted("Request accepted. Processing in background.");
        }

        // ✅ 203 Non-Authoritative Information
        [HttpGet("cache")]
        public IActionResult GetFromCache()
        {
            var data = new { message = "Data returned from cache (not original source)" };
            return StatusCode(203, data);
        }

        // ✅ 204 No Content
        [HttpDelete("delete-204/{id}")]
        public async Task<IActionResult> Delete204(int id)
        {
            var product = await _context.Products.FindAsync(id);

            if (product == null)
                return NotFound("Product not found");

            _context.Products.Remove(product);
            await _context.SaveChangesAsync();

            return NoContent(); // 204
        }

        // ✅ 205 Reset Content
        [HttpPost("reset")]
        public IActionResult Reset()
        {
            return StatusCode(205, "Reset the form on client side");
        }

        // ✅ 206 Partial Content
        [HttpGet("partial")]
        public async Task<IActionResult> GetPartial()
        {
            var data = await _context.Products.Take(2).ToListAsync();
            return StatusCode(206, data);
        }

        // ✅ 207 Multi-Status
        [HttpPost("bulk")]
        public async Task<IActionResult> BulkInsert(List<Product> products)
        {
            int success = 0, fail = 0;

            foreach (var p in products)
            {
                if (string.IsNullOrEmpty(p.Name) || p.Price <= 0)
                    fail++;
                else
                {
                    await _context.Products.AddAsync(p);
                    success++;
                }
            }

            await _context.SaveChangesAsync();

            return StatusCode(207, new { success, fail });
        }

      

        // ✅ 207 + 208 — BulkGet with duplicate ID detection
        // GET: /api/product/bulk-get?ids=1&ids=2&ids=1
        // 🔥 If same ID is requested more than once,
        //    first occurrence → 200 (full data returned)
        //    repeated occurrence → 208 (already reported, skip DB call)
        [HttpGet("bulk-get")]
        public async Task<IActionResult> BulkGet([FromQuery] List<int> ids)
        {
            var results = new List<object>();
            var alreadyReported = new HashSet<int>(); // tracks IDs already returned

            foreach (var id in ids)
            {
                // 208 — duplicate ID in the same request
                if (alreadyReported.Contains(id))
                {
                    results.Add(new
                    {
                        id,
                        status = 208,
                        message = "Already reported in this response"
                    });
                    continue; // skip DB, no need to fetch again
                }

                var product = await _context.Products.FindAsync(id);

                if (product == null)
                {
                    // 404 — product doesn't exist
                    results.Add(new { id, status = 404, message = "Not found" });
                }
                else
                {
                    // 200 — found and reported for the first time
                    results.Add(new { id, status = 200, data = product });
                    alreadyReported.Add(id); // mark so duplicates get 208
                }
            }

            // Outer response is always 207 (multi-status)
            // Individual statuses (200, 208, 404) are inside the body
            return StatusCode(207, results);
        }

        // ✅ 226 IM Used — Last Modified optimization
        [HttpGet("optimized-last-modified")]
        public async Task<IActionResult> GetLastModified()
        {
            var lastModifiedProduct = await _context.Products
                .OrderByDescending(p => p.UpdatedAt)
                .FirstOrDefaultAsync();

            if (lastModifiedProduct == null)
                return NotFound("No data found");

            Response.Headers["Last-Modified"] = lastModifiedProduct.UpdatedAt.ToString("R");

            var response = new
            {
                data = lastModifiedProduct,
                lastModified = lastModifiedProduct.UpdatedAt
            };

            return StatusCode(226, response);
        }
    }
}