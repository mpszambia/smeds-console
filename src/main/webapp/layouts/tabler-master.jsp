<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover"/>
    <meta http-equiv="X-UA-Compatible" content="ie=edge"/>
    <title>${param.pageTitle} - AgroPay Console</title>

    <!-- CSS files -->
    <link href="https://cdn.jsdelivr.net/npm/@tabler/core@1.0.0-beta20/dist/css/tabler.min.css" rel="stylesheet"/>
    <link href="https://cdn.jsdelivr.net/npm/@tabler/icons-webfont@latest/tabler-icons.min.css" rel="stylesheet"/>

    <!-- Custom AgroPay CSS -->
    <style>
        :root {
            --tblr-primary: #206bc4;
            --tblr-primary-rgb: 32, 107, 196;
            --tblr-success: #2fb344;
            --tblr-success-rgb: 47, 179, 68;
            --tblr-warning: #f76707;
            --tblr-warning-rgb: 247, 103, 7;
            --tblr-danger: #d63939;
            --tblr-danger-rgb: 214, 57, 57;
        }

        .navbar-brand-image {
            height: 2rem;
        }

        .page-header {
            margin-bottom: 1.5rem;
        }

        /* Custom dashboard card styling */
        .dashboard-card {
            transition: transform 0.2s, box-shadow 0.2s;
        }

        .dashboard-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 0.5rem 1rem rgba(0, 0, 0, 0.15);
        }

        /* Chart containers */
        .chart-container {
            position: relative;
            height: 300px;
        }

        .chart-lg {
            height: 400px;
        }
    </style>

    <!-- Additional page-specific CSS -->
    <c:if test="${not empty param.additionalCSS}">
        ${param.additionalCSS}
    </c:if>
</head>
<body>
    <div class="page">
        <!-- Sidebar -->
        <jsp:include page="tabler-sidebar.jsp"/>

        <!-- Main content wrapper -->
        <div class="page-wrapper">
            <!-- Header -->
            <jsp:include page="tabler-header.jsp"/>

            <!-- Page body -->
            <div class="page-body">
                <jsp:include page="${param.contentPage}"/>
            </div>

            <!-- Footer -->
            <footer class="footer footer-transparent d-print-none">
                <div class="container-xl">
                    <div class="row text-center align-items-center">
                        <div class="col-12 col-lg-auto mt-3 mt-lg-0">
                            <ul class="list-inline list-inline-dots mb-0">
                                <li class="list-inline-item">
                                    Copyright &copy; <%= java.time.Year.now().getValue() %>
                                    <a href="#" class="link-secondary">AgroPay Console</a>
                                </li>
                                <li class="list-inline-item">
                                    <a href="#" class="link-secondary" rel="noopener">
                                        Version 2.0
                                    </a>
                                </li>
                            </ul>
                        </div>
                    </div>
                </div>
            </footer>
        </div>
    </div>

    <!-- Core JS files -->
    <script src="https://cdn.jsdelivr.net/npm/@tabler/core@1.0.0-beta20/dist/js/tabler.min.js"></script>

    <!-- Chart libraries -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5.4.3/dist/echarts.min.js"></script>

    <!-- Additional page-specific JS -->
    <c:if test="${not empty param.additionalJS}">
        ${param.additionalJS}
    </c:if>
</body>
</html>
