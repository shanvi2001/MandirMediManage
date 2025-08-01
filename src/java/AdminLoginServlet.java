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

@WebServlet("/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession adminSession = request.getSession(false);
        if (adminSession != null && "Admin".equals(adminSession.getAttribute("role"))) {
            response.sendRedirect("Admin_Dashboard.jsp");
        } else {
            response.sendRedirect("Admin_Login.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || password == null || email.trim().isEmpty() || password.trim().isEmpty()) {
            request.setAttribute("error", "Email and password cannot be empty.");
            request.getRequestDispatcher("Admin_Login.jsp").forward(request, response);
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");

            // Step 1: Validate login credentials
            String loginQuery = "SELECT * FROM login WHERE email = ? AND password = ? AND role = 'Admin'";
            try (PreparedStatement loginStmt = conn.prepareStatement(loginQuery)) {
                loginStmt.setString(1, email);
                loginStmt.setString(2, password);
                try (ResultSet loginRs = loginStmt.executeQuery()) {
                    if (loginRs.next()) {
                        // Step 2: Fetch admin name from admin table
                        String name = null;
                        String nameQuery = "SELECT name FROM admin WHERE email = ?";
                        try (PreparedStatement nameStmt = conn.prepareStatement(nameQuery)) {
                            nameStmt.setString(1, email);
                            try (ResultSet nameRs = nameStmt.executeQuery()) {
                                if (nameRs.next()) {
                                    name = nameRs.getString("name");
                                } else {
                                    System.out.println("No matching admin found in admin table for email: " + email);
                                }
                            }
                        }

                        // Step 3: Set session
                        HttpSession adminSession = request.getSession();
                        adminSession.setAttribute("role", "Admin");
                        adminSession.setAttribute("adminEmail", email);
                        adminSession.setAttribute("adminName", name != null ? name : "Admin");
                        adminSession.setAttribute("loginSuccess", "true");
                        adminSession.setMaxInactiveInterval(30 * 60); // 30 minutes

                        response.sendRedirect("Admin_Dashboard.jsp");
                    } else {
                        request.setAttribute("error", "Invalid admin credentials.");
                        request.getRequestDispatcher("Admin_Login.jsp").forward(request, response);
                     }
                }
            }
        } catch (Exception ex) {
            ex.printStackTrace();
            request.setAttribute("error", "Login failed! Please try again.");
            request.getRequestDispatcher("Admin_Login.jsp").forward(request, response);
        }
    }
}
 