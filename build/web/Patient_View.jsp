<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.Map" %>
<%@ page session="true" %>
<%
    HttpSession adminSession = request.getSession(false);
    if (adminSession == null || !"Admin".equals(adminSession.getAttribute("role"))) {
        response.sendRedirect("Admin_Login.jsp?message=Please+login+first");
        return;
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Patient Records</title>
        <style>
            body {
                font-family: 'Arial', sans-serif;
                background-color: #f9f9f9;
                margin: 0;
                padding: 0;
            }
            .header {
                background-color: #2c3e50;
                color: white;
                text-align: center;
                padding: 15px;
                font-size: 24px;
                font-weight: bold;
            }
            .container {
                width: 90%;
                margin: 20px auto;
                padding: 20px;
                background-color: white;
                border-radius: 8px;
                box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
            }
            .search-box {
                text-align: center;
                margin-bottom: 20px;
            }
            .search-box input {
                padding: 8px;
                width: 300px;
                border: 1px solid #ccc;
                border-radius: 4px;
            }
            .search-box button {
                padding: 8px 15px;
                background-color: #3498db;
                color: white;
                border: none;
                border-radius: 4px;
                cursor: pointer;
            }
            .search-box button:hover {
                background-color: #2980b9;
            }
            table {
                width: 100%;
                border-collapse: collapse;
                margin-top: 20px;
            }
            th, td {
                padding: 10px;
                text-align: center;
                border: 1px solid #ddd;
            }
            th {
                background-color: #2c3e50;
                color: white;
            }
            tr:nth-child(even) {
                background-color: #f2f2f2;
            }
            .delete-btn {
                padding: 8px 12px;
                background-color: #e74c3c;
                color: white;
                border: none;
                border-radius: 4px;
                cursor: pointer;
            }
            .delete-btn:hover {
                background-color: #c0392b;
            }
        </style>
        <script>
            function confirmDelete(email, appointmentDate, timeSlot) {
                if (confirm("Are you sure you want to delete this record?")) {
                    document.getElementById("deleteForm").email.value = email;
                    document.getElementById("deleteForm").appointmentDate.value = appointmentDate;
                    document.getElementById("deleteForm").timeSlot.value = timeSlot;
                    document.getElementById("deleteForm").submit();
                }
            }

        </script>
    </head>
    <body>

        <div class="header">Patient Records</div>

        <div class="container">
            <!-- Search Form -->
            <div class="search-box">
                <form action="PatientViewServlet" method="get">
                    <input type="text" name="collegeId" placeholder="Enter College ID" required>
                    <button type="submit">Search</button>
                </form>
            </div>

            <table>
                <tr>
                    <th>Doctor Name</th>
                    <th>Patient Name</th>
                    <th>Email</th>
                    <th>College ID</th>
                    <th>Hostel</th>
                    <th>Appointment Date</th>
                    <th>Time Slot</th>
                    <th>Action</th>  <%-- Delete Column --%>
                </tr>
                <%
                    List<Map<String, String>> patientList = (List<Map<String, String>>) request.getAttribute("patientList");
                    if (patientList != null && !patientList.isEmpty()) {
                        for (Map<String, String> patient : patientList) {
                %>
                <tr>
                    <td><%= patient.get("doctorName")%></td>
                    <td><%= patient.get("patientName")%></td>
                    <td><%= patient.get("email")%></td>
                    <td><%= patient.get("collegeId")%></td>
                    <td><%= patient.get("hostel")%></td>
                    <td><%= patient.get("appointmentDate")%></td>
                    <td><%= patient.get("timeSlot")%></td>
                    <td>
                        <button class="delete-btn" onclick="confirmDelete('<%= patient.get("email")%>', '<%= patient.get("appointmentDate")%>', '<%= patient.get("timeSlot")%>')">Delete</button>
                    </td>
                </tr>
                <%
                    }
                } else {
                %>
                <tr>
                    <td colspan="8">No patient records found.</td>
                </tr>
                <% }%>
            </table>
            <!-- Hidden form for deletion -->
            <form id="deleteForm" action="PatientViewServlet" method="post" style="display:none;">
                <input type="hidden" name="email">
                <input type="hidden" name="appointmentDate">
                <input type="hidden" name="timeSlot">
            </form>
        </div>

    </body>
</html>
