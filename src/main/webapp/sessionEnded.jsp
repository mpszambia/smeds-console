<%@ page contentType="text/html; charset=iso-8859-1" language="java" import="java.net.InetAddress" %>
<%@ page import="java.net.UnknownHostException" %>
<%@ page import="java.sql.Date" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String version = pageContext.getServletContext().getInitParameter("Version");
    pageContext.setAttribute("version", version);
    final String context = application.getContextPath();
    pageContext.setAttribute("context", context);
    String applicationName = pageContext.getServletContext().getInitParameter("applicationName");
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

    Date now = new Date(System.currentTimeMillis());
    pageContext.setAttribute("now", now);
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover"/>
    <meta http-equiv="X-UA-Compatible" content="ie=edge"/>
    <title>Session Ended - ${applicationName}</title>
    <link rel="shortcut icon" href="<c:url value="/images/icons/icon-image-rounded-transparent.ico"/>">
    <link rel="icon" type="image/gif" href="<c:url value="/images/icons/icon-image-rounded-transparent.ico"/>">

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:ital,wght@0,200..800;1,200..800&family=Geist+Mono:wght@100..900&display=swap"
          rel="stylesheet">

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
            height: 1.5rem;
            width: 1.5rem;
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
            line-height: 1.5;
        }

        .message-list {
            margin-top: 1.5rem;
            list-style: none;
            padding: 0;
        }

        .message-list li {
            margin-bottom: 0.75rem;
            padding-left: 1.5rem;
            position: relative;
            font-size: 0.875rem;
            line-height: 1.6;
        }

        .message-list li:before {
            content: "•";
            position: absolute;
            left: 0;
            color: var(--color-primary);
            font-weight: bold;
        }

        .btn-login {
            margin-top: 1.5rem;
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
            text-decoration: none;
        }

        .btn-login:hover {
            opacity: 0.9;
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
</head>

<body>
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
                        <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                        <polyline points="16 17 21 12 16 7"/>
                        <line x1="21" y1="12" x2="9" y2="12"/>
                    </svg>
                </span>
            <h1 class="login-title">Session Ended</h1>
            <p class="login-subtitle"><c:choose><c:when
                    test="${param.signout == 'true'}">You have been successfully signed out.</c:when><c:otherwise>Your session has expired.</c:otherwise></c:choose></p>
        </div>

        <div class="message-content">
            <c:choose>
                <c:when test="${param.signout == 'true'}">
                    <p>Your session was successfully closed and you have been securely signed out of ${applicationName}.</p>
                    <p>It is safe to close your browser window.</p>
                </c:when>
                <c:otherwise>
                    <p>You have been signed out because your session has expired.</p>
                    <p>Please sign in again to continue.</p>
                </c:otherwise>
            </c:choose>
        </ul>

        <a href="<c:url value="/login"/>" class="btn-login">
            Return to Sign In
        </a>
    </div>

    <div class="copyright-text">
        <p>Version ${version} &bull; ${hostName} (${ipAddress})</p>
        <p style="margin-top: 0.5rem;">Copyright &copy; 2012 - <fmt:formatDate value="${now}" pattern="yyyy"/> Agility
            Dataflow Systems Ltd.</p>
    </div>
</div>
</body>
</html>
