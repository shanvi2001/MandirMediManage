import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.net.URLEncoder;

@WebServlet("/AdminDashboardServlet")
@MultipartConfig(fileSizeThreshold = 2 * 1024 * 1024, // 2MB 
        maxFileSize = 10 * 1024 * 1024, // Max 10MB file size
        maxRequestSize = 50 * 1024 * 1024)    // Max 50MB request size
public class AdminDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String UPLOAD_DIR = "C:\\Users\\shanv\\OneDrive\\Documents\\NetBeansProjects\\try\\web\\Report"; // Directory to store uploaded files

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession adminSession = request.getSession(false);
        if (adminSession == null || adminSession.getAttribute("role") == null || !adminSession.getAttribute("role").equals("Admin")) {
            response.sendRedirect("Admin_Login.jsp");
            return;
        }
        response.sendRedirect("Admin_Dashboard.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession adminSession = request.getSession(false);
        if (adminSession == null || adminSession.getAttribute("role") == null || !adminSession.getAttribute("role").equals("Admin")) {
            response.sendRedirect("Admin_Login.jsp?message=Please+login+first");
            return;
        }
        String action = request.getParameter("action");
        String message = "Operation Successful";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin")) {
                if ("addDoctor".equals(action)) {
                    addDoctor(request, conn);
                    message = "Doctor added successfully!";
                } else if ("addReport".equals(action)) {
                    addReport(request, conn);
                    message = "Report added successfully!";
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            message = "Error: " + e.getMessage();
        }

        response.sendRedirect("Admin_Dashboard.jsp?message=" + URLEncoder.encode(message, "UTF-8"));
    }

    private void addDoctor(HttpServletRequest request, Connection conn) throws Exception {
        // Extract parameters from the form
        String doctorName = request.getParameter("name");
        String email = request.getParameter("email");
        String doctorId = request.getParameter("id");
        String position = request.getParameter("position");
        String qualification = request.getParameter("qualification");
        String specialization = request.getParameter("specialization");
        int experience = Integer.parseInt(request.getParameter("experience"));
        String gender = request.getParameter("gender");
        int age = Integer.parseInt(request.getParameter("age"));
        String contact = request.getParameter("contact");

        // Insert query for doctorinformation table
        String query = "INSERT INTO doctorinformation (name, email, doctorid, position, qualification, specialization, experience, gender, age, contact) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (PreparedStatement pstmt = conn.prepareStatement(query)) {
            pstmt.setString(1, doctorName);
            pstmt.setString(2, email);
            pstmt.setString(3, doctorId);
            pstmt.setString(4, position);
            pstmt.setString(5, qualification);
            pstmt.setString(6, specialization);
            pstmt.setInt(7, experience);
            pstmt.setString(8, gender);
            pstmt.setInt(9, age);
            pstmt.setString(10, contact);
            pstmt.executeUpdate(); // Execute insertion
        }
    }

    private void addReport(HttpServletRequest request, Connection conn) throws Exception {
        String patientName = request.getParameter("pname");
        String email = request.getParameter("email");
        String collegeId = request.getParameter("collegeid");
        String reportDate = request.getParameter("reportdate");
        String status = request.getParameter("status");

        File uploadDir = new File(UPLOAD_DIR);
        if (!uploadDir.exists()) {
            uploadDir.mkdir();
        }
        Part filePart = request.getPart("filepath");
        String fileName = extractFileName(filePart);

        if (fileName != null && !fileName.isEmpty()) {
            String filePath = UPLOAD_DIR + File.separator + fileName;
            filePart.write(filePath);

            String query = "INSERT INTO report (email, collegeid, patientname, filepath, date, status) VALUES (?, ?, ?, ?, ?, ?)";

            try (PreparedStatement pstmt = conn.prepareStatement(query)) {
                pstmt.setString(1, email);
                pstmt.setString(2, collegeId);
                pstmt.setString(3, patientName);
                pstmt.setString(4, filePath);
                pstmt.setString(5, reportDate);
                pstmt.setString(6, status);
                int rowsInserted = pstmt.executeUpdate();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private String extractFileName(Part part) {
        String contentDisposition = part.getHeader("content-disposition");
        for (String content : contentDisposition.split(";")) {
            if (content.trim().startsWith("filename")) {
                return content.substring(content.indexOf("=") + 2, content.length() - 1);
            }
        }
        return null;
    }
}
