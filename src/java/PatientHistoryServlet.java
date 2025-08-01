//
//import java.io.IOException;
//import java.sql.*;
//import java.util.ArrayList;
//import java.util.logging.*;
//import javax.servlet.ServletException;
//import javax.servlet.http.*;
//
//public class PatientHistoryServlet extends HttpServlet {
//
//    private static final Logger logger = Logger.getLogger(PatientHistoryServlet.class.getName());
//
//    @Override
//    protected void doGet(HttpServletRequest request, HttpServletResponse response)
//            throws ServletException, IOException {
//
//        HttpSession patientSession = request.getSession(false);
//
//        // Validate session and email attribute
//        if (patientSession == null || patientSession.getAttribute("email") == null) {
//            response.sendRedirect("Patient_Login.jsp"); // Redirect to login if session invalid
//            return;
//        }
//
//        String patientEmail = patientSession.getAttribute("email").toString();
//        Connection conn = null;
//        PreparedStatement ps = null;
//        ResultSet rs = null;
//
//        try {
//            Class.forName("com.mysql.cj.jdbc.Driver");
//            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");
//
//            String query = "SELECT patientName, doctorName, appointmentDate "
//                    + "FROM history "
//                    + "WHERE patientEmail = ? "
//                    + "ORDER BY appointmentDate DESC";
//            ps = conn.prepareStatement(query);
//            ps.setString(1, patientEmail);
//            rs = ps.executeQuery();
//
//            ArrayList<String> history = new ArrayList<>();
//            while (rs.next()) {
//                String patientName = rs.getString("patientName");
//                String doctorName = rs.getString("doctorName");
//                String appointmentDate = rs.getString("appointmentDate");
//                history.add("Patient: " + patientName + ", Doctor: " + doctorName + ", Date: " + appointmentDate);
//            }
//
//            request.setAttribute("history", history);
//            request.getRequestDispatcher("PatientDashboard.jsp").forward(request, response);
//        } catch (Exception e) {
//            logger.log(Level.SEVERE, "An error occurred while fetching patient history", e);
//            response.getWriter().write("An error occurred: " + e.getMessage());
//        } finally {
//            try {
//                if (rs != null) {
//                    rs.close();
//                }
//                if (ps != null) {
//                    ps.close();
//                }
//                if (conn != null) {
//                    conn.close();
//                }
//            } catch (Exception e) {
//                logger.log(Level.SEVERE, "An error occurred while closing resources", e);
//            }
//        }
//    }
//
//    @Override
//    protected void doPost(HttpServletRequest request, HttpServletResponse response)
//            throws ServletException, IOException {
//
//        Connection conn = null;
//        PreparedStatement ps = null;
//        ResultSet rs = null;
//
//        try {
//            Class.forName("com.mysql.cj.jdbc.Driver");
//            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");
//
//            // Retrieve all past appointments not already in history
//            String query = "SELECT a.email AS patientEmail, a.patientName, d.email AS doctorEmail, d.name AS doctorName, a.appointmentDate\n"
//                    + "FROM appointment a"
//                    + "JOIN doctorinformation d ON a.doctorName = d.name\n"
//                    + "WHERE a.appointmentDate < CURDATE()"
//                    + "AND NOT EXISTS ("
//                    + "    SELECT 1 FROM history h"
//                    + "    WHERE h.patientEmail = a.email AND h.doctorEmail = d.email AND h.appointmentDate = a.appointmentDate\n"
//                    + ");";
//            ps = conn.prepareStatement(query);
//            rs = ps.executeQuery();
//
//            // Using batch insert to insert multiple records at once
//            conn.setAutoCommit(false);
//            String insertQuery = "INSERT INTO history (patientEmail, patientName, doctorEmail, doctorName, appointmentDate) "
//                    + "VALUES (?, ?, ?, ?, ?)";
//            PreparedStatement insertPs = conn.prepareStatement(insertQuery);
//
//            while (rs.next()) {
//                String patientEmail = rs.getString("patientEmail");
//                String patientName = rs.getString("patientName");
//                String doctorEmail = rs.getString("doctorEmail");
//                String doctorName = rs.getString("doctorName");
//                String appointmentDate = rs.getString("appointmentDate");
//                System.out.println("Retrieved data: " + patientEmail + ", " + patientName + ", " + doctorEmail + ", " + doctorName + ", " + appointmentDate);
//
//                insertPs.setString(1, patientEmail);
//                insertPs.setString(2, patientName);
//                insertPs.setString(3, doctorEmail);
//                insertPs.setString(4, doctorName);
//                insertPs.setString(5, appointmentDate);
//                insertPs.addBatch();
//            }
//            insertPs.executeBatch();
//            conn.commit();
//            response.getWriter().write("History updated successfully.");
//        } catch (Exception e) {
//            logger.log(Level.SEVERE, "An error occurred while updating patient history", e);
//            response.getWriter().write("An error occurred: " + e.getMessage());
//        } finally {
//            try {
//                if (rs != null) {
//                    rs.close();
//                }
//                if (ps != null) {
//                    ps.close();
//                }
//                if (conn != null) {
//                    conn.close();
//                }
//            } catch (Exception e) {
//                logger.log(Level.SEVERE, "An error occurred while closing resources", e);
//            }
//        }
//    }
//}


import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import javax.servlet.ServletException;
import javax.servlet.http.*;

public class PatientHistoryServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession patientSession = request.getSession(false);

        if (patientSession == null || patientSession.getAttribute("email") == null) {
            response.sendRedirect("Patient_Login.jsp");
            return;
        }

        String patientEmail = patientSession.getAttribute("email").toString();

        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin")) {
            Class.forName("com.mysql.cj.jdbc.Driver");

            // 🧠 Step 1: Insert past appointments to history
            String insertQuery = "INSERT INTO history (patientEmail, patientName, doctorEmail, doctorName, appointmentDate) " +
                    "SELECT a.email, a.patientName, d.email, d.name, a.appointmentDate " +
                    "FROM appointment a " +
                    "JOIN doctorinformation d ON a.doctorName = d.name " +
                    "WHERE a.appointmentDate < CURDATE() " +
                    "AND NOT EXISTS ( " +
                    "    SELECT 1 FROM history h " +
                    "    WHERE h.patientEmail = a.email AND h.doctorEmail = d.email AND h.appointmentDate = a.appointmentDate " +
                    ")";

            try (PreparedStatement psInsert = conn.prepareStatement(insertQuery)) {
                psInsert.executeUpdate();
            }

            // ✅ Step 2: Retrieve this patient's history
            String selectQuery = "SELECT patientName, doctorName, appointmentDate FROM history WHERE patientEmail = ? ORDER BY appointmentDate DESC";
            ArrayList<String> history = new ArrayList<>();

            try (PreparedStatement psSelect = conn.prepareStatement(selectQuery)) {
                psSelect.setString(1, patientEmail);
                try (ResultSet rs = psSelect.executeQuery()) {
                    while (rs.next()) {
                        String patientName = rs.getString("patientName");
                        String doctorName = rs.getString("doctorName");
                        String appointmentDate = rs.getString("appointmentDate");
                        history.add("Patient: " + patientName + ", Doctor: " + doctorName + ", Date: " + appointmentDate);
                    }
                }
            }

            request.setAttribute("history", history);
            request.getRequestDispatcher("PatientDashboard.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("An error occurred: " + e.getMessage());
        }
    }
}
