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

@WebServlet("/DoctorViewServlet")
public class DoctorViewServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession adminSession = request.getSession(false);
        if (adminSession == null || adminSession.getAttribute("role") == null || !adminSession.getAttribute("role").equals("Admin")) {
            response.sendRedirect("Admin_Login.jsp");
            return;
        }
        
        String action = request.getParameter("action");

        if (action == null || action.isEmpty() || action.equals("view")) {
            viewDoctors(request, response);
        } else if (action.equals("delete")) {
            deleteDoctor(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession adminSession = request.getSession(false);
        if (adminSession == null || adminSession.getAttribute("role") == null || !adminSession.getAttribute("role").equals("Admin")) {
            response.sendRedirect("Admin_Login.jsp");
            return;
        }
        
        String action = request.getParameter("action");

        if (action != null && action.equals("update")) {
            updateDoctor(request, response);
        } else {
            response.sendRedirect("DoctorViewServlet?action=view");
        }
    }

    private void viewDoctors(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        List<Map<String, String>> doctorList = new ArrayList<>();

        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");
             PreparedStatement stmt = conn.prepareStatement(
                 "SELECT name, email, doctorid, position, specialization, qualification, experience, gender, age, contact FROM doctorinformation");
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Map<String, String> doctor = new HashMap<>();
                doctor.put("name", rs.getString("name"));
                doctor.put("email", rs.getString("email"));
                doctor.put("doctorid", rs.getString("doctorid"));
                doctor.put("position", rs.getString("position"));
                doctor.put("specialization", rs.getString("specialization"));
                doctor.put("qualification", rs.getString("qualification"));
                doctor.put("experience", String.valueOf(rs.getInt("experience")));
                doctor.put("gender", rs.getString("gender"));
                doctor.put("age", String.valueOf(rs.getInt("age")));
                doctor.put("contact", rs.getString("contact"));
                doctorList.add(doctor);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("doctorList", doctorList);
        request.getRequestDispatcher("Doctor_View.jsp").forward(request, response);
    }

    private void deleteDoctor(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String email = request.getParameter("email");

        if (email != null && !email.isEmpty()) {
            try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin")) {
                String query = "DELETE FROM doctorinformation WHERE email = ?";
                try (PreparedStatement stmt = conn.prepareStatement(query)) {
                    stmt.setString(1, email);
                    stmt.executeUpdate();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        response.sendRedirect("DoctorViewServlet?action=view");
    }

    private void updateDoctor(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String doctorid = request.getParameter("doctorid");
        String position = request.getParameter("position");
        String specialization = request.getParameter("specialization");
        String qualification = request.getParameter("qualification");
        String experience = request.getParameter("experience");
        String gender = request.getParameter("gender");
        String age = request.getParameter("age");
        String contact = request.getParameter("contact");

        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin")) {
            String query = "UPDATE doctorinformation SET name=?, doctorid=?, position=?, specialization=?, qualification=?, experience=?, gender=?, age=?, contact=? WHERE email=?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setString(1, name);
                stmt.setString(2, doctorid);
                stmt.setString(3, position);
                stmt.setString(4, specialization);
                stmt.setString(5, qualification);
                stmt.setString(6, experience);
                stmt.setString(7, gender);
                stmt.setString(8, age);
                stmt.setString(9, contact);
                stmt.setString(10, email);
                stmt.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("DoctorViewServlet?action=view");
    }
}
 