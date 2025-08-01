<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%--<%
    HttpSession patientSession = request.getSession(false);
    if (patientSession != null || "Patient".equals(patientSession.getAttribute("role"))) {
        response.sendRedirect("Patient_Login.jsp");
        return;
    } 
    System.out.println("Patient session confirmed. Access granted.");
%>--%>
<%
    HttpSession patientSession = request.getSession(false);

    if (patientSession == null) {
        System.out.println("DEBUG: Session is null. Redirecting...");
        response.sendRedirect("Patient_Login.jsp");
        return;
    }

    Object role = patientSession.getAttribute("role");

    System.out.println("DEBUG: Session Role = " + role);

    if (role == null || !"Patient".equals(role.toString())) {
        System.out.println("DEBUG: Role invalid. Redirecting...");
        response.sendRedirect("Patient_Login.jsp");
        return;
    }

    System.out.println("DEBUG: Appointment_Form.jsp opened successfully!");
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Book Appointment</title>
        <style>
            @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap');

            body {
                font-family: 'Roboto', sans-serif;
                margin: 0;
                padding: 0;
                height: 100vh;
                background: linear-gradient(-45deg, #003366, #0055a4, #87ceeb, #d9edf7);
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
                overflow: hidden;
            }

            .form-container {
                background: #ffffff;
                width: 40%;
                max-width: 600px;
                height: 80vh; /* Set a fixed height */
                padding: 20px;
                border-radius: 12px;
                box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
                overflow-y: auto; /* Enables vertical scrolling */
                scrollbar-width: thin; /* For modern browsers */
                scrollbar-color: #1abc9c #f9f9f9;
            }

            .form-container::-webkit-scrollbar {
                width: 8px;
            }

            .form-container::-webkit-scrollbar-thumb {
                background: #1abc9c;
                border-radius: 8px;
            }

            .form-container::-webkit-scrollbar-track {
                background: #f9f9f9;
            }

            h2 {
                font-size: 24px;
                color: #2c3e50;
                margin-bottom: 20px;
                font-weight: 600;
            }

            label {
                display: block;
                text-align: left;
                font-size: 14px;
                color: #34495e;
                margin-top: 15px;
                font-weight: 600;
            }

            input, select {
                width: 100%;
                padding: 12px;
                margin-top: 8px;
                border: 1px solid #ddd;
                border-radius: 8px;
                font-size: 14px;
                background-color: #f9f9f9;
                box-shadow: inset 0 2px 4px rgba(0, 0, 0, 0.05);
                transition: all 0.3s ease;
            }

            .message-container {
                background: #fff;
                padding: 30px 50px;
                border-radius: 15px;
                box-shadow: 0 5px 15px rgba(0, 0, 0, 0.2);
                text-align: center;
                animation: slideDown 0.6s ease;
            }

            .message-container h1 {
                font-size: 2.2rem;
                color: #2c3e50;
                margin-bottom: 20px;
            }

            .message-container p {
                font-size: 1.1rem;
                color: #34495e;
                margin-bottom: 30px;
            }

            .message-container a {
                text-decoration: none;
                color: #fff;
                background-color: #3498db;
                padding: 12px 25px;
                border-radius: 8px;
                font-size: 1rem;
                box-shadow: 0 3px 10px rgba(0, 0, 0, 0.2);
                transition: background 0.3s ease;
            }

            .message-container a:hover {
                background-color: #2980b9;
            }

            @keyframes slideDown {
                from {
                    opacity: 0;
                    transform: translateY(-30px);
                }
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }

            input:focus, select:focus {
                border-color: #1abc9c;
                outline: none;
                box-shadow: 0 0 5px rgba(26, 188, 156, 0.5);
            }

            .submit-btn {
                display: inline-block;
                width: 100%;
                padding: 12px 0;
                margin-top: 20px;
                font-size: 16px;
                font-weight: 600;
                color: #ffffff;
                background: blue;
                border: none;
                border-radius: 8px;
                cursor: pointer;
                transition: background 0.3s ease;
            }

            .submit-btn:hover {
                background: #16a085;
            }
            /* Success message styles */
            .success-message {
                display: none;
                position: fixed;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                background-color: #1abc9c;
                color: white;
                padding: 20px 40px;
                border-radius: 12px;
                text-align: center;
                font-size: 18px;
                font-weight: 600;
                box-shadow: 0 4px 20px rgba(0, 0, 0, 0.2);
            }

            .success-message.show {
                display: block;
                animation: fade-in-out 3s ease forwards;
            }

            @keyframes fade-in-out {
                0% {
                    opacity: 0;
                }
                10% {
                    opacity: 1;
                }
                90% {
                    opacity: 1;
                }
                100% {
                    opacity: 0;
                }
            }

            .submit-btn:focus {
                outline: none;
                box-shadow: 0 0 5px rgba(26, 188, 156, 0.8);
            }

            @media (max-width: 768px) {
                .form-container {
                    width: 90%;
                    height: 70vh; /* Adjust for smaller screens */
                    padding: 15px;
                }

                input, select, .submit-btn {
                    font-size: 14px;
                    padding: 10px;
                }
            }
        </style>
        <script>
            // Set the min attribute for the appointment date in DD-MM-YYYY format
            window.onload = function () {
                const today = new Date();
                const dd = String(today.getDate()).padStart(2, '0');
                const mm = String(today.getMonth() + 1).padStart(2, '0'); // Months are 0-based
                const yyyy = today.getFullYear();
                const minDate = `${dd}-${mm}-${yyyy}`;

                        // Set the placeholder for better UX
                        const appointmentField = document.getElementById('appointmentDate');
                        appointmentField.setAttribute('placeholder', minDate);
                        appointmentField.setAttribute('min', `${yyyy}-${mm}-${dd}`); // Min value still needs YYYY-MM-DD format for input date validation
                            };
        </script>
    </head>
    <body>
        <div class="form-container">
            <h2>Book Appointment</h2>
            <form action="BookAppointmentServlet" method="POST">
                <label for="doctorName">Select Doctor:</label>
                <select id="doctorName" name="doctorName" required>
                    <option value="">-- Select a Doctor --</option>
                    <%
                        String patientName = (String) patientSession.getAttribute("patientName");
                        String email = (String) patientSession.getAttribute("email");
                        String hostel = (String) patientSession.getAttribute("hostel");
                        String studentClass = (String) patientSession.getAttribute("studentClass");
                        String collegeId = (String) patientSession.getAttribute("collegeId");
                        String bloodGroup = (String) patientSession.getAttribute("bloodGroup");
                        String contactNumber = (String) patientSession.getAttribute("contact");

                        if (patientSession.getAttribute("role") == null || !"Patient".equals(patientSession.getAttribute("role"))) {
                            response.sendRedirect("Patient_Login.jsp");
                        }
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");
                            PreparedStatement stmt = conn.prepareStatement("SELECT name FROM doctor");
                            ResultSet rs = stmt.executeQuery();

                            while (rs.next()) {
                                String doctorName = rs.getString("name");
                    %>
                    <option value="<%= doctorName%>"><%= doctorName%></option>
                    <%
                            }
                            rs.close();
                            stmt.close();
                            conn.close();
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    %>
                </select>
                <label for="patientName">Your Name</label>
                <input type="text" id="patientName" name="patientName">

                <label for="email">Email</label>
                <input type="email" id="email" name="email">

                <label for="hostel">Hostel</label>
                <input type="text" id="hostel" name="hostel">

                <label for="studentClass">Class/Course</label>
                <input type="text" id="studentClass" name="studentClass">

                <label for="collegeId">College ID</label>
                <input type="text" id="collegeId" name="collegeId">

                <label for="bloodGroup">Blood Group</label>
                <input type="text" id="bloodGroup" name="bloodGroup">

                <label for="appointmentDate">Appointment Date </label>
                <input type="date" id="appointmentDate" name="appointmentDate" required placeholder="DD-MM-YYYY">


                <label for="timeSlot">Choose Time Slot</label>
                <select id="timeSlot" name="timeSlot" required>
                    <option value="8am-2pm">8 AM - 2 PM</option>
                    <option value="2pm-8pm">2 PM - 8 PM</option>
                </select>

                <label for="contactNumber">Contact Number</label>
                <input type="tel" id="contactNumber" name="contactNumber">

                <button type="submit" class="submit-btn">Book Appointment</button>
            </form>
        </div>
    </body>
</html>