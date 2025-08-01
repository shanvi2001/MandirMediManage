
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
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

@WebServlet("/ReportViewServlet")
@MultipartConfig
public class ReportViewServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession adminSession = request.getSession(false);
        if (adminSession == null || adminSession.getAttribute("role") == null || !adminSession.getAttribute("role").equals("Admin")) {
            response.sendRedirect("Admin_Login.jsp");
            return;
        }
        String action = request.getParameter("action");

        if ("delete".equalsIgnoreCase(action)) {
            deleteReport(request, response);
        } else {
            displayReports(request, response);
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

        if ("update".equalsIgnoreCase(action)) {
            updateReport(request, response);
        } else {
            doGet(request, response);
        }
    }

    private void displayReports(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        List<Map<String, String>> reportList = new ArrayList<>();

        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin"); PreparedStatement stmt = conn.prepareStatement(
                "SELECT r.email, r.patientname, r.collegeid, r.filepath, r.date, r.status "
                + "FROM report r INNER JOIN patient p ON r.email = p.email AND r.collegeid = p.collegeid")) {

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> report = new HashMap<>();
                    report.put("email", rs.getString("email"));
                    report.put("patientname", rs.getString("patientname"));
                    report.put("collegeid", rs.getString("collegeid"));
                    report.put("filepath", rs.getString("filepath"));
                    report.put("date", rs.getString("date"));
                    report.put("status", rs.getString("status"));
                    reportList.add(report);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("reportList", reportList);
        request.getRequestDispatcher("Report_View.jsp").forward(request, response);
    }

    // Inside updateReport() method
    private void updateReport(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String email = request.getParameter("email");
        String patientname = request.getParameter("patientname");
        String collegeid = request.getParameter("collegeid");
        String date = request.getParameter("date");
        String status = request.getParameter("status");
        String originalDate = request.getParameter("originalDate");

        Part filePart = request.getPart("file");
        String filepath = null;

        if (filePart != null && filePart.getSize() > 0) {
            String fileName = java.nio.file.Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            String uploadPath = "C:\\Users\\shanv\\OneDrive\\Documents\\NetBeansProjects\\try\\web\\Report\\";
            java.io.File uploadDir = new java.io.File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }

            java.io.File file = new java.io.File(uploadDir, fileName);
            filePart.write(file.getAbsolutePath());
            filepath = "C:\\Users\\shanv\\OneDrive\\Documents\\NetBeansProjects\\try\\web\\Report\\" + fileName;
        }

        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin")) {
            String query = "UPDATE report SET patientname=?, filepath=?, date=?, status=? WHERE email=? AND collegeid=? AND date=?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setString(1, patientname);
                stmt.setString(2, filepath != null ? filepath : "");
                stmt.setString(3, date);
                stmt.setString(4, status);
                stmt.setString(5, email);
                stmt.setString(6, collegeid);
                stmt.setString(7, originalDate); // the key fix
                stmt.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("ReportViewServlet");
    }

// Inside deleteReport() method
    private void deleteReport(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String email = request.getParameter("email");
        String collegeid = request.getParameter("collegeid");
        String date = request.getParameter("date");

        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin")) {
            String query = "DELETE FROM report WHERE email=? AND collegeid=? AND date=?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setString(1, email);
                stmt.setString(2, collegeid);
                stmt.setString(3, date);
                stmt.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("ReportViewServlet");
    }
}
