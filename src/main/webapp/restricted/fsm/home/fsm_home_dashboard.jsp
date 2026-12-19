<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
%>
<c:set var="contextPath" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="en">
<head>
    <meta http-equiv="cache-control" content="no-store"/>
    <meta http-equiv="expires" content="Tue, 01 Jan 1980 1:00:00 GMT"/>
    <meta http-equiv="pragma" content="no-cache"/>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Financial Services Dashboard - AgroPay Console</title>

    <!-- Tabler CSS -->
    <link href="https://cdn.jsdelivr.net/npm/@tabler/core@1.0.0-beta20/dist/css/tabler.min.css" rel="stylesheet"/>
    <link href="https://cdn.jsdelivr.net/npm/@tabler/icons-webfont@latest/tabler-icons.min.css" rel="stylesheet"/>

    <style>
        body {
            margin: 0;
            padding: 0;
            background-color: #f8f9fa;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
        }

        /* Override Tabler defaults for embedded view */
        .page-wrapper {
            margin: 0 !important;
        }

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

        .dashboard-card {
            transition: transform 0.2s, box-shadow 0.2s;
        }

        .dashboard-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 0.5rem 1rem rgba(0, 0, 0, 0.15);
        }

        .chart-container {
            position: relative;
            height: 250px;
        }

        .chart-lg {
            height: 350px;
        }
    </style>
</head>
<body>

