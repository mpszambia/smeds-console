# Tabler Dashboard Implementation Guide for AgroPay Console

## Overview

This guide documents the implementation of modern, visually appealing dashboards for AgroPay Console using:
- **Tabler** - Free, open-source admin dashboard UI framework (MIT License)
- **Chart.js** - Simple, beautiful charts
- **Apache ECharts** - Advanced visualizations

**Implementation Date:** June 12, 2026
**First Module:** FSM (Financial Services Module)

---

## Architecture

### Technology Stack

```
┌─────────────────────────────────────┐
│   Tabler UI Framework (CDN)         │
│   - Layout & Navigation             │
│   - Components & Cards              │
│   - 1,500+ Tabler Icons            │
│   - Responsive Grid System          │
└─────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────┐
│   Chart.js (CDN)                    │
│   - Line, Bar, Pie Charts           │
│   - Sparklines                      │
│   - Responsive & Animated           │
└─────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────┐
│   Apache ECharts (CDN)              │
│   - Timeline/Gantt Charts           │
│   - Sankey Diagrams                 │
│   - Geographic Maps                 │
└─────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────┐
│   JSP Backend (Existing)            │
│   - JSON API Endpoints              │
│   - Database Queries                │
│   - Authentication                  │
└─────────────────────────────────────┘
```

---

## File Structure

```
web/agropay-console.war/
├── layouts/
│   ├── tabler-master.jsp          # Master layout template
│   ├── tabler-sidebar.jsp         # Sidebar navigation
│   └── tabler-header.jsp          # Top header with user menu
│
├── dashboards/
│   └── fsm/
│       ├── fsm-dashboard.jsp          # Dashboard entry point
│       └── fsm-dashboard-content.jsp  # Dashboard HTML content
│
├── api/
│   └── data/
│       └── fsm/
│           └── pendingPaymentSchedulesData.json.jsp  # JSON API
│
└── assets/
    └── js/
        └── custom/
            └── fsm-dashboard.js       # Dashboard JavaScript
```

---

## FSM Dashboard Components

### 1. KPI Cards (4 Cards)
- **Pending Payments** - Amount and count with sparkline
- **Processed This Month** - Amount, count, and growth percentage
- **Vouchers Generated** - Total and awaiting approval
- **Active Beneficiaries** - Active vs total registered

**Features:**
- Real-time updates
- Sparkline trend indicators
- Progress bars
- Color-coded status badges

### 2. Payment Trends Chart (Chart.js Line Chart)
- **Type:** Multi-line area chart
- **Data:** 6 months of payment trends
- **Lines:** Processed, Approved, Pending
- **Features:**
  - Smooth curves (tension: 0.4)
  - Filled areas with transparency
  - Interactive tooltips
  - Responsive sizing

### 3. Payment Status Distribution (Chart.js Doughnut Chart)
- **Type:** Doughnut chart
- **Data:** Distribution by status
- **Features:**
  - Color-coded segments
  - Percentage labels
  - Legend at bottom
  - Click to filter

### 4. Payment Timeline (Apache ECharts Gantt)
- **Type:** Horizontal bar (Gantt-style)
- **Data:** Payment schedules with date ranges
- **Features:**
  - Color-coded by status
  - Zoom and pan
  - Date range selector
  - Export to image

### 5. Recent Payment Schedules Table
- **Type:** Tabler data table
- **Features:**
  - Sortable columns
  - Search/filter
  - Pagination
  - Action buttons (View, Process)
  - Status badges

---

## Implementation Steps

### Step 1: Master Layout Setup

**File:** `layouts/tabler-master.jsp`

```jsp
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>${param.pageTitle} - AgroPay Console</title>

    <!-- Tabler CSS -->
    <link href="https://cdn.jsdelivr.net/npm/@tabler/core@1.0.0-beta20/dist/css/tabler.min.css" rel="stylesheet"/>
    <link href="https://cdn.jsdelivr.net/npm/@tabler/icons-webfont@latest/tabler-icons.min.css" rel="stylesheet"/>
</head>
<body>
    <div class="page">
        <jsp:include page="tabler-sidebar.jsp"/>
        <div class="page-wrapper">
            <jsp:include page="tabler-header.jsp"/>
            <div class="page-body">
                <jsp:include page="${param.contentPage}"/>
            </div>
        </div>
    </div>

    <!-- Libraries -->
    <script src="https://cdn.jsdelivr.net/npm/@tabler/core@1.0.0-beta20/dist/js/tabler.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5.4.3/dist/echarts.min.js"></script>
</body>
</html>
```

