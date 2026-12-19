<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Sep 28, 2012
  Time: 9:29:33 AM
  To change this template use File | Settings | File Templates.
 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>



<util:noCache/>
<html>
<head>
    <title>Invoicing</title>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>


    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

    <script type="text/javascript">
        var dhxModuleLayout, dhxTransactionsLayout, dhxProductSalesLayout,dhxPaymentsLayout;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';
        var dhxTabbar;
        var tab1 = "tab1";
        var tab2 = "tab2";
        var tab3 = "tab3";


        function setupTabbedLayout() {
            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();


            dhxTabbar = dhxModuleLayout.cells("a").attachTabbar();
            dhxTabbar.addTab(tab2, "Products Sales", "100px");
            dhxTabbar.addTab(tab1, "Transactions", "100px");
            dhxTabbar.addTab(tab3, "Payments", "100px");
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");

            dhxTransactionsLayout = dhxTabbar.cells(tab1).attachLayout("1C");
            setUpTransactionsLayout(dhxTransactionsLayout);

            dhxProductSalesLayout = dhxTabbar.cells(tab2).attachLayout("1C");
            setUpProductSalesLayout(dhxProductSalesLayout);

            dhxPaymentsLayout = dhxTabbar.cells(tab3).attachLayout("1C");
            setUpInputPaymentsLayout(dhxPaymentsLayout);

            dhxTabbar.setTabActive(tab2);
            dhxTabbar.setTabActive(tab1);
            dhxTabbar.setTabActive(tab3);

            setLastViewedTab(dhxTabbar);
            dhxTabbar.attachEvent("onSelect",setActiveTabCookie);

        }

        function setUpTransactionsLayout(layout) {
            layout.cells("a").setText("Retail Transactions");
            layout.cells("a").showHeader();
            populateRetailsTransactionsGrid(layout,searchValue);

        }

        function setUpProductSalesLayout(layout) {
            layout.cells("a").setText("Product Sales");
            layout.cells("a").showHeader();
            populateProductSalesGrid(layout,searchValue);
        }


        function setUpInputPaymentsLayout(layout) {
            layout.cells("a").setText("Payments");
            layout.cells("a").showHeader();
            populatePaymentVouchersGrid(layout,searchValue);
        }



        function setupModuleToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton("btnPrint", 0, "&nbsp;Print", "printer.png", "printer.png");
            toolbar.setItemToolTip('btnPrint', 'Print retail report');
            toolbar.addSeparator("sep1", 1);
            toolbar.addButton('btnSearch', 2, "", "view.png", "view.png");
            toolbar.disableItem("btnSearch");
            toolbar.addInput("searchText", 3, "", 200);
            toolbar.setItemToolTip('btnSearch', 'Search for a work package');
            toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
            toolbar.addSeparator("sep4", 4);
            toolbar.addButton('btnRefresh', 5, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the list');
            toolbar.attachEvent("onClick", onButtonClick);
            toolbar.attachEvent("onEnter", handleEnter);
        }



        function handleEnter(itemId) {
            if (itemId === 'searchText') {
                var searchValue = dhxToolbar.getValue(itemId);
                populateRetailsTransactionsGrid(searchValue);
            }
        }

        function populateRetailsTransactionsGrid(layout,searchValue) {
            moduleProgressOn();
            var gridUrl = "<c:url value="retailTransactionsListGrid.jsp"/>?searchValue=" + searchValue;
            layout.cells("a").attachURL(gridUrl);
            moduleProgressOff();
        }

        function populateProductSalesGrid(layout,searchValue) {
            moduleProgressOn();
            var gridUrl = "<c:url value="productsSoldListGrid.jsp"/>?searchValue=" + searchValue;
            layout.cells("a").attachURL(gridUrl);
            moduleProgressOff();
        }

        function populatePaymentVouchersGrid(layout,searchValue) {
            moduleProgressOn();
            var gridUrl = "<c:url value="paymentVoucherListGrid.jsp"/>?searchValue=" + searchValue;
            layout.cells("a").attachURL(gridUrl);
            moduleProgressOff();
        }



        function onButtonClick(buttonId) {
            if (buttonId === 'btnRefresh') {
                searchValue = '';
                dhxToolbar.setValue('searchText', '');
                populateRetailsTransactionsGrid(searchValue);
                loadNoContext();
            }else if (buttonId === 'btnPrint') {
                printRetailReport();
            }
        }


        function moduleProgressOn() {
            dhxModuleLayout.progressOn();
        }

        function moduleProgressOff() {
            dhxModuleLayout.progressOff();
        }

        function setLastViewedTab(tabbar) {
            //now let's see what the user was looking at last before we set the active
            var activeTab = '${cookie.LastViewedDealerInputSalesTab.value}';
            if (activeTab) {
                if (activeTab.indexOf(tab1) > -1) {
                    tabbar.setTabActive(tab1);
                } else if (activeTab.indexOf(tab2) > -1) {
                    tabbar.setTabActive(tab2);
                }else if (activeTab.indexOf(tab3) > -1) {
                    tabbar.setTabActive(tab3);
                }
            } else {
                tabbar.setTabActive(tab1);
            }
            return true;
        }

        function setActiveTabCookie(tabId, lastId) {
            document.cookie = 'LastViewedDealerInputSalesTab=' + tabId + '; expires=${cookieExpiry}; path=/';
            return true;
        }



    </script>
</head>
<body onload="setupTabbedLayout();">
</body>
</html>