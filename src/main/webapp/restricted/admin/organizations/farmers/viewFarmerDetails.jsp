<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.SavingsAccountTransactions" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryResource" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    Long beneficiaryId = Long.valueOf(request.getParameter("beneficiaryId"));
    Beneficiary beneficiary = ConsoleApplicationCore.getInstance().getBeneficiaryResource().getFarmerById(beneficiaryId).getPayload();
    String beneficiaryNumber = String.valueOf(beneficiary.getBeneficiaryId());

    SavingsAccountTransactions savingsAccountTransactions = new SavingsAccountTransactions();
    Boolean isRegisteredWithBank = false;
    String accountStatusMessage = "";
    String accountStatusType = "info"; // info, warning, error

    try {
        BeneficiaryResource beneficiaryResource = ConsoleApplicationCore.getInstance().getBeneficiaryResource();
        RestResponse<Boolean> registeredResponse = beneficiaryResource.isRegisteredWithBank(beneficiaryId);

        if (registeredResponse.isSuccess()) {
            isRegisteredWithBank = registeredResponse.getPayload();

            if (isRegisteredWithBank) {
                String mobileNumber = beneficiary.getActiveMobileNumber();

                if (mobileNumber == null || mobileNumber.trim().isEmpty()) {
                    accountStatusMessage = "Account registered but no active mobile number found. Please add a mobile number to view account details.";
                    accountStatusType = "warning";
                    System.err.println("Farmer ID " + beneficiaryId + " has no active mobile number");
                } else {
                    RestResponse<SavingsAccountTransactions> completeAccountTransactions = beneficiaryResource.getCompleteAccountTransactionsByMobileNumber(mobileNumber);

                    if (completeAccountTransactions.isSuccess()) {
                        if (completeAccountTransactions.getPayload() != null) {
                            savingsAccountTransactions = completeAccountTransactions.getPayload();

                            // Verify account data is populated
                            String accountNo = savingsAccountTransactions.getAccountNo();
                            if (accountNo == null || accountNo.trim().isEmpty()) {
                                accountStatusMessage = "Account registered but account number not available from SMEDS Fin. Mobile: " + mobileNumber + ". The account may still be pending activation in SMEDS Fin system.";
                                accountStatusType = "warning";
                                System.err.println("No account number returned for mobile: " + mobileNumber + " - Account data: " + savingsAccountTransactions);
                                // Clear the empty object so the UI doesn't try to display it
                                savingsAccountTransactions = new SavingsAccountTransactions();
                            } else {
                                accountStatusMessage = "Account details loaded successfully.";
                                accountStatusType = "info";
                            }
                        } else {
                            accountStatusMessage = "Account registered but no account data returned from SMEDS Fin for mobile: " + mobileNumber + ". The account may still be pending activation.";
                            accountStatusType = "warning";
                            System.err.println("Null payload returned for mobile: " + mobileNumber);
                        }
                    } else {
                        accountStatusMessage = "Failed to retrieve account details: " + completeAccountTransactions.getMessage();
                        accountStatusType = "error";
                        System.err.println("API Error for mobile " + mobileNumber + ": " + completeAccountTransactions.getMessage());
                    }
                }
            } else {
                accountStatusMessage = "No account has been opened yet. Click 'Open Account' to create an account.";
                accountStatusType = "info";
            }
        } else {
            accountStatusMessage = "Unable to verify account registration status: " + registeredResponse.getMessage();
            accountStatusType = "error";
            System.err.println("Registration check failed: " + registeredResponse.getMessage());
        }

    } catch (Throwable exception) {
        accountStatusMessage = "System error while checking account: " + exception.getMessage();
        accountStatusType = "error";
        exception.printStackTrace();
    }


    pageContext.setAttribute("isRegisteredWithBank", isRegisteredWithBank);
    pageContext.setAttribute("accountStatusMessage", accountStatusMessage);
    pageContext.setAttribute("accountStatusType", accountStatusType);
    pageContext.setAttribute("beneficiaryNumber", beneficiaryNumber);
    pageContext.setAttribute("beneficiary", beneficiary);
    pageContext.setAttribute("beneficiaryId", beneficiary.getBeneficiaryId());
    pageContext.setAttribute("account", savingsAccountTransactions);
    pageContext.setAttribute("transactions", savingsAccountTransactions.getTransactions());
    pageContext.setAttribute("transactionTotal", savingsAccountTransactions.getTransactions().size());

