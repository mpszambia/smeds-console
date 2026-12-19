<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    String userName = currentUser != null ? currentUser.getFirstName() + " " + currentUser.getLastName() : "User";
    String userRole = currentUser != null && currentUser.getUserRole() != null ? currentUser.getUserRole().getRoleName() : "User";
%>
<c:set var="contextPath" value="${pageContext.request.contextPath}"/>

<header class="navbar navbar-expand-md navbar-light d-print-none">
    <div class="container-xl">
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbar-menu"
                aria-controls="navbar-menu" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="navbar-nav flex-row order-md-last">
            <!-- Notifications -->
            <div class="nav-item dropdown d-none d-md-flex me-3">
                <a href="#" class="nav-link px-0" data-bs-toggle="dropdown" tabindex="-1" aria-label="Show notifications">
                    <i class="ti ti-bell icon"></i>
                    <span class="badge bg-red"></span>
                </a>
                <div class="dropdown-menu dropdown-menu-arrow dropdown-menu-end dropdown-menu-card">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">Notifications</h3>
                        </div>
                        <div class="list-group list-group-flush list-group-hoverable">
                            <div class="list-group-item">
                                <div class="row align-items-center">
                                    <div class="col-auto">
                                        <span class="status-dot status-dot-animated bg-red d-block"></span>
                                    </div>
                                    <div class="col text-truncate">
                                        <a href="#" class="text-body d-block">No new notifications</a>
                                        <div class="d-block text-muted text-truncate mt-n1">
                                            You're all caught up!
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- User menu -->
            <div class="nav-item dropdown">
                <a href="#" class="nav-link d-flex lh-1 text-reset p-0" data-bs-toggle="dropdown" aria-label="Open user menu">
                    <span class="avatar avatar-sm" style="background-image: url(${contextPath}/images/avatar-placeholder.png)">
                        <span class="avatar-placeholder"><i class="ti ti-user"></i></span>
                    </span>
                    <div class="d-none d-xl-block ps-2">
                        <div><%= userName %></div>
                        <div class="mt-1 small text-muted"><%= userRole %></div>
                    </div>
                </a>
                <div class="dropdown-menu dropdown-menu-end dropdown-menu-arrow">
                    <a href="#" class="dropdown-item">
                        <i class="ti ti-user me-2"></i>
                        Profile
                    </a>
                    <a href="#" class="dropdown-item">
                        <i class="ti ti-settings me-2"></i>
                        Settings
                    </a>
                    <div class="dropdown-divider"></div>
                    <a href="${contextPath}/endSession.jsp" class="dropdown-item">
                        <i class="ti ti-logout me-2"></i>
                        Logout
                    </a>
                </div>
            </div>
        </div>
    </div>
</header>