<!-- FSM Financial Services Dashboard Content -->
<div class="page-wrapper">
    <div class="page-body">
        <div class="container-xl">
            <!-- Page header -->
            <div class="page-header d-print-none mb-4">
                <div class="row g-2 align-items-center">
                    <div class="col">
                        <h2 class="page-title">
                            <i class="ti ti-coin me-2"></i>
                            Financial Services Dashboard
                        </h2>
                        <div class="text-muted mt-1">Payment schedules, disbursements, and beneficiary overview</div>
                    </div>
                    <div class="col-auto ms-auto d-print-none">
                        <div class="btn-list">
                            <a href="#" class="btn btn-primary d-none d-sm-inline-block" onclick="exportReport(); return false;">
                                <i class="ti ti-download icon"></i>
                                Export Report
                            </a>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Dashboard Tabs -->
            <div class="card mb-3">
                <div class="card-header">
                    <ul class="nav nav-tabs card-header-tabs" data-bs-toggle="tabs" role="tablist">
                        <li class="nav-item" role="presentation">
                            <a href="#tabs-value" class="nav-link active" data-bs-toggle="tab" aria-selected="true" role="tab">
                                <i class="ti ti-currency-dollar me-2"></i>
                                Value
                            </a>
                        </li>
                        <li class="nav-item" role="presentation">
                            <a href="#tabs-volume" class="nav-link" data-bs-toggle="tab" aria-selected="false" role="tab" tabindex="-1">
                                <i class="ti ti-chart-bar me-2"></i>
                                Volume
                            </a>
                        </li>
                        <li class="nav-item" role="presentation">
                            <a href="#tabs-timeline" class="nav-link" data-bs-toggle="tab" aria-selected="false" role="tab" tabindex="-1">
                                <i class="ti ti-calendar-time me-2"></i>
                                Timeline
                            </a>
                        </li>
                    </ul>
                </div>
                <div class="card-body">
                    <div class="tab-content">
                        <!-- Value Analysis Tab -->
                        <div class="tab-pane active show" id="tabs-value" role="tabpanel">
                            <div class="row row-deck row-cards">
                                <div class="col-sm-6 col-lg-3">
                                    <div class="card dashboard-card">
                                        <div class="card-body">
                                            <div class="subheader">Total Disbursed</div>
                                            <div class="h1 mb-0 me-2" id="totalDisbursedValue">Loading...</div>
                                            <div class="mt-1 text-muted">This month</div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-sm-6 col-lg-3">
                                    <div class="card dashboard-card">
                                        <div class="card-body">
                                            <div class="subheader">Average Payment Value</div>
                                            <div class="h1 mb-0 me-2" id="avgPaymentValue">Loading...</div>
                                            <div class="mt-1 text-muted">Per transaction</div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-sm-6 col-lg-3">
                                    <div class="card dashboard-card">
                                        <div class="card-body">
                                            <div class="subheader">Pending Value</div>
                                            <div class="h1 mb-0 me-2" id="pendingValue">Loading...</div>
                                            <div class="mt-1 text-muted">Awaiting approval</div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-sm-6 col-lg-3">
                                    <div class="card dashboard-card">
                                        <div class="card-body">
                                            <div class="subheader">Largest Payment</div>
                                            <div class="h1 mb-0 me-2" id="largestPayment">Loading...</div>
                                            <div class="mt-1 text-muted">Single transaction</div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="row row-deck row-cards mt-3">
                                <div class="col-lg-8">
                                    <div class="card">
                                        <div class="card-header">
                                            <h3 class="card-title">Payment Value Trends</h3>
                                            <div class="card-actions">
                                                <a href="#" class="btn btn-sm btn-primary" onclick="loadValueTrends(); return false;">
                                                    <i class="ti ti-refresh icon"></i>
                                                    Refresh
                                                </a>
                                            </div>
                                        </div>
                                        <div class="card-body">
                                            <div style="height: 250px;">
                                                <canvas id="valueTrendsChart"></canvas>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-lg-4">
                                    <div class="card">
                                        <div class="card-header">
                                            <h3 class="card-title">Value Distribution by Bank</h3>
                                        </div>
                                        <div class="card-body">
                                            <div style="height: 250px;">
                                                <canvas id="valueDistributionChart"></canvas>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="row row-deck row-cards mt-3">
                                <div class="col-12">
                                    <div class="card">
                                        <div class="card-header">
                                            <h3 class="card-title">Top Beneficiaries by Value</h3>
                                        </div>
                                        <div class="table-responsive">
                                            <table class="table table-vcenter card-table table-striped">
                                                <thead>
                                                    <tr>
                                                        <th>Rank</th>
                                                        <th>Beneficiary</th>
                                                        <th>Total Value</th>
                                                        <th>Transactions</th>
                                                        <th>Average</th>
                                                        <th>Last Payment</th>
                                                    </tr>
                                                </thead>
                                                <tbody id="topBeneficiariesTableBody">
                                                    <tr>
                                                        <td colspan="6" class="text-center">
                                                            <div class="spinner-border spinner-border-sm text-muted" role="status"></div>
                                                            <span class="text-muted ms-2">Loading beneficiaries...</span>
                                                        </td>
                                                    </tr>
                                                </tbody>
                                            </table>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Volume Analysis Tab -->
                        <div class="tab-pane" id="tabs-volume" role="tabpanel">
                            <!-- KPI Cards Row -->
            <div class="row row-deck row-cards">
                <div class="col-sm-6 col-lg-3">
                    <div class="card dashboard-card">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div class="subheader">Pending Payments</div>
                                <div class="ms-auto lh-1">
                                    <span class="badge bg-warning-lt">This week</span>
                                </div>
                            </div>
                            <div class="d-flex align-items-baseline">
                                <div class="h1 mb-0 me-2" id="pendingPaymentsAmount">Loading...</div>
                            </div>
                            <div class="mt-1 text-muted" id="pendingPaymentsCount">0 schedules</div>
                            <div id="chart-pending" class="chart-sm"></div>
                        </div>
                    </div>
                </div>

                <div class="col-sm-6 col-lg-3">
                    <div class="card dashboard-card">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div class="subheader">Processed This Month</div>
                                <div class="ms-auto lh-1">
                                    <span class="badge bg-success-lt" id="processedGrowth">+0%</span>
                                </div>
                            </div>
                            <div class="d-flex align-items-baseline">
                                <div class="h1 mb-0 me-2" id="processedPaymentsAmount">Loading...</div>
                            </div>
                            <div class="mt-1 text-muted" id="processedPaymentsCount">0 schedules</div>
                            <div id="chart-processed" class="chart-sm"></div>
                        </div>
                    </div>
                </div>

                <div class="col-sm-6 col-lg-3">
                    <div class="card dashboard-card">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div class="subheader">Vouchers Generated</div>
                                <div class="ms-auto lh-1">
                                    <span class="badge bg-info-lt">This week</span>
                                </div>
                            </div>
                            <div class="h1 mb-3" id="vouchersGenerated">0</div>
                            <div class="d-flex mb-2">
                                <div>Awaiting approval</div>
                                <div class="ms-auto">
                                    <span class="text-muted" id="vouchersAwaiting">0</span>
                                </div>
                            </div>
                            <div class="progress progress-sm">
                                <div class="progress-bar bg-info" style="width: 0%" role="progressbar" id="voucherProgress"></div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-sm-6 col-lg-3">
                    <div class="card dashboard-card">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div class="subheader">Active Beneficiaries</div>
                            </div>
                            <div class="h1 mb-3" id="activeBeneficiaries">0</div>
                            <div class="d-flex mb-2">
                                <div>Total registered</div>
                                <div class="ms-auto">
                                    <span class="text-muted" id="totalBeneficiaries">0</span>
                                </div>
                            </div>
                            <div class="progress progress-sm">
                                <div class="progress-bar bg-success" style="width: 0%" role="progressbar" id="beneficiaryProgress"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Charts Row -->
            <div class="row row-deck row-cards mt-3">
                <div class="col-lg-8">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">Payment Disbursement Trends</h3>
                            <div class="card-actions">
                                <a href="#" class="btn btn-sm btn-primary" onclick="loadPaymentTrends(); return false;">
                                    <i class="ti ti-refresh icon"></i>
                                    Refresh
                                </a>
                            </div>
                        </div>
                        <div class="card-body">
                            <div style="height: 250px;">
                                <canvas id="paymentTrendsChart"></canvas>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-4">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">Payment Status Distribution</h3>
                        </div>
                        <div class="card-body">
                            <div style="height: 250px;">
                                <canvas id="paymentStatusChart"></canvas>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Payment Timeline -->
            <div class="row row-deck row-cards mt-3">
                <div class="col-12">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">Payment Schedule Timeline</h3>
                        </div>
                        <div class="card-body">
                            <div style="height: 300px;" id="paymentTimelineChart"></div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Recent Payment Schedules Table -->
            <div class="row row-cards mt-3 mb-4">
                <div class="col-12">
                    <div class="card">
                        <div class="card-header">
                            <h3 class="card-title">Recent Payment Schedules</h3>
                            <div class="card-actions">
                                <div class="input-group input-group-flat">
                                    <input type="text" class="form-control form-control-sm" placeholder="Search schedules..." id="searchInput">
                                    <span class="input-group-text">
                                        <i class="ti ti-search icon"></i>
                                    </span>
                                </div>
                            </div>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-vcenter card-table table-striped">
                                <thead>
                                    <tr>
                                        <th>Schedule Code</th>
                                        <th>BCL Code</th>
                                        <th>Bank</th>
                                        <th>Branch</th>
                                        <th>Status</th>
                                        <th>Date</th>
                                        <th class="w-1"></th>
                                    </tr>
                                </thead>
                                <tbody id="paymentSchedulesTableBody">
                                    <tr>
                                        <td colspan="7" class="text-center">
                                            <div class="spinner-border spinner-border-sm text-muted" role="status"></div>
                                            <span class="text-muted ms-2">Loading payment schedules...</span>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                        <div class="card-footer d-flex align-items-center">
                            <p class="m-0 text-muted">Showing <span id="showingCount">0</span> of <span id="totalCount">0</span> entries</p>
                        </div>
                    </div>
                </div>
            </div>
                        </div>

                        <!-- Timeline View Tab -->
                        <div class="tab-pane" id="tabs-timeline" role="tabpanel">
                            <div class="row row-deck row-cards">
                                <div class="col-12">
                                    <div class="card">
                                        <div class="card-header">
                                            <h3 class="card-title">Payment Processing Timeline</h3>
                                            <div class="card-actions">
                                                <a href="#" class="btn btn-sm btn-primary" onclick="loadTimelineData(); return false;">
                                                    <i class="ti ti-refresh icon"></i>
                                                    Refresh
                                                </a>
                                            </div>
                                        </div>
                                        <div class="card-body">
                                            <div id="timelineGanttChart" style="height: 300px;"></div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="row row-deck row-cards mt-3">
                                <div class="col-lg-6">
                                    <div class="card">
                                        <div class="card-header">
                                            <h3 class="card-title">Processing Duration Analysis</h3>
                                        </div>
                                        <div class="card-body">
                                            <div style="height: 250px;">
                                                <canvas id="durationChart"></canvas>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-lg-6">
                                    <div class="card">
                                        <div class="card-header">
                                            <h3 class="card-title">Payment Status Timeline</h3>
                                        </div>
                                        <div class="card-body">
                                            <div style="height: 250px;">
                                                <canvas id="statusTimelineChart"></canvas>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Core JS -->
<script src="https://cdn.jsdelivr.net/npm/@tabler/core@1.0.0-beta20/dist/js/tabler.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.js"></script>
<script src="https://cdn.jsdelivr.net/npm/echarts@5.4.3/dist/echarts.min.js"></script>

<!-- Dashboard JavaScript -->
<script src="${contextPath}/assets/js/custom/fsm-dashboard.js"></script>

<script>
// Export report function
function exportReport() {
    alert('Export functionality will be implemented soon');
}
</script>

</body>
</html>
