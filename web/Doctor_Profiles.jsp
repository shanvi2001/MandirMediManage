<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
    <head>
        <title>Doctor Profiles</title>
        <style>
            body {
                font-family: Arial, sans-serif;
                background-color: #f4f4f4;
                margin: 0;
                padding: 0;
                text-align: center;
            }
            h2 {
                color: #333;
                margin-top: 20px;
            }
            .success-message {
                background-color: #d4edda;
                color: #155724;
                padding: 10px;
                margin: 20px auto;
                width: 50%;
                text-align: center;
                border: 1px solid #c3e6cb;
                border-radius: 5px;
            }
            .container {
                display: flex;
                flex-wrap: wrap;
                justify-content: center;
                margin: 20px;
            }
            .doctor-card {
                background: white;
                border-radius: 12px;
                box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2);
                margin: 15px;
                padding: 20px;
                width: 280px;
                transition: 0.3s;
                text-align: center;
            }
            .doctor-card:hover {
                transform: scale(1.05);
            }
            .doctor-card h3 {
                color: #007bff;
                margin-bottom: 5px;
            }
            .doctor-card p {
                color: #555;
                font-size: 14px;
            }
            .book-btn {
                background-color: #007bff;
                color: white;
                padding: 12px 20px;
                border: none;
                border-radius: 5px;
                cursor: pointer;
                font-size: 14px;
                margin-top: 10px;
                transition: 0.3s;
            }
            .book-btn:hover {
                background-color: #0056b3;
            }
            /* Modal Styles */
            .popup {
                display: none;
                position: fixed;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                background: white;
                padding: 20px;
                border-radius: 10px;
                box-shadow: 0 4px 10px rgba(0, 0, 0, 0.5);
                z-index: 1000;
                width: 350px;
            }
            .popup h2 {
                color: #007bff;
            }
            .popup input, .popup select {
                width: 100%;
                margin: 8px 0;
                padding: 8px;
                border: 1px solid #ccc;
                border-radius: 5px;
            }
            .close-btn {
                background-color: red;
                color: white;
                border: none;
                padding: 8px;
                cursor: pointer;
                width: 100%;
                margin-top: 10px;
                border-radius: 5px;
            }
        </style>
        <script>
            function openPopup(doctorName) {
                document.getElementById("popup").style.display = "block";
                document.getElementById("doctorName").value = doctorName;
            }
            function closePopup() {
                document.getElementById("popup").style.display = "none";
            }
        </script>
    </head>
    <body>

        <h2>Available Doctors</h2>
        <div class="container">
            <%
                try {
                    Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");
                    Statement stmt = conn.createStatement();
                    ResultSet rs = stmt.executeQuery("SELECT name, specialization, qualification FROM doctor");
                    while (rs.next()) {
            %>
            <div class="doctor-card">
                <h3><%= rs.getString("name")%></h3>
                <p><strong>Specialization:</strong> <%= rs.getString("specialization")%></p>
                <p><strong>Qualification:</strong> <%= rs.getString("qualification")%></p>
                <%--<button class="book-btn" onclick="Appointment_Form.jsp">Book Appointment</button>--%>
                <a href="Appointment_Form.jsp" class="btn">Book Appointment</a>
            </div>
            <%
                    }
                    conn.close();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            %>
        </div>
    </body>
</html>
