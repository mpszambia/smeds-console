<%@ page import=" com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<%
    boolean exists = false;
    String login = pageContext.getRequest().getParameter("login");
    User user = new User();
    try {
        user = ConsoleApplicationCore.getInstance().getUser(login);
    } catch (Exception ex) {
        ex.printStackTrace();
        user = new User();
    } finally {
        pageContext.setAttribute("usernameAvailable", !user.getActive());
    }
%>

<script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
<script language="javascript">
    <c:choose>
    <c:when test="${usernameAvailable}">
    parent.LoginNameOk();
    </c:when>
    <c:otherwise>
    var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
    alertDlg(alertPath, 'dvuExclamation', 'Login Name "<c:out value="${param.login}" />" is already in use. Please enter a different Login Name!', 0, 0, 'dvuOKOnly')
    </c:otherwise>
    </c:choose>
</script>