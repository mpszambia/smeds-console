<%@ page import="java.util.Date" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<html>
<head>
    <title>Supported Browsers</title>
    <link rel="shortcut icon" href="<c:url value="/images/icons/favicon.ico"/>">
    <link rel="icon" type="image/gif" href="<c:url value="/images/icons/favicon.ico"/>">
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">

    <%
        Date now = new Date(System.currentTimeMillis());
        pageContext.setAttribute("now", now);
    %>
    <script language="javascript">
        alert('hello from browser detection');
    </script>
</head>

<style>
    body {
        margin: 50px
    }

    div {
        font: 12px Verdana, Arial, sans-serif;
        margin-left: 4px;
        margin-right: 4px;
        color: black
    }
</style>

<body>
<div>
    This version of <%=pageContext.getServletContext().getInitParameter("applicationName")%> requires one of the following browsers:<br>

    <ul>
        <li>Mozilla Firefox (recommended)</li>
        <li>Google Chrome</li>
        <br></ul>

    <a href="https://www.mozilla.org/en-US/firefox/new/">Download and install</a> the latest version of
    Mozilla Firefox for full application compatibility.<br>
    &nbsp;<br>
</div>

<div style="font-size:8pt; padding-bottom: 10px" align="center">Copyright &copy; <fmt:formatDate value="${now}"
                                                                                                 pattern="yyyy"/>
    Agility Dataflow Systems Ltd. All Rights Reserved.
</div>

</body>
</html>
