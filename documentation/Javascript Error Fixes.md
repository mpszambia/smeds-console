# JavaScript Error Fixes

## Summary
This document details all JavaScript and JSP-related errors that were identified and fixed across the AgroPay Console application.

**Total Files Fixed: 347 files**

---

## 1. SQL Column Errors - firstName/lastName (28 files)

### Problem
SQL queries were attempting to select `firstName` and `lastName` columns from the `store_customers_xref` table, which is a cross-reference table that doesn't contain these columns.

### Error
```
java.sql.SQLSyntaxErrorException: Unknown column 'firstName' in 'field list'
```

### Solution
Updated queries to join with the `beneficiaries` table to retrieve the actual firstName and lastName values:

**Before:**
```sql
Select firstName,lastName from store_customers_xref where customerId = ?
```

**After:**
```sql
SELECT sc.firstName, sc.lastName
FROM store_customers_xref scx
INNER JOIN beneficiaries sc ON sc.beneficiaryId = scx.farmerId
WHERE scx.customerId = ?
```

### Files Fixed (28 files)
- `restricted/admin/farmers/input-sales/sub_inputs_sales_grid_data.jsp`
- `restricted/admin/finance/input-sales/sub_inputs_sales_grid_data.jsp`
- `restricted/fsm/farmers/input-sales/sub_inputs_sales_grid_data.jsp`
- `restricted/som/schemes/services/sub_retail_transactions_grid_data.jsp`
- `restricted/som/schemes/inputs/sub_retail_transactions_grid_data.jsp`
- `restricted/som/schemes/farmers/transactions/retail/sub_retail_transactions_grid_data.jsp`
- `restricted/som/schemes/agro-dealer-sales/displayRetailTransactionsGridData.jsp`
- `restricted/som/schemes/agro-dealer-sales/displayFarmerTransactionsGridData.jsp`
- `restricted/som/transactions/retail/sub_retail_transactions_grid_data.jsp`
- `restricted/fsm/transactions/retail/sub_retail_transactions_grid_data.jsp`
- `restricted/fsm/farmers/payments/transfers/retrieveVoucherTransactionsData.jsp`
- `restricted/fsm/farmers/payments/settlement/retrieveVoucherTransactionsData.jsp`
- `restricted/fsm/farmers/payments/pending/displayFarmerTransactionsGridData.jsp`
- `restricted/fsm/farmers/payments/pending/displayRetailTransactionsGridData.jsp`
- `restricted/fsm/farmers/payments/open/sub_open_transactions_data.jsp`
- `restricted/admin/farmers/payments/open/sub_open_transactions_data.jsp`
- `restricted/admin/farmers/payments/pending/displayRetailTransactionsGridData.jsp`
- `restricted/admin/farmers/payments/pending/displayFarmerTransactionsGridData.jsp`
- `restricted/admin/farmers/payments/transfers/retrieveVoucherTransactionsData.jsp`
- `restricted/admin/farmers/payments/settlement/retrieveVoucherTransactionsData.jsp`
- `restricted/admin/dealers/inputs/paymentVoucherTransactionsData.jsp`
- `restricted/admin/finance/payments/exceptions/displayFarmerExceptionsTransactionsGridData.jsp`
- `restricted/admin/finance/payments/pending/displayFarmerTransactionsGridData.jsp`
- `restricted/admin/finance/payments/voucher-generation/sub_voucher_generation_transactions_data.jsp`
- `restricted/admin/finance/payments/voucher-payments/retrieveVoucherTransactionsData.jsp`
- `restricted/admin/finance/payments/voucher-approval/retrieveVoucherTransactionsData.jsp`
- `restricted/admin/finance/purchases/exceptions/displayFarmerExceptionsTransactionsGridData.jsp`
- `restricted/admin/finance/purchases/payment-schedules/displayFarmerTransactionsGridData.jsp`
- `restricted/admin/finance/purchases/voucher-payments/retrieveVoucherTransactionsData.jsp`

---

## 2. Neo4j Visualization Errors (2 files)

### Problem
The application was attempting to connect to a Neo4j graph database at `ws://localhost:7687/` that wasn't running, causing WebSocket connection failures.

### Error
```
Firefox can't establish a connection to the server at ws://localhost:7687/
Neo4jError: WebSocket connection failure
```

### Solution
Commented out Neo4j visualization code to prevent connection attempts. The code is preserved in comments for future use if needed.

