<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.RetailTransactionsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.DataTransferList" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.RetailTransaction" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Date" %>
<%@ page import="static com.ads.agropay.persistence.views.enums.GlobalTransactionStatus.VOUCHER_APPROVED" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title></title>
    <style type="text/css">

        BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }

    table, th, td {
        border: 1px solid black;
        border-collapse: collapse;
    }
    th, td {
        padding: 5px;
        text-align: left;
    }

    </style>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        Long voucherId = Long.valueOf(request.getParameter("voucherId"));
        Long organizationId = Long.valueOf(request.getParameter("organizationId"));
        List<RetailTransaction> retailTransactions = new ArrayList<>();
        List<RetailTransaction> approveTransactions = new ArrayList<>();
        //now get all transactions that are going to be in this payment voucher for this organization
        RetailTransactionsResource retailTransactionsResource = ConsoleApplicationCore.getInstance().getRetailTransactionsResource();
        RestResponse<DataTransferList<RetailTransaction>> restResponse = null;
        //RestResponse<DataTransferList<RetailTransaction>> restResponse = retailTransactionsResource.getRetailerTransactionsInState(GlobalTransactionStatus.VOUCHER_APPROVED.getStatus(),organizationId);
        restResponse = retailTransactionsResource.getRetailTransactionsInPaymentVoucher(voucherId);
        GlobalTransactionStatus currentStatus = null;
        double total = 0;
        if(restResponse.isSuccess()){
            retailTransactions = restResponse.getPayload().getValues();
            if(retailTransactions!=null && retailTransactions.size()>0) {
                for (RetailTransaction retailTransaction : retailTransactions) {
                    currentStatus = retailTransaction.getStatus();
                    if (currentStatus == VOUCHER_APPROVED) {
                        total = total + retailTransaction.getTransactionTotal();
                        approveTransactions.add(retailTransaction);
                    }
                }
            }
        }


        session.setAttribute(RetailTransaction.class.getName(),retailTransactions);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("total", total);
        pageContext.setAttribute("approveTransactions", approveTransactions);
        pageContext.setAttribute("time", (new Date()).getTime());

    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:98%; height:80%;">
    <form method="POST" action="#" name="createInputForm" id="createInputForm" class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <c:set var="iFrameSrc" value="/html/blank.html"/>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0; left: 0; width: 0; height: 0; display:none"></iframe>
        <%--start form here--%>
        <%--place toolbar here--%>
        <div id="mainToolBarObj" style="width: 100%"></div>
        <div id="toolBarObj"></div>
        <%--this section is displayed if the vehicle already exists within the system--%>
            <legend>Voucher Approval Form</legend>
            <ul>
                <li>This payment voucher wil be approved for payment when this form is submitted.</li>
                <li>All selected transactions will be added to the voucher for <b>Payment Authorization</b>.</li>
                <li>The rejected ones will be returned into a <b><font style="color: red" >PENDING</font></b> state for processing once again.</li>
                <li>The voucher will be submitted to your supervisor for <b><font style="color: red" >Payment Authorization</font></b> and final payment.</li>
                <li>Current voucher total is <b><font style="color: red" ><fmt:formatNumber value="${total}" type = "currency" currencyCode="ZMK" /></font></b>, issued for <b>${param.organizationName}</b></li>
            </ul>

            <hr width="100%" size="1" style="color:green;" align="center">
            <table style="width:100%">

                <tr style="background-color: #70aaaf;">
                    <td>Reference#</td>
                    <td>Date</td>
                    <td>Terminal</td>
                    <td>Current Status</td>
                    <td>Amount</td>
                </tr>
                <c:forEach items="${approveTransactions}" var="retailTransaction">
                    <tr>
                        <td>${retailTransaction.receiptNumber}</td>
                        <td><fmt:formatDate value="${retailTransaction.creationTime}" pattern="dd/MM/YY" /></td>
                        <td>${retailTransaction.terminalId}</td>
                        <td>${retailTransaction.status.readableValue}</td>
                        <td><fmt:formatNumber value="${retailTransaction.transactionTotal}" type = "currency" currencyCode="ZMK" /></td>
                    </tr>
                </c:forEach>
            </table>
    </form>
</div>

</body>
<script>

    function onButtonClick(buttonId) {
        if (buttonId === 'btnCancel') {
            closeWindow();


        } else if (buttonId === 'btnSave') {
            approvePaymentVoucher(${param.voucherId});
        }
    }

    function closeWindow() {
        parent.setupVoucheredTransactionsTab();
        parent.refreshRetailersGrid();
        parent.dhxWins.window("launchWinDialog").close(); // close a window
    }

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Submit voucher approval');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }

    function approvePaymentVoucher(voucherId){
        var urlParams = "&voucherId="+voucherId;
        var url = '<c:url value="../../actions/actionApproveInputsPaymentVoucher.jsp?organizationId=${param.organizationId}"/>'+urlParams;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                parent.displayProgressOff();
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if(code==='0') {
                        closeWindow();
                    }else{
                        alert(resultList[1]);
                    }
                }
            }
        };
        parent.displayProgressOn();
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);

</script>
</html>