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
        var dhxModuleLayout,dhxLayoutCenter,dhxSchemeLoansTabLayout,dhxOrderFinancingTabLayout,dhxInvoiceDiscountingTabLayout;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';

        function setupLayout() {

            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");

            /**
             * Create tabs to house modules
             */
            dhxTabbar = dhxModuleLayout.cells("a").attachTabbar();
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs/"/>");
            dhxTabbar.addTab("tab1", "Scheme Loans", "130px");
            dhxTabbar.addTab("tab2", "Order Financing", "130px");
            dhxTabbar.addTab("tab3", "Invoice Discounting", "130px");
            /**
             * Setting layout for Scheme loans tab
             */
            dhxSchemeLoansTabLayout = dhxTabbar.cells('tab1').attachLayout("1C");
            setupSchemeLoansTab(dhxSchemeLoansTabLayout);
            /**
             * Setting out order financing tab
             */
            dhxOrderFinancingTabLayout = dhxTabbar.cells("tab2").attachLayout("1C");
            setupOrderFinancingTab(dhxOrderFinancingTabLayout);
            dhxTabbar.setTabActive('tab2');
            /**
             * Setting ut the invoice discounting tab
             */
            dhxInvoiceDiscountingTabLayout = dhxTabbar.cells("tab3").attachLayout("1C");
            setupInvoiceDiscountingTab(dhxInvoiceDiscountingTabLayout);
            dhxTabbar.setTabActive('tab3');
            dhxTabbar.setTabActive('tab1');

            setActiveTab(dhxTabbar);
            dhxTabbar.attachEvent("onSelect",setActiveTabCookie);



        }

        function setupSchemeLoansTab(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="schemes/sub_scheme_loan_products.jsp?moduleIcon=${param.moduleIcon}"/> ");
        }

        function setupOrderFinancingTab(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="disbursements/sub_disbursements.jsp"/> ");
        }

        function setupInvoiceDiscountingTab(layout) {
            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="history/sub_history.jsp"/> ");
        }


        function setActiveTab(tabbar){
            //now let's see what the user was looking at last before we set the active
            var activeTab =  '${cookie.LastViewedFinancePaymentsTab.value}';
            if(activeTab){
                if(activeTab.indexOf('tab1')>-1){
                    tabbar.setTabActive('tab1');
                }else if(activeTab.indexOf('tab2')>-1){
                    tabbar.setTabActive('tab2');
                }else if(activeTab.indexOf('tab3')>-1){
                    tabbar.setTabActive('tab3');
                }
            }else{
                tabbar.setTabActive('tab1');
            }
            return true;
        }

        function setActiveTabCookie(tabId,lastId){
            var cookieEntry = 'LastViewedFinancePaymentsTab='+tabId+'; expires=${cookieExpiry}; path=/';
            document.cookie = cookieEntry;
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