**Changes:**
1. Commented out Neo4j neovis.js library import
2. Commented out Neo4j connection configuration and `draw()` function
3. Removed `onload="draw()"` from body tags
4. Commented out `<div id="viz">` visualization containers

### Files Fixed (2 files)
- `restricted/admin/schemes/details/displaySchemeDetails.jsp`
- `restricted/admin/schemes/NoContext.jsp`

---

## 3. JavaScript displayApplication Error (1 file)

### Problem
A debugging `alert(displayApplication);` statement was trying to reference a function that doesn't exist in the local scope, causing JavaScript errors.

### Error
```
Uncaught ReferenceError: displayApplication is not defined
```

### Solution
Removed the debugging alert line. The `parent.displayApplication()` call was correct, but the standalone reference was causing the error.

**Before:**
```javascript
parent.displayApplication('${moduleCode}','${homeModule}', '${contextPath}${homeModuleUrl}','${homeModuleDynamic}');
alert(displayApplication);
```

**After:**
```javascript
parent.displayApplication('${moduleCode}','${homeModule}', '${contextPath}${homeModuleUrl}','${homeModuleDynamic}');
```

### Files Fixed (1 file)
- `restricted/admin/adminServiceModuleDisplay.jsp`

---

## 4. Parent Function Safety Checks (49 files)

### Problem
JavaScript functions were calling `parent.applicationProgressOn()` and `parent.applicationProgressOff()` without checking if they exist, causing errors when the parent context isn't properly loaded.

### Error
```
Uncaught TypeError: parent.applicationProgressOn is not a function
```

### Solution
Added safety checks to verify the parent and function exist before calling them.

**Before:**
```javascript
function moduleProgressOn() {
    parent.applicationProgressOn();
}

function moduleProgressOff() {
    parent.applicationProgressOff();
}
```

**After:**
```javascript
function moduleProgressOn() {
    if (parent && typeof parent.applicationProgressOn === 'function') {
        parent.applicationProgressOn();
    }
}

function moduleProgressOff() {
    if (parent && typeof parent.applicationProgressOff === 'function') {
        parent.applicationProgressOff();
    }
}
```

### Files Fixed (49 files)
All `*ServiceModuleDisplay.jsp` and navigation JSP files across:
- `restricted/admin/*`
- `restricted/ctm/*`
- `restricted/fsm/*`
- `restricted/ism/*`
- `restricted/lsm/*`
- `restricted/som/*`

---

## 5. XML Parsing Errors (9 files)

### Problem
Dashboard data JSP files had empty catch blocks that silently swallowed database exceptions, resulting in no XML output and causing "no root element found" errors in the browser.

### Error
```
XML Parsing Error: no root element found
Location: http://localhost/restricted/ism/home/data/provinces_volume_data.jsp
Line Number 6, Column 1
```

### Solution
Modified catch blocks to log exceptions and return empty but valid XML when errors occur.

**Before:**
```java
out.write("</data>");
} catch (Exception ex) {

}
```

**After:**
```java
out.write("</data>");
} catch (Exception ex) {
    ex.printStackTrace();
    // Return empty XML data on error
    out.println("<data></data>");
}
```

### Files Fixed (9 files)

**ISM Module (3 files):**
- `restricted/ism/home/data/provinces_volume_data.jsp`
- `restricted/ism/home/data/current_month_purchases_volumes_data.jsp`
- `restricted/ism/home/data/monthly_purchase_volumes_data.jsp`

**FSM Module (3 files):**
- `restricted/fsm/home/data/provinces_volume_data.jsp`
- `restricted/fsm/home/data/current_month_purchases_volumes_data.jsp`
- `restricted/fsm/home/data/monthly_purchase_volumes_data.jsp`

**SOM Module (3 files):**
- `restricted/som/home/data/provinces_volume_data.jsp`
- `restricted/som/home/data/current_month_purchases_volumes_data.jsp`
- `restricted/som/home/data/monthly_purchase_volumes_data.jsp`

---

## 6. Empty Module Icon Parameters (227 files)

### Problem
The application was attempting to load images with empty `moduleIcon` parameters, resulting in invalid URLs and NS_BINDING_ABORTED errors.

### Error
```
GET http://localhost/images/modIcons/
NS_BINDING_ABORTED
HTTP 403 Forbidden
```

### Solution
Added JSTL conditional check to only render the `<img>` tag when `moduleIcon` parameter is not empty.

