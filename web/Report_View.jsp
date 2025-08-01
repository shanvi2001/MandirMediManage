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
    <title>Report Information</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f4f4;
            margin: 0;
            padding: 20px;
        }
        h2 {
            text-align: center;
            color: #2c3e50;
        }
        table {
            width: 80%;
            margin: auto;
            border-collapse: collapse;
            background: white;
        }
        th, td {
            padding: 10px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        th {
            background-color: #2c3e50;
            color: white;
        }
        tr:hover {
            background-color: #f5f5f5;
        }
        .btn {
            padding: 5px 10px;
            margin: 2px;
            border: none;
            cursor: pointer;
        }
        .edit-btn {
            background-color: #3498db;
            color: white;
        }
        .delete-btn {
            background-color: #e74c3c;
            color: white;
        }
        .modal {
            display: none;
            position: fixed;
            left: 50%;
            top: 50%;
            transform: translate(-50%, -50%);
            background: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.2);
        }
    </style>
    <script>
        function openEditModal(email, collegeid, patientname, filepath, date, status) {
            document.getElementById("editEmail").value = email;
            document.getElementById("editCollegeID").value = collegeid;
            document.getElementById("editPatientName").value = patientname;
            document.getElementById("editDate").value = date;
            document.getElementById("editStatus").value = status;
            document.getElementById("originalDate").value = date; // important
            document.getElementById("editModal").style.display = "block";

            console.log("Email:", email);
            console.log("College ID:", collegeid);
            console.log("Original Date:", date);
        }

        function closeEditModal() {
            document.getElementById("editModal").style.display = "none";
        }

        function confirmDelete(email, collegeid, date) {
            if (confirm("Are you sure you want to delete this report?")) {
                window.location.href = "ReportViewServlet?action=delete&email=" + email + "&collegeid=" + collegeid + "&date=" + date;
            }
        }
    </script>
</head>
<body>
<h2>Report Information</h2>
<table>
    <tr>
        <th>Email</th>
        <th>Patient Name</th>
        <th>College ID</th>
        <th>Report File</th>
        <th>Date</th>
        <th>Status</th>
        <th>Actions</th>
    </tr>
    <%
        List<Map<String, String>> reportList = (List<Map<String, String>>) request.getAttribute("reportList");
        if (reportList != null) {
            for (Map<String, String> report : reportList) {
    %>
    <tr>
        <td><%= report.get("email")%></td>
        <td><%= report.get("patientname")%></td>
        <td><%= report.get("collegeid")%></td>
        <td><a href="<%= report.get("filepath") %>" target="_blank">View Report</a></td>
        <td><%= report.get("date")%></td>
        <td><%= report.get("status")%></td>
        <td>
            <button class="btn edit-btn"
                    onclick="openEditModal('<%= report.get("email")%>', '<%= report.get("collegeid")%>', '<%= report.get("patientname")%>', '<%= report.get("filepath")%>', '<%= report.get("date")%>', '<%= report.get("status")%>')">
                Edit
            </button>
            <button class="btn delete-btn"
                    onclick="confirmDelete('<%= report.get("email")%>', '<%= report.get("collegeid")%>', '<%= report.get("date")%>')">
                Delete
            </button>
        </td>
    </tr>
    <%
        }
    } else {
    %>
    <tr>
        <td colspan="7" style="text-align: center;">No reports found</td>
    </tr>
    <%
        }
    %>
</table>

<!-- Edit Modal -->
<div id="editModal" class="modal">
    <h3>Edit Report</h3>
    <form action="ReportViewServlet?action=update" method="post" enctype="multipart/form-data">
        <input type="hidden" id="editEmail" name="email">
        <input type="hidden" id="editCollegeID" name="collegeid">
        <input type="hidden" id="originalDate" name="originalDate"> <!-- required for WHERE clause -->
        Patient Name: <input type="text" id="editPatientName" name="patientname" required><br>
        Report File: <input type="file" id="editFilePath" name="file"><br>
        Date: <input type="date" id="editDate" name="date" required><br>
        Status:
        <select id="editStatus" name="status">
            <option value="Pending">Pending</option>
            <option value="Completed">Completed</option>
        </select><br>
        <button type="submit">Update</button>
        <button type="button" onclick="closeEditModal()">Cancel</button>
    </form>
</div>
</body>
</html>
