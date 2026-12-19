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
    var dhxDashboardTab, dhxPaymentProcessingTab, dhxBeneficiariesTab,dhxCardsTab, dhxFundsManagementTab, dhxPurchasesTab;
    var  applicationLayout, dashboardCell,
        paymentProcessingCell, fundsManagementCell, beneficiariesCell,cardsCell, purchasesCell;

    var dashboardTab = "dashboardTab";
    var beneficiariesTab = "beneficiariesTab";
    var cardsTab = "cardsTab";
    var purchasesTab = "purchasesTab";
    var inputSalesTab = "inputSalesTab";
    var paymentsTab = "paymentsTab";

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

        dhxTabbar.addTab(dashboardTab, "Dashboard", "150px");
        dhxTabbar.addTab(beneficiariesTab, "Register", "100px");
        //dhxTabbar.addTab(cardsTab, "Cards", "100px");
        dhxTabbar.addTab(purchasesTab, "Sales", "100px");
        dhxTabbar.addTab(inputSalesTab, "Purchases", "100px");
        dhxTabbar.addTab(paymentsTab, "Payments", "100px");

        setUpDashboardTab(dashboardTab, dhxTabbar);
        setUpBeneficiariesTab(beneficiariesTab, dhxTabbar);
        //setUpCardsTab(cardsTab, dhxTabbar);
        setUpPurchasesTab(purchasesTab, dhxTabbar);
        setupInputSalesTab(inputSalesTab, dhxTabbar);
        setUpPaymentsTab(paymentsTab, dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive(dashboardTab);
        dhxTabbar.setTabActive(purchasesTab);
        //dhxTabbar.setTabActive(cardsTab);
        dhxTabbar.setTabActive(inputSalesTab);
        dhxTabbar.setTabActive(beneficiariesTab);
        dhxTabbar.setTabActive(paymentsTab);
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
        beneficiariesCell.attachURL("<c:url value="population/sub_population.jsp?moduleIcon=people_recipient.png"/>");

    }

    function setUpCardsTab(name, tabbar) {
        dhxCardsTab = tabbar.cells(name).attachLayout("1C");
        cardsCell = dhxCardsTab.cells('a');
        cardsCell.hideHeader();
        cardsCell.attachURL("<c:url value="cards/sub_farmer_cards.jsp?moduleIcon=credit_card-info.png"/>");

    }

    function setUpPurchasesTab(name, tabbar) {
        dhxPurchasesTab = tabbar.cells(name).attachLayout("1C");
        purchasesCell = dhxPurchasesTab.cells('a');
        purchasesCell.hideHeader();
        purchasesCell.attachURL("<c:url value="purchases/sub_purchases.jsp?moduleIcon=cashier.png"/>");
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
        var activeTab = '${cookie.LastViewedBeneficiaryTab.value}';
        if (activeTab) {
            if (activeTab.indexOf(paymentsTab) > -1) {
                tabbar.setTabActive(paymentsTab);
            } else if (activeTab.indexOf(purchasesTab) > -1) {
                tabbar.setTabActive(purchasesTab);
            } else if (activeTab.indexOf(inputSalesTab) > -1) {
                tabbar.setTabActive(inputSalesTab);
            }else if (activeTab.indexOf(cardsTab) > -1) {
                tabbar.setTabActive(cardsTab);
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
        document.cookie = 'LastViewedBeneficiaryTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        return true;
    }


</script>

</body>
</html>