<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Forgot Password</title>
    <style>
        body {
            margin: 0;
            padding: 0;
            font-family: Arial, sans-serif;
            overflow: hidden;
            background: linear-gradient(135deg, #f9f9f9, #e0f0ff);
            height: 100vh;
        }

        .background {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            z-index: -1;
            overflow: hidden;
        }

        .bubble {
            position: absolute;
            bottom: -100px;
            width: 40px;
            height: 40px;
            background: rgba(0, 123, 255, 0.2);
            border-radius: 50%;
            animation: floatUp 10s linear infinite;
        }

        .bubble:nth-child(2) {
            left: 20%;
            animation-duration: 12s;
            width: 30px;
            height: 30px;
        }

        .bubble:nth-child(3) {
            left: 40%;
            animation-duration: 14s;
            width: 50px;
            height: 50px;
        }

        .bubble:nth-child(4) {
            left: 60%;
            animation-duration: 11s;
            width: 25px;
            height: 25px;
        }

        .bubble:nth-child(5) {
            left: 80%;
            animation-duration: 13s;
            width: 35px;
            height: 35px;
        }

        @keyframes floatUp {
            0% {
                transform: translateY(0) scale(1);
                opacity: 1;
            }
            100% {
                transform: translateY(-110vh) scale(1.5);
                opacity: 0;
            }
        }

        .container {
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
        }

        .form-box {
            background-color: white;
            padding: 40px 30px;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
            width: 350px;
            text-align: center;
            z-index: 1;
        }

        h2 {
            margin-bottom: 20px;
            color: #007BFF;
        }

        input[type="email"],
        input[type="password"] {
            width: 90%;
            padding: 10px;
            margin: 10px 0;
            border: 1px solid #ccc;
            border-radius: 6px;
            box-sizing: border-box;
        }

        button {
            background-color: #007BFF;
            color: white;
            padding: 10px 20px;
            margin-top: 15px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            width: 100%;
            font-size: 16px;
        }

        button:hover {
            background-color: #0056b3;
        }
    </style>
</head>
<body>
    <div class="background">
        <div class="bubble"></div>
        <div class="bubble"></div>
        <div class="bubble"></div>
        <div class="bubble"></div>
        <div class="bubble"></div>
    </div>
    <div class="container">
        <div class="form-box">
            <h2>Reset Password</h2>
            <form action="PatientForgotPasswordServlet" method="post">
                <input type="email" name="email" placeholder="Enter Your Email" required><br>
                <input type="password" name="newpassword" placeholder="Enter New Password" required><br>
                <input type="password" name="confirmpassword" placeholder="Confirm New Password" required><br>
                <button type="submit">Reset Password</button>
            </form>
        </div>
    </div>  
</body>
</html>
