import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/PatientViewServlet")
public class PatientViewServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession adminSession = request.getSession(false);
        if (adminSession == null || adminSession.getAttribute("role") == null || !adminSession.getAttribute("role").equals("Admin")) {
            response.sendRedirect("Admin_Login.jsp");
            return;
        }
        String collegeId = request.getParameter("collegeId");
        List<Map<String, String>> patientList = new ArrayList<>();

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin")) {

                // Query to fetch patient records
                String sql = "SELECT id, doctorName, patientName, email, collegeId, hostel, appointmentDate, timeSlot FROM appointment";

                if (collegeId != null && !collegeId.isEmpty()) {
                    sql += " WHERE collegeId = ?";
                }

                try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                    if (collegeId != null && !collegeId.isEmpty()) {
                        stmt.setString(1, collegeId);
                    }

                    try (ResultSet rs = stmt.executeQuery()) {
                        while (rs.next()) {
                            Map<String, String> patient = new HashMap<>();
                            patient.put("id", rs.getString("id"));
                            patient.put("doctorName", rs.getString("doctorName"));
                            patient.put("patientName", rs.getString("patientName"));
                            patient.put("email", rs.getString("email"));
                            patient.put("collegeId", rs.getString("collegeId"));
                            patient.put("hostel", rs.getString("hostel"));
                            patient.put("appointmentDate", rs.getString("appointmentDate"));
                            patient.put("timeSlot", rs.getString("timeSlot"));
                            patientList.add(patient);
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("patientList", patientList);
        request.getRequestDispatcher("Patient_View.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession adminSession = request.getSession(false);
        if (adminSession == null || adminSession.getAttribute("role") == null || !adminSession.getAttribute("role").equals("Admin")) {
            response.sendRedirect("Admin_Login.jsp");
            return;
        }
        String email = request.getParameter("email");
        String appointmentDate = request.getParameter("appointmentDate");
        String timeSlot = request.getParameter("timeSlot");

        System.out.println("Received email: " + email);
        System.out.println("Received appointmentDate: " + appointmentDate);
        System.out.println("Received timeSlot: " + timeSlot);

        if (email != null && !email.isEmpty() && appointmentDate != null && !appointmentDate.isEmpty() && timeSlot != null && !timeSlot.isEmpty()) {
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin")) {
                    String query = "DELETE FROM appointment WHERE email = ? AND appointmentDate = ? AND timeSlot = ?";
                    try (PreparedStatement stmt = conn.prepareStatement(query)) {
                        stmt.setString(1, email);
                        stmt.setString(2, appointmentDate);
                        stmt.setString(3, timeSlot);

                        int rowsAffected = stmt.executeUpdate();
                        System.out.println("Rows affected: " + rowsAffected);
                        if (rowsAffected > 0) {
                            System.out.println("Appointment with email " + email + ", date " + appointmentDate + ", and timeSlot " + timeSlot + " was successfully deleted.");
                        } else {
                            System.out.println("No appointment found with email " + email + " and date " + appointmentDate + ".");
                        }
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        } else {
            System.out.println("Invalid or missing `email` or `appointmentDate` parameter.");
        }

        response.sendRedirect("PatientViewServlet");
    }
}
