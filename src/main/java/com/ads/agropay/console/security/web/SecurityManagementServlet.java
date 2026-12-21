package com.ads.agropay.console.security.web;

import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.console.spring.SpringAppContext;
import com.ads.agropay.console.spring.interfaces.UserLoginServiceInterface;
import com.ads.agropay.persistence.rest.resources.LocationResource;
import com.ads.agropay.persistence.rest.resources.OTPResource;
import com.ads.agropay.persistence.security.SecurityConstants;
import com.ads.agropay.persistence.security.exceptions.ActiveSessionException;
import com.ads.agropay.persistence.security.exceptions.AuthenticationException;
import com.ads.agropay.persistence.security.exceptions.SessionCreationException;
import com.ads.agropay.persistence.security.views.LoginAttempt;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.security.views.UserOTP;
import com.ads.agropay.persistence.views.RestResponse;
import com.ads.agropay.persistence.views.enums.SystemAccessType;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import jakarta.servlet.ServletConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.ArrayList;


/**
 * Created by IntelliJ IDEA.
 * User: marcus
 * Date: Feb 24, 2009
 * Time: 3:17:40 PM
 * Purpose:
 */

public class SecurityManagementServlet extends HttpServlet {

    private static final Logger log = LoggerFactory.getLogger(SecurityManagementServlet.class.getName());

    public static final String otpGenerationCall = "/security/otp";
    public static final String loginCall = "/security/login";
    public static final String logOutCall = "/security/logout";
    public static final String invalidateSessionCall = "/security/invalidate";
    public static final String addUserCall = "/security/addUser";
    public static final String editUserCall = "/security/editUser";
    public static final String deactivateUserCall = "/security/deactivateUser";
    public static String applicationName = "";

    private String loginHomeUser;
    private String applicationHome;
    private String logOutPage;
    private String loginPage;
    private String otpPage;

    private int unsuccessfulAttempts;
    private int maxAttempt;

    private UserLoginServiceInterface userLoginService;

    private SessionManager sessionManager;

    private LocationResource locationResource;


    public SecurityManagementServlet() {

    }

    @Override
    public void init(ServletConfig servletConfig) throws ServletException {
        log.info("SecurityManagementServlet.init");
        super.init(servletConfig);
        if (servletConfig != null) {
            //initiate forwarding pages
            loginHomeUser = servletConfig.getInitParameter("loginHomeUser");
            applicationHome = servletConfig.getInitParameter("applicationHome");
            loginPage = servletConfig.getInitParameter("loginPage");
            otpPage = servletConfig.getInitParameter("otpPage");
            logOutPage = servletConfig.getInitParameter("logOutPage");
            if (logOutPage == null) logOutPage = loginPage;
            applicationName = servletConfig.getInitParameter("applicationName");
            userLoginService = (UserLoginServiceInterface) SpringAppContext.getApplicationContext().getBean("userLoginServiceBean");
            sessionManager = (SessionManager) SpringAppContext.getApplicationContext().getBean("sessionManager");
            locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
        }
    }


    protected void service(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        log.info("SecurityManagementServlet.service");
        boolean activeSession = false;
        boolean otpOutcome = false;
        String methodCall = request.getRequestURI();
        if(methodCall.contains(otpGenerationCall)){
            try{
                otpOutcome = this.generateUserOTP(request);
            }catch(Throwable throwable){
                throwable.printStackTrace();
            }
        }else if (methodCall.contains(loginCall)) {
            try {
                this.loginUser(request);
                activeSession = false;
                //then forward on to next page after this, which is the main dashboard
            } catch (ActiveSessionException ase) {
                activeSession = true;
                log.error(ase.getMessage());
            } catch (SessionCreationException | AuthenticationException e) {
                e.printStackTrace();
            }
        } else if (methodCall.contains(logOutCall)) {
            this.logOutUser(request);
        }
        //then move to target page
        this.forwardToTargetPage(methodCall, request, response, activeSession);
    }

    private boolean generateUserOTP(HttpServletRequest request) throws AuthenticationException, SessionCreationException {
        log.info("SecurityManagementServlet.generateUserOTP");
        String userName = request.getParameter("username");
        User currentUser = userLoginService.getUserByUserName(userName);
        boolean generated = false;
        String otp = "";
        if(currentUser!=null && currentUser.isValidUser()) {
            //generate an OTP for this user
            String phoneNumber = currentUser.getPhoneNumber();
            SystemAccessType systemAccessType = SystemAccessType.USER;
            OTPResource otpResource = ConsoleApplicationCore.getInstance().getOtpResource();
            RestResponse<UserOTP> restResponse =  otpResource.generateOTP(phoneNumber,systemAccessType.getType());
            generated = restResponse.isSuccess();
            if(generated){
                otp = restResponse.getPayload().getOtpNumber();
                currentUser.setPassword(otp);
                // Dev/test sign-in relies on the session starting here (no SMS sender in this environment).
                // Security review item: in production the session should start only after the code is entered.
                sessionManager.createSession(request, currentUser);
            }
            log.info("OTP generation for user [{}]: success={}, message={}", userName, restResponse.isSuccess(), restResponse.getMessage());
        }else{
            throw new AuthenticationException("Unknown user ["+userName+"].");
        }
        return generated;
    }

