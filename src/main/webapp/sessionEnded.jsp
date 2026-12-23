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
    <title>Session ended - SMEDS</title>
    <link rel="icon" type="image/svg+xml" href="<c:url value="/images/icons/smeds-mark.svg"/>">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --navy: #001722; --navy-2: #011C2A; --line: #123B4C; --red: #D40924; --red-dark: #B00820;
            --orange: #F0A35E; --ink: #1B2A33; --muted: #4A5A63; --field: #DDE3E6; --color-input: #DDE3E6;
        }
        * { box-sizing: border-box; }
        html, body { margin: 0; min-height: 100%; }
        body { font-family: 'Plus Jakarta Sans', system-ui, sans-serif; background: var(--navy); color: var(--ink); -webkit-font-smoothing: antialiased; }
        .page { min-height: 100vh; display: flex; flex-direction: column; align-items: center; }
        .login-header { width: 100%; border-bottom: 1px solid #0C2C3A; }
        .login-header-inner { max-width: 1200px; margin: 0 auto; padding: 16px 32px; display: flex; align-items: center; gap: 24px; }
        .logo { display: flex; align-items: center; gap: 12px; color: #fff; text-decoration: none; }
        .logo-icon { width: 38px; height: 38px; border-radius: 10px; background: var(--red); display: flex; align-items: center; justify-content: center; }
        .logo-icon svg { width: 22px; height: 22px; fill: none; stroke: #fff; stroke-width: 2; stroke-linecap: round; }
        .logo-text { display: flex; flex-direction: column; line-height: 1.15; }
        .logo-title { font-weight: 800; font-size: 18px; letter-spacing: 0.02em; color: #fff; }
        .logo-subtitle { font-size: 11px; letter-spacing: 0.14em; text-transform: uppercase; color: #B9CAD3; }
        .back-home { margin-left: auto; color: #DCE6EB; font-size: 14px; font-weight: 600; text-decoration: none; }
        .back-home:hover { color: var(--orange); }
        .login-card { width: 100%; max-width: 420px; margin: 56px 16px 24px; background: #fff; border-radius: 16px; padding: 36px 32px 28px; box-shadow: 0 20px 50px rgba(0, 0, 0, 0.3); }
        .login-icon-wrapper { text-align: center; margin-bottom: 24px; }
        .login-icon { width: 52px; height: 52px; border-radius: 14px; background: #FCEDEA; display: inline-flex; align-items: center; justify-content: center; margin-bottom: 14px; }
        .login-icon svg { width: 26px; height: 26px; fill: none; stroke: var(--red); stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; }
        .login-title { margin: 0 0 8px; font-size: 24px; font-weight: 800; color: var(--navy); letter-spacing: -0.01em; }
        .login-subtitle { margin: 0; font-size: 15px; line-height: 1.55; color: var(--muted); }
        .error-message, .info-message { border-radius: 10px; padding: 12px 14px; font-size: 14px; line-height: 1.5; margin-bottom: 18px; }
        .error-message { background: #FCEDEA; color: #8E2414; border: 1px solid #F3C6BD; }
        .info-message { background: #EAF3F7; color: #1E4D63; border: 1px solid #C7DEE8; }
        .form-group { margin-bottom: 18px; }
        .form-label { display: block; font-size: 14px; font-weight: 700; color: var(--ink); margin-bottom: 6px; }
        .form-control { width: 100%; height: 46px; padding: 0 14px; font: inherit; font-size: 16px; color: var(--ink); background: #fff; border: 1px solid #C5CFD4; border-radius: 10px; outline: none; transition: border-color 0.15s, box-shadow 0.15s; }
        .form-control:focus { border-color: var(--navy); box-shadow: 0 0 0 3px rgba(0, 23, 34, 0.15); }
        .form-control[readonly] { background: #F1F4F5 !important; color: var(--muted); }
        .form-check { display: flex; align-items: center; gap: 10px; margin: 4px 0 22px; cursor: pointer; }
        .form-check-input { width: 18px; height: 18px; accent-color: var(--red); margin: 0; }
        .form-check-label { font-size: 14px; color: var(--muted); }
        .btn-login { width: 100%; height: 48px; border: 0; border-radius: 10px; background: var(--red); color: #fff; font: inherit; font-size: 16px; font-weight: 700; cursor: pointer; transition: background 0.15s; }
        .btn-login:hover { background: var(--red-dark); }
        .btn-login:focus-visible { outline: 3px solid var(--orange); outline-offset: 2px; }
        .login-footer { margin-top: 22px; padding-top: 18px; border-top: 1px solid #E8ECEE; text-align: center; font-size: 13px; line-height: 1.5; color: var(--muted); }
        .login-footer p { margin: 0; }
        .login-footer a { color: var(--navy); font-weight: 600; }
        .message-content { font-size: 15px; line-height: 1.6; color: var(--ink); margin: 0 0 24px; text-align: center; }
        .message-content p { margin: 0 0 6px; }
        a.btn-login { display: flex; align-items: center; justify-content: center; text-decoration: none; }
        .copyright-text { text-align: center; font-size: 12px; color: #9FB4BF; padding: 8px 16px 28px; }
        .copyright-text p { margin: 0; }
        @media (max-width: 480px) { .login-card { margin-top: 28px; padding: 28px 20px 22px; } .login-header-inner { padding: 14px 18px; } }
    </style>
</head>

<body>
    <div class="page">
        <div class="login-header">
            <div class="login-header-inner">
                <a class="logo" href="<c:url value="/"/>">
                    <span class="logo-icon">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 12h3l2-5 4 10 2-5h7"/></svg>
                    </span>
                    <span class="logo-text">
                        <span class="logo-title">SMEDS</span>
                        <span class="logo-subtitle">SME Digital Services</span>
                    </span>
                </a>
                <a class="back-home" href="<c:url value="/"/>">&larr; Back to home</a>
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
                <c:choose>
                    <c:when test="${param.signout == 'true'}">
                        <h1 class="login-title">You're signed out</h1>
                        <p class="login-subtitle">Your session was closed securely. It is safe to close this window.</p>
                    </c:when>
                    <c:otherwise>
                        <h1 class="login-title">Your session has ended</h1>
                        <p class="login-subtitle">You were signed out because your session expired. Sign in again to continue.</p>
                    </c:otherwise>
                </c:choose>
            </div>

            <a href="<c:url value="/login"/>" class="btn-login">Sign in again</a>
        </div>

        <div class="copyright-text">
            <p>Version ${version}</p>
            <p style="margin-top: 0.5rem;">Copyright &copy; 2012 - <fmt:formatDate value="${now}" pattern="yyyy"/> Mobile Payment Solutions Ltd.</p>
        </div>
    </div>
</body>
</html>
