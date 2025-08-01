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

@WebServlet("/PatientSignUpServlet")
public class PatientSignUpServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("PatientSignUp.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String cpassword = request.getParameter("cpassword");
        String collegeId = request.getParameter("collegeid");
        String studentClass = request.getParameter("class");
        String hostel = request.getParameter("hostel");
        String gender = request.getParameter("gender");
        String dob = request.getParameter("dob");
        String bloodGroup = request.getParameter("bloodgroup");
        String contact = request.getParameter("contact");
        String motherName = request.getParameter("mothername");
        String fatherName = request.getParameter("fathername");

        int age=0;
        try {
            age = Integer.parseInt(request.getParameter("age"));
        } catch (NumberFormatException e) {
            response.sendRedirect("PatientSignUp.jsp?msg=invalid_age");
            return;
        }

        if (!password.equals(cpassword)) {
            response.sendRedirect("PatientSignUp.jsp?msg=password_mismatch");
            return;
        }

        Connection conn = null;
        PreparedStatement checkStmt = null;
        PreparedStatement insertDoctorStmt = null;
        PreparedStatement insertLoginStmt = null;
        ResultSet rs = null;
        try {
            // Load MySQL JDBC Driver before creating a connection
            Class.forName("com.mysql.cj.jdbc.Driver");

            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");

            // Check if user already exists
            checkStmt = conn.prepareStatement("SELECT * FROM login WHERE email = ?");
            checkStmt.setString(1, email);
            rs = checkStmt.executeQuery();

            if (rs.next()) {
                response.sendRedirect("PatientSignUp.jsp?msg=user_exists");
                return;
            }

            // Insert into patient table
            PreparedStatement stmt = conn.prepareStatement(
                    "INSERT INTO patient (name, email, password, collegeid, class, hostel, gender, dob, age, bloodgroup, contact, mothername, fathername) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            );
            stmt.setString(1, name);
            stmt.setString(2, email);
            stmt.setString(3, password);
            stmt.setString(4, collegeId);
            stmt.setString(5, studentClass);
            stmt.setString(6, hostel);
            stmt.setString(7, gender);
            stmt.setString(8, dob);
            stmt.setInt(9, age);
            stmt.setString(10, bloodGroup);
            stmt.setString(11, contact);
            stmt.setString(12, motherName);
            stmt.setString(13, fatherName);

            int rowsInserted = stmt.executeUpdate();
            if (rowsInserted == 0) {
                response.sendRedirect("PatientSignUp.jsp?msg=signup_failed");
                return;
            }

            // Insert into login table
            PreparedStatement loginStmt = conn.prepareStatement("INSERT INTO login (email, password, role) VALUES (?, ?, ?)");
            loginStmt.setString(1, email);
            loginStmt.setString(2, password);
            loginStmt.setString(3, "Patient");
            loginStmt.executeUpdate();

            HttpSession session = request.getSession();
            session.setAttribute("user", email);
            session.setAttribute("role", "Patient");

            response.sendRedirect("Welcome.jsp?msg=signup_success");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("PatientSignUp.jsp?msg=signup_failed&error=" + e.getMessage());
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