### Step 2: Create Dashboard Entry Point

**File:** `dashboards/fsm/fsm-dashboard.jsp`

```jsp
<jsp:include page="/layouts/tabler-master.jsp">
    <jsp:param name="pageTitle" value="Financial Services Dashboard"/>
    <jsp:param name="contentPage" value="/dashboards/fsm/fsm-dashboard-content.jsp"/>
</jsp:include>
```

### Step 3: Convert Data Endpoints to JSON

**Original (XML):**
```jsp
response.setContentType("text/xml");
out.println("<rows total_count='" + totalCount + "'>");
while (resultSet.next()) {
    out.println("<row id='" + id + "'>");
    out.println("<cell>" + value + "</cell>");
    out.println("</row>");
}
out.println("</rows>");
```

**New (JSON):**
```jsp
response.setContentType("application/json");
JSONObject response = new JSONObject();
JSONArray dataArray = new JSONArray();

while (resultSet.next()) {
    JSONObject item = new JSONObject();
    item.put("id", id);
    item.put("value", value);
    dataArray.put(item);
}

response.put("data", dataArray);
response.put("totalCount", totalCount);
out.print(response.toString());
```

### Step 4: Load Data with JavaScript

```javascript
async function loadPaymentSchedules() {
    const response = await fetch('/api/data/fsm/pendingPaymentSchedulesData.json.jsp');
    const data = await response.json();

    if (data.success) {
        renderPaymentSchedulesTable(data.data);
        updatePagination(data.totalCount);
    }
}
```

---

## Color Palette

Tabler's color scheme (CSS variables):

```css
:root {
    --tblr-primary: #206bc4;     /* Blue */
    --tblr-success: #2fb344;     /* Green */
    --tblr-warning: #f76707;     /* Orange */
    --tblr-danger: #d63939;      /* Red */
    --tblr-info: #4299e1;        /* Light Blue */
}
```

**Usage in Charts:**
```javascript
const tablerColors = {
    primary: '#206bc4',
    success: '#2fb344',
    warning: '#f76707',
    danger: '#d63939',
    info: '#4299e1'
};

datasets: [{
    backgroundColor: tablerColors.primary,
    borderColor: tablerColors.primary
}]
```

---

## Navigation Integration

### Sidebar Structure

```
📊 Admin Dashboard
💰 Financial Services (FSM)
   └─ Dashboard
   └─ Pending Payments
   └─ Disbursements
   └─ Beneficiaries
📦 Input Supply (ISM)
   └─ Dashboard
   └─ Warehouses
   └─ Stock Levels
🚚 Commodity Trading (CTM)
   └─ Dashboard
   └─ Purchases
   └─ Delivery Notes
🛒 Services/Retail (SOM)
   └─ Dashboard
   └─ Retail Transactions
⚙️ Administration
   └─ Organizations
   └─ Farmers
   └─ Schemes
```

### Active Module Highlighting

```jsp
<li class="nav-item ${activeModule == 'FSM' ? 'active' : ''}">
    <a class="nav-link" href="/dashboards/fsm/fsm-dashboard.jsp?activeModule=FSM">
        <span class="nav-link-icon">
            <i class="ti ti-coin"></i>
        </span>
        <span class="nav-link-title">Financial Services</span>
    </a>
</li>
```

---

## API Endpoints

### FSM Module APIs

| Endpoint | Description | Returns |
|----------|-------------|---------|
| `/api/data/fsm/pendingPaymentSchedulesData.json.jsp` | Pending payment schedules | JSON array of schedules |
| `/api/data/fsm/kpis.json.jsp` | Dashboard KPIs | JSON object with metrics |
| `/api/data/fsm/paymentTrends.json.jsp` | 6-month payment trends | JSON time series data |
| `/api/data/fsm/statusDistribution.json.jsp` | Payment status breakdown | JSON aggregated counts |

### JSON Response Format

