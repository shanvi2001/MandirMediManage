<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<%@ page import="javax.servlet.http.*, javax.servlet.*" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Patient Sign Up | Apaji Arogya Mandir</title>
        <meta name="viewport" content="width=device-width, initial-scale=1">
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
                max-height: 800px;
                overflow-y: auto;
                background: #fff;
                padding: 30px;
                border-radius: 12px;
                box-shadow: 0 8px 20px rgba(0, 0, 0, 0.3);
                text-align: center;
            }

            h2 {
                color: #003366;
                margin-bottom: 20px;
                font-size: 24px;
            }

            input, select {
                width: 100%;
                padding: 12px;
                margin: 10px 0;
                border: 1px solid #ccc;
                border-radius: 8px;
                font-size: 16px;
            }

            input[readonly] {
                background-color: #f5f5f5;
                cursor: not-allowed;
            }


            button {
                width: 100%;
                padding: 12px;
                background: #003366;
                color: white;
                border: none;
                border-radius: 8px;
                font-size: 18px;
                cursor: pointer;
            }

            button:hover {
                background: #0055a4;
                transform: translateY(-2px);
            }

            .error-message {
                color: red;
                font-size: 14px;
                margin-top: -8px;
                margin-bottom: 8px;
                text-align: left;
            }

            p a {
                color: #003366;
                text-decoration: none;
                font-weight: bold;
            }

            p a:hover {
                color: #0055a4;
            }
        </style>

        <script>
            function validatePatientForm() {
                let valid = true;

                function showError(id, msg) {
                    document.getElementById(id).innerText = msg;
                    valid = false;
                }

                function clearError(id) {
                    document.getElementById(id).innerText = '';
                }

                const name = document.forms[0]["name"].value.trim();
                const email = document.forms[0]["email"].value.trim();
                const password = document.getElementById("password").value;
                const cpassword = document.getElementById("cpassword").value;
                const collegeid = document.forms[0]["collegeid"].value.trim();
                const contact = document.forms[0]["contact"].value.trim();

                if (!/^[A-Za-z\s]+$/.test(name))
                    showError("nameError", "Only alphabets and spaces allowed");
                else
                    clearError("nameError");

                if (!/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[A-Za-z]{2,}$/.test(email))
                    showError("emailError", "Invalid email format");
                else
                    clearError("emailError");

                if (!/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&_+-=.#)(]).{8,}$/.test(password))
                    showError("passwordError", "Min 8+ chars incl. A-Z, a-z, 0-9, special char");
                else
                    clearError("passwordError");

                if (password !== cpassword)
                    showError("cpasswordError", "Passwords do not match");
                else
                    clearError("cpasswordError");

                if (!/^[A-Za-z0-9]+$/.test(collegeid))
                    showError("collegeidError", "College ID must be alphanumeric");
                else
                    clearError("collegeidError");

                if (!/^\d{10}$/.test(contact))
                    showError("contactError", "Contact must be 10 digits");
                else
                    clearError("contactError");

                return valid;
            }

            function calculateAge() {
                const dob = document.forms[0]["dob"].value;
                if (dob) {
                    const birthDate = new Date(dob);
                    const today = new Date();
                    let age = today.getFullYear() - birthDate.getFullYear();
                    const m = today.getMonth() - birthDate.getMonth();

                    if (m < 0 || (m === 0 && today.getDate() < birthDate.getDate())) {
                        age--;
                    }

                    document.forms[0]["age"].value = age;
                }
            }
        </script>
    </head>
    <body>
        <div class="container">
            <h2>Patient Sign Up</h2>

            <form action="PatientSignUpServlet" method="post" onsubmit="return validatePatientForm()" autocomplete="off">
                <input type="text" name="name" placeholder="Full Name" required>
                <span id="nameError" class="error-message"></span>

                <input type="email" name="email" placeholder="Email" required autocomplete="username">
                <span id="emailError" class="error-message"></span>

                <input type="password" id="password" name="password" placeholder="Password" required autocomplete="new-password">
                <span id="passwordError" class="error-message"></span>

                <input type="password" id="cpassword" name="cpassword" placeholder="Confirm Password" required autocomplete="new-password">
                <span id="cpasswordError" class="error-message"></span>

                <input type="text" name="collegeid" placeholder="College ID" required>
                <span id="collegeidError" class="error-message"></span>

                <input type="text" name="studentClass" placeholder="Class">

                <input type="text" name="hostel" placeholder="Hostel Name">

                <select name="gender" required>
                    <option value="">Select Gender</option>
                    <option value="Male">Male</option>
                    <option value="Female">Female</option>
                    <option value="Other">Other</option>
                </select>

                <input type="date" name="dob" placeholder="Date of Birth" required onchange="calculateAge()">

                <input type="number" name="age" placeholder="Age" required readonly>

                <select name="bloodgroup" required>
                    <option value="">Select Blood Group</option>
                    <option value="A+">A+</option>
                    <option value="A−">A−</option>
                    <option value="B+">B+</option>
                    <option value="B−">B−</option>
                    <option value="AB+">AB+</option>
                    <option value="AB−">AB−</option>
                    <option value="O+">O+</option>
                    <option value="O−">O−</option>
                </select>

                <input type="text" name="contact" placeholder="Contact Number" required>
                <span id="contactError" class="error-message"></span>

                <input type="text" name="mothername" placeholder="Mother's Name" required>

                <input type="text" name="fathername" placeholder="Father's Name" required>

                <button type="submit">Sign Up</button>
            </form>

            <p>Already have an account? <a href="Patient_Login.jsp">Login here</a></p>
        </div>
    </body>
</html>
