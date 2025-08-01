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
    <title>Doctor Information</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f4f4f4; margin: 0; padding: 20px; }
        h2 { text-align: center; color: #2c3e50; }
        table { width: 90%; margin: auto; border-collapse: collapse; background: white; }
        th, td { padding: 10px; text-align: left; border-bottom: 1px solid #ddd; }
        th { background-color: #2c3e50; color: white; }
        tr:hover { background-color: #f5f5f5; }
        .btn { padding: 5px 10px; margin: 2px; border: none; cursor: pointer; }
        .edit-btn { background-color: #3498db; color: white; }
        .delete-btn { background-color: #e74c3c; color: white; }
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
            z-index: 1000;
        }
    </style>
    <script>
        function openEditModal(name, email, doctorid, position, specialization, qualification, experience, gender, age, contact) {
            document.getElementById("editModal").style.display = "block";
            document.getElementById("editName").value = name;
            document.getElementById("editEmail").value = email;
            document.getElementById("editDoctorID").value = doctorid;
            document.getElementById("editPosition").value = position;
            document.getElementById("editSpecialization").value = specialization;
            document.getElementById("editQualification").value = qualification;
            document.getElementById("editExperience").value = experience;
            document.getElementById("editGender").value = gender;
            document.getElementById("editAge").value = age;
            document.getElementById("editContact").value = contact;
        }

        function closeEditModal() {
            document.getElementById("editModal").style.display = "none";
        }

        function confirmDelete(email) {
            if (confirm("Are you sure you want to delete this doctor?")) {
                window.location.href = "DoctorViewServlet?action=delete&email=" + encodeURIComponent(email);
            }
        }

        window.onclick = function(event) {
            const modal = document.getElementById("editModal");
            if (event.target == modal) {
                modal.style.display = "none";
            }
        }
    </script>
</head>
<body>
    <h2>Doctor Information</h2>
    <table>
        <tr>
            <th>Name</th>
            <th>Email</th>
            <th>Doctor ID</th>
            <th>Position</th>
            <th>Specialization</th>
            <th>Qualification</th>
            <th>Experience</th>
            <th>Gender</th>
            <th>Age</th>
            <th>Contact</th>
            <th>Actions</th>
        </tr>
        <% 
            List<Map<String, String>> doctorList = (List<Map<String, String>>) request.getAttribute("doctorList");
            if (doctorList != null) {
                for (Map<String, String> doctor : doctorList) { 
        %>
        <tr>
            <td><%= doctor.get("name") %></td>
            <td><%= doctor.get("email") %></td>
            <td><%= doctor.get("doctorid") %></td>
            <td><%= doctor.get("position") %></td>
            <td><%= doctor.get("specialization") %></td>
            <td><%= doctor.get("qualification") %></td>
            <td><%= doctor.get("experience") %> years</td>
            <td><%= doctor.get("gender") %></td>
            <td><%= doctor.get("age") %> years</td>
            <td><%= doctor.get("contact") %></td>
            <td>
                <button class="btn edit-btn" onclick="openEditModal('<%= doctor.get("name") %>', '<%= doctor.get("email") %>', '<%= doctor.get("doctorid") %>', '<%= doctor.get("position") %>', '<%= doctor.get("specialization") %>', '<%= doctor.get("qualification") %>', '<%= doctor.get("experience") %>', '<%= doctor.get("gender") %>', '<%= doctor.get("age") %>', '<%= doctor.get("contact") %>')">Edit</button>
                <button class="btn delete-btn" onclick="confirmDelete('<%= doctor.get("email") %>')">Delete</button>
            </td>
        </tr>
        <% 
                }
            } 
        %>
    </table>

    <!-- Edit Modal -->
    <div id="editModal" class="modal">
        <h3>Edit Doctor</h3>
        <form action="DoctorViewServlet" method="post">
            <input type="hidden" name="action" value="update">
            <input type="hidden" id="editEmail" name="email">
            Name: <input type="text" id="editName" name="name" required><br>
            Doctor ID: <input type="text" id="editDoctorID" name="doctorid" required><br>
            Position: <input type="text" id="editPosition" name="position" required><br>
            Specialization: <input type="text" id="editSpecialization" name="specialization" required><br>
            Qualification: <input type="text" id="editQualification" name="qualification" required><br>
            Experience: <input type="number" id="editExperience" name="experience" required><br>
            Gender: <input type="text" id="editGender" name="gender" required><br>
            Age: <input type="number" id="editAge" name="age" required><br>
            Contact: <input type="text" id="editContact" name="contact" required><br><br>
            <button type="submit">Update</button>
            <button type="button" onclick="closeEditModal()">Cancel</button>
        </form>
    </div>
</body>
</html>
