<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<html>
<head>
    <title>New User</title>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript">
        var barr = new Array("newuserwizard");
        window.onunload = new Function("closeWins();");

        function window

        .onload()
        {
            <%--         launchWin(550,400,"NewUserWizard/Step1.jsp",0, window);--%>
        }
    </script>
</head>
<body>
</body>
</html>