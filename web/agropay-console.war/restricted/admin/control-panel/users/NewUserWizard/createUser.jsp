<%@ page import="com.mps.security.web.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="mail" uri="pammail" %>
<%@ taglib prefix="actions" uri="mps-actions" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<actions:saveUser/>
<sql:setDataSource dataSource="jdbc/ads"/>

<%
    User creator = (User) request.getSession().getAttribute(User.SessionAttributeName);

    ServletContext context = pageContext.getServletContext();
    Boolean email_on_new_account = Boolean.valueOf(context.getInitParameter("email_on_new_account"));

    StringBuffer codebaseBuffer = new StringBuffer();
    codebaseBuffer.append(!request.isSecure() ? "http://" : "https://");
    codebaseBuffer.append(request.getServerName());
    if (request.getServerPort() != (!request.isSecure() ? 80 : 443)) {
        codebaseBuffer.append(':');
        codebaseBuffer.append(request.getServerPort());
    }
    String contextPath = context.getContextPath();
    codebaseBuffer.append(contextPath);
    pageContext.setAttribute("codebase", codebaseBuffer);
    pageContext.setAttribute("email_on_new_account", email_on_new_account);
%>

<c:if test="${email_on_new_account}">
    <sql:query var="serverData">
        select * from smtp where id = ?
        <sql:param value="1"/>
    </sql:query>
    <c:forEach items="${serverData.rows}" var="serverOptions">
        <mail:Sendmail toName="${param.first} ${param.last}" toEmail="${param.email}"
                       host="${serverOptions.smtp_server_name}" port="${serverOptions.smtp_server_port}"
                       subject="Your New UtiliPay Account" fromName="${serverOptions.display_name}"
                       fromEmail="${serverOptions.email_address}" user="${serverOptions.login_user}"
                       password="${serverOptions.login_password}">

            Dear <c:out value="${param.first}"/>,

            This is to inform you that the administrator of the UtiliPay Payment Gateway has now
            activated your new UtiliPay account.
            To login please visit:

            <c:out value="${codebase}"/>

            Your login details are:

            Username: <c:out value="${param.login}"/>
            Password: <c:out value="${param.pwd}"/>

            Please remember to change your password once you have successfully logged in.
            We hope you enjoy using UtiliPay .

            This is an automated message, please do not reply or send e-mails to this address.
        </mail:Sendmail>
    </c:forEach>
</c:if>
<script language="javascript">
    parent.next();
</script>