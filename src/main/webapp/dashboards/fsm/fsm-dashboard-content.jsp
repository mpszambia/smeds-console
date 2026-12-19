<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}"/>

<div class="container-xl">
    <!-- Page header -->
    <div class="page-header d-print-none">
        <div class="row g-2 align-items-center">
            <div class="col">
                <h2 class="page-title">
                    <i class="ti ti-coin me-2"></i>
                    Financial Services Dashboard
                </h2>
                <div class="text-muted mt-1">Overview of payment schedules, disbursements, and beneficiaries</div>
            </div>
            <div class="col-auto ms-auto d-print-none">
                <div class="btn-list">
                    <a href="#" class="btn btn-primary d-none d-sm-inline-block" data-bs-toggle="modal" data-bs-target="#modal-report">
                        <i class="ti ti-download icon"></i>
                        Export Report
                    </a>
                    <a href="#" class="btn btn-primary d-sm-none btn-icon" data-bs-toggle="modal" data-bs-target="#modal-report" aria-label="Export">
                        <i class="ti ti-download icon"></i>
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- KPI Cards Row -->
    <div class="row row-deck row-cards">
        <div class="col-sm-6 col-lg-3">
            <div class="card dashboard-card">
                <div class="card-body">
                    <div class="d-flex align-items-center">
                        <div class="subheader">Pending Payments</div>
                        <div class="ms-auto lh-1">
                            <div class="dropdown">
                                <a class="dropdown-toggle text-muted" href="#" data-bs-toggle="dropdown" aria-haspopup="true" aria-expanded="false">Last 7 days</a>
                                <div class="dropdown-menu dropdown-menu-end">
                                    <a class="dropdown-item active" href="#">Last 7 days</a>
                                    <a class="dropdown-item" href="#">Last 30 days</a>
                                    <a class="dropdown-item" href="#">Last 3 months</a>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="d-flex align-items-baseline">
                        <div class="h1 mb-0 me-2" id="pendingPaymentsAmount">K 0.00</div>
                        <div class="me-auto">
                            <span class="badge bg-warning-lt" id="pendingPaymentsCount">0 schedules</span>
                        </div>
                    </div>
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
                        <div class="h1 mb-0 me-2" id="processedPaymentsAmount">K 0.00</div>
                        <div class="me-auto">
                            <span class="text-muted" id="processedPaymentsCount">0 schedules</span>
                        </div>
                    </div>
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
                        <a href="#" class="btn btn-sm btn-primary">
                            <i class="ti ti-refresh icon"></i>
                            Refresh
                        </a>
                    </div>
                </div>
                <div class="card-body">
                    <div class="chart-container">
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
                    <div class="chart-container">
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
                    <div class="card-actions">
                        <div class="dropdown">
                            <a href="#" class="btn-action dropdown-toggle" data-bs-toggle="dropdown">
                                <i class="ti ti-dots-vertical icon"></i>
                            </a>
                            <div class="dropdown-menu dropdown-menu-end">
                                <a href="#" class="dropdown-item">Export to PDF</a>
                                <a href="#" class="dropdown-item">Export to Excel</a>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="card-body">
                    <div id="paymentTimelineChart" class="chart-lg"></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Recent Payment Schedules Table -->
    <div class="row row-cards mt-3">
        <div class="col-12">
            <div class="card">
                <div class="card-header">
                    <h3 class="card-title">Recent Payment Schedules</h3>
                    <div class="card-actions">
                        <div class="input-group input-group-flat">
                            <input type="text" class="form-control form-control-sm" placeholder="Search schedules..." id="searchInput">
                            <span class="input-group-text">
                                <a href="#" class="link-secondary" title="Search" data-bs-toggle="tooltip">
                                    <i class="ti ti-search icon"></i>
                                </a>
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
                                <th>Amount</th>
                                <th>Status</th>
                                <th>Date</th>
                                <th class="w-1"></th>
                            </tr>
                        </thead>
                        <tbody id="paymentSchedulesTableBody">
                            <!-- Data will be loaded here via AJAX -->
                            <tr>
                                <td colspan="8" class="text-center">
                                    <div class="spinner-border spinner-border-sm text-muted" role="status"></div>
                                    <span class="text-muted ms-2">Loading payment schedules...</span>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
                <div class="card-footer d-flex align-items-center">
                    <p class="m-0 text-muted">Showing <span id="showingCount">0</span> of <span id="totalCount">0</span> entries</p>
                    <ul class="pagination m-0 ms-auto" id="pagination">
                        <!-- Pagination will be generated here -->
                    </ul>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Export Report Modal -->
<div class="modal modal-blur fade" id="modal-report" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-lg" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Export Financial Report</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="mb-3">
                    <label class="form-label">Date Range</label>
                    <div class="row g-2">
                        <div class="col">
                            <input type="date" class="form-control" placeholder="Start date">
                        </div>
                        <div class="col">
                            <input type="date" class="form-control" placeholder="End date">
                        </div>
                    </div>
                </div>
                <div class="mb-3">
                    <label class="form-label">Report Type</label>
                    <select class="form-select">
                        <option value="summary">Summary Report</option>
                        <option value="detailed">Detailed Report</option>
                        <option value="beneficiary">Beneficiary Report</option>
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label">Format</label>
                    <div class="form-selectgroup">
                        <label class="form-selectgroup-item">
                            <input type="radio" name="report-format" value="pdf" class="form-selectgroup-input" checked>
                            <span class="form-selectgroup-label">PDF</span>
                        </label>
                        <label class="form-selectgroup-item">
                            <input type="radio" name="report-format" value="excel" class="form-selectgroup-input">
                            <span class="form-selectgroup-label">Excel</span>
                        </label>
                        <label class="form-selectgroup-item">
                            <input type="radio" name="report-format" value="csv" class="form-selectgroup-input">
                            <span class="form-selectgroup-label">CSV</span>
                        </label>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <a href="#" class="btn btn-link link-secondary" data-bs-dismiss="modal">Cancel</a>
                <a href="#" class="btn btn-primary ms-auto" data-bs-dismiss="modal">
                    <i class="ti ti-download icon"></i>
                    Generate Report
                </a>
            </div>
        </div>
    </div>
</div>

<script src="${contextPath}/assets/js/custom/fsm-dashboard.js"></script>
