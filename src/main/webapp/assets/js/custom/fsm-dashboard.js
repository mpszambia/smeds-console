/**
 * FSM (Financial Services Module) Dashboard
 * Uses Tabler UI Framework + Chart.js + Apache ECharts
 */

// Tabler color palette for consistent theming
const tablerColors = {
    primary: '#206bc4',
    secondary: '#626976',
    success: '#2fb344',
    danger: '#d63939',
    warning: '#f76707',
    info: '#4299e1',
    light: '#f8f9fa',
    dark: '#354052'
};

// Dashboard data cache
let dashboardData = {
    kpis: {},
    trends: [],
    schedules: [],
    statusDistribution: {}
};

/**
 * Get context path from current URL
 */
function getContextPath() {
    return window.location.pathname.substring(0, window.location.pathname.indexOf("/", 2));
}

/**
 * Initialize the FSM Dashboard
 */
document.addEventListener('DOMContentLoaded', function() {
    console.log('Initializing FSM Dashboard with Tabler...');

    // Load dashboard data for Value tab (default)
    loadValueTabData();

    // Initialize tooltips (Tabler feature)
    var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    tooltipTriggerList.map(function (tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl);
    });

    // Tab change event listeners
    const tabElements = document.querySelectorAll('[data-bs-toggle="tab"]');
    tabElements.forEach(function(tab) {
        tab.addEventListener('shown.bs.tab', function(event) {
            const targetTab = event.target.getAttribute('href');
            handleTabChange(targetTab);
        });
    });
});

/**
 * Load all dashboard data from backend
 */
async function loadDashboardData() {
    try {
        // Load KPIs
        await loadKPIs();

        // Load payment trends
        await loadPaymentTrends();

        // Load payment status distribution
        await loadPaymentStatusDistribution();

        // Load payment schedules table
        await loadPaymentSchedules();

        // Load payment timeline
        await loadPaymentTimeline();

    } catch (error) {
        console.error('Error loading dashboard data:', error);
        showErrorNotification('Failed to load dashboard data');
    }
}

/**
 * Load KPI Cards Data
 */
async function loadKPIs() {
    try {
        // Using mock data until proper persistence API integration
        const kpis = {
            pendingPayments: {
                amount: 2500000,
                count: 124,
                trend: 5
            },
            processedPayments: {
                amount: 8700000,
                count: 456,
                growth: 18
            },
            vouchersGenerated: {
                total: 1234,
                awaiting: 89
            },
            beneficiaries: {
                active: 5678,
                total: 6200
            }
        };

        // Update KPI cards
        updateKPICards(kpis);

        // Create sparkline charts for KPI cards (Tabler feature)
        createSparklineCharts(kpis);

    } catch (error) {
        console.error('Error loading KPIs:', error);
    }
}

/**
 * Update KPI card values
 */
function updateKPICards(kpis) {
    // Pending Payments
    document.getElementById('pendingPaymentsAmount').textContent = formatCurrency(kpis.pendingPayments.amount);
    document.getElementById('pendingPaymentsCount').textContent = `${kpis.pendingPayments.count} schedules`;

    // Processed Payments
    document.getElementById('processedPaymentsAmount').textContent = formatCurrency(kpis.processedPayments.amount);
    document.getElementById('processedPaymentsCount').textContent = `${kpis.processedPayments.count} schedules`;
    document.getElementById('processedGrowth').textContent = `+${kpis.processedPayments.growth}%`;

    // Vouchers
    document.getElementById('vouchersGenerated').textContent = kpis.vouchersGenerated.total;
    document.getElementById('vouchersAwaiting').textContent = kpis.vouchersGenerated.awaiting;
    const voucherProgress = ((kpis.vouchersGenerated.total - kpis.vouchersGenerated.awaiting) / kpis.vouchersGenerated.total * 100).toFixed(0);
    document.getElementById('voucherProgress').style.width = voucherProgress + '%';

    // Beneficiaries
    document.getElementById('activeBeneficiaries').textContent = kpis.beneficiaries.active.toLocaleString();
    document.getElementById('totalBeneficiaries').textContent = kpis.beneficiaries.total.toLocaleString();
    const beneficiaryProgress = (kpis.beneficiaries.active / kpis.beneficiaries.total * 100).toFixed(0);
    document.getElementById('beneficiaryProgress').style.width = beneficiaryProgress + '%';
}

