<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page session="true" %>
<%
    // Step 1: Check session for login success flag and show alert
    String loginSuccess = (String) session.getAttribute("loginSuccess");
    if ("true".equals(loginSuccess)) {
%>
<script>
    alert("Successfully Logged In!");
</script>
<%
        session.removeAttribute("loginSuccess");
    }
    // Step 2: Admin access control
    HttpSession adminSession = request.getSession(false);
    if (adminSession == null || !"Admin".equals(adminSession.getAttribute("role"))) {
        response.sendRedirect("Admin_Login.jsp?message=Please+login+first");
        return;
    }
    String adminName = (String) adminSession.getAttribute("adminName");
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Admin Dashboard</title>
        <style>
            body {
                font-family: 'Arial', sans-serif;
                margin: 0;
                padding: 0;
                background-color: #f9f9f9;
                color: #333;
            }
            .header {
                background-color: #2c3e50;
                color: white;
                padding: 20px 0;
                text-align: center;
                box-shadow: 0px 4px 6px rgba(0, 0, 0, 0.2);
            }
            .header h1 {
                margin: 0;
                font-size: 2.5rem;
                font-weight: bold;
            }
            .logout-btn {
                position: absolute;
                top: 10px;
                right: 20px;
                background-color: #e74c3c;
                color: white;
                border: none;
                padding: 10px 15px;
                cursor: pointer;
                border-radius: 5px;
                font-size: 1rem;
            }
            .navbar {
                display: flex;
                justify-content: space-evenly;
                align-items: center;
                padding: 10px 12px;
                border-radius: 8px;
                margin-bottom: 20px;
            }
            .navbar a {
                color: #ffffff;
                text-decoration: none;
                font-weight: bold;
                padding: 10px 15px;
                border-radius: 5px;
            }

            .container {
                width: 90%;
                margin: 20px auto;
            }
            h2 {
                margin-top: 30px;
                text-align: left;
                font-size: 1.8rem;
                color: #34495e;
            }
            .form-container {
                display: flex;
                flex-wrap: wrap;
                gap: 10px;
                margin-bottom: 20px;
            }
            .form-container input,
            .form-container select {
                padding: 8px 12px;
                border: 1px solid #ccc;
                border-radius: 5px;
                width: 20%;
            }
            .form-container button {
                background-color: #27ae60;
                color: white;
                border: none;
                padding: 10px 15px;
                cursor: pointer;
                border-radius: 5px;
                font-size: 1rem;
            }
            .btn-view {
                background-color: #2c3e50;
                color: white;
                border: none;
                padding: 10px 15px;
                font-size: 14px;
                cursor: pointer;
                border-radius: 5px;
                text-decoration: none;
            }
            .message {
                font-weight: bold;
                margin-bottom: 15px;
                color: green;
            }
            footer {
                margin-top: 40px;
                text-align: center;
                font-size: 0.8rem;
                color: #666;
            }
        </style>
        <%
            response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
            response.setHeader("Pragma", "no-cache");
            response.setHeader("Expires", "0");
        %>
    </head>
    <body>
        <div class="header">
            <h1>Welcome to Admin's Dashboard</h1>
            <p>Welcome, <strong><%= adminName != null ? adminName : "Admin"%></strong></p>
        </div>

        <div class="container">
            <div class="navbar">
                <a href="index.html" class="btn-view">Home</a>
                <a href="AdminLogoutServlet" class="logout-btn">Logout</a>
            </div>

            <% if (request.getParameter("message") != null) {%>
            <p class="message"><%= request.getParameter("message")%></p>
            <% }%>

            <a href="PatientViewServlet" class="btn-view">View Patient Info</a>

            <h2>Doctor Information</h2>
            <form class="form-container" method="post" action="AdminDashboardServlet?action=addDoctor">
                <input type="text" name="name" placeholder="Doctor Name" required>
                <input type="email" name="email" placeholder="Email" required>
                <input type="text" name="id" placeholder="Doctor ID" required>
                <input type="text" name="specialization" placeholder="Specialization" required>
                <input type="text" name="qualification" placeholder="Qualification" required>
                <input type="text" name="position" placeholder="Position" required>
                <input type="number" name="experience" placeholder="Experience (Years)" required>
                <input type="text" name="gender" placeholder="Gender" required>
                <input type="number" name="age" placeholder="Age" required>
                <input type="text" name="contact" placeholder="Contact Number" required>
                <button type="submit">Add Doctor</button>
            </form>
            <a href="DoctorViewServlet" class="btn-view">View Doctor Info</a>

            <h2>Manage Reports</h2>
            <form class="form-container" method="post" action="AdminDashboardServlet?action=addReport" enctype="multipart/form-data">
                <input type="text" name="pname" placeholder="Patient Name" required>
                <input type="text" name="collegeid" placeholder="College ID" required>
                <input type="email" name="email" placeholder="Email" required>
                <input type="date" name="reportdate" required>
                <input type="file" name="filepath" required>
                <select name="status" required>
                    <option value="Pending">Pending</option>
                    <option value="Completed">Completed</option>
                </select>
                <button type="submit">Add Report</button>
            </form>
            <a href="ReportViewServlet" class="btn-view">View Reports</a>
        </div>

        <footer>
            <p>&copy; 2025 Apaji Arogya Mandir. All rights reserved.</p>
        </footer>
    </body>
</html>
