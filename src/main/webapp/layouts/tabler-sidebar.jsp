<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    String currentModule = request.getParameter("activeModule");
    if (currentModule == null) {
        currentModule = "";
    }
%>
<c:set var="contextPath" value="${pageContext.request.contextPath}"/>
<c:set var="activeModule" value="<%= currentModule %>"/>

<aside class="navbar navbar-vertical navbar-expand-lg navbar-dark">
    <div class="container-fluid">
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#sidebar-menu"
                aria-controls="sidebar-menu" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <!-- Brand/Logo -->
        <h1 class="navbar-brand navbar-brand-autodark">
            <a href="${contextPath}/restricted/admin/adminServiceModuleDisplay.jsp">
                <img src="${contextPath}/images/smeds.png" width="110" height="32" alt="AgroPay"
                     class="navbar-brand-image">
            </a>
        </h1>

        <!-- User menu for mobile -->
        <div class="navbar-nav flex-row d-lg-none">
            <div class="nav-item dropdown">
                <a href="#" class="nav-link d-flex lh-1 text-reset p-0" data-bs-toggle="dropdown"
                   aria-label="Open user menu">
                    <span class="avatar avatar-sm">
                        <i class="ti ti-user"></i>
                    </span>
                </a>
                <div class="dropdown-menu dropdown-menu-end dropdown-menu-arrow">
                    <a href="${contextPath}/endSession.jsp" class="dropdown-item">Logout</a>
                </div>
            </div>
        </div>

        <!-- Sidebar content -->
        <div class="collapse navbar-collapse" id="sidebar-menu">
            <ul class="navbar-nav pt-lg-3">
                <!-- Admin Module -->
                <li class="nav-item ${activeModule == 'ADMIN' ? 'active' : ''}">
                    <a class="nav-link" href="${contextPath}/dashboards/admin-dashboard.jsp?activeModule=ADMIN">
                        <span class="nav-link-icon d-md-none d-lg-inline-block">
                            <i class="ti ti-dashboard"></i>
                        </span>
                        <span class="nav-link-title">Admin Dashboard</span>
                    </a>
                </li>

                <!-- Financial Services Module (FSM) -->
                <li class="nav-item dropdown ${activeModule == 'FSM' ? 'active' : ''}">
                    <a class="nav-link dropdown-toggle" href="#navbar-fsm" data-bs-toggle="dropdown"
                       data-bs-auto-close="false" role="button" aria-expanded="false">
                        <span class="nav-link-icon d-md-none d-lg-inline-block">
                            <i class="ti ti-coin"></i>
                        </span>
                        <span class="nav-link-title">Financial Services</span>
                    </a>
                    <div class="dropdown-menu ${activeModule == 'FSM' ? 'show' : ''}">
                        <div class="dropdown-menu-columns">
                            <div class="dropdown-menu-column">
                                <a class="dropdown-item" href="${contextPath}/dashboards/fsm/fsm-dashboard.jsp?activeModule=FSM">
                                    <i class="ti ti-chart-bar me-2"></i>
                                    Dashboard
                                </a>
                                <a class="dropdown-item" href="${contextPath}/restricted/fsm/finance/payments/pending/displayPaymentSchedules.jsp">
                                    <i class="ti ti-clock-pause me-2"></i>
                                    Pending Payments
                                </a>
                                <a class="dropdown-item" href="${contextPath}/restricted/fsm/finance/payments/disbursements/displayPaymentSchedules.jsp">
                                    <i class="ti ti-cash me-2"></i>
                                    Disbursements
                                </a>
                                <a class="dropdown-item" href="${contextPath}/restricted/fsm/finance/beneficiaries/displayBeneficiaries.jsp">
                                    <i class="ti ti-users me-2"></i>
                                    Beneficiaries
                                </a>
                            </div>
                        </div>
                    </div>
                </li>

                <!-- Input Supply Module (ISM) -->
                <li class="nav-item dropdown ${activeModule == 'ISM' ? 'active' : ''}">
                    <a class="nav-link dropdown-toggle" href="#navbar-ism" data-bs-toggle="dropdown"
                       data-bs-auto-close="false" role="button" aria-expanded="false">
                        <span class="nav-link-icon d-md-none d-lg-inline-block">
                            <i class="ti ti-package"></i>
                        </span>
                        <span class="nav-link-title">Input Supply</span>
                    </a>
                    <div class="dropdown-menu ${activeModule == 'ISM' ? 'show' : ''}">
                        <a class="dropdown-item" href="${contextPath}/dashboards/ism/ism-dashboard.jsp?activeModule=ISM">
                            <i class="ti ti-chart-bar me-2"></i>
                            Dashboard
                        </a>
                        <a class="dropdown-item" href="${contextPath}/restricted/ism/warehouses/displayLocations.jsp">
                            <i class="ti ti-building-warehouse me-2"></i>
                            Warehouses
                        </a>
                        <a class="dropdown-item" href="${contextPath}/restricted/ism/stock-levels/displayStockLevels.jsp">
                            <i class="ti ti-box me-2"></i>
                            Stock Levels
                        </a>
                    </div>
                </li>

                <!-- Commodity Trading Module (CTM) -->
                <li class="nav-item dropdown ${activeModule == 'CTM' ? 'active' : ''}">
                    <a class="nav-link dropdown-toggle" href="#navbar-ctm" data-bs-toggle="dropdown"
                       data-bs-auto-close="false" role="button" aria-expanded="false">
                        <span class="nav-link-icon d-md-none d-lg-inline-block">
                            <i class="ti ti-truck-delivery"></i>
                        </span>
                        <span class="nav-link-title">Commodity Trading</span>
                    </a>
                    <div class="dropdown-menu ${activeModule == 'CTM' ? 'show' : ''}">
                        <a class="dropdown-item" href="${contextPath}/dashboards/ctm/ctm-dashboard.jsp?activeModule=CTM">
                            <i class="ti ti-chart-bar me-2"></i>
                            Dashboard
                        </a>
                        <a class="dropdown-item" href="${contextPath}/restricted/ctm/stock-management/purchases/displayPurchases.jsp">
                            <i class="ti ti-shopping-cart me-2"></i>
                            Purchases
                        </a>
                        <a class="dropdown-item" href="${contextPath}/restricted/ctm/stock-management/delivery-notes/displayDeliveryNotes.jsp">
                            <i class="ti ti-file-text me-2"></i>
                            Delivery Notes
                        </a>
                    </div>
                </li>

                <!-- Services/Retail Module (SOM) -->
                <li class="nav-item dropdown ${activeModule == 'SOM' ? 'active' : ''}">
                    <a class="nav-link dropdown-toggle" href="#navbar-som" data-bs-toggle="dropdown"
                       data-bs-auto-close="false" role="button" aria-expanded="false">
                        <span class="nav-link-icon d-md-none d-lg-inline-block">
                            <i class="ti ti-shopping-bag"></i>
                        </span>
                        <span class="nav-link-title">Services/Retail</span>
                    </a>
                    <div class="dropdown-menu ${activeModule == 'SOM' ? 'show' : ''}">
                        <a class="dropdown-item" href="${contextPath}/dashboards/som/som-dashboard.jsp?activeModule=SOM">
                            <i class="ti ti-chart-bar me-2"></i>
                            Dashboard
                        </a>
                        <a class="dropdown-item" href="${contextPath}/restricted/som/transactions/retail/displayTransactions.jsp">
                            <i class="ti ti-receipt me-2"></i>
                            Retail Transactions
                        </a>
                    </div>
                </li>

                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" href="#navbar-extra" data-bs-toggle="dropdown"
                       data-bs-auto-close="false" role="button" aria-expanded="false">
                        <span class="nav-link-icon d-md-none d-lg-inline-block">
                            <i class="ti ti-settings"></i>
                        </span>
                        <span class="nav-link-title">Administration</span>
                    </a>
                    <div class="dropdown-menu">
                        <a class="dropdown-item" href="${contextPath}/restricted/admin/organizations/displayOrganizations.jsp">
                            <i class="ti ti-building me-2"></i>
                            Organizations
                        </a>
                        <a class="dropdown-item" href="${contextPath}/restricted/admin/farmers/displayFarmers.jsp">
                            <i class="ti ti-users me-2"></i>
                            Farmers
                        </a>
                        <a class="dropdown-item" href="${contextPath}/restricted/admin/schemes/displaySchemes.jsp">
                            <i class="ti ti-list-details me-2"></i>
                            Schemes
                        </a>
                    </div>
                </li>
            </ul>
        </div>
    </div>
</aside>
