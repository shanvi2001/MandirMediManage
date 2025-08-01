
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/DownloadReportServlet")
public class DownloadReportServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession patientSession = request.getSession(false);
        if (patientSession == null || !"Patient".equals(patientSession.getAttribute("role")) || patientSession.getAttribute("email") == null) {
            response.sendRedirect("Patient_Login.jsp");
            return;
        }

        String patientEmail = (String) patientSession.getAttribute("email");
        String fileName = request.getParameter("file");

        if (fileName == null || fileName.isEmpty()) {
            response.getWriter().write("Invalid file request.");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {

            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");

            String query = "SELECT patientname, date, status, filepath FROM report WHERE email = ? AND filepath LIKE ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, patientEmail);
            pstmt.setString(2, "%" + fileName);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                String reportStatus = rs.getString("status");
                String filePath = rs.getString("filepath");

                if ("Pending".equalsIgnoreCase(reportStatus)) {
                    response.getWriter().write("The report is still pending and cannot be downloaded.");
                    return;
                }

                String baseDirectory = "C:\\Users\\shanv\\OneDrive\\Documents\\NetBeansProjects\\try\\web\\Report\\";
                File reportFile = new File(baseDirectory + fileName);
                System.out.println("Base Directory: " + baseDirectory);
                System.out.println("Requested File Name: " + fileName);
                System.out.println("Full File Path: " + reportFile.getAbsolutePath());

                // Check if the file exists and is authorized
                //if (!reportFile.exists() || !reportFile.getCanonicalPath().startsWith(baseDirectory)) {
                //   response.getWriter().write("File not found or unauthorized access.");
                //   return;
                //}
                response.setContentType("application/octet-stream");
                response.setHeader("Content-Disposition", "attachment; filename=\"" + reportFile.getName() + "\"");

                try (FileInputStream fileInputStream = new FileInputStream(reportFile); OutputStream outputStream = response.getOutputStream()) {
                    byte[] buffer = new byte[4096];
                    int bytesRead;
                    while ((bytesRead = fileInputStream.read(buffer)) != -1) {
                        outputStream.write(buffer, 0, bytesRead);
                    }
                    outputStream.flush();
                }
            } else {
                response.getWriter().write("Unauthorized access or file not found.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("An error occurred while processing your request.");
        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
                if (pstmt != null) {
                    pstmt.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        }
    }
}
