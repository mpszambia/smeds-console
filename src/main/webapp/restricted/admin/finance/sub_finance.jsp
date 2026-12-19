<%@ page import="java.util.Calendar" %>
<%--
  Mobile Payment Solutions.
  User: marcus
  Date: Nov 28, 2010
  Time: 3:33:35 PM
  Purpose:
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<head>
    <meta http-equiv="cache-control" content="no-store"/>
    <meta http-equiv="expires" content="Tue, 01 Jan 1980 1:00:00 GMT"/>
    <meta http-equiv="pragma" content="no-cache"/>
</head>
<link rel="shortcut icon" href="<c:url value="/images/icons/favicon.ico"/>">
<link rel="icon" type="image/gif" href="<c:url value="/images/icons/favicon.ico"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/> ">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_blue.css"/>"/>
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/tabbar/codebase/dhtmlxtabbar.css"/>"/>
<link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>"/>

<%

    String[] monthName = {"January", "February",
            "March", "April", "May", "June", "July",
            "August", "September", "October", "November",
            "December"};
    Calendar cal = Calendar.getInstance();
    String month = monthName[cal.get(Calendar.MONTH)];
    pageContext.setAttribute("month", month);
    String pageColor = "#e6f5fb";
    pageContext.setAttribute("pageColor", pageColor);


%>
<style>
    .dhx_chart_title {
        padding-left: 3px
    }

</style>
<script type="text/javascript">

</script>

