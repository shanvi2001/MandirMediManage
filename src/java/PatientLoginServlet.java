import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/PatientLoginServlet")
public class PatientLoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession patientSession = request.getSession(false);
        String patientEmail=(String)patientSession.getAttribute("email");
        patientSession.setAttribute("role", "Patient");
        patientSession.setAttribute("email", patientEmail);
        if (patientSession != null && "Patient".equals(patientSession.getAttribute("role"))) {
            System.out.println("Login successful. Session set with role = " + patientSession.getAttribute("role"));
            response.sendRedirect("PatientDashboard.jsp");
        } else {
            response.sendRedirect("Patient_Login.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || password == null || email.trim().isEmpty() || password.trim().isEmpty()) {
            request.setAttribute("error", "Email and password cannot be empty.");
            request.getRequestDispatcher("Patient_Login.jsp").forward(request, response);
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");

            // Step 1: Validate login credentials
            String loginQuery = "SELECT * FROM login WHERE email = ? AND password = ? AND role = 'Patient'";
            try (PreparedStatement loginStmt = conn.prepareStatement(loginQuery)) {
                loginStmt.setString(1, email);
                loginStmt.setString(2, password);
                try (ResultSet loginRs = loginStmt.executeQuery()) {
                    if (loginRs.next()) {
                        // Step 2: Fetch patient name from patient table
                        String name = null;
                        String nameQuery = "SELECT name FROM patient WHERE email = ?";
                        try (PreparedStatement nameStmt = conn.prepareStatement(nameQuery)) {
                            nameStmt.setString(1, email);
                            try (ResultSet nameRs = nameStmt.executeQuery()) {
                                if (nameRs.next()) {
                                    name = nameRs.getString("name");
                                } else {
                                    System.out.println("No matching patient found in patient table for email: " + email);
                                }
                            }
                        }

                        // Step 3: Set session
                        HttpSession patientSession = request.getSession();
                        patientSession.setAttribute("role", "Patient");
                        patientSession.setAttribute("email", email);
                        patientSession.setAttribute("name", name != null ? name : "Patient");
                        patientSession.setAttribute("loginSuccess", "true");
                        patientSession.setMaxInactiveInterval(30 * 60); // 30 minutes

                        response.sendRedirect("PatientDashboardServlet");
                    } else {
                        request.setAttribute("error", "Invalid patient credentials.");
                        request.getRequestDispatcher("Patient_Login.jsp").forward(request, response);
                    }
                }
            }
        } catch (Exception ex) {
            ex.printStackTrace();
            request.setAttribute("error", "Login failed! Please try again.");
            request.getRequestDispatcher("Patient_Login.jsp").forward(request, response);
        }
    }
}
