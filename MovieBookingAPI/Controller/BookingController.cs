using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using System.Data;

[ApiController]
[Route("api/[controller]")]
public class BookingController : ControllerBase
{
    private readonly IConfiguration _config;

    public BookingController(IConfiguration config)
    {
        _config = config;
    }

    // LOCK SEAT API
    [HttpPost("lock-seat")]
    public IActionResult LockSeat([FromBody] LockSeatRequest request)
    {
        using (SqlConnection conn = new SqlConnection(_config.GetConnectionString("DefaultConnection")))
        {
            conn.Open();

            using (SqlCommand cmd = new SqlCommand("pr_LockSeat", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;

                cmd.Parameters.AddWithValue("@user_id", request.UserId);
                cmd.Parameters.AddWithValue("@seat_id", request.SeatId);
                cmd.Parameters.AddWithValue("@show_id", request.ShowId);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                var result =  new List<Dictionary<string, object>>();
                foreach(DataColumn column in dt.Columns)
                {
                    result.Add(new Dictionary<string, object>
                    {
                        { column.ColumnName, dt.Rows[0][column] }
                    });
                }

                return Ok(result);
            }
        }


    }

    [HttpGet("movies")]
    public IActionResult GetMovies()
    {
        using SqlConnection conn = new SqlConnection(_config.GetConnectionString("DefaultConnection"));
        conn.Open();

        SqlCommand cmd = new SqlCommand("SELECT * FROM movies", conn);
        SqlDataAdapter da = new SqlDataAdapter(cmd);
        DataTable dt = new DataTable();
        da.Fill(dt);

        var result = new List<Dictionary<string, object>>();
        foreach (DataRow row in dt.Rows)        {
            var dict = new Dictionary<string, object>();
            foreach (DataColumn column in dt.Columns)
            {
                dict[column.ColumnName] = row[column];
            }
            result.Add(dict);
        }
        return Ok(result);
    }

    [HttpGet("seats/{showId}")]
    public IActionResult GetSeats(int showId)
    {
        using SqlConnection conn = new SqlConnection(_config.GetConnectionString("DefaultConnection"));
        conn.Open();

        SqlCommand cmd = new SqlCommand(@"
        SELECT s.seat_id, s.seat_number, si.status
        FROM seats s
        JOIN seat_inventory si ON s.seat_id = si.seat_id
        WHERE si.show_id = @showId
    ", conn);

        cmd.Parameters.AddWithValue("@showId", showId);

        SqlDataAdapter da = new SqlDataAdapter(cmd);
        DataTable dt = new DataTable();
        da.Fill(dt);

        var result = new List<Dictionary<string, object>>();
        foreach (DataRow row in dt.Rows)
        {
            var dict = new Dictionary<string, object>();
            foreach (DataColumn column in dt.Columns)
            {
                dict[column.ColumnName] = row[column];
            }
            result.Add(dict);
        }

        return Ok(result);
    }
}