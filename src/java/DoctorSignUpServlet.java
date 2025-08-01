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

@WebServlet("/DoctorSignUpServlet")
public class DoctorSignUpServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("DoctorSignUp.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String cpassword = request.getParameter("cpassword");
        String doctorid = request.getParameter("doctorid");
        String position = request.getParameter("position");
        String qualification = request.getParameter("qualification");
        String specialization = request.getParameter("specialization");
        String gender = request.getParameter("gender");
        String dob = request.getParameter("dob");
        String bloodgroup = request.getParameter("bloodgroup");
        String contact = request.getParameter("contact");
        
        int experience = 0;
        int age = 0;
        try {
            experience = Integer.parseInt(request.getParameter("experience"));
            age = Integer.parseInt(request.getParameter("age"));
        } catch (NumberFormatException e) {
            response.sendRedirect("DoctorSignUp.jsp?msg=invalid_input");
            return;
        }

        if (!password.equals(cpassword)) {
            response.sendRedirect("DoctorSignUp.jsp?msg=password_mismatch");
            return;
        }

        Connection conn = null;
        PreparedStatement checkStmt = null;
        PreparedStatement insertDoctorStmt = null;
        PreparedStatement insertLoginStmt = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");

            checkStmt = conn.prepareStatement("SELECT * FROM login WHERE email = ?");
            checkStmt.setString(1, email);
            rs = checkStmt.executeQuery();

            if (rs.next()) {
                response.sendRedirect("DoctorSignUp.jsp?msg=user_exists");
                return;
            }

            insertDoctorStmt = conn.prepareStatement("INSERT INTO doctor (name, email, password, doctorid, position, qualification, specialization, experience, gender, dob, age, bloodgroup, contact) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
            insertDoctorStmt.setString(1, name);
            insertDoctorStmt.setString(2, email);
            insertDoctorStmt.setString(3, password);
            insertDoctorStmt.setString(4, doctorid);
            insertDoctorStmt.setString(5, position);
            insertDoctorStmt.setString(6, qualification);
            insertDoctorStmt.setString(7, specialization);
            insertDoctorStmt.setInt(8, experience);
            insertDoctorStmt.setString(9, gender);
            insertDoctorStmt.setString(10, dob);
            insertDoctorStmt.setInt(11, age);
            insertDoctorStmt.setString(12, bloodgroup);
            insertDoctorStmt.setString(13, contact);
            insertDoctorStmt.executeUpdate();

            insertLoginStmt = conn.prepareStatement("INSERT INTO login (email, password, role) VALUES (?, ?, ?)");
            insertLoginStmt.setString(1, email);
            insertLoginStmt.setString(2, password);
            insertLoginStmt.setString(3, "Doctor");
            insertLoginStmt.executeUpdate();

             HttpSession session = request.getSession(true); // true ensures new session if one doesn't exist
            session.setAttribute("user", email);
            session.setAttribute("role", "Doctor");
            session.setMaxInactiveInterval(30 * 60); // Optional: session timeout of 30 minutes
            response.sendRedirect("Welcome.jsp?msg=signup_success");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("DoctorSignUp.jsp?msg=signup_failed");
        } finally {
            try {
                if (rs != null) rs.close();
                if (checkStmt != null) checkStmt.close();
                if (insertDoctorStmt != null) insertDoctorStmt.close();
                if (insertLoginStmt != null) insertLoginStmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