%>
<html>
<head>
    <title>No Context</title>
    <style>
        .infotable {
            border-right: 5px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
            table-layout: fixed;
        }

        .infotableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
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
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="24"><img src="<c:url value="/images/icons/${param.moduleIcon}"/>" width="24"
                                                     height="24"></td>
                    <td width="100%"><b>${beneficiary.firstName} ${beneficiary.lastName} Account.</b></td>
                </tr>
                <tr>
                    <td align="left" id="MessageBoard" valign="top" colspan="2"></td>
                </tr>
                <c:if test="${not empty accountStatusMessage}">
                    <tr>
                        <td valign="top" colspan="2">
                            <div style="padding: 10px; margin: 10px 0; border-radius: 4px;
                                        <c:choose>
                                            <c:when test="${accountStatusType == 'error'}">background-color: #ffebee; border-left: 4px solid #f44336; color: #c62828;</c:when>
                                            <c:when test="${accountStatusType == 'warning'}">background-color: #fff3e0; border-left: 4px solid #ff9800; color: #e65100;</c:when>
                                            <c:otherwise>background-color: #e3f2fd; border-left: 4px solid #2196f3; color: #1565c0;</c:otherwise>
                                        </c:choose>">
                                <strong>
                                    <c:choose>
                                        <c:when test="${accountStatusType == 'error'}">&#9888; Error: </c:when>
                                        <c:when test="${accountStatusType == 'warning'}">&#9888; Notice: </c:when>
                                        <c:otherwise>&#9432; Info: </c:otherwise>
                                    </c:choose>
                                </strong>
                                ${accountStatusMessage}
                            </div>
                        </td>
                    </tr>
                </c:if>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>Personal Details: ${beneficiaryNumber}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;Name: ${beneficiary.firstName} ${beneficiary.lastName}</li>
                            <li>&nbsp;&nbsp;NRC: ${beneficiary.NRC}</li>
                            <li>&nbsp;&nbsp;Phone Number: ${beneficiary.activeMobileNumber}</li>
                            <li>&nbsp;&nbsp;Town: ${beneficiary.town.townName}</li>

                        </ul>
                    </td>
                </tr>
                <c:if test="${isRegisteredWithBank}">
                    <tr>
                        <td valign="top" colspan="2">
                            <BR>
                            <ul>
                                <b>Account Details:</b>
                                <hr/>
                                <c:choose>
                                    <c:when test="${not empty account.accountNo}">
                                        <li>&nbsp;&nbsp;Account Number: ${account.accountNo}</li>
                                        <li>&nbsp;&nbsp;Date Activated: ${account.timeline.activatedOnDate}</li>
                                        <li>&nbsp;&nbsp;Account Balance: ${account.summary.accountBalance}</li>
                                        <li>&nbsp;&nbsp;Transaction Count: ${transactionTotal}</li>
                                        <li>&nbsp;&nbsp;Total Deposits: ${account.summary.totalDeposits}</li>
                                        <li>&nbsp;&nbsp;Total Withdrawals: ${account.summary.totalWithdrawals}</li>
                                    </c:when>
                                    <c:otherwise>
                                        <li style="color: #ff6f00;">&nbsp;&nbsp;Account details are not available. See notice above for more information.</li>
                                    </c:otherwise>
                                </c:choose>

                            </ul>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top" colspan="2">
                            <BR>
                            <ul>
                                <b>Transaction History:</b>
                                <hr/>
                                <c:forEach items="${transactions}" var="transaction">
                                    <li>&nbsp;&nbsp;${transaction.date} - ${transaction.transactionType.value}
                                        - ${transaction.transfer.transferDescription} - ${transaction.amount}</li>
                                </c:forEach>

                            </ul>
                        </td>
                    </tr>
                </c:if>
            </table>
        </td>
    </tr>

</table>
<br>
</body>
<script type="text/javascript">


    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/"/>");
        toolbar.addButton('btnRegister', 0, "Open Account", "credit_card-add.png", "credit_card-add-disabled.png");
        toolbar.setItemToolTip('btnRegister', 'Open an MPower account');
        toolbar.addSeparator("sep", 1);
        toolbar.disableItem("btnRegister");
        toolbar.addButton('btnCancel', 2, "Cancel", "button_close.gif", "button_close.gif");
        toolbar.setItemToolTip('btnCancel', 'Cancel search');
        toolbar.addSeparator("sep", 3);
        toolbar.attachEvent("onClick", onButtonClick);
        <%
            if(!isRegisteredWithBank){
        %>
        toolbar.enableItem("btnRegister");
        <%
         }
        %>

    }

    function onButtonClick(buttonId) {
        if (buttonId == 'btnSearch') {

        } else if (buttonId == 'btnRegister') {
            registerBankAccount()
        } else if (buttonId == 'btnCancel') {
            parent.closeWindow();
        }
    }

    function registerBankAccount() {
        var url = '<c:url value="empower-account/ActionCreateMPowerAccount.jsp?beneficiaryId=${beneficiaryId}"/>';

        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState == 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    var messageBoard = document.getElementById("MessageBoard");
                    if (code == 0) {
                        messageBoard.style.color = "green";
                    } else {
                        messageBoard.style.color = "red";
                    }
                    messageBoard.innerHTML = resultList[1];
                    parent.moduleProgressOff();
                    parent.loadFarmersGrid();
                }
            }
        };
        parent.moduleProgressOn();
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }

    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);

</script>
</html>
