<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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
        HttpSession patientSession = request.getSession(false);
        String patientName = (String) patientSession.getAttribute("name");
        if (patientSession == null || !"Patient".equals(patientSession.getAttribute("role"))) {
            response.sendRedirect("Patient_Login.jsp?message=Please+login+first");
            return;
        } 
%>

<html>
    <head>
        <title>Patient Dashboard</title>
        <style>
            @keyframes gradientAnimation {
                0% {
                    background-position: 0% 50%;
                }
                50% {
                    background-position: 100% 50%;
                }
                100% {
                    background-position: 0% 50%;
                }
            }
            /*            @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap');*/

            body {
                font-family: 'Poppins', sans-serif;
                background: linear-gradient(-45deg, #003366, #0055a4, #87ceeb, #d9edf7);
                background-size: 400% 400%;
                animation: gradientAnimation 12s ease infinite;
                margin: 0;
                display: flex;
                justify-content: center;
                align-items: center;
                min-height: 100vh;
            }
            .container {
                max-width: 1000px;
                margin: 30px auto;
                background: #ffffff;
                border-radius: 10px;
                box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
                padding: 20px;
            }

            header {
                text-align: center;
            }

            header h2 {
                font-size: 24px;
                color: #0056b3;
                margin-bottom: 10px;
            }

            header p {
                font-size: 16px;
                color: #666;
            }
            .navbar {
                display: flex;
                justify-content: space-between;
                align-items: center;
                background-color: #0056b3;
                padding: 15px 20px;
                border-radius: 12px;
                margin-bottom: 30px;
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
            .container {
                max-width: 1200px;
                margin: 30px auto;
                padding: 20px;
                background-color: #ffffff;
                border-radius: 10px;
                box-shadow: 0 6px 12px rgba(0, 0, 0, 0.1);
            }

            h2, h3 {
                font-weight: bold;
                color: #003366;
                margin-bottom: 20px;
            }

            .section {
                margin-bottom: 30px;
                padding: 20px;
                border-radius: 10px;
                background-color: #f7f9fc;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
            }
            .section h3 {
                margin-bottom: 15px;
                font-size: 20px;
                color: #333;
            }
            .btn {
                display: inline-block;
                background-color: #003366;
                color: #ffffff;
                padding: 12px 18px;
                margin: 5px 0;
                border: none;
                border-radius: 5px;
                text-decoration: none;
                font-size: 14px;
                text-align: center;
                cursor: pointer;
                transition: background-color 0.3s ease;
            }

            .btn:hover {
                background-color: #002244;
            }
            .btn-danger:hover {
                background-color: #b71c1c;
            }

            ul {
                list-style-type: none;
                padding: 0;
            }
            ul li {
                padding: 10px;
                background: #ffffff;
                margin: 5px 0;
                border-radius: 6px;
                box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            }

            ul li:hover {
                background: #f1f5ff;
            }

            li {
                margin-bottom: 10px;
                padding: 15px;
                background-color: #ffffff;
                border: 1px solid #ddd;
                border-radius: 8px;
                box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
                transition: transform 0.2s, box-shadow 0.2s;
            }

            li:hover {
                transform: scale(1.02);
                box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
            }

            p {
                color: #555;
            }

            /* Responsive Design */
            @media (max-width: 768px) {
                .container {
                    padding: 15px;
                }

                .navbar {
                    flex-direction: column;
                    align-items: flex-start;
                }

                .navbar a {
                    margin-bottom: 10px;
                }
            }

        </style>
    </head>
    <body>
        <div class="container">
            <header style="text-align: center; margin-bottom: 30px;">
                <h2>Welcome to Patient Dashboard</h2>
                <p style="font-size: 18px; color: #555;">
                    Manage your appointments, view reports, and track your medical history all in one place.
                </p>
                <p>Welcome, <strong><%= patientName != null ? patientName : "Patient"%></strong></p>
            </header>
            <!-- Navigation Bar -->
            <div class="navbar">
                <a href="index.html" class="btn">Home</a>
                <a href="DownloadReport.jsp" class="btn">Report</a>
                <a href="DoctorProfilesServlet" class="btn">View Doctor Profiles</a>
                <a href="Appointment_Form.jsp" class="btn">Book Appointment</a>
                <a href="PatientLogoutServlet" class="btn-danger">Logout</a>
            </div>

            <!-- Appointments Section -->
            <div class="section">
                <h3>Your Appointments</h3>
                <%
                    List<String> appointments = (List<String>) request.getAttribute("appointments");
                    if (appointments != null && !appointments.isEmpty()) {
                %>
                <ul>
                    <% for (String appointment : appointments) {%>
                    <li><%= appointment%></li>
                        <% } %>
                </ul>
                <% } else { %>
                <p>No appointments booked.</p>
                <% } %>
            </div>

            <!-- Reports Section -->
            <div class="section">
                <h3>Your Reports</h3>
                <%
                    List<String> reports = (List<String>) request.getAttribute("reports");
                    if (reports != null && !reports.isEmpty()) {
                %>
                <ul>
                    <% for (String report : reports) {%>
                    <li><%= report%></li>
                        <% } %>
                </ul>
                <% } else { %>
                <p>No reports available.</p>
                <% } %>
            </div>

            <!-- Patient History Section -->
            <div class="section">
                <h3>Patient History</h3>
                <%
                    List<String> history = (List<String>) request.getAttribute("history");
                if (history != null && !history.isEmpty()) {
                %>
                <ul>
                    <% for (String historyEntry : history) {%>
                    <li><%= historyEntry%></li>
                        <% } %>
                </ul>
                <% } else { %>
                <p>No patient history found.</p>
                <% }%>
            </div>
        </div>
    </body>
</html>


