<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.lafarge.qms.console.security.SessionManager" %>
<%@ page import="com.ads.lafarge.qms.persistence.security.views.Role" %>
<%@ page import="com.ads.lafarge.qms.persistence.security.views.User" %>
<%@ page import="com.mps.util.CalendarUtility" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.Date" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="adsmail" uri="adsmail" %>

<%

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    User user = new User();
    Date expiryDate = CalendarUtility.addToDate(new java.sql.Date(System.currentTimeMillis()), Calendar.MONTH, 3);

    String first = request.getParameter("first");
    String last = request.getParameter("last");
    String middle = request.getParameter("middle");
    String email = request.getParameter("email");
    String cellphone = request.getParameter("cellphone");
    String organizationId = request.getParameter("organizationId");
    String login = request.getParameter("login");
    String locationId = request.getParameter("locationId");
    String defaultRole = request.getParameter("defaultRole");
    String encryptedValue;
    encryptedValue = SessionManager.encryptPassword(request.getParameter("pwd"));

    Role assignedRole = ConsoleApplicationCore.getInstance().getRoleByCode(defaultRole);

    user.setAccountEnabled(true);
    user.setCreatedBy(currentUser.getUserId());
    user.setAccountExpiryDate(new Timestamp(expiryDate.getTime()));
    user.setAccountExpired(false);
    user.setAccountLocked(false);
    user.setLatest(true);

    user.setEmail(email);
    user.setFirstName(first);
    user.setMiddleName(middle);
    user.setOrganizationId(Integer.parseInt(organizationId));
    user.setLastName(last);
    user.setPhoneNumber(cellphone);
    user.setPassword(encryptedValue);
    user.setUsername(login);
    user.setCurrentRole(assignedRole);
    user.setLocationId(Integer.parseInt(locationId));
    user.setUserId(ConsoleApplicationCore.getInstance().createUser(user));
    ConsoleApplicationCore.getInstance().createUserProfile(request, user, user.getUserId());

    ArrayList<String> adminAddresses = new ArrayList<String>();

    StringBuffer codebaseBuffer = new StringBuffer();
    codebaseBuffer.append(!request.isSecure() ? "http://" : "https://");
    codebaseBuffer.append(request.getServerName());
    if (request.getServerPort() != (!request.isSecure() ? 80 : 443)) {
        codebaseBuffer.append(':');
        codebaseBuffer.append(request.getServerPort());
    }
    String contextPath = application.getContextPath();
    codebaseBuffer.append(contextPath);
    pageContext.setAttribute("codebase", codebaseBuffer);

    ServletContext servletContext = pageContext.getServletContext();

    String host = servletContext.getInitParameter("SMTPHost");
    String port = servletContext.getInitParameter("SMTPPort");
    String userName = servletContext.getInitParameter("Sender");
    String displayName = servletContext.getInitParameter("DisplayName");
    String password = servletContext.getInitParameter("SMTPAuthorizationCode");

    String fromEmail = "notifications@adszambia.com";

    pageContext.setAttribute("host", host);
    pageContext.setAttribute("port", port);
    pageContext.setAttribute("displayName", displayName);
    pageContext.setAttribute("userName", userName);
    pageContext.setAttribute("fromEmail", fromEmail);
    pageContext.setAttribute("password", password);
    pageContext.setAttribute("adminAddresses", adminAddresses);

%>


<adsmail:SendMail toName="${param.first} ${param.last}" toEmail="${param.email}" host="${host}" port="${port}"
                  subject="Your New QMaster Account" fromName="${displayName}" fromEmail="${fromEmail}"
                  user="${userName}" password="${password}">
    <html>
    <head>
        <meta http-equiv=Content-Type content="text/html; charset=windows-1252">
        <meta name=Generator content="Microsoft Word 15 (filtered)">
        <style>
            <!--
            /* Font Definitions */
            @font-face {
                font-family: "Cambria Math";
                panose-1: 2 4 5 3 5 4 6 3 2 4;
            }

            @font-face {
                font-family: Calibri;
                panose-1: 2 15 5 2 2 2 4 3 2 4;
            }

            /* Style Definitions */
            p.MsoNormal, li.MsoNormal, div.MsoNormal {
                margin: 0in;
                margin-bottom: .0001pt;
                font-size: 12.0pt;
                font-family: "Times New Roman", serif;
            }

            a:link, span.MsoHyperlink {
                color: #0563C1;
                text-decoration: underline;
            }

            a:visited, span.MsoHyperlinkFollowed {
                color: #954F72;
                text-decoration: underline;
            }

            .MsoChpDefault {
                font-family: "Calibri", sans-serif;
            }

            .MsoPapDefault {
                margin-bottom: 8.0pt;
                line-height: 107%;
            }

            @page WordSection1 {
                size: 8.5in 11.0in;
                margin: 1.0in 1.0in 1.0in 1.0in;
            }

            div.WordSection1 {
                page: WordSection1;
            }

            -->
        </style>
    </head>
    <body lang=EN-US link="#0563C1" vlink="#954F72">
    <div class=WordSection1>
        <p class=MsoNormal><span style='font-family:"Calibri",sans-serif'>Dear ${param.first},<br>
This is to inform you that the administrator of the QueueMaster system has now
activated your new QueueMaster account. </span></p>
        <p class=MsoNormal><span style='font-family:"Calibri",sans-serif'>To login
please visit: <a href="http://localhost/qms-console">${codebase}</a>
</span></p>
        <p class=MsoNormal><span style='font-family:"Calibri",sans-serif'><br>
Your login details are: <br>
<b>Username</b>: ${param.login} <br>
<b>Password</b>: ${param.pwd} </span></p>
        <p class=MsoNormal><span style='font-family:"Calibri",sans-serif'><br>
Please remember to change your password once you have successfully logged in. </span></p>
        <p class=MsoNormal><span style='font-family:"Calibri",sans-serif'>We hope you
enjoy using QueueMaster. </span></p>
        <p class=MsoNormal><span style='font-family:"Calibri",sans-serif'>&nbsp;</span></p>
        <p class=MsoNormal><i><span style='font-size:10.0pt;font-family:"Calibri",sans-serif'>Note:
This is an automated message, please do not reply or send e-mails to this
address.<br>
        Agility Dataflow Systems<br>
5 Beit Road, Rhodes Park<br>
Lusaka, Zambia<br>
Landline:+260.211.257.046<br>
        </span></i></p>
        <p class=MsoNormal><span style='font-family:"Calibri",sans-serif'>
        </span></p>
    </div>
    </body>
    </html>
</adsmail:SendMail>
<script type="text/javascript" language="javascript">
    parent.next();
</script>