```json
{
    "success": true,
    "data": [
        {
            "scheduleId": 1,
            "scheduleCode": "PS-2026-001",
            "bclCode": "BCL-001-2026",
            "bank": "Zanaco",
            "branch": "Lusaka Main",
            "amount": 150000,
            "status": "Pending",
            "date": "12 Jun, 2026",
            "timestamp": 1781284919987
        }
    ],
    "totalCount": 681,
    "posStart": 0,
    "count": 5
}
```

---

## Tabler Components Used

### 1. Cards
```html
<div class="card dashboard-card">
    <div class="card-body">
        <div class="subheader">Title</div>
        <div class="h1 mb-3">Value</div>
        <div class="progress progress-sm">
            <div class="progress-bar bg-success" style="width: 75%"></div>
        </div>
    </div>
</div>
```

### 2. Tables
```html
<table class="table table-vcenter card-table table-striped">
    <thead>
        <tr><th>Column</th></tr>
    </thead>
    <tbody>
        <tr><td>Data</td></tr>
    </tbody>
</table>
```

### 3. Badges
```html
<span class="badge bg-success-lt">Completed</span>
<span class="badge bg-warning-lt">Pending</span>
<span class="badge bg-danger-lt">Rejected</span>
```

### 4. Icons (Tabler Icons)
```html
<i class="ti ti-coin"></i>
<i class="ti ti-dashboard"></i>
<i class="ti ti-users"></i>
```

---

## Next Modules to Implement

### Priority Order:
1. ✅ **FSM (Financial Services)** - Completed
2. **ISM (Input Supply Module)** - Warehouse & stock visualizations
3. **CTM (Commodity Trading)** - Commodity flow diagrams
4. **SOM (Services/Retail)** - Transaction trends
5. **Admin Dashboard** - Executive overview

### ISM Dashboard Preview
- Warehouse capacity gauges
- Stock levels by product (treemap)
- Province distribution map
- Low stock alerts

### CTM Dashboard Preview
- Commodity flow (Sankey diagram)
- Delivery note tracking
- Purchase trends by commodity
- Geographic heat map

---

## Benefits Achieved

### Before (DHTMLX)
- ❌ Outdated UI design
- ❌ XML data format
- ❌ Limited chart types
- ❌ Not mobile responsive
- ❌ Difficult to customize

### After (Tabler)
- ✅ Modern, professional UI
- ✅ JSON API architecture
- ✅ Rich visualizations
- ✅ Fully responsive
- ✅ Easy to customize
- ✅ 100% Free & Open Source

---

## Testing

### 1. Access the Dashboard
```
URL: http://localhost:8080/agropay-console/dashboards/fsm/fsm-dashboard.jsp
```

### 2. Check Browser Console
- No JavaScript errors
- API calls successful
- Charts rendering properly

### 3. Test Responsiveness
- Desktop (1920x1080)
- Tablet (768x1024)
- Mobile (375x667)

### 4. Test Data Loading
- KPI cards populate
- Charts display
- Table loads with data
- Search/filter works

---

## Troubleshooting

### Charts Not Displaying
1. Check CDN links are loading
2. Verify Chart.js and ECharts are loaded
3. Check browser console for errors
4. Ensure canvas elements have IDs

### API Returning Empty Data
1. Verify database connection
2. Check SQL queries
3. Verify JSON formatting
4. Check authentication

### Styling Issues
1. Clear browser cache
2. Verify Tabler CSS is loaded
3. Check custom CSS conflicts
4. Inspect element styles

---

## Maintenance

### Adding New Charts
1. Add canvas/div element to JSP
2. Create chart in JavaScript
3. Load data from API
4. Apply Tabler color scheme

### Adding New KPIs
1. Add card HTML to dashboard
2. Create data endpoint
3. Update JavaScript to load data
4. Add sparkline if needed

### Modifying Colors
Update CSS variables:
```css
:root {
    --tblr-primary: #your-color;
}
```

---

## Resources

- **Tabler Documentation:** https://tabler.io/docs
- **Chart.js Documentation:** https://www.chartjs.org/docs
- **ECharts Documentation:** https://echarts.apache.org/en/index.html
- **Tabler Icons:** https://tabler-icons.io/

---

## Credits

**Implementation:** AgroPay Development Team
**Framework:** Tabler (MIT License)
**Charts:** Chart.js & Apache ECharts (Open Source)
**Date:** June 12, 2026
