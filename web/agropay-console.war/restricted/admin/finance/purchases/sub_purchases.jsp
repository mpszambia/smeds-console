<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Simple jsp page</title></head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_black.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<%
    String persistenceUrl = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();

    persistenceUrl = persistenceUrl + "/resources/report/prcn/id/";

    pageContext.setAttribute("persistenceUrl", persistenceUrl);
%>
<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxTabbar;
    var dhxDashboardTab, dhxPaymentProcessingTab, dhxBeneficiariesTab, dhxFundsManagementTab, dhxPurchasesTab;
    var  applicationLayout, dashboardCell,
        paymentProcessingCell, fundsManagementCell, beneficiariesCell, purchasesCell;

    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField;
    var filterText = "*";
    var stateMap;
    var gridUrl = '<c:url value="sub_purchases_grid.jsp"/>';
    var harvestedGridUrl = '<c:url value="sub_purchases_grid.jsp"/>';

    function setupTabBar(dhxLayoutCenter) {

        dhxTabbar = dhxLayoutCenter.cells("a").attachTabbar();
        dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

        dhxTabbar.addTab("dashboardTab", "Finance Dashboard", "200px");
        dhxTabbar.addTab("purchasesTab", "Commodity Purchases", "200px");
        dhxTabbar.addTab("inputSalesTab", "Input Sales", "200px");
        dhxTabbar.addTab("paymentsTab", "" +
            "Payment Processing", "200px");
        dhxTabbar.addTab("beneficiariesTab", "Registered Farmers", "200px");

        setUpDashboardTab('dashboardTab', dhxTabbar);
        setUpPurchasesTab('purchasesTab', dhxTabbar);
        setupInputSalesTab('inputSalesTab', dhxTabbar);
        setUpBeneficiariesTab('beneficiariesTab', dhxTabbar);
        setUpPaymentsTab('paymentsTab', dhxTabbar);

        /*run the following code to make the tabs look good*/
        dhxTabbar.setTabActive('dashboardTab');
        dhxTabbar.setTabActive('purchasesTab');
        dhxTabbar.setTabActive('inputSalesTab');
        dhxTabbar.setTabActive('beneficiariesTab');
        dhxTabbar.setTabActive('paymentsTab');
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
        var activeTab = '${cookie.LastViewedFinanceTab.value}';
        if (activeTab) {
            if (activeTab.indexOf('paymentsTab') > -1) {
                tabbar.setTabActive('paymentsTab');
            } else if (activeTab.indexOf('purchasesTab') > -1) {
                tabbar.setTabActive('purchasesTab');
            } else if (activeTab.indexOf('inputSalesTab') > -1) {
                tabbar.setTabActive('inputSalesTab');
            } else if (activeTab.indexOf('beneficiariesTab') > -1) {
                tabbar.setTabActive('beneficiariesTab');
            } else {
                tabbar.setTabActive('dashboardTab');
            }
        } else {
            tabbar.setTabActive('dashboardTab');
        }
        return true;
    }

    function setActiveTabCookie(tabId, lastId) {
        var cookieEntry = 'LastViewedFinanceTab=' + tabId + '; expires=${cookieExpiry}; path=/';
        document.cookie = cookieEntry;
        return true;
    }



    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field) {
        searchField = field;

        setupLayout();
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);

        /**
         * Filter toolbar
         */
        loadSubOrderGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("a").setWidth(900);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");

    }

    function loadNoContext() {

        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/>");
    }

    function loadSubOrderGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Receipts");
        var url = gridUrl + "?searchField=" + searchField + "&filterText=" + filterText;

        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "ALL";
        stateMap["PENDING"] = "Pending";
        stateMap["COMMITTED"] = "Committed";
        stateMap["FULFILLED"] = "Fulfilled";

        var opts = new Array(
                new Array('*', 'obj', 'ALL'),
                new Array('PENDING', 'obj', 'Pending'),
                new Array('COMMITTED', 'obj', 'Committed'),
                new Array('FULFILLED', 'obj', 'Fulfilled')
        );

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for an load');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

       /* toolbar.addSeparator("sep", 7);
        toolbar.addButton('btnCreateReceipt', 8, "&nbsp;Create New Receipt", "agropay_receipt_add.png",
                "agropay_receipt_add.png");
        toolbar.setItemToolTip('btnCreateReceipt', 'Create a Produce Receipt');*/

        toolbar.addSeparator("sep3", 9);
        toolbar.addButton('btnClose', 10, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchOrders(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchOrders(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";

        var url = gridUrl + "?searchField=" + searchValue + "&filterText=" + filterText;

        dhxLayoutCenter.cells("a").attachURL(url);
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' :
            {
                loadSubOrderGrid();
            }
                break;

            case 'btnCreateReceipt' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="purchasesReceiptForm.jsp"/> ");
            }
                break;

            case 'btnClose' :
            {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
            }
                break;
            default:
            {
                filterText = buttonId;
                var searchValue = dhxToolbar.getValue("searchText");
                searchOrders(searchValue);
                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function displayPrcnDetails(prcnId) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="viewPurchaseDetails.jsp"/>?purchaseId=" + prcnId);
    }

    function displayPrcnPDF(prcnId){
        var url = "${persistenceUrl}" + prcnId;

        dhxLayoutCenter.cells("b").attachURL(url);
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp?moduleIcon=${param.moduleIcon}"/> ");
        dhxLayoutCenter.cells("b").progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("b").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("b").progressOff();

    }

    function reloadOrderGrid(params) {


    }

</script>

<body onload="setupLayout();"></body>
</html>