/**
 * Create sparkline charts in KPI cards
 */
function createSparklineCharts(kpis) {
    // Pending payments trend sparkline
    const pendingCtx = document.getElementById('chart-pending');
    if (pendingCtx) {
        new Chart(pendingCtx, {
            type: 'line',
            data: {
                labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                datasets: [{
                    data: [2.1, 2.3, 2.5, 2.4, 2.6, 2.5, 2.5],
                    borderColor: tablerColors.warning,
                    backgroundColor: 'transparent',
                    borderWidth: 2,
                    pointRadius: 0,
                    tension: 0.4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false }, tooltip: { enabled: false } },
                scales: {
                    x: { display: false },
                    y: { display: false }
                }
            }
        });
    }

    // Processed payments trend sparkline
    const processedCtx = document.getElementById('chart-processed');
    if (processedCtx) {
        new Chart(processedCtx, {
            type: 'line',
            data: {
                labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                datasets: [{
                    data: [7.2, 7.5, 8.1, 8.3, 8.5, 8.6, 8.7],
                    borderColor: tablerColors.success,
                    backgroundColor: 'transparent',
                    borderWidth: 2,
                    pointRadius: 0,
                    tension: 0.4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false }, tooltip: { enabled: false } },
                scales: {
                    x: { display: false },
                    y: { display: false }
                }
            }
        });
    }
}

/**
 * Load and display payment trends chart (Chart.js)
 */
async function loadPaymentTrends() {
    try {
        // Using mock data until proper persistence API integration
        const trendsData = {
            labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
            pending: [1.2, 1.5, 1.3, 1.8, 2.0, 2.5],
            processed: [5.5, 6.2, 6.8, 7.5, 8.0, 8.7],
            approved: [4.8, 5.5, 6.0, 6.8, 7.2, 7.8]
        };

        const ctx = document.getElementById('paymentTrendsChart');
        if (ctx) {
            new Chart(ctx, {
                type: 'line',
                data: {
                    labels: trendsData.labels,
                    datasets: [
                        {
                            label: 'Processed',
                            data: trendsData.processed,
                            borderColor: tablerColors.success,
                            backgroundColor: hexToRgba(tablerColors.success, 0.1),
                            fill: true,
                            tension: 0.4
                        },
                        {
                            label: 'Approved',
                            data: trendsData.approved,
                            borderColor: tablerColors.primary,
                            backgroundColor: hexToRgba(tablerColors.primary, 0.1),
                            fill: true,
                            tension: 0.4
                        },
                        {
                            label: 'Pending',
                            data: trendsData.pending,
                            borderColor: tablerColors.warning,
                            backgroundColor: hexToRgba(tablerColors.warning, 0.1),
                            fill: true,
                            tension: 0.4
                        }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'top',
                            labels: {
                                usePointStyle: true,
                                padding: 15
                            }
                        },
                        tooltip: {
                            mode: 'index',
                            intersect: false,
                            callbacks: {
                                label: function(context) {
                                    return context.dataset.label + ': K ' + context.parsed.y + 'M';
                                }
                            }
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                callback: function(value) {
                                    return 'K ' + value + 'M';
                                }
                            }
                        }
                    }
                }
            });
        }
    } catch (error) {
        console.error('Error loading payment trends:', error);
    }
}

/**
 * Load and display payment status distribution (Chart.js Doughnut)
 */
async function loadPaymentStatusDistribution() {
    try {
        // Using mock data until proper persistence API integration
        const statusData = {
            labels: ['Processed', 'Pending', 'Approved', 'Rejected'],
            values: [456, 124, 89, 12]
        };

        const ctx = document.getElementById('paymentStatusChart');
        if (ctx) {
            new Chart(ctx, {
                type: 'doughnut',
                data: {
                    labels: statusData.labels,
                    datasets: [{
                        data: statusData.values,
                        backgroundColor: [
                            tablerColors.success,
                            tablerColors.warning,
                            tablerColors.primary,
                            tablerColors.danger
                        ],
                        borderWidth: 2,
                        borderColor: '#fff'
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom',
                            labels: {
                                padding: 15,
                                usePointStyle: true
                            }
                        },
                        tooltip: {
                            callbacks: {
                                label: function(context) {
                                    const total = context.dataset.data.reduce((a, b) => a + b, 0);
                                    const percentage = ((context.parsed / total) * 100).toFixed(1);
                                    return context.label + ': ' + context.parsed + ' (' + percentage + '%)';
                                }
                            }
                        }
                    }
                }
            });
        }
    } catch (error) {
        console.error('Error loading payment status distribution:', error);
    }
}

