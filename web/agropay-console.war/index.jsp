<%@ page contentType="text/html; charset=iso-8859-1" language="java" import="java.net.InetAddress" %>
<%@ page import="java.net.UnknownHostException" %>
<%@ page import="java.sql.Date" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<html>
<head>
    <%

        String version = pageContext.getServletContext().getInitParameter("Version");
        pageContext.setAttribute("version", version);
        final String context = application.getContextPath();
        pageContext.setAttribute("context", context);
        String applicationName = pageContext.getServletContext().getInitParameter("applicationName");
        String login_error = request.getParameter("login_error");
        boolean badCredentials = false;
        String body = "";
        if (login_error != null) {
            badCredentials = new Boolean(login_error);
        }
        final String logoutURL = "/j_spring_security_logout";
        final String loginURL = "/j_spring_security_check";
        String springSecurityURL = "";
        if (badCredentials) {
            body = "Unregistered mobile number or wrong PIN. Contact service desk for further assistance.";
            springSecurityURL = context + logoutURL;
            //now we need to destroy the authenticateCredentials cookie that was created by spring
        } else {
            body = "Enter PIN:";
            springSecurityURL = context + loginURL;
        }
        String ipAddress = null;
        String hostName = null;

        try {
            ipAddress = request.getRemoteAddr();
            try {
                InetAddress ad = InetAddress.getByName(ipAddress);
                hostName = ad.getHostName();
            } catch (UnknownHostException e) {
                e.printStackTrace();
            }

            pageContext.setAttribute("ipAddress", ipAddress);
            pageContext.setAttribute("hostName", hostName);
            pageContext.setAttribute("applicationName", applicationName);

        } catch (Exception ex) {
            ex.printStackTrace();

        }

        pageContext.setAttribute("springSecurityURL", springSecurityURL);


    %>
    <TITLE>${applicationName}</TITLE>
    <link rel="shortcut icon" href="<c:url value="/images/icons/mps-icon.jpg"/>">
    <link rel="icon" type="image/gif" href="<c:url value="/images/icons/mps-icon.jpg"/>">
    <link rel=stylesheet href="<c:url value="/css/login.css"/>" type="text/css">
    <script type="text/javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/OnLoadEvents.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/index.js"/>" ></script>

    <STYLE>Body {
        margin: 0;
        border: 0;
    }

    HTMl {
        margin: 0;
        border: 0;
    }</STYLE>
    <script language="javascript">

        function submitViaEnter(evt) {
            evt = (evt) ? evt : event;
            var target = (evt.target) ? evt.target : evt.srcElement;
            var form = target.form;
            var charCode = (evt.charCode) ? evt.charCode : ((evt.which) ? evt.which : evt.keyCode);
            if (charCode === 13 || charCode === 3) {
                submitCredentials('${context}');
                return false;
            }
            return true;
        }

        function submitCredentials(context) {
            if (document.form1.onsubmit()) {
                if (document.form1.checker.checked) {
                    toMem(this, context);
                } else {
                    delMem(this, context);
                }
                document.form1.submit();
            }
        }

        function buttonDown(el) {
            if (el) {
                el.style.position = "relative";
                el.style.top = "1px";
                el.style.left = "1px";
            }
        }

        function buttonUp(el) {
            if (el) {
                el.style.position = "relative";
                el.style.top = "0px";
                el.style.left = "0px";
            }
        }

    </script>
</head>

