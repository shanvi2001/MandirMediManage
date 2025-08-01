import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/DoctorProfilesServlet")
public class DoctorProfilesServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Doctor> doctors = new ArrayList<>();

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");
            String query = "SELECT name, doctor_id, specialization, qualification FROM doctor";
            PreparedStatement stmt = conn.prepareStatement(query);
            ResultSet rs = stmt.executeQuery();

            while (rs.next()) {
                doctors.add(new Doctor(
                        rs.getString("name"),
                        rs.getInt("doctor_id"),
                        rs.getString("specialization"),
                        rs.getString("qualification")));
            }

            rs.close();
            stmt.close();
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("doctors", doctors);
        request.getRequestDispatcher("Doctor_Profiles.jsp").forward(request, response);
    }

    public static class Doctor {
        private final String name;
        private final int doctorId;
        private final String specialization;
        private final String qualification;

        public Doctor(String name, int doctorId, String specialization, String qualification) {
            this.name = name;
            this.doctorId = doctorId;
            this.specialization = specialization;
            this.qualification = qualification;
        }

        public String getName() {
            return name;
        }

        public int getDoctorId() {
            return doctorId;
        }

        public String getSpecialization() {
            return specialization;
        }

        public String getQualification() {
            return qualification;
        }
    }
}
