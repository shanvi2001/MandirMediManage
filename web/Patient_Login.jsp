<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page session="true"%>
<%
    HttpSession patientSession = request.getSession(false);
    if (patientSession != null && "Patient".equals(patientSession.getAttribute("role"))) {
        response.sendRedirect("PatientDashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Patient Login</title>
        <style>
            /* General Styles */
            body {
                background-image: url('./images/home4.jpg');
                background-size: cover;
                background-repeat: no-repeat;
                background-attachment: fixed;
                background-position: center;
                margin: 0;
                padding: 0;
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
                font-family: 'Arial', sans-serif;
                color: #333;
            }

            .container {
                width: 350px;
                background-color: #ffffff;
                padding: 30px 20px;
                border-radius: 10px;
                box-shadow: 0 6px 12px rgba(0, 0, 0, 0.1);
                text-align: center;
            }

            h2 {
                margin-bottom: 20px;
                color: #003366;
                font-size: 24px;
                font-weight: bold;
            }

            form {
                display: flex;
                flex-direction: column;
                align-items: center;
            }
            label {
                font-size: 14px;
                margin-bottom: 5px;
            }

            input {
                width: 100%;
                padding: 12px;
                margin-bottom: 15px;
                border: 1px solid #ccc;
                border-radius: 5px;
                font-size: 14px;
            }

            .login-btn {
                width: 100%;
                padding: 12px;
                background-color: #003366;
                color: white;
                border: none;
                border-radius: 5px;
                font-size: 16px;
                font-weight: bold;
                cursor: pointer;
                transition: background-color 0.3s ease;
            }

            .login-btn:hover {
                background-color: #002244;
            }

            .error-message {
                color: red;
                font-size: 14px;
                margin-bottom: 15px;
            }

            .signup-link {
                margin-top: 15px;
                font-size: 14px;
                color: #003366;
            }

            .signup-link a {
                text-decoration: none;
                color: #003366;
                font-weight: bold;
                transition: color 0.3s ease;
            }

            .signup-link a:hover {
                color: #002244;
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

                const email = document.forms[0]["email"].value.trim();
                const password = document.getElementById("password").value;

                if (!/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[A-Za-z]{2,}$/.test(email))
                    showError("emailError", "Invalid email format");
                else
                    clearError("emailError");

                if (!/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&_+-=.#)(]).{8,}$/.test(password)) {
                    showError("passwordError", "Min 8+ chars with A-Z, a-z, 0-9, special char");
                } else
                    clearError("passwordError");
                return valid;
            }
        </script>
    </head>
    <body>
        <div class="container">
            <h2>Patient Login</h2>
            <form action="PatientLoginServlet" method="post" onsubmit="return validatePatientForm()" autocomplete="off">
                <input type="email" name="email" placeholder="Enter Patient Email" required autocomplete="username">
                <div class="error-message" id="emailError"></div>

                <input type="password" name="password" id="password" placeholder="Enter Password" required autocomplete="new-password">
                <div class="error-message" id="passwordError"></div>

                <button type="submit" class="login-btn">Login</button>
            </form>
            <p class="signup-link">New User? <a href="PatientSignUp.jsp">Sign Up Here</a></p>
            <p class="signup-link"><a href="PatientForgotPassword.jsp">Forgot Password?</a></p>
        </div>
    </body>
</html>
