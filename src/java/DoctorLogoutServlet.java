import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/DoctorLogoutServlet")
public class DoctorLogoutServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession doctorSession = request.getSession(false);
        if (doctorSession != null && "Doctor".equals(doctorSession.getAttribute("role"))) {
            doctorSession.invalidate(); 
        }
        response.sendRedirect("Patient_Login.jsp?message=Logged+out+successfully");
    }
}