    /**
     * @param request
     */
    private void loginUser(HttpServletRequest request) throws AuthenticationException, ActiveSessionException, SessionCreationException, AuthenticationException {
        long start = System.currentTimeMillis();
        String userName, pwd = null;
        pwd = request.getParameter("password");
        userName = request.getParameter("username");
        log.info("SecurityManagementServlet.loginUser [" + userName + "]");
        User validUser = this.authenticateUser(request);
        if (validUser != null) {
            if (validUser.isAccountLocked()) {
                //User account is locked
                //create the session for the user
                sessionManager.createSession(request, validUser);
            } else if (validUser.isValidUser()) {
                ArrayList<LoginAttempt> failedAttempts = userLoginService.getUnsuccessfulLoginAttempts(validUser.getUserName());
                if (failedAttempts != null && failedAttempts.size() > 0) {
                    userLoginService.deActivateLoginAttempts(validUser.getUserName());
                }
                //create the session for the user
                sessionManager.createSession(request, validUser);
            } else {
                String lockUserAccounts = getServletContext().getInitParameter("LockUserAccounts");
                lockUserAccounts = (lockUserAccounts != null) ? lockUserAccounts : "1";
                /**
                 * Lock user account
                 */
                pwd = SessionManager.encryptPassword(pwd);
                lockUserAccount(request, pwd, userName, validUser, lockUserAccounts);
            }
        }
        long end = System.currentTimeMillis();
        long processingTime = end - start;
        log.info("loginUser() processing time for [" + userName + "] = " + processingTime + " ms.");
    }

