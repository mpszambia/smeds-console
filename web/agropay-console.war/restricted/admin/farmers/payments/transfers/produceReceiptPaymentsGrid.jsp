<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.BankPaymentSchedule" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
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
    boolean isPendingApproval = false;
    boolean isPendingAuthorization = false;
    boolean isAuthorized = false;
    boolean isSubmittedForPayment = false;
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        long scheduleId = Long.valueOf(request.getParameter("scheduleId"));
        BankPaymentSchedule bankPaymentSchedule = ConsoleApplicationCore.getInstance().getBankPaymentScheduleResource().getById(scheduleId).getPayload();
        pageContext.setAttribute("bankPaymentSchedule", bankPaymentSchedule);
        isPendingApproval = bankPaymentSchedule.isPendingApproval();
        System.out.println("isPendingApproval = " + isPendingApproval);
        isPendingAuthorization = bankPaymentSchedule.isPendingApproval();
        System.out.println("isPendingAuthorization = " + isPendingAuthorization);
        isAuthorized = bankPaymentSchedule.isApproved();
        System.out.println("isAuthorized = " + isAuthorized);
        isSubmittedForPayment = bankPaymentSchedule.getDualControlStatus() == DualControlStatus.PROCESSED;
        System.out.println("isSubmittedForPayment = " + isSubmittedForPayment);

    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("isPendingApproval", isPendingApproval);
    pageContext.setAttribute("isPendingAuthorization", isPendingAuthorization);
    pageContext.setAttribute("isAuthorized", isAuthorized);
    pageContext.setAttribute("isSubmittedForPayment", isSubmittedForPayment);
%>
<html>
<head>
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
            setupSubmissionsGrid(true);
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/"/>");

            if (${isPendingReview}) {
                toolbar.addButton('btnReview', 4, "Reviewed", "check2.png", "check2-inactive.png");
                toolbar.setItemToolTip('btnReview', 'Reviewed Payment Schedule ${bankPaymentSchedule.scheduleCode}');
                toolbar.addSeparator("sep1", 3);
                toolbar.addButton('btnRejectReview', 4, "Reject", "cross.gif", "cross-inactive.gif");
                toolbar.setItemToolTip('btnRejectReview', 'Reject Payment Schedule ${bankPaymentSchedule.scheduleCode}');

            } else if (${isPendingAuthorization}) {
                toolbar.addButton('btnAuthorize', 1, "Approve", "check2.png", "check2-inactive.png");
                toolbar.setItemToolTip('btnAuthorize', 'Approve Payment Schedule ${bankPaymentSchedule.scheduleCode}');
                toolbar.addSeparator("sep4", 6);
                toolbar.addButton('btnRejectAuthorize', 7, "Reject", "cross.gif", "cross-inactive.gif");
                toolbar.setItemToolTip('btnRejectAuthorize', 'Reject Payment Schedule ${bankPaymentSchedule.scheduleCode}');

            }

            /*You can always print a payment schedule*/
            toolbar.addSeparator("sep4", 6);
            toolbar.addButton('btnPrint', 5, "Print", "button_print.gif", "button_print-inactive.gif");
            toolbar.setItemToolTip('btnPrint', 'Print Payment schedule for  ~ ${bankPaymentSchedule.scheduleCode}');
            toolbar.attachEvent("onClick", onButtonClick);
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnReview') {
                reviewPaymentSchedule();
            }
            else if (buttonId === 'btnRejectReview') {
                rejectReviewPaymentSchedule();
            }
            else if (buttonId === 'btnAuthorize') {
                authorizePaymentSchedule();
            }
            else if (buttonId === 'btnRejectAuthorize') {
                unauthorizePaymentSchedule();
            } else if (buttonId === 'btnPrint') {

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

        function reviewPaymentSchedule() {
            progressOn();
            dhxToolbar.disableItem('btnReview');
            dhxToolbar.disableItem('btnRejectReview');
            var color_success = 'green';
            var color_error = 'red';
            var url = "<c:url value="actionReviewPaymentSchedule.jsp"/>?scheduleId=${param.scheduleId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();

                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            refreshPaymentsGrid();
                        } else {
                            //an error occured so display the error
                        }
                    }
                    progressOff();
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function rejectReviewPaymentSchedule() {
            progressOn();
            dhxToolbar.disableItem('btnReview');
            dhxToolbar.disableItem('btnRejectReview');

            var color_success = 'green';
            var color_error = 'red';

            var url = "<c:url value="actionRejectReviewPaymentSchedule.jsp"/>?scheduleId=${param.scheduleId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();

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

        function authorizePaymentSchedule() {
            progressOn();
            /*

                        dhxToolbar.disableItem('btnAuthorize');
                        dhxToolbar.disableItem('btnRejectAuthorize');
            */

            var color_success = 'green';
            var color_error = 'red';

            var url = "<c:url value="actionAuthorizePaymentSchedule.jsp"/>?scheduleId=${param.scheduleId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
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

        function unauthorizePaymentSchedule() {
            progressOn();
            dhxToolbar.disableItem('btnAuthorize');
            dhxToolbar.disableItem('btnRejectAuthorize');
            var color_success = 'green';
            var color_error = 'red';

            var url = "<c:url value="actionUnauthorizePaymentSchedule.jsp"/>?scheduleId=${param.scheduleId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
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
            page = '<c:url value="pendingPaymentSchedulePrint.jsp"/>?scheduleId=${bankPaymentSchedule.scheduleId}';
            launchWin(1000, 400, page, 1, window, true);
        }

        function refreshPaymentsGrid() {
            setupSubmissionsGrid(false);
            /*parent.loadNoContext();
            parent.loadPaymentSchedulesGrid('');*/

        }

        function setupSubmissionsGrid(initialSetup) {
            searchValue = "${searchValue}";
            var qString;
            if (searchValue == null || searchValue == "") {
                qString = "<c:url value="produceReceiptPaymentsData.jsp"/>?scheduleId=${param.scheduleId}&searching=false";
            } else {
                qString = "<c:url value="produceReceiptPaymentsData.jsp"/>?scheduleId=${param.scheduleId}&searching=true&searchValue=" + searchValue;
            }
            if (initialSetup) {
                dhxDataGridView = new dhtmlXGridObject('gridbox');
                dhxDataGridView.setHeader("Payment#,PRCN#,Total Amount,Product Qty,Approval Status, Payment Status,Payee,Payee NRC,Payee Mobile");
                dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxDataGridView.setSkin("dhx_skyblue");
                dhxDataGridView.setColTypes("ro,ro,ro,ro,ro,ro,ro,ro,ro");
                dhxDataGridView.setInitWidths("150,85,90,90,100,140,100,100,*");
                dhxDataGridView.setColAlign("left");
                dhxDataGridView.setColSorting("str");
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
<div id="gridbox" style="width:100%;height:90%;background-color:white;margin:0;padding:0;"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>
</body>
<script>
    dhxToolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(dhxToolbar);
</script>

</html>