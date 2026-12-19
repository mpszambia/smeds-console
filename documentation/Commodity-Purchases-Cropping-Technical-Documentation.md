# Commodity Purchases (Cropping) - Technical Documentation

## Overview

The Commodity Trading Module (CTM) includes a comprehensive system for managing commodity purchases, specifically designed to handle the **poultry value chain** where birds are harvested from farmers. This feature is implemented under the "cropping purchases" functionality within the stock management subsystem.

---

## Table of Contents

1. [Database Schema](#database-schema)
2. [System Architecture](#system-architecture)
3. [User Interface Components](#user-interface-components)
4. [Data Flow](#data-flow)
5. [Code Components](#code-components)
6. [Business Logic](#business-logic)
7. [Integration Points](#integration-points)

---

## 1. Database Schema

### Primary Table: `commodity_purchases`

This is the main table storing all commodity purchase records including poultry harvesting transactions.

#### Key Columns:

| Column Name | Data Type | Description |
|------------|-----------|-------------|
| `purchaseId` | BIGINT | Primary key, unique identifier for each purchase |
| `commodityPurchaseType` | VARCHAR | Type of purchase (e.g., 'ASSET_CROPPING' for poultry) |
| `purchaseNumber` | VARCHAR | Human-readable reference number |
| `commodityId` | BIGINT | Foreign key to `commodities` table |
| `qtyReceived` | DOUBLE | Number of units received (e.g., number of birds) |
| `uom` | VARCHAR | Unit of measurement (e.g., UNITS, KG) |
| `inspectedBagWeight` | DOUBLE | Total weight of all units in the purchase |
| `cyclePurchaseTotal` | DOUBLE | Cumulative total for the current cycle/month |
| `purchasePrice` | DOUBLE | Price per unit or total purchase price |
| `purchaseStatus` | VARCHAR | Status of the purchase |
| `deliveredBy` | BIGINT | Foreign key to `beneficiaries` (the farmer) |
| `deliveredTo` | BIGINT | Foreign key to `locations` (collection point) |
| `purchasingOrganizationId` | BIGINT | Foreign key to `organizations` (off-taker) |
| `inspectionDate` | TIMESTAMP | Date and time of inspection/weighing |
| `creationTime` | TIMESTAMP | Record creation timestamp |

#### Purchase Statuses:

- `PENDING_COLLECTION` - Purchase recorded but not yet collected
- `SCHEDULED_FOR_COLLECTION` - Collection has been scheduled
- `COLLECTED` - Successfully collected from farmer

### Secondary Table: `livestock_weighing`

Stores individual weighing records for each commodity purchase, allowing for multiple weighing sessions per purchase.

#### Key Columns:

| Column Name | Data Type | Description |
|------------|-----------|-------------|
| `weighingId` | BIGINT | Primary key |
| `croppingId` | BIGINT | Foreign key to `commodity_purchases.purchaseId` |
| `weighingCode` | VARCHAR | Unique code for the weighing session |
| `totalWeight` | DOUBLE | Total weight for this weighing session |
| `unitCount` | INT | Number of units weighed in this session |
| `active` | BOOLEAN | Whether this weighing is active |
| `createdBy` | BIGINT | User who performed the weighing |
| `creationTime` | TIMESTAMP | When the weighing was performed |

### Related Tables:

1. **`commodities`** - Commodity definitions (e.g., "Broiler Chicken", "Layer Chicken")
   - `commodityId`, `commodityName`

2. **`beneficiaries`** - Farmer/supplier information
   - `beneficiaryId`, `firstName`, `lastName`, `NRC` (National Registration Card)

3. **`locations`** - Collection/delivery locations
   - `locationId`, `locationName`, `townId`

4. **`organizations`** - Off-takers/purchasing organizations
   - `organizationId`, `organizationName`

5. **`towns`** & **`districts`** - Geographic hierarchy
   - For location-based reporting and filtering

---

## 2. System Architecture

### Module Hierarchy:

```
CTM (Commodity Trading Module)
└── Stock Management
    └── Purchases
        └── Cropping Purchases
```

### Technology Stack:

- **Backend**: Java JSP (JavaServer Pages)
- **Database**: MySQL with direct JDBC connections
- **UI Framework**: DHTMLX (JavaScript library for grids and layouts)
- **Data Format**: XML for AJAX data exchange
- **Connection Management**: Custom `DatabaseConnector` class

---

## 3. User Interface Components

### Main Interface Layout

The cropping purchases interface uses a **3-panel layout** (dhtmlXLayout "3J" pattern):

```
┌─────────────────────────────────────────────────────┐
│  Panel A: Cropping Commodities (Left - 25% width)  │
├─────────────────────────────────────────────────────┤
│  Panel B: Cropping Purchases (Center - Auto)       │
├─────────────────────────────────────────────────────┤
│  Panel C: Cropping Aggregators (Bottom - 25% ht)   │
└─────────────────────────────────────────────────────┘
```

### Panel A: Cropping Commodities Grid

**Purpose**: Display summary of all commodities with cropping purchases

**Columns**:
- Icon (status indicator: green/red)
- Cropping Commodity name
- Volume Purchased (total quantity)
- Last Purchase date

**Data Source**: `sub_list_cropping_commodities_data.jsp`

**SQL Query**:
```sql
SELECT
    DISTINCT(c.commodityName),
    SUM(cp.qtyReceived) as qtyReceived,
    MAX(cp.inspectionDate) as inspectionDate,
    c.commodityId,
    cp.purchaseStatus
FROM commodities c, commodity_purchases cp
WHERE c.commodityId = cp.commodityId
AND cp.commodityPurchaseType = 'ASSET_CROPPING'
GROUP BY commodityName
ORDER BY inspectionDate DESC
```

**Functionality**:
- Click on a commodity row to load related purchases in Panel B
- Click triggers `doOnCroppingCommodityRowSelected(rowID, cellInd)` event

### Panel B: Cropping Purchases Grid

**Purpose**: Display detailed purchase records for selected commodity

**Columns**:
- Weighings (expandable sub-grid)
- Reference (purchase number)
- Total Weight
- Units (quantity of birds)
- Average Weight (calculated: total weight / units)
- Off-Taker (purchasing organization)
- Supplier (location/depot)
- Farmer (beneficiary name)
- Inspected (inspection date)
- Uploaded (creation timestamp)

**Data Source**: `sub_list_cropping_purchases_data.jsp`

**Key Features**:
- **Sub-row grid**: Each purchase can be expanded to show individual weighing records
- **Dynamic loading**: Data loads when a commodity is selected from Panel A
- **Filtering**: Can filter by organization or show all purchases

**SQL Query**:
```sql
SELECT
    purchaseId, commodityPurchaseType, o.organizationName,
    purchaseNumber, cp.uom, cp.inspectedBagWeight,
    cp.cyclePurchaseTotal, cp.purchasePrice, purchaseStatus,
    c.commodityName, qtyReceived, l.locationName, d.districtName,
    b.NRC, CONCAT(b.firstName,' ',b.lastName) as beneficiaryName,
    cp.inspectionDate, cp.creationTime
FROM commodity_purchases cp, commodities c, locations l,
     beneficiaries b, towns t, districts d, organizations o
WHERE cp.commodityId = c.commodityId
AND cp.deliveredTo = l.locationId
AND l.townId = t.townId
AND t.districtId = d.districtId
AND cp.purchasingOrganizationId = o.organizationId
AND cp.deliveredBy = b.beneficiaryId
AND cp.commodityPurchaseType = 'ASSET_CROPPING'
AND cp.purchaseStatus IN ('PENDING_COLLECTION', 'SCHEDULED_FOR_COLLECTION', 'COLLECTED')
AND c.commodityId = ?
ORDER BY purchaseId DESC
```

### Panel C: Cropping Aggregators Grid

**Purpose**: Display organizations purchasing a specific commodity with aggregated totals

**Columns**:
- Icon
- Organization name
- Commodity
- Purchased (total quantity)
- Last Purchase date

**Data Source**: `sub_list_cropping_commodity_aggregators_data.jsp`

**Key Features**:
- **Grouping**: Automatically groups by commodity using DHTMLX groupBy function
- **Aggregation**: Shows max sales and totals per commodity group
- Loads when a commodity is selected from Panel A

### Sub-Grid: Weighing Records

**Purpose**: Show individual weighing sessions for a purchase

**Columns**:
- Weighing Code
- Total Weight (for this weighing)
- Units (number weighed)
- Average Weight
- Inspected (timestamp)
- Weighed By (user ID)

**Data Source**: `sub_list_cropping_weighings_data.jsp`

**SQL Query**:
```sql
SELECT *
FROM livestock_weighing lw
WHERE lw.croppingId = ?
ORDER BY weighingId DESC
```

---

## 4. Data Flow

### User Interaction Flow:

```
1. User navigates to CTM → Stock Management → Purchases → Cropping Purchases
   ↓
2. System loads commodity summary (Panel A)
   ↓
3. User clicks on a commodity (e.g., "Broiler Chicken")
   ↓
4. JavaScript event: doOnCroppingCommodityRowSelected(commodityId)
   ↓
5. System loads:
   - Purchases grid (Panel B) with commodityId filter
   - Aggregators grid (Panel C) with commodityId filter
   ↓
6. User expands a purchase row
   ↓
7. Sub-grid dynamically loads weighing records via AJAX
   ↓
8. User views detailed weighing information
```

### Data Loading Sequence:

1. **Initial Page Load** (`sub_cropping_purchases.jsp`):
   - Sets up DHTMLX layout and grids
   - Configures grid columns and properties
   - Loads commodity summary data

2. **Commodity Selection**:
   - JavaScript captures row selection event
   - Extracts `commodityId` from selected row
   - Calls `loadCroppingCommodityPurchasesGrid(commodityId)`
   - Calls `loadAggregatorsGrid(commodityId)`

3. **Purchase Detail Expansion**:
   - User clicks expand icon on purchase row
   - Grid detects sub_row_grid cell type
   - AJAX call to `sub_list_cropping_weighings_data.jsp?croppingId={purchaseId}`
   - Weighing records rendered inline

4. **Aggregator Selection** (Optional):
   - User can select specific organization in Panel C
   - Reloads Panel B with additional organization filter
   - Shows only purchases from that organization

---

## 5. Code Components

### JSP Files

#### `sub_cropping_purchases.jsp`

**Location**: `web/agropay-console.war/restricted/ctm/stock-management/purchases/`

**Purpose**: Main UI controller and layout manager

**Key Functions**:

```javascript
setupLayout()
// Initializes the 3-panel layout structure

setupCommoditiesGrid()
// Configures Panel A with commodity summary

setupCroppingCommodityPurchasesGrid()
// Configures Panel B with expandable purchase grid

setupCroppingAggregatorsGrid()
// Configures Panel C with organization aggregations

doOnCroppingCommodityRowSelected(rowID, cellInd)
// Event handler for commodity selection
// Loads purchases and aggregators for selected commodity

loadCroppingCommodityPurchasesGrid(commodityId)
// Loads purchase data via AJAX with commodity filter

loadAggregatorsGrid(commodityId)
// Loads organization aggregation data

aggregatorPurchasesDataLoadingEnded(grid_obj)
// Post-load event handler
// Applies grouping and custom formatting
```

**Key Variables**:
```javascript
var croppingPurchasesDataUrl = 'sub_list_cropping_purchases_data.jsp';
var croppingCommoditiesDataUrl = 'sub_list_cropping_commodities_data.jsp';
var croppingAggregatorsDataUrl = 'sub_list_cropping_commodity_aggregators_data.jsp';

var dhxCroppingCommoditiesDataGridView;
var dhxCroppingAggregatorsDataGridView;
var dhxCroppingCommodityPurchasesDataGridView;
```

#### `sub_list_cropping_purchases_data.jsp`

**Purpose**: Data provider for purchase records (Panel B)

**Parameters**:
- `commodityId` (required): Filter purchases by commodity
- `organizationId` (optional): Further filter by purchasing organization
- `searchField` (optional): Text search on purchase number or farmer NRC
- `posStart` (default: 0): Pagination offset
- `count` (default: 1000): Records per page

**Output Format**: XML for DHTMLX grid consumption

**Key Logic**:
```java
// Build base query
String purchasesQuery = "SELECT ... FROM commodity_purchases cp ...";

// Apply organization filter if provided
if (organizationId != null && organizationId.length() > 0) {
    purchasesQuery += " AND cp.purchasingOrganizationId = " + organizationId;
}

// Apply status filter (only active purchases)
purchasesQuery += " AND cp.purchaseStatus IN ('PENDING_COLLECTION',
                   'SCHEDULED_FOR_COLLECTION', 'COLLECTED')";

// Apply commodity filter
purchasesQuery += " AND c.commodityId = " + commodityId;

// Add text search if provided
if (!fieldValue.equals("") && !fieldValue.equals("*")) {
    purchasesQuery += " AND (purchaseNumber like '%" + fieldValue +
                      "%' OR b.NRC LIKE '%" + fieldValue + "%')";
}

// Pagination
purchasesQuery += " ORDER BY purchaseId DESC LIMIT " + posStart + "," + count;
```

**Calculations**:
```java
// Calculate average weight per unit
averageWeight = totalWeight / qty;

// Status-based color coding
if (purchaseStatus == CommodityPurchaseStatus.PENDING_COLLECTION) {
    img = "red.gif";  // Indicates urgent collection needed
} else {
    img = "green.gif";  // Collection scheduled or completed
}
```

#### `sub_list_cropping_weighings_data.jsp`

**Purpose**: Data provider for weighing sub-records

**Parameters**:
- `croppingId`: The parent purchase ID

**Output Format**: XML grid data

**SQL**:
```sql
SELECT *
FROM livestock_weighing lw
WHERE lw.croppingId = ?
ORDER BY weighingId DESC
```

**Calculations**:
```java
averageWeight = totalWeight / unitCount;
```

#### `sub_list_cropping_commodities_data.jsp`

**Purpose**: Data provider for commodity summary (Panel A)

**Key Feature**: Uses aggregate functions to summarize purchases

```sql
SELECT
    DISTINCT(c.commodityName),
    SUM(cp.qtyReceived) as qtyReceived,  -- Total quantity across all purchases
    MAX(cp.inspectionDate) as inspectionDate,  -- Most recent purchase
    c.commodityId,
    cp.purchaseStatus
FROM commodities c, commodity_purchases cp
WHERE c.commodityId = cp.commodityId
AND cp.commodityPurchaseType = 'ASSET_CROPPING'
GROUP BY commodityName
```

---

## 6. Business Logic

### Purchase Types

The system uses the `CommodityPurchaseType` enum to distinguish different purchase categories:

- **ASSET_CROPPING**: Used for harvesting livestock/poultry from farmers
  - Live birds collected from farmers
  - Weighed and recorded at collection points

Other types (not covered in this document):
- YIELD_CROPPING: For crop harvesting
- SERVICE_DISBURSEMENT: For service-based transactions

### Purchase Workflow

```
┌─────────────────────────────────────────────────────────┐
│ 1. PENDING_COLLECTION                                   │
│    - Purchase order created                             │
│    - Farmer notified                                    │
│    - Awaiting collection                                │
└────────────────────┬────────────────────────────────────┘
                     ↓
┌─────────────────────────────────────────────────────────┐
│ 2. SCHEDULED_FOR_COLLECTION                             │
│    - Collection date/time set                           │
│    - Logistics arranged                                 │
│    - Vehicle/driver assigned                            │
└────────────────────┬────────────────────────────────────┘
                     ↓
┌─────────────────────────────────────────────────────────┐
│ 3. COLLECTED                                            │
│    - Birds collected from farmer                        │
│    - Weighing completed                                 │
│    - Receipt generated                                  │
└─────────────────────────────────────────────────────────┘
```

### Weighing Process

The system supports **multiple weighing sessions** per purchase:

1. **Initial Weighing**:
   - Birds arrive at collection point
   - First weighing record created
   - `totalWeight`, `unitCount` recorded

2. **Additional Weighings**:
   - Quality control or reweighing
   - New weighing record created with same `croppingId`
   - Maintains audit trail of all weighing activities

3. **Aggregate Calculation**:
   - Purchase shows total of all weighings
   - Each weighing maintains individual average weight

### Unit of Measurement (UOM)

System uses `ServicesTypeUOM` enum:
- **UNITS**: Count-based (number of birds)
- **KG**: Weight-based
- **BAGS**: Container-based
- Other standard UOMs

### Data Aggregation

**By Commodity**:
- Total quantity purchased across all farmers
- Last purchase date
- Purchase status summary

**By Organization**:
- Total purchases per off-taker
- Max/min purchase volumes
- Commodity breakdown

---

## 7. Integration Points

### Database Connection

**Class**: `com.ads.agropay.console.services.DatabaseConnector`

**Usage Pattern**:
```java
Connection connection = null;
try {
    connection = DatabaseConnector.getConnection();
    Statement statement = connection.createStatement();
    ResultSet resultSet = statement.executeQuery(sql);
    // Process results
} catch (Exception ex) {
    ex.printStackTrace();
} finally {
    // Always close resources
    if (resultSet != null) resultSet.close();
    if (statement != null) statement.close();
    if (connection != null) connection.close();
}
```

### Enum Utilities

**CommodityPurchaseType**:
```java
CommodityPurchaseType.ASSET_CROPPING.getType()  // Returns: "ASSET_CROPPING"
```

**CommodityPurchaseStatus**:
```java
CommodityPurchaseStatus.resolve(String status)  // Converts DB string to enum
purchaseStatus.getStatus()  // Returns DB string value
```

**ServicesTypeUOM**:
```java
ServicesTypeUOM.resolve(String uom)  // Converts DB string to enum
```

### Currency Formatting

**Class**: `com.mps.util.CurrencyFormatter`

```java
CurrencyFormatter.format(double amount, boolean withSymbol)
```

### Date Formatting

```java
SimpleDateFormat dateTimeFormat = new SimpleDateFormat("dd MMM yyyy, HH:mm");
SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy");

String formattedDateTime = dateTimeFormat.format(timestamp);
String formattedDate = dateFormat.format(timestamp);
```

### Frontend-Backend Communication

**DHTMLX Grid XML Format**:
```xml
<rows>
    <head>
        <column width="100" type="ro" align="left" sort="str">Column Name</column>
        <!-- More columns -->
    </head>
    <row id='123'>
        <cell>Value 1</cell>
        <cell>Value 2</cell>
    </row>
    <!-- More rows -->
</rows>
```

**Sub-Grid Cell Type**:
```xml
<column type="sub_row_grid">Weighings</column>
<cell>sub_list_cropping_weighings_data.jsp?croppingId=123</cell>
```

---

## Key Features & Capabilities

### 1. Real-time Status Indicators
- Color-coded status icons (red/green)
- Visual indication of collection urgency
- Status-based filtering

### 2. Multi-level Data Hierarchy
- Commodity → Purchases → Weighings (3 levels)
- Drill-down capability
- Expandable sub-grids

### 3. Flexible Filtering
- By commodity type
- By purchasing organization
- By status
- Text search on reference numbers and farmer IDs

### 4. Aggregation & Reporting
- Commodity-level summaries
- Organization-level summaries
- Statistical grouping (max, total, average)

### 5. Audit Trail
- Multiple weighing records per purchase
- Creation timestamps
- User tracking (createdBy)

### 6. Performance Optimization
- Pagination (default: 1000 records)
- Lazy loading of sub-grids
- AJAX-based data refresh
- Caching prevention headers

---

## Performance Considerations

### Database Query Optimization

**Indexes Recommended**:
```sql
-- Primary indexes
CREATE INDEX idx_cp_commodity ON commodity_purchases(commodityId);
CREATE INDEX idx_cp_type_status ON commodity_purchases(commodityPurchaseType, purchaseStatus);
CREATE INDEX idx_cp_org ON commodity_purchases(purchasingOrganizationId);
CREATE INDEX idx_lw_cropping ON livestock_weighing(croppingId);

-- Composite indexes for common queries
CREATE INDEX idx_cp_commodity_type ON commodity_purchases(commodityId, commodityPurchaseType);
```

### Pagination

- Default page size: 1000 records
- Adjustable via `count` parameter
- Offset-based pagination using LIMIT clause

### Caching Strategy

```java
response.addHeader("Expires", "-1");
response.addHeader("Pragma", "no-cache");
```
Prevents browser caching to ensure fresh data on each request.

---

## Security Considerations

### SQL Injection Protection

**Current Implementation**: Direct SQL concatenation (vulnerable)

**Recommendation**: Use PreparedStatement for all queries

**Example**:
```java
// CURRENT (Vulnerable)
String query = "SELECT * FROM commodity_purchases WHERE commodityId = " + commodityId;

// RECOMMENDED
String query = "SELECT * FROM commodity_purchases WHERE commodityId = ?";
PreparedStatement ps = connection.prepareStatement(query);
ps.setLong(1, Long.parseLong(commodityId));
ResultSet rs = ps.executeQuery();
```

### Input Validation

**Current**: Minimal validation
**Recommendation**: Add input sanitization and type checking

### Access Control

**Current**: Basic session-based authentication
**Recommendation**: Role-based access control for data viewing/modification

---

## Future Enhancements

1. **Mobile Interface**: Farmer-facing app for purchase notifications
2. **Real-time Weight Integration**: IoT scales directly updating weighing records
3. **Photo Documentation**: Camera integration for quality inspection
4. **Batch Operations**: Bulk update of purchase statuses
5. **Advanced Analytics**: Predictive analytics for harvest volumes
6. **API Endpoints**: RESTful API for third-party integrations
7. **Export Functionality**: Excel/PDF export of purchase reports
8. **Notification System**: SMS/Email alerts for collection schedules

---

## Appendix

### File Locations

```
web/agropay-console.war/restricted/ctm/stock-management/purchases/
├── sub_cropping_purchases.jsp                    # Main UI
├── sub_list_cropping_purchases_data.jsp         # Purchase data provider
├── sub_list_cropping_weighings_data.jsp         # Weighing data provider
├── sub_list_cropping_commodities_data.jsp       # Commodity summary provider
├── sub_list_cropping_commodity_aggregators_data.jsp  # Organization aggregations
└── NoContext.jsp                                 # Empty state placeholder
```

### Related Modules

- **Beneficiary Management**: Farmer registration and profiles
- **Location Management**: Collection points and depots
- **Organization Management**: Off-taker setup
- **Logistics Management**: Vehicle and driver assignment
- **Finance Module**: Payment processing for purchases

---

## Conclusion

The Cropping Purchases feature provides a comprehensive solution for managing the poultry value chain, from initial purchase order to final collection and weighing. The system maintains detailed audit trails, supports multiple weighing sessions, and provides rich aggregation capabilities for reporting and analysis.

The architecture leverages DHTMLX for a responsive user interface while maintaining direct database connectivity for performance. Future enhancements should focus on modernizing the security model, adding mobile capabilities, and integrating real-time IoT data sources.

---

**Document Version**: 1.0
**Last Updated**: 2026-06-15
**Author**: Technical Documentation Team
**Module**: Commodity Trading Module (CTM)
**Subsystem**: Stock Management - Purchases
