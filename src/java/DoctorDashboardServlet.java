import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class DoctorDashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String DB_URL = "jdbc:mysql://localhost:3306/mmm";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "admin";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession doctorSession = request.getSession(false);
        if (doctorSession == null || doctorSession.getAttribute("role") == null || !doctorSession.getAttribute("role").equals("Doctor")) {
            response.sendRedirect("Doctor_Login.jsp");
            return;
        }

        String appointmentDate = request.getParameter("appointmentDate");
        String doctorName = (String) doctorSession.getAttribute("doctorName");
        ArrayList<String[]> patients = new ArrayList<>();

        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
            if (appointmentDate != null && !appointmentDate.isEmpty() && doctorName != null) {
                String sql = "SELECT * FROM appointment WHERE appointmentDate = ? AND doctorName = ?";
                PreparedStatement statement = conn.prepareStatement(sql);
                statement.setString(1, appointmentDate);
                statement.setString(2, doctorName);

                ResultSet resultSet = statement.executeQuery();

                while (resultSet.next()) {
                    String[] patient = new String[11];
                    patient[0] = String.valueOf(resultSet.getInt("id"));
                    patient[1] = resultSet.getString("doctorName");
                    patient[2] = resultSet.getString("patientName");
                    patient[3] = resultSet.getString("email");
                    patient[4] = resultSet.getString("collegeId");
                    patient[5] = resultSet.getString("hostel");
                    patient[6] = resultSet.getString("class");
                    patient[7] = resultSet.getString("bloodGroup");
                    patient[8] = resultSet.getString("contact");
                    patient[9] = resultSet.getString("appointmentDate");
                    patient[10] = resultSet.getString("timeSlot");

                    patients.add(patient);
                }

                resultSet.close();
                statement.close();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Set attributes for the JSP
        request.setAttribute("patients", patients);
        request.setAttribute("selectedDate", appointmentDate);

        // Forward request to JSP
        request.getRequestDispatcher("DoctorDashboard.jsp").forward(request, response);
    }
} 