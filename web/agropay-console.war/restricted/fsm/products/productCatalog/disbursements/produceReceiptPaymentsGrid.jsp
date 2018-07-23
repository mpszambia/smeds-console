<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.Summary" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.BankPaymentSchedule" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.OrganizationVault" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 21, 2012
 Time: 3:07:15 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    boolean isPendingReview = false;
    boolean isPendingAuthorization = false;
    boolean isAuthorized = false;
    boolean isSubmittedForPayment = false;
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    long organizationId = currentUser.getOrganizationId();
    OrganizationVault organizationVault = null;
    Summary accountSummary = null;
    try {
        long scheduleId = Long.valueOf(request.getParameter("scheduleId"));
        BankPaymentSchedule bankPaymentSchedule = ConsoleApplicationCore.getInstance().getBankPaymentScheduleResource().getById(scheduleId).getPayload();
        Organization organization = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(organizationId).getPayload();
        RestResponse<Summary> restResponse = ConsoleApplicationCore.getInstance().getOrganizationResource().getAccountSummary(organizationId);
        if (restResponse.isSuccess()) {
            accountSummary = restResponse.getPayload();
        }
        pageContext.setAttribute("bankPaymentSchedule", bankPaymentSchedule);
        pageContext.setAttribute("hasActiveAccount", restResponse.isSuccess());
        pageContext.setAttribute("accountSummary", accountSummary);
        String preBalance = "0.00";
        String postBalance = "0.00";
        String deposits = "0.00";
        String preWithdrawals = "0.00";
        String postWithdrawals = "0.00";
        if (accountSummary != null) {
            preBalance = CurrencyFormatter.format(accountSummary.getAccountBalance(), true);
            pageContext.setAttribute("preBalance", preBalance);

            deposits = CurrencyFormatter.format(accountSummary.getTotalDeposits(), true);
            pageContext.setAttribute("deposits", deposits);

            preWithdrawals = CurrencyFormatter.format(accountSummary.getTotalWithdrawals(), true);
            pageContext.setAttribute("preWithdrawals", preWithdrawals);

            //deduct
            postBalance = CurrencyFormatter.format(accountSummary.getAccountBalance() - bankPaymentSchedule.getTotalValue(), true);
            pageContext.setAttribute("postBalance", postBalance);

            postWithdrawals = CurrencyFormatter.format(accountSummary.getTotalWithdrawals() + bankPaymentSchedule.getTotalValue(), true);
            pageContext.setAttribute("postWithdrawals", postWithdrawals);

        }
        pageContext.setAttribute("organization", organization);
        isPendingReview = bankPaymentSchedule.isPendingReview();
        isPendingAuthorization = bankPaymentSchedule.isPendingApproval();
        isAuthorized = bankPaymentSchedule.isApproved();
        isSubmittedForPayment = bankPaymentSchedule.getDualControlStatus() == DualControlStatus.PROCESSED;

    } catch (Throwable ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("isPendingReview", isPendingReview);
    pageContext.setAttribute("isPendingAuthorization", isPendingAuthorization);
    pageContext.setAttribute("isAuthorized", isAuthorized);
    pageContext.setAttribute("isSubmittedForPayment", isSubmittedForPayment);
    pageContext.setAttribute("widgetWidth", 100);
%>
<html>
<head>
    <style type="text/css">
        .tg {
            border-collapse: collapse;
            border-spacing: 0;
            border-color: #ccc;
        }

        .tg th {
            font-family: Tahoma, serif;
            font-size: 11px;
            padding: 2px 5px;
            overflow: hidden;
            word-break: normal;
            border: 1px solid #ccc;
            font-weight: bold;
            color: #333;
            background-color: #f0f0f0;
        }

        .tg td {
            font-family: Tahoma, serif;
            font-size: 11px;
            padding: 2px 5px;
            overflow: hidden;
            word-break: normal;
            border: 1px solid #ccc;
            color: #333;
            background-color: #fff;
        }

        .tg .tg-yw4l {
            vertical-align: top
        }

        .even {
            background-color: #E6E6FA;
        }

        .uneven {
            background-color: #F0F8FF;
        }
    </style>
    <title>Payment Schedule</title>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

    <script type="text/javascript">

        var dhxMainLayout;
        var dhxToolbar;
        var appSkin = 'dhx_skyblue';
        var searchValue = '';
        var dhxDataGridView;
        var recordsPerPage = 50;
        var pagesToDisplay = 10;

        function setupLayout() {
            setupDisbursementsGrid(true);
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/"/>");

            if (${isAuthorized}) {
                toolbar.addButton('btnPay', 4, "Disburse", "check2.png", "check2-inactive.png");
                toolbar.setItemToolTip('btnPay', 'Pay Schedule ~ ${bankPaymentSchedule.scheduleCode}');
                toolbar.addSeparator("sep1", 3);
            }

            /*You can always print a payment schedule*/
            toolbar.addButton('btnPrint', 5, "Print", "button_print.gif", "button_print-inactive.gif");
            toolbar.setItemToolTip('btnPrint', 'Print Payment schedule for  ~ ${bankPaymentSchedule.scheduleCode}');
            toolbar.attachEvent("onClick", onButtonClick);
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnPay') {
                processPaymentOfSchedule();
            } else if (buttonId == 'btnPrint') {
                printPaymentSchedule();
            }
        }


        function moduleProgressOn() {
            dhxMainLayout.cells("a").progressOn();

        }

        function moduleProgressOff() {
            dhxMainLayout.cells("a").progressOff();
        }

        function progressOn() {
            //parent is sub_payments.jsp
            parent.moduleProgressOn();
        }

        function progressOff() {
            //parent is sub_payments.jsp
            parent.moduleProgressOff();
        }

        function processPaymentOfSchedule() {
            progressOn();

            var color_success = 'green';
            var color_error = 'red';

            var url = "<c:url value="actionDisbursePaymentSchedule.jsp"/>?scheduleId=${param.scheduleId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        refreshPaymentsGrid();
                    }
                    progressOff();

                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function printPaymentSchedule() {
            var page = '';
            page = '<c:url value="disbursementsPaymentSchedulePrint.jsp"/>?scheduleId=${bankPaymentSchedule.scheduleId}';
            launchWin(1000, 400, page, 1, window, true);
        }

        function refreshPaymentsGrid() {
            setupDisbursementsGrid(false);
        }

        function setupDisbursementsGrid(initialSetup) {
            searchValue = "${searchValue}";
            var qString;
            if (searchValue == null || searchValue == "") {
                qString = "<c:url value="produceReceiptPaymentsData.jsp"/>?scheduleId=${param.scheduleId}&searching=false";
            } else {
                qString = "<c:url value="produceReceiptPaymentsData.jsp"/>?scheduleId=${param.scheduleId}&searching=true&searchValue=" + searchValue;
            }
            if (initialSetup) {
                dhxDataGridView = new dhtmlXGridObject('gridbox');
                dhxDataGridView.setHeader("Payment#,PRCN#,Total Amount,Product Qty,Payment Channel, Payment Status,Payee,Payee NRC,Payee Mobile");
                dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxDataGridView.setSkin("dhx_skyblue");
                dhxDataGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro,ro,ro");
                dhxDataGridView.setInitWidths("150,85,90,90,140,140,100,100,*");
                dhxDataGridView.setColAlign("left");
                dhxDataGridView.setColSorting("str");
                dhxDataGridView.enableMultiline(true);
                dhxDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
                dhxDataGridView.setPagingSkin("bricks");
                dhxDataGridView.init();
                dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
                dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            dhxDataGridView.loadXML(qString);

        }


        function dataLoadingStarted(grid_obj) {
            //parent is viewWorkPackage.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is viewWorkPackage.jsp
            parent.moduleProgressOff();
        }

        function doOnRowSelected(rowID, celInd) {
        }


    </script>

</head>

<c:set var="dateFormat" value="dd MMM yyyy"/>
<body onload="setupLayout();">
<div id="toolBarObj"></div>
<table class="controlbox" width="${widgetWidth}%">
    <tr valign="top">
        <td width="50%">
            <fieldset>
                <legend>Current Funds Position :</legend>
                <table class="fieldbox" width="75%" cellspacing="4" id="editableForm">
                    <tr valign="top">
                        <c:choose>
                            <c:when test="${hasActiveAccount}">
                                <td style="color:#357219; border-right: 1px #9CBEE7 solid;">
                                    <table>
                                        <tr>
                                            <b>Account Snapshot Pre-Disbursal:</b>
                                        </tr>
                                        <tr>
                                            <td width="50%">
                                                <table class="tg" id="preDisbursalView">

                                                    <tr>
                                                        <td colspan="3" class="tg-yw4l">${organization.organizationName}
                                                            Account
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <th class="tg-yw4l">Available Funds</th>
                                                        <th class="tg-yw4l">Total Deposits</th>
                                                        <th class="tg-yw4l">Total Withdrawals</th>
                                                    </tr>
                                                    <tr style="height: 10px;">
                                                        <td>${preBalance}</td>
                                                        <td>${deposits}</td>
                                                        <td>${preWithdrawals}</td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                                <td style="color:#d40000; ">
                                    <table>
                                        <tr>
                                            <b>Account Snapshot Post-Disbursal:</b>
                                        </tr>
                                        <tr>
                                            <td width="50%">
                                                <table class="tg" id="postDisbursalView">
                                                    <tr>&nbsp;</tr>
                                                    <tr>
                                                        <th class="tg-yw4l">Available Funds</th>
                                                        <th class="tg-yw4l">Total Deposits</th>
                                                        <th class="tg-yw4l">Total Withdrawals</th>
                                                    </tr>
                                                    <tr style="height: 10px;">
                                                        <td>${postBalance}</td>
                                                        <td>${deposits}</td>
                                                        <td>${postWithdrawals}</td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </c:when>
                            <c:otherwise>
                                <td>
                                    <img src="<c:url value="/images/icons/information.png"/>"/>
                                </td>
                                <td style="color:#d40000; border-left: 1px #9CBEE7 solid;">
                                    &nbsp;Your organization does not have an account. Please register one in the
                                    Administration Module.
                                </td>
                            </c:otherwise>
                        </c:choose>
                    </tr>
                </table>
            </fieldset>
        </td>
    </tr>
</table>
<div id="gridbox" style="width:100%;height:60%;"></div>
<div id="recinfoArea"></div>
<div id="pagingArea"></div>
</body>
<script>
    dhxToolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(dhxToolbar);
</script>

</html>