/**
 * Load and display payment timeline (Apache ECharts Gantt)
 */
async function loadPaymentTimeline() {
    try {
        const chartDom = document.getElementById('paymentTimelineChart');
        if (!chartDom) return;

        const myChart = echarts.init(chartDom);

        // TODO: Replace with actual API data
        const timelineData = [
            {
                name: 'PS-2026-001',
                value: ['2026-06-01', '2026-06-05', 'Pending'],
                itemStyle: { color: tablerColors.warning }
            },
            {
                name: 'PS-2026-002',
                value: ['2026-06-03', '2026-06-08', 'Approved'],
                itemStyle: { color: tablerColors.primary }
            },
            {
                name: 'PS-2026-003',
                value: ['2026-06-06', '2026-06-12', 'Processing'],
                itemStyle: { color: tablerColors.info }
            },
            {
                name: 'PS-2026-004',
                value: ['2026-06-02', '2026-06-07', 'Completed'],
                itemStyle: { color: tablerColors.success }
            }
        ];

        const option = {
            tooltip: {
                formatter: function (params) {
                    return params.marker + params.name + ': ' + params.value[2];
                }
            },
            grid: {
                left: '10%',
                right: '5%',
                top: '10%',
                bottom: '10%'
            },
            xAxis: {
                type: 'time',
                axisLabel: {
                    formatter: function (val) {
                        return echarts.format.formatTime('MM-dd', val);
                    }
                }
            },
            yAxis: {
                type: 'category',
                data: timelineData.map(item => item.name)
            },
            series: [{
                type: 'bar',
                data: timelineData.map(item => ({
                    name: item.name,
                    value: [item.value[0], item.value[1]],
                    itemStyle: item.itemStyle
                })),
                encode: {
                    x: [0, 1],
                    y: 2
                }
            }]
        };

        myChart.setOption(option);

        // Responsive resize
        window.addEventListener('resize', function() {
            myChart.resize();
        });

    } catch (error) {
        console.error('Error loading payment timeline:', error);
    }
}

/**
 * Load payment schedules table
 */
async function loadPaymentSchedules(page = 1, searchTerm = '') {
    try {
        const tbody = document.getElementById('paymentSchedulesTableBody');
        if (!tbody) return;

        // Using mock data until proper persistence API integration
        tbody.innerHTML = '<tr><td colspan="7" class="text-center"><div class="spinner-border spinner-border-sm text-muted" role="status"></div><span class="text-muted ms-2">Loading payment schedules...</span></td></tr>';

        // Simulate API call
        setTimeout(() => {
            const schedules = getMockPaymentSchedules();
            renderPaymentSchedulesTable(schedules);
            updatePagination(schedules.length, 681, page);
        }, 500);

    } catch (error) {
        console.error('Error loading payment schedules:', error);
    }
}

/**
 * Render payment schedules table
 */
function renderPaymentSchedulesTable(schedules) {
    const tbody = document.getElementById('paymentSchedulesTableBody');
    if (!tbody) return;

    if (schedules.length === 0) {
        tbody.innerHTML = '<tr><td colspan="8" class="text-center text-muted">No payment schedules found</td></tr>';
        return;
    }

    tbody.innerHTML = schedules.map(schedule => `
        <tr>
            <td>
                <div class="d-flex py-1 align-items-center">
                    <div class="flex-fill">
                        <div class="font-weight-medium">${schedule.scheduleCode}</div>
                    </div>
                </div>
            </td>
            <td class="text-muted">${schedule.bclCode}</td>
            <td class="text-muted">${schedule.bank}</td>
            <td class="text-muted">${schedule.branch}</td>
            <td>${formatCurrency(schedule.amount)}</td>
            <td>
                <span class="badge ${getStatusBadgeClass(schedule.status)}">${schedule.status}</span>
            </td>
            <td class="text-muted">${schedule.date}</td>
            <td>
                <div class="btn-list flex-nowrap">
                    <a href="#" class="btn btn-sm btn-icon" title="View details">
                        <i class="ti ti-eye"></i>
                    </a>
                    <a href="#" class="btn btn-sm btn-icon" title="Process">
                        <i class="ti ti-check"></i>
                    </a>
                </div>
            </td>
        </tr>
    `).join('');
}