**Before:**
```jsp
<td valign="top" width="40">
    <img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>" width="32" height="32">
</td>
```

**After:**
```jsp
<td valign="top" width="40">
    <c:if test="${not empty param.moduleIcon}">
        <img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>" width="32" height="32">
    </c:if>
</td>
```

### Files Fixed (227 files)
All `NoContext.jsp` and detail display JSP files across the entire application in directories:
- `restricted/admin/*` (multiple subdirectories)
- `restricted/ctm/*` (multiple subdirectories)
- `restricted/fsm/*` (multiple subdirectories)
- `restricted/ism/*` (multiple subdirectories)
- `restricted/lsm/*` (multiple subdirectories)
- `restricted/som/*` (multiple subdirectories)

---

## 7. SQL Column Error - p.name in provinces table (15 files)

### Problem
SQL queries were using `p.name` to reference the province name, but the correct column name in the `provinces` table is `provinceName`, not `name`.

### Error
```
java.sql.SQLSyntaxErrorException: Unknown column 'p.name' in 'field list'
```

### Solution
Updated all SQL queries to use the correct column name `p.provinceName`.

**Before:**
```sql
SELECT sum(pr.qtyReceived) as totalVolume, p.name as province
FROM produce_receipts pr, provinces p, locations l, towns t
WHERE ...
GROUP BY p.name
```

**After:**
```sql
SELECT sum(pr.qtyReceived) as totalVolume, p.provinceName as province
FROM produce_receipts pr, provinces p, locations l, towns t
WHERE ...
GROUP BY p.provinceName
```

### Files Fixed (15 files)

**Provinces Volume Data (7 files):**
- `restricted/fsm/home/data/provinces_volume_data.jsp`
- `restricted/som/home/data/provinces_volume_data.jsp`
- `restricted/ism/home/data/provinces_volume_data.jsp`
- `restricted/ism/finance/dashboard/data/provinces_volume_data.jsp`
- `restricted/ctm/operations/dashboard/data/provinces_volume_data.jsp`
- `restricted/ctm/finance/dashboard/data/provinces_volume_data.jsp`
- `restricted/ism/warehouses/sub_list_locations_data.jsp`

**Province Stock Levels Data (8 files):**
- `restricted/som/transactions/dashboard/province_stock_levels_data.jsp`
- `restricted/som/schemes/farmers/transactions/dashboard/province_stock_levels_data.jsp`
- `restricted/ism/transactions/dashboard/province_stock_levels_data.jsp`
- `restricted/ism/stock-levels/data/province_stock_levels_data.jsp`
- `restricted/ism/products/data/province_stock_levels_data.jsp`
- `restricted/fsm/transactions/dashboard/province_stock_levels_data.jsp`
- `restricted/fsm/stock-levels/data/province_stock_levels_data.jsp`
- `restricted/admin/global-transactions/dashboard/province_stock_levels_data.jsp`

---

## 8. SQL Table Name Error - bank_payment_schedules (15 files)

### Problem
SQL queries were referencing `bank_payment_schedules` table, but the correct table name is `payment_schedules` (without the "bank_" prefix).

### Error
```
java.sql.SQLSyntaxErrorException: Table 'ads_agro_pay.bank_payment_schedules' doesn't exist
```

### Solution
Updated all SQL queries to use the correct table name `payment_schedules`.

**Before:**
```sql
SELECT bps.scheduleId, bps.scheduleCode, bps.creationTime, bps.paymentScheduleStatus
FROM bank_payment_schedules bps, bank_confirmation_lists bcl
WHERE bps.sourceBclId = bcl.bclId
```

**After:**
```sql
SELECT bps.scheduleId, bps.scheduleCode, bps.creationTime, bps.paymentScheduleStatus
FROM payment_schedules bps, bank_confirmation_lists bcl
WHERE bps.sourceBclId = bcl.bclId
```