<body onload="indexOnLoad('${context}');" BGCOLOR="#FFFFFF" topmargin=0 rightmargin=0 leftmargin=0>
<form name="form1" action="<c:url value="/security/login"/>" method="post" onsubmit="return false;">
    <table width="100%" height="100%" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td align="center" valign="middle">
                <table width="400" border="0" cellspacing="0" cellpadding="0">
                    <tr>
                        <td width="100%" valign="middle" style="padding-right:20px">
                           <%-- <img src="<c:url value="/images/clients/fnb-logo.jpg"/>" align="right"
                                 alt="First National Bank" title="First National Bank">--%>
                            <img src="<c:url value="/images/agropay-logo.png"/>" align="right"
                                 alt="Agropay~Agro-business Digital Intelligence" title="Agropay~Agro-business Digital Intelligence">
                           <%-- <img src="<c:url value="/images/clients/cargill.gif"/>" align="right"
                                 alt="Cargill" title="Cargill">
                            <img src="<c:url value="/images/clients/nwk-logo.png"/>" align="right"
                                 alt="NWK Service" title="NWK">--%>
                        </td>
                        <td>
                            <div align="center"><img src="<c:url value="/images/softspacer.gif"/>" width="12"
                                                     height="391" align="right"></div>
                        </td>
                        <td width="100%" style="padding-left:20px">
                            <table width="400" border="1" height="198" bgcolor="#EFEFEF" bordercolor="#C1CFC1"
                                   cellpadding="10" cellspacing="0" align="left">
                                <tr>
                                    <td height="72">
                                        <table width="100%" border="0" cellspacing="0" cellpadding="10">
                                            <tr>
                                                <td style="border-bottom: 2px #CCCCCC solid">
                                                    <div align="center"><b><font color="#666666" size="4"
                                                                                 face="Verdana, Arial, Helvetica, sans-serif">${applicationName}</font></b></div>
                                                </td>
                                            </tr>
                                        </table>
                                        <br>
                                        <table width="100%" border="0" cellspacing="0" cellpadding="0">
                                            <tr>
                                                <td align="center">
                                                    <font color="#dd0000"><c:out value="${param.error}"/></font><BR><BR>
                                                    <c:choose>
                                                        <c:when test="${! empty param.message}">
                                                            <font style="color:#000099"><c:out
                                                                    value="${param.message}"/></font><BR><BR>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <font color="#666666">Please enter your user-details below
                                                                and click 'Login'.</font><BR><BR>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </table>
                                        <table width="100%" border="0" align="left" cellpadding="2" cellspacing="1"
                                               bgcolor="#EEEEEE">
                                            <tr colspan=3>
                                                <td>
                                                    <div align="right">
                                                        <nobr><font color="#666666"><strong>User name:</strong></font>&nbsp;&nbsp;
                                                        </nobr>
                                                    </div>
                                                </td>
                                                <td>
                                                    <input tabindex="1"
                                                           class="textfield_effect"
                                                           onfocus="highlight(event);"
                                                           type="text"
                                                           name="username"
                                                           title="enter your username"
                                                           value=""
                                                           onkeypress="return submitViaEnter(event);">
                                                </td>
                                            </tr>
                                            <tr colspan=3>
                                                <td>
                                                    <div align="right"><font color="#666666"><strong>Password:</strong></font>&nbsp;&nbsp;
                                                    </div>
                                                </td>
                                                <td><input tabindex="2"
                                                           class="textfield_effect"
                                                           onfocus="highlight(event);"
                                                           type="password"
                                                           name="password"
                                                           id="password"
                                                           value=""
                                                           title="enter your password"
                                                           onkeypress="return submitViaEnter(event);"></td>
                                            </tr>
                                            <tr>
                                                <td width="170">
                                                    <div align="right"><font color="#666666"><strong>
                                                        Remember me:
                                                    </strong></font></div>
                                                </td>
                                                <td width="290">
                                                    <input type="checkbox" id="checker" name="checker">
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan=2 style="padding-top: 2.5px">
                                                    <div align="center">
                                                        <img title="send OTP to mobile" alt="send OTP to mobile"
                                                             src="<c:url value="/images/otp-mobile.png"/>"
                                                             onmousedown="buttonDown(this);" onmouseup="buttonUp(this);"
                                                             onClick="submitCredentials('${context}');">&nbsp;
                                                    </div>
                                                </td>
                                        </table>
                                    </td>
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
                Date now = new Date(System.currentTimeMillis());
                pageContext.setAttribute("now", now);
            %>
            <td>
                <div style="padding-bottom: 10px" align="center">${applicationName} - Version ${version}. <br>Your
                    location: ${hostName} (${ipAddress})
                    <br>Copyright &copy; 2012 - <fmt:formatDate value="${now}" pattern="yyyy"/> Agility Dataflow Systems
                    Ltd. All Rights Reserved.
                </div>
            </td>

        </tr>
    </table>
</form>
<script type="text/javascript">
    var frmValidator = new Validator("form1");
    frmValidator.EnableMsgsTogether();
    frmValidator.addValidation("username", "req", "Please enter your username");
    frmValidator.addValidation("password", "req", "Please enter your password");
    document.form1.username.focus();
    <c:if test="${! empty param.error}">
    if (top.location != document.location) {
        top.location = document.location;
    }
    </c:if>
</script>
</body>
</html>
<%--TODO - ensure user login is working correctly after changing passwords--%>