/**
 * Update pagination
 */
function updatePagination(showing, total, currentPage) {
    document.getElementById('showingCount').textContent = showing;
    document.getElementById('totalCount').textContent = total;

    // TODO: Implement full pagination
}

/**
 * Get status badge class (Tabler badge styles)
 */
function getStatusBadgeClass(status) {
    const statusMap = {
        'Pending': 'bg-warning-lt',
        'Approved': 'bg-primary-lt',
        'Processing': 'bg-info-lt',
        'Completed': 'bg-success-lt',
        'Rejected': 'bg-danger-lt'
    };
    return statusMap[status] || 'bg-secondary-lt';
}

/**
 * Format currency
 */
function formatCurrency(amount) {
    return 'K ' + (amount / 1000000).toFixed(2) + 'M';
}

/**
 * Convert hex color to rgba
 */
function hexToRgba(hex, alpha) {
    const r = parseInt(hex.slice(1, 3), 16);
    const g = parseInt(hex.slice(3, 5), 16);
    const b = parseInt(hex.slice(5, 7), 16);
    return `rgba(${r}, ${g}, ${b}, ${alpha})`;
}

/**
 * Show error notification (Tabler toast)
 */
function showErrorNotification(message) {
    // TODO: Implement Tabler toast notification
    console.error(message);
}

/**
 * Mock data (to be replaced with real API calls)
 */
function getMockPaymentSchedules() {
    return [
        {
            scheduleCode: 'PS-2026-001',
            bclCode: 'BCL-001-2026',
            bank: 'Zanaco',
            branch: 'Lusaka Main',
            amount: 150000,
            status: 'Pending',
            date: '12 Jun, 2026'
        },
        {
            scheduleCode: 'PS-2026-002',
            bclCode: 'BCL-002-2026',
            bank: 'Stanbic',
            branch: 'Kitwe',
            amount: 250000,
            status: 'Approved',
            date: '11 Jun, 2026'
        },
        {
            scheduleCode: 'PS-2026-003',
            bclCode: 'BCL-003-2026',
            bank: 'FNB',
            branch: 'Ndola',
            amount: 180000,
            status: 'Processing',
            date: '10 Jun, 2026'
        },
        {
            scheduleCode: 'PS-2026-004',
            bclCode: 'BCL-004-2026',
            bank: 'Zanaco',
            branch: 'Chipata',
            amount: 95000,
            status: 'Completed',
            date: '09 Jun, 2026'
        },
        {
            scheduleCode: 'PS-2026-005',
            bclCode: 'BCL-005-2026',
            bank: 'Atlas Mara',
            branch: 'Livingstone',
            amount: 220000,
            status: 'Pending',
            date: '08 Jun, 2026'
        }
    ];
}

// Search functionality
document.addEventListener('DOMContentLoaded', function() {
    const searchInput = document.getElementById('searchInput');
    if (searchInput) {
        searchInput.addEventListener('input', function(e) {
            const searchTerm = e.target.value;
            loadPaymentSchedules(1, searchTerm);
        });
    }
});

/**
 * Handle tab changes
 */
function handleTabChange(targetTab) {
    console.log('Tab changed to:', targetTab);

    switch(targetTab) {
        case '#tabs-value':
            // Value tab already loaded on initial page load
            break;
        case '#tabs-volume':
            loadDashboardData();
            break;
        case '#tabs-timeline':
            loadTimelineTabData();
            break;
    }
}

/**
 * Load Timeline Tab Data
 */
function loadTimelineTabData() {
    loadTimelineGanttChart();
    loadDurationChart();
    loadStatusTimelineChart();
}

/**
 * Load Timeline Gantt Chart (ECharts)
 */
