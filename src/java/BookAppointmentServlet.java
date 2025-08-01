import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Properties;
import javax.mail.Authenticator;
import javax.mail.Message;
import javax.mail.MessagingException;
import javax.mail.PasswordAuthentication;
import javax.mail.Session;
import javax.mail.Transport;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/BookAppointment")
public class BookAppointmentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendRedirect("Appointment_Form.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession sessionPatient = request.getSession(false);
        if (sessionPatient == null || !"Patient".equals(sessionPatient.getAttribute("role"))) {
            response.sendRedirect("Patient_Login.jsp");
            return;
        }
        String doctorName = request.getParameter("doctorName");
        String patientName = request.getParameter("patientName");
        String patientEmail = request.getParameter("email");
        String collegeId = request.getParameter("collegeId");
        String hostel = request.getParameter("hostel");
        String patientClass = request.getParameter("studentClass");
        String bloodGroup = request.getParameter("bloodGroup");
        String contact = request.getParameter("contactNumber");
        String appointmentDate = request.getParameter("appointmentDate");
        String timeSlot = request.getParameter("timeSlot");

        if (doctorName == null || doctorName.trim().isEmpty()
                || patientName == null || patientName.trim().isEmpty()
                || patientEmail == null || patientEmail.trim().isEmpty()
                || collegeId == null || collegeId.trim().isEmpty()
                || hostel == null || hostel.trim().isEmpty()
                || patientClass == null || patientClass.trim().isEmpty()
                || bloodGroup == null || bloodGroup.trim().isEmpty()
                || contact == null || contact.trim().isEmpty()
                || appointmentDate == null || appointmentDate.trim().isEmpty()
                || timeSlot == null || timeSlot.trim().isEmpty()) {

            // Send an error response if validation fails
            response.getWriter().println("Error: All fields are required. Please fill out all fields.");
            return;
        }

        try {
            // Database connection
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/mmm", "root", "admin");

            String emailCheckQuery = "SELECT email FROM patient WHERE email = ?";
            PreparedStatement emailCheckStmt = conn.prepareStatement(emailCheckQuery);
            emailCheckStmt.setString(1, patientEmail);
            ResultSet rs = emailCheckStmt.executeQuery();

            if (!rs.next()) {
                response.getWriter().println("Error: Patient email does not exist in the database.");
                rs.close();
                emailCheckStmt.close();
                conn.close();
                return;
            }
            rs.close();
            emailCheckStmt.close();

            String checkDuplicateQuery = "SELECT * FROM appointment WHERE email = ? AND doctorName = ? AND appointmentDate = ? AND timeSlot = ?";
            PreparedStatement checkStmt = conn.prepareStatement(checkDuplicateQuery);
            checkStmt.setString(1, patientEmail);
            checkStmt.setString(2, doctorName);
            checkStmt.setString(3, appointmentDate);
            checkStmt.setString(4, timeSlot);
            ResultSet duplicateRs = checkStmt.executeQuery();

            if (duplicateRs.next()) {
                // Appointment already exists
                response.getWriter().println("Error: You have already booked an appointment with Dr. " + doctorName + " on " + appointmentDate + " at " + timeSlot + ".");
                duplicateRs.close();
                checkStmt.close();
                conn.close();
                return;
            }
            duplicateRs.close();
            checkStmt.close();

            String query = "INSERT INTO appointment (doctorName, patientName, email, collegeId, hostel, class, bloodGroup, contact, appointmentDate, timeSlot) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, doctorName);
            ps.setString(2, patientName);
            ps.setString(3, patientEmail);
            ps.setString(4, collegeId);
            ps.setString(5, hostel);
            ps.setString(6, patientClass);
            ps.setString(7, bloodGroup);
            ps.setString(8, contact);
            ps.setString(9, appointmentDate);
            ps.setString(10, timeSlot);

            int rowsInserted = ps.executeUpdate();

            if (rowsInserted > 0) {

                EmailService emailService = new EmailService();
                emailService.processAppointment(doctorName, patientName, patientEmail, appointmentDate, timeSlot);

                response.getWriter().println("Appointment booked successfully");
            } else {
                response.getWriter().println("Failed to book the appointment.");
            }
            ps.close();
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("An error occurred: " + e.getMessage());
        }
    }

    public class EmailService {

        private static final String SENDER_EMAIL = "shanvikumari2001@gmail.com";
        private static final String SENDER_PASSWORD = "goga gsyw fwdi wmrk";

        private Session createEmailSession() {
            Properties props = new Properties();
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.host", "smtp.gmail.com");
            props.put("mail.smtp.port", "587");
            props.put("mail.smtp.auth", "true");

            return Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(SENDER_EMAIL, SENDER_PASSWORD);
                }
            });
        }

        public void processAppointment(String doctorName, String patientName, String patientEmail, String appointmentDate, String timeSlot) {
            String doctorEmail = getDoctorEmailByName(doctorName);
            if (doctorEmail == null) {
                System.out.println("Doctor email not found for: " + doctorName);
                return;
            }

            String messagePatient = "Dear " + patientName + ",\n\nYour appointment is confirmed.\nDate: " + appointmentDate + "\nTime Slot: " + timeSlot + "\n\nRegards,\nApaji Aarogya Mandir";
            String messageDoctor = "Dear Dr. " + doctorName + ",\n\nA new appointment has been booked.\nPatient: " + patientName + "\nDate: " + appointmentDate + "\nTime Slot: " + timeSlot + "\n\nRegards,\nApaji Aarogya Mandir";

            sendEmail(patientEmail, "Appointment Confirmation", messagePatient);
            sendEmail(doctorEmail, "New Appointment Notification", messageDoctor);
            storeNotificationInDatabase(patientName, patientEmail, doctorName, doctorEmail, messagePatient, messageDoctor, appointmentDate, timeSlot);
        }

        private void sendEmail(String recipient, String subject, String content) {
            try {
                Session session = createEmailSession();
                Message message = new MimeMessage(session);
                message.setFrom(new InternetAddress(SENDER_EMAIL));
                message.setRecipient(Message.RecipientType.TO, new InternetAddress(recipient));
                message.setSubject(subject);
                message.setText(content);
                Transport.send(message);
            } catch (MessagingException e) {
                e.printStackTrace();
            }
        }

        private void storeNotificationInDatabase(String patientName, String patientEmail, String doctorName, String doctorEmail, String messagePatient, String messageDoctor, String appointmentDate, String timeSlot) {
            try {
                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");
                String query = "INSERT INTO notification (patientName, patientEmail, doctorName, doctorEmail, messagePatient, messageDoctor, appointmentDate, timeSlot) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
                PreparedStatement ps = conn.prepareStatement(query);
                ps.setString(1, patientName);
                ps.setString(2, patientEmail);
                ps.setString(3, doctorName);
                ps.setString(4, doctorEmail);
                ps.setString(5, messagePatient);
                ps.setString(6, messageDoctor);
                ps.setString(7, appointmentDate);
                ps.setString(8, timeSlot);
                ps.executeUpdate();
                ps.close();
                conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        private String getDoctorEmailByName(String doctorName) {
            String doctorEmail = null;
            try {
                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/mmm", "root", "admin");
                String query = "SELECT email FROM doctor WHERE name = ?";
                PreparedStatement ps = conn.prepareStatement(query);
                ps.setString(1, doctorName);
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    doctorEmail = rs.getString("email");
                }
                rs.close();
                ps.close();
                conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
            return doctorEmail;
        }
    }
}
