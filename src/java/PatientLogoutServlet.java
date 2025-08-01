import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/PatientLogoutServlet")
public class PatientLogoutServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession patientSession = request.getSession(false);
        if (patientSession != null && "Patient".equals(patientSession.getAttribute("role"))) {
            patientSession.invalidate(); 
        }
        response.sendRedirect("Patient_Login.jsp?message=Logged+out+successfully");
    }
}