<body onload="doOnLoad();" style="background-color:${pageColor};">
<script type="text/javascript">

    var dhxTabbar;
    var dhxDashboardTab, dhxPaymentProcessingTab, dhxBeneficiariesTab, dhxFundsManagementTab, dhxPurchasesTab, dhxDeliveryNotesTab;
    var  applicationLayout, dashboardCell,
        paymentProcessingCell, fundsManagementCell, beneficiariesCell, purchasesCell,deliveryNotesTabCell;

    var inputSalesPaymentsTab = "salesPaymentsTab";
    var purchasePaymentsTab = "purchasePaymentsTab";
    var commodityPurchasesTab = "commodityPurchasesTab";
    var deliveryNotesTab = "deliveryNotesTab";
    var deliveryInvoicesTab = "deliveryInvoicesTab";
    var inputSalesTab = "inputSalesTab";
    var beneficiariesTab = "beneficiariesTab";
    var dashboardTab = "dashboardTab";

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

    function doOnLoad() {
        applicationLayout = new dhtmlXLayoutObject(document.body, '1C');
        moduleProgressOn();
        setupTabBar(applicationLayout);
        moduleProgressOff();

    }

    function setupTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        //dhxTabbar.addTab(dashboardTab, "Finance Dashboard", "200px");
        dhxTabbar.addTab(commodityPurchasesTab, "Commodity Purchases", "200px");
        dhxTabbar.addTab(deliveryNotesTab, "Delivery Notes", "200px");
        dhxTabbar.addTab(deliveryInvoicesTab, "Delivery Invoices", "200px");
        //dhxTabbar.addTab(inputSalesTab, "Input Sales", "200px");
        dhxTabbar.addTab(inputSalesPaymentsTab, "Input Sales", "200px");
        //dhxTabbar.addTab(beneficiariesTab, "Registered Farmers", "200px");

        //setUpDashboardTab(dashboardTab, dhxTabbar);
        setUpPurchasesTab(commodityPurchasesTab, dhxTabbar);
        setUpDeliveryNotesTab(deliveryNotesTab, dhxTabbar);
        setUpDeliveryInvoicesTab(deliveryInvoicesTab, dhxTabbar);
        //setupInputSalesTab(inputSalesTab, dhxTabbar);
        //setUpBeneficiariesTab(beneficiariesTab, dhxTabbar);
        setUpPaymentsTab(inputSalesPaymentsTab, dhxTabbar);

        /*run the following code to make the tabs look good*/
        //dhxTabbar.setTabActive(dashboardTab);
        dhxTabbar.setTabActive(commodityPurchasesTab);
        //dhxTabbar.setTabActive(inputSalesTab);
        dhxTabbar.setTabActive(deliveryNotesTab);
        dhxTabbar.setTabActive(deliveryInvoicesTab);
        //dhxTabbar.setTabActive(beneficiariesTab);
        dhxTabbar.setTabActive(inputSalesPaymentsTab);
        setActiveTab(dhxTabbar);
        dhxTabbar.attachEvent("onSelect", setActiveTabCookie);


    }

    function setUpDashboardTab(name, tabbar) {
        dhxDashboardTab = tabbar.cells(name).attachLayout("1C");
        dashboardCell = dhxDashboardTab.cells('a');
        dashboardCell.hideHeader();
        dashboardCell.attachURL("<c:url value="dashboard/sub_finance_dashboard.jsp?moduleIcon=people_recipient.png"/>");
    }

    function setUpPaymentsTab(name, tabbar) {
        dhxPaymentProcessingTab = tabbar.cells(name).attachLayout("1C");
        paymentProcessingCell = dhxPaymentProcessingTab.cells('a');
        paymentProcessingCell.hideHeader();
        paymentProcessingCell.attachURL("<c:url value="payments/sub_payments.jsp?moduleIcon=money2.gif"/>");

    }

    function setUpBeneficiariesTab(name, tabbar) {
        dhxBeneficiariesTab = tabbar.cells(name).attachLayout("1C");
        beneficiariesCell = dhxBeneficiariesTab.cells('a');
        beneficiariesCell.hideHeader();
        beneficiariesCell.attachURL("<c:url value="beneficiaries/sub_beneficiaries.jsp?moduleIcon=people_recipient.png"/>");

    }

    function setUpPurchasesTab(name, tabbar) {
        dhxPurchasesTab = tabbar.cells(name).attachLayout("1C");
        purchasesCell = dhxPurchasesTab.cells('a');
        purchasesCell.hideHeader();
        purchasesCell.attachURL("<c:url value="purchases/sub_purchases.jsp?moduleIcon=cashier.png"/>");
    }

    function setUpDeliveryInvoicesTab(name, tabbar) {
        dhxDeliveryNotesTab = tabbar.cells(name).attachLayout("1C");
        deliveryNotesTabCell = dhxDeliveryNotesTab.cells('a');
        deliveryNotesTabCell.hideHeader();
        deliveryNotesTabCell.attachURL("<c:url value="delivery-invoices/sub_delivery_invoices.jsp?moduleIcon=cashier.png"/>");
    }

    function setUpDeliveryNotesTab(name, tabbar) {
        dhxDeliveryNotesTab = tabbar.cells(name).attachLayout("1C");
        deliveryNotesTabCell = dhxDeliveryNotesTab.cells('a');
        deliveryNotesTabCell.hideHeader();
        deliveryNotesTabCell.attachURL("<c:url value="delivery-notes/sub_delivery_notes.jsp?moduleIcon=cashier.png"/>");
    }

    function setupInputSalesTab(name, tabbar) {
        dhxPurchasesTab = tabbar.cells(name).attachLayout("1C");
        purchasesCell = dhxPurchasesTab.cells('a');
        purchasesCell.hideHeader();
        purchasesCell.attachURL("<c:url value="input-sales/sub_input_sales.jsp?moduleIcon=cashier.png"/>");
    }

    function setUpFundsManagementTab(name, tabbar) {
        dhxFundsManagementTab = tabbar.cells(name).attachLayout("1C");
        fundsManagementCell = dhxFundsManagementTab.cells('a');
        fundsManagementCell.hideHeader();
        fundsManagementCell.attachURL("<c:url value="funds-management/sub_funds_management.jsp?moduleIcon=cashier.png"/>");
    }

    function setActiveTab(tabbar) {
        //now let's see what the user was looking at last before we set the active
        var activeTab = '${cookie.LastViewedAdminFinanceTab.value}';

        if (activeTab) {
            if (activeTab.indexOf(inputSalesPaymentsTab) > -1) {
                tabbar.setTabActive(inputSalesPaymentsTab);
            } else if (activeTab.indexOf(commodityPurchasesTab) > -1) {
                tabbar.setTabActive(commodityPurchasesTab);
            }else if (activeTab.indexOf(deliveryNotesTab) > -1) {
                tabbar.setTabActive(deliveryNotesTab);
            } else if (activeTab.indexOf(deliveryInvoicesTab) > -1) {
                tabbar.setTabActive(deliveryInvoicesTab);
            } else if (activeTab.indexOf(inputSalesTab) > -1) {
                tabbar.setTabActive(inputSalesTab);
            } else if (activeTab.indexOf(beneficiariesTab) > -1) {
                tabbar.setTabActive(beneficiariesTab);
            } else {
                tabbar.setTabActive(dashboardTab);
            }
        } else {
            tabbar.setTabActive(dashboardTab);
        }
        return true;
    }

    function setActiveTabCookie(tabId, lastId) {
        document.cookie = 'LastViewedAdminFinanceTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        return true;
    }


</script>

</body>
</html>