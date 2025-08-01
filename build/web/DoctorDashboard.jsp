<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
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
    HttpSession doctorSession = request.getSession(false);
    if (doctorSession == null || !"Doctor".equals(doctorSession.getAttribute("role"))) {
        response.sendRedirect("Doctor_Login.jsp?message=Please+login+first");
        return;
    }
    String doctorName = (String) doctorSession.getAttribute("doctorName");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Doctor Dashboard</title>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">
        <style>
            @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap');

            /* General Styling */
            body {
                font-family: 'Inter', sans-serif;
                margin: 0;
                padding: 0;
                background-color: #002855; /* Use the desired shade of blue */
                color: white;
                min-height: 100vh; /* Ensures the body covers the full viewport height */
                display: flex;
                flex-direction: column;
                justify-content: center; /* Centers the content vertically */
                align-items: center; /* Centers the content horizontally */
            }
            .container {
                width: 90%; /* Increase the width of the container */
                max-height: calc(100vh - 100px); /* Adjust the height to fit below the header */
                overflow-y: auto; /* Enable vertical scrolling */
                overflow-x: hidden; /* Disable horizontal scrolling if not needed */
                margin: 0 auto; /* Center the container */
                padding: 20px; /* Add some padding for content spacing */
                box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1); /* Optional: Add a shadow for styling */
            }


            .header {
                width: 100%;
                height: 100px; /* Fixed height for the header */
                background-color: #f4f4f4; /* Background color for the header */
                position: fixed; /* Fix the header at the top */
                top: 0;
                left: 0;
                z-index: 1000; /* Ensure it stays above other content */
                display: flex;
                align-items: center;
                justify-content: center;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1); /* Optional shadow for styling */
            }

            .navbar {
                display: flex;
                justify-content: space-evenly;
                align-items: center;
                background-color: #0056b3;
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
                transition: background-color 0.3s ease;
            }

            .navbar a:hover {
                background-color: #004099;
            }
            .main-container {
                width: 90%;
                max-width: 1400px;
                height: 600px;
                margin: 20px auto;
                padding: 20px;
                background: white;
                box-shadow: 0px 4px 10px rgba(0, 0, 0, 0.1);
                border-radius: 10px;
                overflow: hidden;
                display: flex;
                flex-direction: column;
                gap: 20px;
            }
            /* Filter Form Styling */
            form {
                margin-bottom: 20px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                gap: 15px;
                flex-wrap: wrap;
                background: #e9f0ff;
                padding: 15px;
                border-radius: 8px;
            }


            form label {
                font-size: 16px;
                font-weight: 500;
                color: #003366;
                margin-right: 10px;
            }

            form input[type="date"] {
                padding: 10px;
                border: 1px solid #ccc;
                border-radius: 5px;
                font-size: 16px;
                width: 250px;
            }

            form button {
                padding: 10px 20px;
                background: #007bff;
                color: white;
                border: none;
                border-radius: 5px;
                font-size: 16px;
                cursor: pointer;
                transition: background 0.3s ease;
            }

            form button:hover {
                background: #0056b3;
            }
            .btn-danger {
                background: #ff4d4d;
                color: white;
                border: none;
                padding: 8px 12px;
                cursor: pointer;
                font-weight: bold;
            }

            .btn-danger:hover {
                background-color: #b71c1c;
            }

            /* Table Styling */
            table {
                width: 100%;
                border-collapse: collapse;
                margin: 20px 0;
                background: white;
                box-shadow: 0px 4px 10px rgba(0, 0, 0, 0.1);
                border-radius: 10px;
                overflow: hidden;
            }

            table thead {
                background-color: #003366;
                color: white;
                font-size: 16px;
                text-transform: uppercase;
            }

            table th, table td {
                padding: 12px 15px;
                text-align: left;
                border-bottom: 1px solid #ddd;
            }

            table tbody tr:hover {
                background-color: #f5f5f5;
            }

            table tbody tr:last-child td {
                border-bottom: none;
            }

            table td {
                font-size: 14px;
                color: #333;
            }
            @media (max-width: 768px) {
                .header {
                    font-size: 28px;
                    padding: 20px;
                }

                form {
                    flex-direction: column;
                    align-items: flex-start;
                }

                form input[type="date"], form button {
                    width: 100%;
                }

                table th, table td {
                    font-size: 12px;
                }
            }
            /* Sliding Text Styling */
            .sliding-text {
                font-size: 40px;
                font-weight: bold;
                color: white;
                text-align: center;
                white-space: nowrap;
                position: absolute;
                top: 10px; /* Adjust as needed */
                left: 0;
                right: 0;
                overflow: hidden;
                z-index: 10;
                animation: slide-and-stop 5s ease-out forwards;
            }
            footer {
                margin-top: 40px;
                text-align: center;
                font-size: 18px;
                color: #666;
            }

            @keyframes slide-and-stop {
                0% {
                    transform: translateX(-100%);
                }
                50% {
                    transform: translateX(0);
                }
                100% {
                    transform: translateX(0);
                }
            }
        </style>
    </head>
    <body>
        <div class="sliding-text">
            Welcome to Doctor's Dashboard
        </div>
        <div class="container">
            <p>Welcome, <strong><%= doctorName != null ? doctorName : "Doctor"%></strong></p>
            <div class="main-container">
                <div class="navbar">
                    <a href="index.html" class="btn">Home</a>
                    <a href="DoctorLogoutServlet" class="btn-danger">Logout</a>
                </div>

                <!-- Filter Form -->
                <form method="get" action="DoctorDashboardServlet">
                    <label for="appointmentDate">Select Appointment Date:</label>
                    <input type="date" id="appointmentDate" name="appointmentDate" value="<%= request.getAttribute("selectedDate") != null ? request.getAttribute("selectedDate") : ""%>" required>
                    <button type="submit">Filter</button>
                </form>

                <!-- Patients Table -->
                <h2 style="text-align: center;">Patients List</h2>
                <%
                    ArrayList<String[]> patients = (ArrayList<String[]>) request.getAttribute("patients");
                    if (patients != null && !patients.isEmpty()) {
                %>
                <table border="1">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Doctor Name</th>
                            <th>Patient Name</th>
                            <th>Email</th>
                            <th>College ID</th>
                            <th>Hostel</th>
                            <th>Class</th>
                            <th>Blood Group</th>
                            <th>Contact</th>
                            <th>Appointment Date</th>
                            <th>Time Slot</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            for (String[] patient : patients) {
                        %>
                        <tr>
                            <td><%= patient[0]%></td>
                            <td><%= patient[1]%></td>
                            <td><%= patient[2]%></td>
                            <td><%= patient[3]%></td>
                            <td><%= patient[4]%></td>
                            <td><%= patient[5]%></td>
                            <td><%= patient[6]%></td>
                            <td><%= patient[7]%></td>
                            <td><%= patient[8]%></td>
                            <td><%= patient[9]%></td>
                            <td><%= patient[10]%></td>
                        </tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
                <%
                } else if (request.getAttribute("selectedDate") != null) {
                %>
                <p>No patients found for the selected date.</p>
                <%
                } else {
                %>
                <p>Select a date to view patients.</p>
                <%
                    }
                %>
            </div>
            <footer>
                <p>&copy; 2025 Apaji Arogya Mandir. All rights reserved.</p>
            </footer>
    </body>
</html>
