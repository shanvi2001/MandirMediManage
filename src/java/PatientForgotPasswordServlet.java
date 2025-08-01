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

@WebServlet("/PatientForgotPasswordServlet")
public class PatientForgotPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendRedirect("PatientForgotPassword.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String newPassword = request.getParameter("newpassword");
        String confirmPassword = request.getParameter("confirmpassword");

        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect("PatientForgotPassword.jsp?msg=password_mismatch");
            return;
        }

        Connection conn = null;
        PreparedStatement checkStmt = null;
        PreparedStatement updateLoginStmt = null;
        PreparedStatement updateDoctorStmt = null;
        ResultSet rs = null;

        try {
            // Database connection
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");

            // Check if email exists in the login table
            checkStmt = conn.prepareStatement("SELECT * FROM login WHERE email = ?");
            checkStmt.setString(1, email);
            rs = checkStmt.executeQuery();

            if (rs.next()) {
                // Update password in the login table
                updateLoginStmt = conn.prepareStatement("UPDATE login SET password = ? WHERE email = ?");
                updateLoginStmt.setString(1, newPassword);
                updateLoginStmt.setString(2, email);
                updateLoginStmt.executeUpdate();

                // Update password in the doctor table
                updateDoctorStmt = conn.prepareStatement("UPDATE patient SET password = ? WHERE email = ?");
                updateDoctorStmt.setString(1, newPassword);
                updateDoctorStmt.setString(2, email);
                updateDoctorStmt.executeUpdate();

                response.sendRedirect("Patient_Login.jsp?msg=password_updated");
            } else {
                response.sendRedirect("PatientForgotPassword.jsp?msg=email_not_found");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("PatientForgotPassword.jsp?msg=error");
        } finally {
            try {
                if (rs != null) rs.close();
                if (checkStmt != null) checkStmt.close();
                if (updateLoginStmt != null) updateLoginStmt.close();
                if (updateDoctorStmt != null) updateDoctorStmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
