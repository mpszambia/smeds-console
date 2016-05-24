<%@ page import="com.mps.transfers.domain.business.FundsController" %>
<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.security.SecurityConstants" %>
<%@ page import="com.mps.transfers.security.web.business.PasswordGenerator" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.util.CalendarUtility" %>
<%@ page import="com.mps.util.mail.Email" %>
<%@ page import="com.mps.util.mail.Mailer" %>
<%@ page import="com.mps.util.mail.SMTPSetup" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Calendar" %>


<%
    String userId = request.getParameter("id");
    try {

        SecurityController securityController = SecurityController.getInstance();

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        User user = securityController.getUserById(Long.valueOf(userId));

        ServletContext servletContext = pageContext.getServletContext();

        String pwdType = servletContext.getInitParameter("PasswordType");
        String pwdLength = servletContext.getInitParameter("PasswordLength");
        String pinLength = servletContext.getInitParameter("PINLength");

        pwdType = (pwdType != null) ? pwdType.trim() : SecurityConstants.PRINTABLE_ASCII;
        pwdLength = (pwdLength != null) ? pwdLength.trim() : SecurityConstants.DEFAULT_PWD_LENGTH;

        String pwd = PasswordGenerator.generatePassword(pwdType, pwdLength);
        String encryptedPwd = SessionManager.encryptPassword(pwd);

        String pin = PasswordGenerator.generatePassword(SecurityConstants.NUMERIC, pinLength);
        String encryptedPin = SessionManager.encryptPassword(pin);

        Integer expiryPeriod = Integer.valueOf(servletContext.getInitParameter("passwordExpiryPeriod"));
        java.util.Date expiryDate = CalendarUtility.addToDate(new java.sql.Date(System.currentTimeMillis()), Calendar.MONTH, expiryPeriod);

//        long userRecordId = -1;
//        user.setUserRecordId(userRecordId);
        user.setPwd(encryptedPwd);
        user.setPin(encryptedPin);
        user.setPwdExpiryDate(new Timestamp(System.currentTimeMillis()));
        user.setCreationDate(new Timestamp(System.currentTimeMillis()));
        user.setCreatedBy(currentUser.getUserId());
        user.setPwdExpired(true);
        user.setActive(true);
        user.setLocked(false);
        user.setLatest(true);
        securityController.updateUser(user);

        securityController.deactivateUserLoginAttempts(user.getUserName());


        if (user.isAssignedConsultant()) {
            FundsController.getInstance().createCashBox(user, currentUser.getUserId());
        }

        /**
         * Notify user and administrator about that the account has been locked
         *
         */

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
        ArrayList<String> to_admins = new ArrayList<String>();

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

            String firstName = "";
            String lastName = "";
            String email = "";

            while (resultSet.next()) {
                firstName = resultSet.getString("firstName");
                lastName = resultSet.getString("lastName");
                email = resultSet.getString("email");

                to_admins.add(firstName + " " + lastName + "<" + email + ">");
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

        String hostName = "";
        String ipAddress = "";
        try {
            java.net.InetAddress i = java.net.InetAddress.getLocalHost();
            hostName = i.getHostName();
            ipAddress = i.getHostAddress();
        } catch (Exception ex) {
            ex.printStackTrace();
        }
        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMM, d yyyy HH:mm");
        Calendar now = Calendar.getInstance();

        to.add(user.getFirstName() + " " + user.getLastName() + "<" + user.getEmail() + ">");
        String subject = "QueueMaster User Account Reset";
        String body = "This is an automated email. The user account below has been reset. Please take note of the credentials." +
                "<br><br><b>Username:</b> " + user.getUserName() +
                "<br><b>Password:</b>" + pwd;
        if (user.isMobileEnabled()) {
            body += "<br><b>Pin:</b>" + pin;
        }

        body += "<br><b>Reset Time:</b> " + dateTimeFormat.format(now.getTime()) +
                "<br><b>Server Instance:</b>" + hostName + "(" + ipAddress + ")" +
                "<br><br><font color = \"red\">NB: This a one-time-use password. You will be required to reset the password on logon.</font>" +
                "<br><br>Please do not reply to this email.";
        String body_admin = "This is an automated email. The user account below has been reset." +
                "<br><br><b>Username:</b> " + user.getUserName() +
                "<br><b>Reset Time:</b> " + dateTimeFormat.format(now.getTime()) +
                "<br><b>Server Instance:</b>" + hostName + "(" + ipAddress + ")" +
                "<br><br>NB:Please do not reply to this email.";

        Email email = new Email();
        email.setMailTo(to);
        email.setSubject(subject);
        email.setBody(body);

        Email adminEmail = new Email();
        adminEmail.setMailTo(to_admins);
        adminEmail.setSubject(subject);
        adminEmail.setBody(body_admin);


        try {
            Mailer mailer = new Mailer(smtpSetup.getHost(), smtpSetup.getPort(), smtpSetup.getUsername(), smtpSetup.getDisplayName(), smtpSetup.getPassword());

            mailer.queueMessage(email);
            mailer.queueMessage(adminEmail);
            mailer.processesMessages();

            System.out.println("*** Account[" + user.getUserName() + "] lock notification sent");
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        pageContext.setAttribute("userId", user.getUserId());
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>