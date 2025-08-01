<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Apaji Arogya Mandir</title>
        <link rel="stylesheet" type="text/css" href="<%= request.getContextPath()%>/styles.css">
        <style>
            body {
                font-family: Arial sans-serif;
                margin: 0;
                padding: 0;
                background-color: #f5f5dc;
            }
            header {
                background-color: #2b6777;
                color: white;
                padding: 10px 20px;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            header h1 {
                margin: 0;
                font-size: 30px;
            }
            nav {
                display: flex;
                align-items: center;
            }
            nav ul {
                list-style: none;
                margin: 0;
                padding: 0;
                display: flex;
                align-items: center;
            }

            nav ul li {
                margin-left: 20px;
                position: relative;
            }
            .dropdown {
                position: absolute;
                top: 100%;
                left: 0;
                background-color: #eaf4f4;
                border: 1px solid #2b6777;
                display: none;
                flex-direction: column;
                z-index: 10;
                min-width: 150px;
            }
            nav ul li:hover .dropdown {
                display: block;
            }

            nav ul li a {
                color: white;
                text-decoration: none;
                font-size: 16px;
                padding: 5px 10px;
               
            }

            nav ul li a:hover {
                background: rgba(255,255,255,0.2);
                border-radius: 5px;
            }
            .dropdown {
                position: absolute;
                top: 100%;
                left: 0;
                background-color: #eaf4f4;
                border: 1px solid #2b6777;
                display: none;
                flex-direction: column;
                z-index: 10;
                min-width: 150px;
            }
            .dropdown a {
                color: #2b6777;
                padding: 10px 15px;
                text-decoration: none;
                font-size: 14px;
                display: block;
                
            }
            .dropdown a:hover {
                background-color: blue;
            }
            .theme-btn {
                background-color: #fff;
                color: #000;
                border: 1px solid #ccc;
                padding: 5px 10px;
                border-radius: 5px;
                cursor: pointer;
                margin-right: 10px;
            }
            .dark-mode .theme-btn {
                background-color: #333;
                color: #fff;
            }
            .hero {
                display: flex;
                flex-direction: column;
                justify-content: center;
                align-items: center;
                text-align: center;
                min-height: 50vh;
                padding: 20px;
                margin-bottom: 30px;
            }
            .hero h2 {
                font-size: 26px;
                color: #2b6777;
                margin-bottom: 40px;
            }
            .about-us-container {
                margin: 70px 50px;
                padding: 20px;
                background: white;
                border-radius: 10px;
                box-shadow: 0px 4px 8px rgba(0, 0, 0, 0.2);
            }
            .about-us-container h2 {
                font-size: 24px;
                color: #2b6777;
                margin-bottom: 20px;
            }
            .about-us-container p {
                text-align: left;
                font-size: 14px;
                color: #333;
                line-height: 1.8;
            }
            footer {
                text-align: center;
                padding: 10px;
                background-color: #2b6777;
                color: white;
                position: relative;
                bottom: 0;
                width: 100%;
            }
            .dark-mode {
                background-color: #222;
                color: white;
            }
            header.dark-mode, footer.dark-mode {
                background-color: #111;
            }
            .theme-btn {
                background-color: #fff;
                color: #000;
                border: 1px solid #ccc;
                padding: 6px 12px;
                border-radius: 8px;
                cursor: pointer;
                font-weight: bold;
                transition: background 0.3s;
            }

            .theme-btn:hover {
                background: #eee;
            }

            Hero Section
            .hero {
                display: flex;
                flex-direction: column;
                justify-content: center;
                align-items: center;
                text-align: center;
                min-height: 50vh;
                padding: 20px;
                margin-bottom: 30px;
            }

            .hero h2 {
                font-size: 28px;
                color: #2b6777;
                margin-bottom: 20px;
            }

            About Us
            .about-us-container {
                margin: 70px 50px;
                padding: 25px;
                background: white;
                border-radius: 12px;
                box-shadow: 0px 4px 10px rgba(0, 0, 0, 0.15);
            }

            .about-us-container h2 {
                font-size: 24px;
                color: #2b6777;
                margin-bottom: 15px;
            }

            .about-us-container p {
                text-align: left;
                font-size: 15px;
                color: #555;
                line-height: 1.8;
            }

            Footer
            footer {
                text-align: center;
                padding: 12px;
                background-color: #2b6777;
                color: white;
                position: relative;
                bottom: 0;
                width: 100%;
            }

            Dark Mode
            .dark-mode {
                background-color: #222;
                color: white;
            }

            .dark-mode header,
            .dark-mode footer {
                background-color: #111;
            }

            .dark-mode .about-us-container {
                background-color: #333;
                color: white;
                border: 1px solid #444;
            }

            .dark-mode .theme-btn {
                background-color: #555;
                color: white;
            }

            .dark-mode nav ul li a {
                color: white;
            }

            .dark-mode .hero h2 {
                color: white;
            }
            #system-time {
                font-size: 22px;
                font-weight: bold;
                color: #feb236;
                margin-left: 20px;
                margin-top: 20px;
            }

            .slider-container {
                position: relative;
                width: 100%;
                height: 500px;
                overflow: hidden;
                display: flex;
                justify-content: center;
                align-items: center;
                background-color: transparent;
                margin: 20px auto;
                border-radius: 10px;
            }

            .slider-container img {
                width: 100%;
                height: 100%;
                object-fit: cover;
                border-radius: 10px;
                transition: opacity 0.5s ease-in-out;
            }
            .slider-btn {
                position: absolute;
                top: 50%;
                transform: translateY(-50%);
                background-color: rgba(0, 0, 0, 0.5);
                color: white;
                border: none;
                padding: 10px 15px;
                font-size: 24px;
                cursor: pointer;
                border-radius: 5px;
                transition: background 0.3s;
            }

            .slider-btn:hover {
                background-color: rgba(0, 0, 0, 0.8);
            }

            #prevBtn {
                left: 10px;
            }

            #nextBtn {
                right: 10px;
            }

            .slider-text {
                position: absolute;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                font-size: 28px;
                font-weight: bold;
                color: white;
                background-color: rgba(0, 0, 0, 0.5);
                padding: 15px 25px;
                border-radius: 8px;
                text-align: center;
            }

        </style>
        <script>
            function updateTime() {
                const now = new Date();
                const timeString = now.toLocaleTimeString();
                document.getElementById("system-time").textContent = timeString;
            }
            setInterval(updateTime, 1000);
            document.addEventListener("DOMContentLoaded", updateTime);
        </script>


    </head>
    <body>

        <script>

            function closePopup(button) {
                button.parentElement.parentElement.remove();
            }
            document.addEventListener("DOMContentLoaded", function () {
                const themeToggleBtn = document.querySelector(".theme-btn");
                themeToggleBtn.addEventListener("click", function () {
                    document.body.classList.toggle("dark-mode");

                    // Save preference in local storage
                    if (document.body.classList.contains("dark-mode")) {
                        localStorage.setItem("theme", "dark");
                    } else {
                        localStorage.setItem("theme", "light");
                    }
                });

                // Load theme preference from local storage
                const savedTheme = localStorage.getItem("theme");
                if (savedTheme === "dark") {
                    document.body.classList.add("dark-mode");
                }
            });

            // Load saved theme preference
            if (localStorage.getItem("theme") === "dark") {
                document.body.classList.add("dark-mode");
            }

        </script>

    </body>

    <header>
        <h1>Apaji Arogya Mandir</h1>
        <nav>
            <button id="theme-toggle" class="theme-btn">Dark Mode</button>
            <ul>
                <li>
                    <a href="<%= request.getContextPath()%>/Login_Page.jsp">Login</a>
                    <div class="dropdown">
                        <a href="Admin_Login.jsp">login As Admin</a>
                        <a href="Doctor_Login.jsp">Login As Doctor</a>
                        <a href="Patient_Login.jsp">Login As Patient</a>
                    </div>
                </li>
            </ul>
        </nav>
    </header>
    <span id="system-time"></span>

    <div class="slider-container">
        <button id="prevBtn" class="slider-btn">❮</button>
        <img id="sliderImage" src="./images/slider1.jpeg" alt="Image Not Found">
        <button id="nextBtn" class="slider-btn">❯</button>
        <div class="slider-text">From Our Mandir to Your Well-Being</div>
    </div>
    <script>
        document.addEventListener("DOMContentLoaded", function () {
            var images = [
                "./images/slider1.jpeg",
                "./images/slider2.jpeg",
                "./images/SLIDER3.png"
            ];

            var index = 0;
            var sliderImage = document.getElementById("sliderImage");

            function changeImage(next = true) {
                sliderImage.style.opacity = 0; // Fade out effect
                setTimeout(() => {
                    index = next ? (index + 1) % images.length : (index - 1 + images.length) % images.length;
                    sliderImage.src = images[index]; // Change image source
                    sliderImage.style.opacity = 1; // Fade in effect
                }, 500); // Time to switch image
            }

            // Auto-slide every 2 seconds
            var slideInterval = setInterval(changeImage, 3000);

            // Navigation buttons
            document.getElementById("prevBtn").addEventListener("click", function () {
                clearInterval(slideInterval); // Stop auto-slide when manually navigating
                changeImage(false); // Show previous image
                slideInterval = setInterval(changeImage, 2000); // Restart auto-slide
            });

            document.getElementById("nextBtn").addEventListener("click", function () {
                clearInterval(slideInterval);
                changeImage(true); // Show next image
                slideInterval = setInterval(changeImage, 3000);
            });
        });

    </script>
    <div class="about-us-container">
        <h2>About Us</h2>
        <p>
            Apaji Arogya Mandir, located in Tonk, is a premier healthcare facility dedicated to providing exceptional medical care to individuals of all ages.
            With a history of unwavering commitment to excellence, we have become a trusted name in the healthcare sector, serving patients with compassion and expertise for many years.
            Our hospital is equipped with state-of-the-art infrastructure and offers a comprehensive range of services, including advanced treatments and surgeries.
            <br><br>
            Our dedicated team of highly qualified doctors, nurses, and medical professionals prioritize patient comfort and well-being, ensuring a nurturing and supportive environment for every visitor.
            We take pride in offering tailored healthcare packages to meet the diverse needs of our patients.
            Whether you require routine checkups, specialized care, or surgical procedures, Apaji Arogya Mandir provides a wide array of services designed to promote health and recovery.
            <br><br>
            Located conveniently in Tonk, our hospital is easily accessible for patients from neighboring areas.
            With a steadfast focus on quality and innovation, Apaji Arogya Mandir remains committed to delivering world-class healthcare to the community.
            <br><br>
            Join us in our mission to transform lives through compassionate care and advanced medical solutions.
        </p>
    </div>

    <footer>
        <p>&copy; 2025 Apaji Arogya Mandir. All rights reserved.</p>
    </footer>
</html>