function loadTimelineGanttChart() {
    const chartDom = document.getElementById('timelineGanttChart');
    if (!chartDom) return;

    const myChart = echarts.init(chartDom);

    // Mock data - replace with API call
    const timelineData = [
        {
            name: 'PS-2026-001',
            value: ['2026-06-01', '2026-06-05'],
            itemStyle: { color: tablerColors.warning }
        },
        {
            name: 'PS-2026-002',
            value: ['2026-06-03', '2026-06-08'],
            itemStyle: { color: tablerColors.primary }
        },
        {
            name: 'PS-2026-003',
            value: ['2026-06-06', '2026-06-12'],
            itemStyle: { color: tablerColors.info }
        },
        {
            name: 'PS-2026-004',
            value: ['2026-06-02', '2026-06-07'],
            itemStyle: { color: tablerColors.success }
        },
        {
            name: 'PS-2026-005',
            value: ['2026-06-08', '2026-06-14'],
            itemStyle: { color: tablerColors.warning }
        }
    ];

    const option = {
        tooltip: {
            formatter: function (params) {
                const start = new Date(params.value[0]).toLocaleDateString();
                const end = new Date(params.value[1]).toLocaleDateString();
                return params.name + '<br/>Start: ' + start + '<br/>End: ' + end;
            }
        },
        grid: {
            left: '12%',
            right: '5%',
            top: '5%',
            bottom: '10%'
        },
        xAxis: {
            type: 'time',
            axisLabel: {
                formatter: function (val) {
                    return echarts.format.formatTime('MM-dd', val);
                }
            }
        },
        yAxis: {
            type: 'category',
            data: timelineData.map(item => item.name)
        },
        series: [{
            type: 'custom',
            renderItem: function (params, api) {
                const categoryIndex = api.value(2);
                const start = api.coord([api.value(0), categoryIndex]);
                const end = api.coord([api.value(1), categoryIndex]);
                const height = api.size([0, 1])[1] * 0.6;

                return {
                    type: 'rect',
                    shape: {
                        x: start[0],
                        y: start[1] - height / 2,
                        width: end[0] - start[0],
                        height: height
                    },
                    style: api.style()
                };
            },
            encode: {
                x: [0, 1],
                y: 2
            },
            data: timelineData.map((item, idx) => ({
                value: [item.value[0], item.value[1], idx],
                itemStyle: item.itemStyle
            }))
        }]
    };

    myChart.setOption(option);

    window.addEventListener('resize', function() {
        myChart.resize();
    });
}

/**
 * Load Duration Chart (Chart.js)
 */
function loadDurationChart() {
    const ctx = document.getElementById('durationChart');
    if (!ctx) return;

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: ['PS-001', 'PS-002', 'PS-003', 'PS-004', 'PS-005'],
            datasets: [{
                label: 'Processing Days',
                data: [4, 5, 6, 5, 6],
                backgroundColor: tablerColors.primary
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    title: {
                        display: true,
                        text: 'Days'
                    }
                }
            }
        }
    });
}

/**
 * Load Status Timeline Chart (Chart.js)
 */
function loadStatusTimelineChart() {
    const ctx = document.getElementById('statusTimelineChart');
    if (!ctx) return;

    new Chart(ctx, {
        type: 'line',
        data: {
            labels: ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
            datasets: [
                {
                    label: 'Completed',
                    data: [12, 19, 25, 32],
                    borderColor: tablerColors.success,
                    backgroundColor: hexToRgba(tablerColors.success, 0.1),
                    fill: true,
                    tension: 0.4
                },
                {
                    label: 'Pending',
                    data: [8, 12, 10, 15],
                    borderColor: tablerColors.warning,
                    backgroundColor: hexToRgba(tablerColors.warning, 0.1),
                    fill: true,
                    tension: 0.4
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    position: 'top'
                }
            },
            scales: {
                y: {
                    beginAtZero: true
                }
            }
        }
    });
}

/**
 * Load Value Tab Data
 */
function loadValueTabData() {
    loadValueKPIs();
    loadValueTrends();
    loadValueDistributionChart();
    loadTopBeneficiaries();
}

/**
 * Load Value KPIs
 */
