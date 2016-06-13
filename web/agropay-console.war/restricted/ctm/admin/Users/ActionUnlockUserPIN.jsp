<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.util.mail.Email" %>
<%@ page import="com.mps.util.mail.Mailer" %>
<%@ page import="com.mps.util.mail.SMTPSetup" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="javax.mail.MessagingException" %>
<%@ page import="java.net.InetAddress" %>
<%@ page import="java.net.UnknownHostException" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Calendar" %>

<%
    String userId = request.getParameter("id");
    String locked = request.getParameter("locked");
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    User user = new User();
    try {

        SecurityController securityController = SecurityController.getInstance();

        locked = (locked == null || locked.trim().equals("") ? "false" : locked);


        user = securityController.getUserById(Long.valueOf(userId));
        user.setPinLocked(Boolean.valueOf(locked));
        user.setCreationDate(new Timestamp(System.currentTimeMillis()));
        user.setCreatedBy(currentUser.getUserId());
        user.setLatest(true);
        securityController.updateUser(user);

        securityController.deactivateUserLoginAttempts(user.getUserName());

        /**
         * Notify user and administrator about that the account has been locked
         *
         */

        ServletContext servletContext = pageContext.getServletContext();

        String host = servletContext.getInitParameter("SMTPHost");
        String port = servletContext.getInitParameter("SMTPPort");
        String sender = servletContext.getInitParameter("Sender");
        String displayName = servletContext.getInitParameter("DisplayName");
        String password = servletContext.getInitParameter("SMTPAuthorizationCode");

        SMTPSetup smtpSetup = new SMTPSetup();
        smtpSetup.setHost(host);
        smtpSetup.setPort(port);
        smtpSetup.setUsername(sender);
        smtpSetup.setDisplayName(displayName);
        smtpSetup.setPassword(password);

        ArrayList<String> to = new ArrayList<String>();
        ArrayList<String> bcc = new ArrayList<String>();

        Session hbmSession = null;
        Connection connection = null;
        Statement statement = null;
        ResultSet resultSet = null;


        String userQuery = "SELECT u.firstName,u.lastName,u.email FROM users u " +
                "JOIN user_roles ur on u.userId = ur.userId " +
                "JOIN roles r on ur.roleId = r.roleId " +
                "where r.roleId = 1 " +
                "AND u.active=true " +
                "AND u.latest = true " +
                "AND username NOT IN('system1')";

        try {
            hbmSession = DatabaseConnector.getSession();
            connection = hbmSession.connection();
            statement = connection.createStatement();
            resultSet = statement.executeQuery(userQuery);

            String firstName;
            String lastName;
            String email;

            while (resultSet.next()) {
                firstName = resultSet.getString("firstName");
                lastName = resultSet.getString("lastName");
                email = resultSet.getString("email");

                bcc.add(firstName + " " + lastName + "<" + email + ">");
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        } finally {
            try {
                if (resultSet != null)
                    resultSet.close();
                if (statement != null)
                    statement.close();
                if (connection != null)
                    connection.close();
                if (hbmSession != null)
                    hbmSession.close();

            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMM, d yyyy HH:mm");
        Calendar now = Calendar.getInstance();

//        String ipAddress = "";
        String hostName = "";
//        ipAddress = request.getRemoteHost();
        try {
            InetAddress address = InetAddress.getLocalHost();
//            InetAddress ad = InetAddress.getByName(ipAddress);
            hostName = address.getHostName();
        } catch (UnknownHostException e) {
            e.printStackTrace();
        }


        to.add(user.getFirstName() + " " + user.getLastName() + "<" + user.getEmail() + ">");
        String subject = "QueueMaster User PIN " + (user.isPinLocked() ? "Lock" : "Unlock");
        String body = "This is an automated email. The user PIN below has been " + (user.isPinLocked() ? "locked" : "unlocked") + ".<br>" +
                "<table>" +
                "<tr><td><b>Username</b></td><td>" + user.getUserName() + "</td></tr>" +
                "<tr><td><b>PIN</b></td><td>" + user.getServiceNumber() + "</td></tr>" +
                "<tr><td><b>Time</b></td><td>" + dateTimeFormat.format(now.getTime()) + "</td></tr>" +
                "<tr><td><b>Operator</b></td><td>" + currentUser.getFirstName() + " " + currentUser.getLastName() + "</td></tr>" +
                "<tr><td><b>Server</b></td><td>" + hostName + "</td></tr>" +
                "</table>";

        Email email = new Email();
        email.setMailTo(to);
        email.setMailToBCC(bcc);
        email.setSubject(subject);
        email.setBody(body);

        try {
            Mailer mailer = new Mailer(smtpSetup.getHost(), smtpSetup.getPort(), smtpSetup.getUsername(), smtpSetup.getDisplayName(), smtpSetup.getPassword());
            mailer.sendMail(email);

            System.out.println("*** PIN[" + user.getServiceNumber() + "] lock notification sent");
        } catch (MessagingException ex) {
            ex.printStackTrace();
        }

        pageContext.setAttribute("userId", user.getUserId());
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>

<script>

    parent.reloadUser(${param.id});

</script>