### Files Fixed (15 files)
- `restricted/som/schemes/credit-products/productCatalog/disbursements/paymentSchedulesData.jsp`
- `restricted/ism/finance/payments/pending/pendingPaymentSchedulesData.jsp`
- `restricted/ism/finance/payments/disbursements/paymentSchedulesData.jsp`
- `restricted/fsm/products/productCatalog/disbursements/paymentSchedulesData.jsp`
- `restricted/fsm/finance/payments/pending/pendingPaymentSchedulesData.jsp`
- `restricted/fsm/finance/payments/disbursements/paymentSchedulesData.jsp`
- `restricted/fsm/farmers/payments/transfers/pendingPaymentSchedulesData.jsp`
- `restricted/fsm/farmers/payments/settlement/pendingPaymentSchedulesData.jsp`
- `restricted/ctm/finance/payments/pending/pendingPaymentSchedulesData.jsp`
- `restricted/ctm/finance/payments/disbursements/paymentSchedulesData.jsp`
- `restricted/admin/schemes/credit-products/productCatalog/disbursements/paymentSchedulesData.jsp`
- `restricted/admin/finance/purchases/voucher-payments/pendingPaymentSchedulesData.jsp`
- `restricted/admin/finance/payments/voucher-payments/pendingPaymentSchedulesData.jsp`
- `restricted/admin/farmers/payments/transfers/pendingPaymentSchedulesData.jsp`
- `restricted/admin/farmers/payments/settlement/pendingPaymentSchedulesData.jsp`

---

## 9. Tabbar Cell Null Reference Error (1 file)

### Problem
The code was attempting to set up a "Scheme Credit" tab that was never added to the tabbar for InputPurchaseScheme types, causing `tabbar.cells(name)` to return null.

### Error
```
Uncaught TypeError: can't access property "attachLayout", tabbar.cells(...) is null
    setUpCardCreditTab http://localhost/restricted/admin/schemes/viewSchemeDetails.jsp
```

### Root Cause
**Inconsistent conditional logic:**
- The `creditTab` was only added to the tabbar if `scheme.isCreditScheme()` was true
- But `setUpCardCreditTab()` was called if `scheme.isInputPurchaseScheme() OR scheme.isCreditScheme()` was true
- This caused the function to try setting up a tab that didn't exist for InputPurchaseScheme types

### Solution
Fixed the conditional logic to only set up the credit tab when it has actually been added to the tabbar.

**Before:**
```javascript
if(${scheme.isInputPurchaseScheme() || scheme.isCreditScheme() }) {
    setUpSellingInputsTab(inputsTab, dhxTabbar);
    setUpCardCreditTab(creditTab, dhxTabbar);
}
```

**After:**
```javascript
if(${scheme.isInputPurchaseScheme() || scheme.isCreditScheme() }) {
    setUpSellingInputsTab(inputsTab, dhxTabbar);
}
if(${scheme.isCreditScheme()}) {
    setUpCardCreditTab(creditTab, dhxTabbar);
}
```

### Files Fixed (1 file)
- `restricted/admin/schemes/viewSchemeDetails.jsp`

---

## Testing & Verification

### Steps to Verify Fixes

1. **SQL firstName/lastName Errors**: Test any page that displays farmer/customer transaction data
2. **Neo4j Errors**: Navigate to scheme details pages
3. **JavaScript displayApplication Error**: Check browser console when loading admin/module dashboards
4. **Parent Function Errors**: Navigate between modules and check console
5. **XML Parsing Errors**: Load ISM/FSM/SOM home dashboards
6. **Module Icon Errors**: Navigate to any NoContext page
7. **SQL p.name Errors**: Load province volume and stock level dashboards
8. **SQL bank_payment_schedules Errors**: Navigate to pending payment schedules pages
9. **Tabbar Errors**: View scheme details for InputPurchaseScheme types

### Expected Results
- No SQL syntax errors in logs
- No Neo4j connection errors in browser console
- No JavaScript "function not defined" errors
- No "XML Parsing Error: no root element found" errors
- No HTTP 403 errors for `/images/modIcons/`
- Clean browser console with no critical errors

---

## Additional Notes

### HTTP 403 for /images/modIcons/
The HTTP 403 error when accessing `http://localhost/images/modIcons/` directly is **expected behavior** - the web server correctly blocks directory listing for security. Individual icon files load fine when requested with their full filename.

### NS_BINDING_ABORTED
`NS_BINDING_ABORTED` is not an error but an informational browser status indicating a request was cancelled (often due to page navigation or dynamic content loading). This is normal behavior with DHTMLX layouts.

---

## Implementation Date
June 12, 2026

## Tested On
- Browser: Firefox
- Server: WildFly/JBoss
- OS: Windows

---

## Related Documentation
- See `infrastructure-credentials.txt` for database connection details
- See `Environment Setup Summary.md` for development environment setup