    private void lockUserAccount(HttpServletRequest request, String pwd, String userName, User validUser, String lockUserAccounts) {
        log.info("SecurityManagementServlet.lockUserAccount["+userName+","+lockUserAccounts+"]");
        try {
            /*BeanFactory ourFactory = BeanFactory.getInstance();
            UserInterface userBean = (UserInterface) ourFactory.getBean(UserBean.class);
            LoginAttemptInterface loginAttemptBean = (LoginAttemptInterface) ourFactory.getBean(LoginAttemptBean.class);*/
            if (lockUserAccounts.equals(SecurityConstants.LOCK_USER_ACCOUNTS_TRUE)) {
                LoginAttempt loginAttempt = new LoginAttempt();
                User user = userLoginService.getUserByUserName(userName);
                long loginAttemptId = -1;
                loginAttempt.setAttemptId(loginAttemptId);
                loginAttempt.setUsername(userName);
                loginAttempt.setPwd(pwd);
                loginAttempt.setActive(true);
                if (user != null && user.getUserId() > 1) {
                    loginAttempt.setAttemptError(SecurityConstants.BAD_PASSWORD);
                    log.info(" ***** BAD PASSWORD **** ");
                } else {
                    loginAttempt.setAttemptError(SecurityConstants.BAD_USERNAME);
                    log.info(" ***** BAD USERNAME **** ");
                }
                unsuccessfulAttempts = userLoginService.getUnsuccessfulLoginAttemptsCount(userName);
                unsuccessfulAttempts++;
                String loginAttemptLimit = getServletContext().getInitParameter("LoginAttemptLimit");
                loginAttemptLimit = (loginAttemptLimit != null && !loginAttemptLimit.trim().equals("")) ? loginAttemptLimit : "0";
                maxAttempt = Integer.parseInt(loginAttemptLimit.trim());
                if (unsuccessfulAttempts <= maxAttempt) {
                    loginAttempt.setAttemptCount(unsuccessfulAttempts);
                    loginAttempt.setAttemptTime(new Timestamp(System.currentTimeMillis()));
                    userLoginService.createLoginAttempt(loginAttempt);
                }
                if (loginAttempt.getAttemptError().trim().equalsIgnoreCase(SecurityConstants.BAD_PASSWORD) && unsuccessfulAttempts >= maxAttempt) {
                    userLoginService.lockUserAccount(user);
                    /**
                     * Notify user and administrator about that the account has been locked
                     *
                     */
                    sendAccountLockedNotification(request, user, loginAttempt);
                }
            }

        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }

    /**
     * @param request
     * @param validUser
     * @param loginAttempt
     */
    private void sendAccountLockedNotification(HttpServletRequest request, User validUser, LoginAttempt loginAttempt) {
        log.info("SecurityManagementServlet.sendAccountLockedNotification");
/*

        Session session;
        Connection connection;
        Statement statement;
        ResultSet resultSet;
        String host = getServletContext().getInitParameter("SMTPHost");
        String port = getServletContext().getInitParameter("SMTPPort");
        String sender = getServletContext().getInitParameter("Sender");
        String displayName = getServletContext().getInitParameter("DisplayName");
        // Mail account code: WildFly system property smeds.smtp.authorization (kept out of the repository)
        String password = System.getProperty("smeds.smtp.authorization",
                getServletContext().getInitParameter("SMTPAuthorizationCode"));

        SMTPSetup smtpSetup = new SMTPSetup();
        smtpSetup.setHost(host);
        smtpSetup.setPort(port);
        smtpSetup.setUsername(sender);
        smtpSetup.setDisplayName(displayName);
        smtpSetup.setPassword(password);

        ArrayList<String> to = new ArrayList<String>();
        ArrayList<String> bcc = new ArrayList<String>();

        session = null;
        connection = null;
        statement = null;
        resultSet = null;

        String userQuery = " SELECT u.firstName,u.lastName,u.email FROM users u " +
                " JOIN user_roles ur on u.userId = ur.userId " +
                " JOIN roles r on ur.roleId = r.roleId " +
                " where r.roleId = 1 " +
                " AND u.active=true " +
                " AND u.latest = true " +
                " AND username NOT IN('system1')";

        try {


            connection = DatabaseConnector.getConnection();
            statement = connection.createStatement();
            resultSet = statement.executeQuery(userQuery);

            String firstName = "";
            String lastName = "";
            String email = "";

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
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMM, d yyyy HH:mm");

        String ipAddress = "";
        String hostName = "";
        ipAddress = request.getRemoteHost();
        try {
            InetAddress ad = InetAddress.getByName(ipAddress);
            hostName = ad.getHostName();
        } catch (UnknownHostException e) {
            e.printStackTrace();
        }

        String svrHostName = "";
        String svrIPAddress = "";
        try {
            InetAddress i = InetAddress.getLocalHost();
            svrHostName = i.getHostName();
            svrIPAddress = i.getHostAddress();
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        to.add(validUser.getFirstName() + " " + validUser.getLastName() + "<" + validUser.getEmail() + ">");
        String subject = "Kwacha Mover User Account Lock";



        String body = "This is an automated email. The user account below has been locked.<br><br><b>Username:</b> " + validUser.getUserName() +
                "<br><b>Time:</b> " + dateTimeFormat.format(new Timestamp(System.currentTimeMillis())) +
                "<br><b>Location:</b> " + ipAddress +
                "<br><b>Machine Name:</b> " + hostName +
                "<br><b>Server Instance:</b>" + svrHostName + "(" + svrIPAddress + ")" +
                "<br><br>NB:Please do not reply to this email.";

        Email email = new Email();
        email.setMailTo(to);
        email.setMailToBCC(bcc);
        email.setSubject(subject);
        email.setBody(body);

        try {
            Mailer mailer = new Mailer(smtpSetup.getHost(), smtpSetup.getPort(), smtpSetup.getUsername(), smtpSetup.getDisplayName(), smtpSetup.getPassword());
            mailer.sendMail(email);

            System.out.println("*** Account[" + validUser.getUserName() + "] lock notification sent");
        } catch (MessagingException ex) {
            ex.printStackTrace();
        }*/
    }

    /**
     * @param request
     */
    private void logOutUser(HttpServletRequest request) {
        log.info("SecurityManagementServlet.logOutUser");
        sessionManager.invalidateSession(request);
    }

    /**
     * @param request
     * @return
     */
    private User authenticateUser(HttpServletRequest request) throws AuthenticationException, ActiveSessionException {
        log.info("SecurityManagementServlet.authenticateUser");
        User user = null;
        String pwd = request.getParameter("password");
        String username = request.getParameter("username");
        if (pwd != null && username != null) {
            if (userLoginService.isUserLoggedIn(username)) {
                sessionManager.deRegisterSession(username);
            }
            user = userLoginService.authenticateUser(username, pwd);
        } else {
            user = null;
        }
        return user;
    }

    private User getSessionUser(HttpServletRequest request) {
        log.info("SecurityManagementServlet.getSessionUser");
        User user = null;
        HttpSession session = request.getSession(false);
        if (session != null) {
            user = (User) session.getAttribute(User.SessionAttributeName);
        }
        return user;
    }
    /**
     * Determines where to send the user to given the user's request
     *
     * @param methodCall
     * @param request
     * @param response
     * @param activeSession
     */
    private void forwardToTargetPage(String methodCall, HttpServletRequest request, HttpServletResponse response, boolean activeSession) {
        log.info("SecurityManagementServlet.forwardToTargetPage");
        String targetPage = "";
        if(methodCall.contains(otpGenerationCall)){
            targetPage = this.otpPage;
        }else if (methodCall.contains(loginCall)) {
            User user = getSessionUser(request);
            if (user != null && user.isValidUser() && !user.isAccountLocked() && !activeSession) {
                targetPage = this.applicationHome;
            } else if (activeSession) {
                //invalid user
                targetPage = this.loginPage + "?error=This+username+has+an+active+session+on+the+system.";
            } else {
                targetPage = this.loginPage + "?error=Invalid+username+or+password.";
            }
        } else if (methodCall.contains(logOutCall)) {
            targetPage = this.logOutPage;
        }
        try {
            String contextPath = request.getContextPath();
            response.sendRedirect(contextPath + targetPage);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

}