function loadValueKPIs() {
    // Using mock data until proper persistence API integration
    const valueKPIs = {
        totalDisbursed: 45600000,
        avgPayment: 125000,
        pendingValue: 8500000,
        largestPayment: 850000
    };

    document.getElementById('totalDisbursedValue').textContent = formatCurrency(valueKPIs.totalDisbursed);
    document.getElementById('avgPaymentValue').textContent = formatCurrency(valueKPIs.avgPayment);
    document.getElementById('pendingValue').textContent = formatCurrency(valueKPIs.pendingValue);
    document.getElementById('largestPayment').textContent = formatCurrency(valueKPIs.largestPayment);
}

/**
 * Load Value Trends Chart (Chart.js)
 */
function loadValueTrends() {
    // Using mock data until proper persistence API integration
    const ctx = document.getElementById('valueTrendsChart');
    if (!ctx) return;

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
            datasets: [
                {
                    label: 'Disbursed (K M)',
                    data: [32.5, 38.2, 42.8, 45.5, 48.0, 45.6],
                    backgroundColor: tablerColors.success,
                    yAxisID: 'y'
                },
                {
                    label: 'Average Payment (K)',
                    data: [95, 105, 115, 120, 125, 125],
                    type: 'line',
                    borderColor: tablerColors.primary,
                    backgroundColor: 'transparent',
                    tension: 0.4,
                    yAxisID: 'y1'
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            interaction: {
                mode: 'index',
                intersect: false
            },
            plugins: {
                legend: {
                    position: 'top'
                }
            },
            scales: {
                y: {
                    type: 'linear',
                    display: true,
                    position: 'left',
                    title: {
                        display: true,
                        text: 'Total (K M)'
                    }
                },
                y1: {
                    type: 'linear',
                    display: true,
                    position: 'right',
                    title: {
                        display: true,
                        text: 'Average (K)'
                    },
                    grid: {
                        drawOnChartArea: false
                    }
                }
            }
        }
    });
}

/**
 * Load Value Distribution Chart (Chart.js)
 */
function loadValueDistributionChart() {
    // Using mock data until proper persistence API integration
    const ctx = document.getElementById('valueDistributionChart');
    if (!ctx) return;

    new Chart(ctx, {
        type: 'doughnut',
        data: {
            labels: ['Zanaco', 'Stanbic', 'FNB', 'Atlas Mara', 'Others'],
            datasets: [{
                data: [15.2, 12.8, 9.5, 5.3, 2.8],
                backgroundColor: [
                    tablerColors.primary,
                    tablerColors.success,
                    tablerColors.warning,
                    tablerColors.info,
                    tablerColors.secondary
                ],
                borderWidth: 2,
                borderColor: '#fff'
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    position: 'bottom',
                    labels: {
                        padding: 15,
                        usePointStyle: true
                    }
                },
                tooltip: {
                    callbacks: {
                        label: function(context) {
                            return context.label + ': K ' + context.parsed + 'M';
                        }
                    }
                }
            }
        }
    });
}

/**
 * Load Top Beneficiaries Table
 */
function loadTopBeneficiaries() {
    // Using mock data until proper persistence API integration
    const tbody = document.getElementById('topBeneficiariesTableBody');
    if (!tbody) return;

    const beneficiaries = [
        { rank: 1, name: 'John Mwale', totalValue: 850000, transactions: 12, average: 70833, lastPayment: '10 Jun, 2026' },
        { rank: 2, name: 'Sarah Banda', totalValue: 720000, transactions: 10, average: 72000, lastPayment: '11 Jun, 2026' },
        { rank: 3, name: 'David Phiri', totalValue: 680000, transactions: 9, average: 75556, lastPayment: '09 Jun, 2026' },
        { rank: 4, name: 'Grace Lungu', totalValue: 620000, transactions: 8, average: 77500, lastPayment: '12 Jun, 2026' },
        { rank: 5, name: 'Moses Tembo', totalValue: 580000, transactions: 7, average: 82857, lastPayment: '08 Jun, 2026' }
    ];

    tbody.innerHTML = beneficiaries.map(b => `
        <tr>
            <td><strong>#${b.rank}</strong></td>
            <td>${b.name}</td>
            <td><strong>${formatCurrency(b.totalValue)}</strong></td>
            <td>${b.transactions}</td>
            <td>${formatCurrency(b.average)}</td>
            <td class="text-muted">${b.lastPayment}</td>
        </tr>
    `).join('');
}
