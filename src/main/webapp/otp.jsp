<%@ page contentType="text/html; charset=iso-8859-1" language="java" import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="java.net.InetAddress" %>
<%@ page import="java.net.UnknownHostException" %>
<%@ page import="java.sql.Date" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String version = pageContext.getServletContext().getInitParameter("Version");
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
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
        body = "Wrong OTP. Please try again or contact service desk for assistance.";
        springSecurityURL = context + logoutURL;
    } else {
        body = "Enter OTP:";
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
    pageContext.setAttribute("currentUser", currentUser);

    Date now = new Date(System.currentTimeMillis());
    pageContext.setAttribute("now", now);
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover"/>
    <meta http-equiv="X-UA-Compatible" content="ie=edge"/>
    <title>Verify OTP - ${applicationName}</title>
    <link rel="shortcut icon" href="<c:url value="/images/icons/icon-image-rounded-transparent.ico"/>">
    <link rel="icon" type="image/gif" href="<c:url value="/images/icons/icon-image-rounded-transparent.ico"/>">

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:ital,wght@0,200..800;1,200..800&family=Geist+Mono:wght@100..900&display=swap" rel="stylesheet">

    <script type="text/javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/OnLoadEvents.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/index.js"/>"></script>

    <style>
        :root {
            --color-background: oklch(19% .04 230);
            --color-foreground: oklch(97% .005 230);
            --color-card: oklch(23% .045 230);
            --color-primary: oklch(55% .22 25);
            --color-primary-foreground: oklch(98% 0 0);
            --color-muted-foreground: oklch(65% .03 230);
            --color-border: oklch(32% .05 230);
            --color-input: oklch(28% .05 230);
            --color-ring: oklch(55% .22 25);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            border-color: var(--color-border);
        }

        body {
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            background-color: var(--color-background);
            background-image: radial-gradient(1200px circle at 20% -10%, rgba(212, 9, 36, 0.12), transparent 45%),
                              radial-gradient(1000px circle at 90% 10%, rgba(0, 163, 170, 0.08), transparent 50%);
            color: var(--color-foreground);
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, system-ui, sans-serif;
            -webkit-font-smoothing: antialiased;
            -moz-osx-font-smoothing: grayscale;
        }

        .page {
            width: 100%;
            max-width: 28rem;
            margin: 0 auto;
            padding: 1.5rem;
        }

        .login-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 3rem;
            padding-top: 1rem;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            text-decoration: none;
            color: inherit;
        }

        .logo-icon {
            position: relative;
            display: inline-flex;
            height: 2.25rem;
            width: 2.25rem;
            align-items: center;
            justify-content: center;
            border-radius: 0.75rem;
            background: linear-gradient(135deg, #d40924, #d71e1e, #da2b16 25%, #de4000, #dd5800, #de6800);
            box-shadow: 0 10px 15px -3px rgba(212, 9, 36, 0.3);
            border: 1px solid rgba(255, 255, 255, 0.1);
        }

        .logo-icon svg {
            height: 1.25rem;
            width: 1.25rem;
            color: rgb(249 250 251);
        }

        .logo-text {
            display: flex;
            flex-direction: column;
            line-height: 1;
        }

        .logo-title {
            font-size: 1rem;
            font-weight: 800;
            letter-spacing: -0.025em;
        }

        .logo-subtitle {
            font-size: 0.625rem;
            font-weight: 500;
            text-transform: uppercase;
            letter-spacing: 0.18em;
            color: var(--color-muted-foreground);
        }

        .login-card {
            border-radius: 1rem;
            border: 1px solid var(--color-border);
            background-color: color-mix(in oklab, var(--color-card) 80%, transparent);
            backdrop-filter: blur(12px);
            padding: 2rem;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.4);
        }

        .login-icon-wrapper {
            display: flex;
            flex-direction: column;
            align-items: center;
            text-align: center;
            margin-bottom: 2rem;
        }

        .login-icon {
            display: inline-flex;
            height: 2.75rem;
            width: 2.75rem;
            align-items: center;
            justify-content: center;
            border-radius: 0.75rem;
            background: linear-gradient(135deg, #d40924, #d71e1e, #da2b16 25%, #de4000, #dd5800, #de6800);
            border: 1px solid rgba(255, 255, 255, 0.1);
        }

        .login-icon svg {
            height: 1.25rem;
            width: 1.25rem;
            color: rgb(249 250 251);
            stroke-width: 2;
            fill: none;
            stroke: currentColor;
        }

        .login-title {
            margin-top: 1rem;
            font-size: 1.5rem;
            font-weight: 800;
            letter-spacing: -0.025em;
        }

        .login-subtitle {
            margin-top: 0.5rem;
            font-size: 0.875rem;
            color: var(--color-muted-foreground);
        }

        .form-group {
            margin-top: 2rem;
        }

        .form-label {
            display: block;
            font-size: 0.875rem;
            font-weight: 500;
            margin-bottom: 0.5rem;
        }

        .form-control {
            margin-top: 0.5rem;
            display: block;
            width: 100%;
            border-radius: 0.375rem;
            border: 1px solid var(--color-border);
            background-color: color-mix(in oklab, var(--color-input) 40%, transparent);
            padding: 0.625rem 0.75rem;
            font-size: 0.875rem;
            color: var(--color-foreground);
            outline: none;
            transition: all 0.15s;
        }

        .form-control::placeholder {
            color: var(--color-muted-foreground);
        }

        .form-control:focus {
            outline: none;
            box-shadow: 0 0 0 2px var(--color-ring);
        }

        .error-message {
            font-size: 0.75rem;
            font-weight: 500;
            color: rgb(239, 68, 68);
            margin-top: 1rem;
            padding: 0.75rem;
            background-color: rgba(239, 68, 68, 0.1);
            border-radius: 0.375rem;
            border: 1px solid rgba(239, 68, 68, 0.2);
        }

        .info-message {
            font-size: 0.75rem;
            font-weight: 500;
            color: rgb(59, 130, 246);
            margin-top: 1rem;
            padding: 0.75rem;
            background-color: rgba(59, 130, 246, 0.1);
            border-radius: 0.375rem;
            border: 1px solid rgba(59, 130, 246, 0.2);
        }

        .btn-login {
            margin-top: 1rem;
            display: inline-flex;
            width: 100%;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            border-radius: 0.375rem;
            background: linear-gradient(135deg, #d40924, #d71e1e, #da2b16 25%, #de4000, #dd5800, #de6800);
            padding: 0.625rem 1rem;
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--color-primary-foreground);
            border: none;
            cursor: pointer;
            transition: opacity 0.15s;
        }

        .btn-login:hover {
            opacity: 0.9;
        }

        .btn-login:disabled {
            opacity: 0.6;
            cursor: not-allowed;
        }

        .form-check {
            display: flex;
            align-items: center;
            margin-top: 1rem;
            margin-bottom: 1rem;
        }

        .form-check-input {
            width: 1rem;
            height: 1rem;
            margin-right: 0.5rem;
            cursor: pointer;
        }

        .form-check-label {
            font-size: 0.875rem;
            color: var(--color-muted-foreground);
            cursor: pointer;
            user-select: none;
        }

        .login-footer {
            margin-top: 2rem;
            text-align: center;
            font-size: 0.6875rem;
            color: var(--color-muted-foreground);
        }

        .login-footer a {
            text-decoration: underline;
            text-underline-offset: 2px;
            color: inherit;
        }

        .login-footer a:hover {
            color: var(--color-foreground);
        }

        .copyright-text {
            margin-top: 1.5rem;
            text-align: center;
            font-size: 0.75rem;
            color: var(--color-muted-foreground);
        }

        @media (max-width: 768px) {
            .login-card {
                padding: 1.5rem;
            }

            .login-title {
                font-size: 1.25rem;
            }
        }
    </style>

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
    </script>
</head>

<body onload="indexOnLoad('${context}');">
    <div class="page">
        <div class="login-header">
            <div class="logo">
                <span class="logo-icon">
                    <svg viewBox="0 0 24 24">
                        <path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20"/>
                        <path d="M2 12h20"/>
                        <path d="M12 2v20"/>
                    </svg>
                </span>
                <span class="logo-text">
                    <span class="logo-title">SMEDS</span>
                    <span class="logo-subtitle">Digital Services Platform</span>
                </span>
            </div>
        </div>

        <div class="login-card">
            <div class="login-icon-wrapper">
                <span class="login-icon">
                    <svg viewBox="0 0 24 24">
                        <path d="M21 10c0-7-9-7-9-7s-9 0-9 7v5c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2v-5z"/>
                        <path d="M12 17v3"/>
                        <path d="M8 20h8"/>
                    </svg>
                </span>
                <h1 class="login-title">Verify Your Identity</h1>
                <p class="login-subtitle">We've sent a one-time code to your registered contact. Enter it below to continue.</p>
            </div>

            <c:if test="${! empty param.error}">
                <div class="error-message">
                    <c:out value="${param.error}"/>
                </div>
            </c:if>

            <c:if test="${! empty param.message}">
                <div class="info-message">
                    <c:out value="${param.message}"/>
                </div>
            </c:if>

            <form name="form1" action="<c:url value="/security/login"/>" method="post" onsubmit="return false;">
                <div class="form-group">
                    <label class="form-label">Username</label>
                    <input
                        type="text"
                        name="username"
                        class="form-control"
                        value="${currentUser.userName}"
                        readonly
                        style="background-color: color-mix(in oklab, var(--color-input) 20%, transparent); cursor: not-allowed;">
                </div>

                <div class="form-group">
                    <label class="form-label">One-Time Code</label>
                    <input
                        type="text"
                        name="password"
                        id="password"
                        class="form-control"
                        value="${currentUser.password}"
                        placeholder="Enter the code sent to you"
                        autocomplete="one-time-code"
                        tabindex="1"
                        autofocus
                        onkeypress="return submitViaEnter(event);">
                </div>

                <label class="form-check">
                    <input type="checkbox" class="form-check-input" id="checker" name="checker">
                    <span class="form-check-label">Remember me on this device</span>
                </label>

                <button type="button" class="btn-login" onclick="submitCredentials('${context}')">
                    Verify and Sign In
                </button>
            </form>

            <div class="login-footer">
                <p>Didn't receive a code? <a href="/login">Request a new one</a></p>
            </div>
        </div>

        <div class="copyright-text">
            <p>Version ${version} &bull; ${hostName} (${ipAddress})</p>
            <p style="margin-top: 0.5rem;">Copyright &copy; 2012 - <fmt:formatDate value="${now}" pattern="yyyy"/> Agility Dataflow Systems Ltd.</p>
        </div>
    </div>

    <script type="text/javascript">
        var frmValidator = new Validator("form1");
        frmValidator.EnableMsgsTogether();
        frmValidator.addValidation("username", "req", "Please enter your username");
        frmValidator.addValidation("password", "req", "Please enter your OTP code");
        document.form1.password.focus();
        <c:if test="${! empty param.error}">
        if (top.location !== document.location) {
            top.location = document.location;
        }
        </c:if>
    </script>
</body>
</html>
