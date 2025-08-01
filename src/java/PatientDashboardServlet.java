import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/PatientDashboardServlet")
public class PatientDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession patientSession = request.getSession();
        String patientEmail = (String) patientSession.getAttribute("email");
        if (patientEmail == null || patientEmail.isEmpty()) {
            response.sendRedirect("Patient_Login.jsp?message=Please+login+first");
            return;
        }
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {

            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");

            String appointmentQuery = "SELECT doctorName, appointmentDate FROM appointment WHERE email = ? AND appointmentDate >= CURDATE() AND appointmentDate <= CURDATE() + INTERVAL 30 DAY";
            ps = conn.prepareStatement(appointmentQuery);
            ps.setString(1, patientEmail);
            rs = ps.executeQuery();
            ArrayList<String> appointments = new ArrayList<>();
            while (rs.next()) {
                appointments.add("Doctor: " + rs.getString("doctorName") + ", Date: " + rs.getDate("appointmentDate"));
            }
            System.out.println("Appointments retrieved: " + appointments.size());
            request.setAttribute("appointments", appointments);
            rs.close();

            // Retrieve reports
            String reportQuery = "SELECT date, status FROM report WHERE email = ?";
            ps = conn.prepareStatement(reportQuery);
            ps.setString(1, patientEmail);
            rs = ps.executeQuery();
            ArrayList<String> reports = new ArrayList<>();
            while (rs.next()) {
                reports.add("Date: " + rs.getDate("date") + ", Status: " + rs.getString("status"));
            }
            System.out.println("Reports retrieved: " + reports.size());
            request.setAttribute("reports", reports);
            rs.close(); // Close ResultSet before reusing PreparedStatement
             
            // Retrieve patient history
            String historyQuery = "SELECT patientName, doctorName, appointmentDate FROM history WHERE patientEmail = ? AND appointmentDate < CURDATE() ORDER BY appointmentDate DESC";
            ps = conn.prepareStatement(historyQuery);
            ps.setString(1, patientEmail);
            rs = ps.executeQuery();
            List<String> historyList = new ArrayList<>();
            while (rs.next()) {
                historyList.add("Patient: " + rs.getString("patientName") + ", Doctor: " + rs.getString("doctorName")
                        + ", Date: " + rs.getDate("appointmentDate"));
            }
            System.out.println("History retrieved: " + historyList.size());
            request.setAttribute("history", historyList);
            request.getRequestDispatcher("PatientHistoryServlet").include(request, response);

            request.getRequestDispatcher("PatientDashboard.jsp").forward(request, response);

        } catch (ClassNotFoundException | SQLException e) {
            e.printStackTrace();
            response.getWriter().write("An error occurred: " + e.getMessage());
        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
                if (ps != null) {
                    ps.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String userEmail = request.getParameter("email");
        String password = request.getParameter("password");

        // Authenticate user...
        if (isValidUser(userEmail, password)) {
            HttpSession patientSession = request.getSession();
            patientSession.setAttribute("email", userEmail);
            System.out.println("User authenticated. Email set in session: " + userEmail);
            response.sendRedirect("PatientDashboardServlet");
        } else {
            response.sendRedirect("Patient_Login.jsp?error=invalid");
        }
    }

    private boolean isValidUser(String userEmail, String password) {
        throw new UnsupportedOperationException("Not supported yet.");
    }
}
