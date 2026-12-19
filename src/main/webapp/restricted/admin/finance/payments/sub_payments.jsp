
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 10, 2012
  Time: 4:45:55 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<%
    User currentUser = new User();

    try {
        currentUser = (User) session.getAttribute(User.SessionAttributeName);
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>

<util:noCache/>
<html>
<head><title>Payment</title>


    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <script type="text/javascript">
        var dhxTabbar;
        var dhxModuleLayout, dhxLayoutCenter,
            dhxPendingTabLayout,dhxSettlementTabLayout,dhxVoucherTabLayout, dhxProcessedTabLayout, dhxHistoryTabLayout,dhxExceptionsTabLayout;

        var pendingTransactions = "tab1";
        var voucherGeneration = "tab2";
        var voucherApproval = "tab3";
        var voucherPayments = "v";
        var paymentHistory = "tab5";
        var exceptions = "tab6";
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';

        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();

            /**
             * Create tabs to house modules
             */
            dhxTabbar = dhxModuleLayout.cells("a").attachTabbar();
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            dhxTabbar.addTab(pendingTransactions, "Pending Transactions", "200px");
            dhxTabbar.addTab(voucherGeneration, "Voucher Generation", "150px");
            dhxTabbar.addTab(voucherApproval, "Voucher Approval", "150px");
            dhxTabbar.addTab(voucherPayments, "Voucher Payments", "150px");
            dhxTabbar.addTab(paymentHistory, "Payment History", "150px");
            dhxTabbar.addTab(exceptions, "Transaction Exceptions", "150px");
            /**
             * Setting layout for Pending Payment tab
             */
            dhxPendingTabLayout = dhxTabbar.cells(pendingTransactions).attachLayout("1C");
            setupPendingPaymentsTab(dhxPendingTabLayout);
            /**
             * Setting out the payments tab
             */
            dhxProcessedTabLayout = dhxTabbar.cells(voucherGeneration).attachLayout("1C");
            setupOpenPaymentsTab(dhxProcessedTabLayout);
            dhxTabbar.setTabActive(voucherGeneration);

            dhxSettlementTabLayout = dhxTabbar.cells(voucherApproval).attachLayout("1C");
            setupSettlementTab(dhxSettlementTabLayout);
            dhxTabbar.setTabActive(voucherApproval);

            dhxVoucherTabLayout = dhxTabbar.cells(voucherPayments).attachLayout("1C");
            setupBankTransfersTab(dhxVoucherTabLayout);
            dhxTabbar.setTabActive(voucherPayments);
            /**
             * Setting ut the payment history tab
             */
            dhxHistoryTabLayout = dhxTabbar.cells(paymentHistory).attachLayout("1C");
            setupPaymentHistoryTab(dhxHistoryTabLayout);


            dhxExceptionsTabLayout = dhxTabbar.cells(exceptions).attachLayout("1C");
            setupExceptionsTab(dhxExceptionsTabLayout);



            dhxTabbar.setTabActive(voucherPayments);
            dhxTabbar.setTabActive(voucherApproval);
            dhxTabbar.setTabActive(voucherGeneration);
            dhxTabbar.setTabActive(pendingTransactions);
            dhxTabbar.setTabActive(paymentHistory);
            dhxTabbar.setTabActive(exceptions);

            setActiveTab(dhxTabbar);
            dhxTabbar.attachEvent("onSelect", setActiveTabCookie);


        }

        function setupPendingPaymentsTab(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="pending/sub_pending.jsp"/> ");
        }

        function setupOpenPaymentsTab(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="voucher-generation/sub_voucher_generation.jsp"/> ");
        }

        function setupSettlementTab(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="voucher-approval/sub_voucher_approval.jsp"/> ");
        }

        function setupBankTransfersTab(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="voucher-payments/sub_voucher_payments.jsp"/> ");
        }




        function setupPaymentHistoryTab(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="history/sub_voucher_history.jsp"/> ");
        }


        function setupExceptionsTab(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="exceptions/sub_exceptions.jsp?schemeId=6"/> ");
        }


        function setActiveTab(tabbar) {
            //now let's see what the user was looking at last before we set the active
            var activeTab = '${cookie.LastViewedFinancePaymentsTab.value}';
            if (activeTab) {
                if (activeTab.indexOf(pendingTransactions) > -1) {
                    tabbar.setTabActive(pendingTransactions);
                } else if (activeTab.indexOf(voucherGeneration) > -1) {
                    tabbar.setTabActive(voucherGeneration);
                } else if (activeTab.indexOf(voucherApproval) > -1) {
                    tabbar.setTabActive(voucherApproval);
                }else if (activeTab.indexOf(voucherPayments) > -1) {
                    tabbar.setTabActive(voucherPayments);
                }else if (activeTab.indexOf(paymentHistory) > -1) {
                    tabbar.setTabActive(paymentHistory);
                }else if (activeTab.indexOf(exceptions) > -1) {
                    tabbar.setTabActive(exceptions);
                }
            } else {
                tabbar.setTabActive(pendingTransactions);
            }
            return true;
        }

        function setActiveTabCookie(tabId, lastId) {
            document.cookie = 'LastViewedFinancePaymentsTab=' + tabId + '; expires=${cookieExpiry}; path=/';
            return true;
        }

        function moduleProgressOn() {
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            parent.moduleProgressOff();
        }

    </script>

</head>
<body onload="setupLayout();">

</body>
</html>