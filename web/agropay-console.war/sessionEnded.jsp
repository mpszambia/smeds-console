<%@ page import="java.sql.Date" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="security" uri="ads-security" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<head>
    <title>ADS - Agropay Information Management System - Session Ended</title>
    <link rel=stylesheet href="<c:url value="/css/login.css"/>" type="text/css">
    <link rel="shortcut icon" href="<c:url value="/images/icons/icon-image-rounded.png"/>">
    <link rel="icon" type="image/gif" href="<c:url value="/images/icons/icon-image-rounded.png"/>">
    <script>
        function sdown(el) {
            el.style.position = "relative";
            el.style.top = "1px";
            el.style.left = "1px";
        }

        function sup(el) {
            el.style.position = "relative";
            el.style.top = "0px";
            el.style.left = "0px";
        }
    </script>
</head>
<%
    String version = pageContext.getServletContext().getInitParameter("Version");
    pageContext.setAttribute("version", version);
%>
<BODY leftmargin="0" topmargin="0" marginwidth="0" marginheight="0" bgcolor="#FFFFFF">
<table width="100%" height="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td align="center" valign="middle">
            <table width="400" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td width="100%" valign="middle" style="padding-right:20px">
                        <%--<img src="<c:url value="/images/clients/fnb-logo.jpg"/>" align="right"
                             alt="First National Bank" title="First National Bank">--%>
                        <img src="<c:url value="/images/agropay-logo.png"/>" align="right"
                             alt="AgroPay~Agri-Intelligence" title="">
                       <%-- <img src="<c:url value="/images/clients/cargill.gif"/>" align="right"
                             alt="Cargill" title="Cargill">
                        <img src="<c:url value="/images/clients/nwk-logo.png"/>" align="right"
                             alt="NWK Service" title="NWK">--%>
                    </td>
                    <td>
                        <div align="center"><img src="<c:url value="/images/softspacer.gif"/>" width="12" height="391"
                                                 align="right"></div>
                    </td>
                    <td width="100%" style="padding-left:20px">
                        <table width="400" border="1" height="198" bgcolor="#EFEFEF" bordercolor="#C1CFC1"
                               cellpadding="10" cellspacing="0" align="left">
                            <tr>
                                <td height="72">
                                    <table width="100%" border="0" cellspacing="0" cellpadding="10">
                                        <tr>
                                            <td style="border-bottom: 2px #CCCCCC solid">
                                                <div align="center"><b><font color="#666666" size="2"
                                                                             face="Verdana, Arial, Helvetica, sans-serif">Session
                                                    Ended</font></b></div>
                                            </td>
                                        </tr>
                                    </table>
                                    <br>
                                    <br>
                                    <table width="100%" border="0" cellspacing="0" cellpadding="0">
                                        <tr>
                                            <td>
                                                <font color="#666666">
                                                    <ul>
                                                        <c:choose>
                                                            <c:when test="${param.signout == 'true'}">
                                                                <li>Your session was successfully closed and you have
                                                                    been securely signed out of
                                                                        <%=pageContext.getServletContext().getInitParameter("applicationName")%>.<br><br>
                                                                </li>
                                                                <li>It is safe to close your browser window.<br><br>
                                                                </li>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <li>You have been signed out because your session has
                                                                    expired.<br><br></li>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </ul>
                                                </font>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%" border="0" cellspacing="0" cellpadding="0">
                                        <tr>
                                            <td>
                                                <div align="center"><img onmousedown="sdown(this);"
                                                                         onmouseleave="sup(this);"
                                                                         onmouseup="sup(this);" style="cursor: hand"
                                                                         src="<c:url value="/images/modIcons/lock_ok_48.png"/>"
                                                                         onClick="document.location.replace('index.jsp')">
                                                </div>
                                            </td>
                                        </tr>
                                    </table>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <br>
            <br>
        </td>
    </tr>
    <tr>
        <%
            String applicationName = pageContext.getServletContext().getInitParameter("applicationName");

            Date now = new Date(System.currentTimeMillis());
            pageContext.setAttribute("now", now);
            pageContext.setAttribute("applicationName", applicationName);


        %>
        <td>
            <div style="padding-bottom: 10px" align="center">${applicationName} - Version ${version}. <br>
                Copyright &copy; 2008 - <fmt:formatDate value="${now}" pattern="yyyy"/> Agility Dataflow Systems Ltd.
                All Rights Reserved.
            </div>
        </td>
    </tr>
</table>
</div>
</BODY>
<script type="text/javascript">

</script>
