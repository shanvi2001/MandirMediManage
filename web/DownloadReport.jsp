<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.io.File" %>
<%
    HttpSession patientSession = request.getSession(false);
    String patientEmail = (String)patientSession.getAttribute("email");
    if (patientSession == null && "Patient".equals(patientSession.getAttribute("role"))) {
        response.sendRedirect("Patient_Login.jsp");
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    String errorMessage = null;

    try {
        // Database connection
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");

        // Query to fetch reports associated with the user
        String query = "SELECT filepath, date, status FROM report WHERE email = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setString(1, patientEmail);
        rs = pstmt.executeQuery();
    } catch (Exception e) {
        e.printStackTrace();
        errorMessage = "An error occurred while fetching your reports.";
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Download Report</title>
        <style>
            body {
                font-family: Arial, sans-serif;
                background-color: #f4f4f4;
                margin: 0;
                padding: 20px;
            }
            h1 {
                text-align: center;
                color: #2c3e50;
            }
            table {
                width: 90%;
                margin: auto;
                border-collapse: collapse;
                background: white;
                border-radius: 8px;
                overflow: hidden;
                box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
            }
            th, td {
                padding: 12px;
                text-align: left;
                border-bottom: 1px solid #ddd;
            }
            th {
                background-color: #2c3e50;
                color: white;
                text-align: center;
            }
            tr:hover {
                background-color: #f5f5f5;
            }
            .btn {
                padding: 5px 10px;
                margin: 2px;
                border: none;
                cursor: pointer;
                text-decoration: none;
                border-radius: 4px;
                font-size: 14px;
            }
            .btn-download {
                background-color: #3498db;
                color: white;
            }
            .btn-download:hover {
                background-color: #2980b9;
            }
            .logout-btn {
                position: absolute;
                top: 20px;
                right: 20px;
                background-color: #e74c3c;
                color: white;
                padding: 10px 20px;
                text-decoration: none;
                border: none;
                border-radius: 4px;
                cursor: pointer;
                transition: background-color 0.3s;
            }
            .logout-btn:hover {
                background-color: #c0392b;
            }
            .error-message {
                text-align: center;
                color: red;
                font-weight: bold;
            }
        </style>
    </head>
    <body>
        <a href="PatientLogoutServlet" class="logout-btn">Logout</a>
        <h1>Download Report</h1>

        <%
            if (errorMessage != null) {
                out.println("<p style='color: red;'>" + errorMessage + "</p>");
            } else {
        %>
        <table border="1">
            <thead>
                <tr>
                    <th>Date</th>
                    <th>Status</th>
                    <th>Download</th>
                </tr>
            </thead>
            <tbody>
                <%
                    if (rs != null) {
                        boolean hasReports = false;
                        while (rs.next()) {
                            hasReports = true;
                            String filePath = rs.getString("filepath");
                            String date = rs.getDate("date").toString();
                            String status = rs.getString("status");

                            if ("Completed".equalsIgnoreCase(status)) {
                %>
                <tr>
                    <td><%= date%></td>
                    <td style="color: green;"><%= status%></td>
                    <td>
                        <a href="DownloadReportServlet?file=<%= new File(filePath).getName()%>">Download Report</a>
                    </td>
                </tr>
                <%
                } else {
                %>
                <tr>
                    <td><%= filePath%></td>
                    <td><%= date%></td>
                    <td style="color: orange;"><%= status%></td>
                    <td>Not Available</td>
                </tr>
                <%
                        }
                    }
                    if (!hasReports) {
                %>
                <tr>
                    <td colspan="4" style="text-align: center;">No reports found.</td>
                </tr>
                <%
                        }
                    }
                %>
            </tbody>
        </table>
        <% } %>
    </body>
</html>
<%
    // Close database resources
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
%>
