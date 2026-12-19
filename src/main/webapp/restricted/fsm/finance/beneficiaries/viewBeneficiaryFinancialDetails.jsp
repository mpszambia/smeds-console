<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.SavingsAccountTransactions" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryResource" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    // Prevent caching
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); // HTTP 1.1
    response.setHeader("Pragma", "no-cache"); // HTTP 1.0
    response.setDateHeader("Expires", 0); // Proxies
%>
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
    <title>Farmer Account Details</title>
    <style>
        body {
            font-family: 'Open Sans', Tahoma, Arial, sans-serif;
            background-color: #fafafa !important;
            padding: 0 !important;
            margin: 0 !important;
        }

        .page-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 10px;
        }

        .page-header {
            background: linear-gradient(135deg, #1976d2 0%, #26dad2 100%);
            color: white;
            padding: 10px 16px;
            border-radius: 4px;
            margin-bottom: 10px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.12);
        }

        .page-header h1 {
            margin: 0;
            font-size: 16px;
            font-weight: 600;
        }

        .card {
            background: white;
            border-radius: 4px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
            margin-bottom: 10px;
            overflow: hidden;
            border: 1px solid #e9ecef;
        }

        .card:hover {
            box-shadow: 0 2px 6px rgba(0,0,0,0.15);
        }

        .card-header {
            background: #f8f9fa;
            border-bottom: 1px solid #dee2e6;
            padding: 8px 12px;
            font-weight: 600;
            font-size: 13px;
            color: #455a64;
        }

        .card-body {
            padding: 12px;
        }

        .alert {
            padding: 10px 12px;
            margin-bottom: 10px;
            border-radius: 4px;
            border-left: 4px solid;
            display: flex;
            align-items: flex-start;
        }

        .alert-icon {
            font-size: 20px;
            margin-right: 12px;
            flex-shrink: 0;
        }

        .alert-info {
            background-color: #e8f4fd;
            border-left-color: #1976d2;
            color: #1565c0;
        }

        .alert-warning {
            background-color: #fff3e0;
            border-left-color: #ff9800;
            color: #e65100;
        }

        .alert-error {
            background-color: #ffebee;
            border-left-color: #f44336;
            color: #c62828;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 12px;
        }

        .info-item {
            display: flex;
            flex-direction: column;
        }

        .info-label {
            font-size: 11px;
            color: #67757c;
            text-transform: uppercase;
            letter-spacing: 0.3px;
            margin-bottom: 4px;
            font-weight: 600;
        }

        .info-value {
            font-size: 14px;
            color: #455a64;
            font-weight: normal;
        }

        .info-value.empty {
            color: #99abb4;
            font-style: italic;
        }

        .transaction-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .transaction-item {
            padding: 10px 12px;
            border-bottom: 1px solid #e9ecef;
            display: flex;
            justify-content: space-between;
            align-items: center;
            transition: background-color 0.2s;
        }

        .transaction-item:last-child {
            border-bottom: none;
        }

        .transaction-item:hover {
            background-color: #f8f9fa;
        }

        .transaction-details {
            flex: 1;
        }

        .transaction-date {
            font-size: 13px;
            color: #6c757d;
            margin-bottom: 4px;
        }

        .transaction-description {
            font-size: 14px;
            color: #2c3e50;
            font-weight: 500;
        }

        .transaction-amount {
            font-size: 14px;
            font-weight: 600;
            color: #1976d2;
        }

        .empty-state {
            text-align: center;
            padding: 20px 15px;
            color: #6c757d;
        }

        .empty-state-icon {
            font-size: 32px;
            margin-bottom: 8px;
            opacity: 0.3;
        }

        .empty-state-text {
            font-size: 13px;
            margin-bottom: 4px;
        }

        .empty-state-subtext {
            font-size: 12px;
            color: #adb5bd;
        }

        .badge {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 16px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
        }

        .badge-success {
            background-color: #e8f4fd;
            color: #1976d2;
        }

        .badge-warning {
            background-color: #fff3e0;
            color: #ff9800;
        }

        /* Legacy compatibility styles */
        .infotable {
            display: none;
        }
        .infotableborder {
            display: none;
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
<body>
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>

<div class="page-container">
    <%-- Page Header --%>
    <div class="page-header">
        <h1>${beneficiary.firstName} ${beneficiary.lastName} - Transaction Account Details</h1>
    </div>

    <%-- Message Board for AJAX responses --%>
    <div id="MessageBoard" style="margin-bottom: 20px;"></div>

    <%-- Status Message Alert --%>
    <c:if test="${not empty accountStatusMessage}">
        <div class="alert alert-${accountStatusType}">
            <span class="alert-icon">
                <c:choose>
                    <c:when test="${accountStatusType == 'error'}">&#9888;</c:when>
                    <c:when test="${accountStatusType == 'warning'}">&#9888;</c:when>
                    <c:otherwise>&#9432;</c:otherwise>
                </c:choose>
            </span>
            <div>
                <strong>
                    <c:choose>
                        <c:when test="${accountStatusType == 'error'}">Error: </c:when>
                        <c:when test="${accountStatusType == 'warning'}">Notice: </c:when>
                        <c:otherwise>Information: </c:otherwise>
                    </c:choose>
                </strong>
                ${accountStatusMessage}
            </div>
        </div>
    </c:if>

    <%-- Personal Details Card --%>
    <div class="card">
        <div class="card-header">
            Personal Details (ID: ${beneficiaryNumber})
        </div>
        <div class="card-body">
            <div class="info-grid">
                <div class="info-item">
                    <div class="info-label">Full Name</div>
                    <div class="info-value">${beneficiary.firstName} ${beneficiary.lastName}</div>
                </div>
                <div class="info-item">
                    <div class="info-label">National ID (NRC)</div>
                    <div class="info-value"><c:choose><c:when test="${not empty beneficiary.NRC}">${beneficiary.NRC}</c:when><c:otherwise><span class="empty">Not provided</span></c:otherwise></c:choose></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Phone Number</div>
                    <div class="info-value"><c:choose><c:when test="${not empty beneficiary.activeMobileNumber}">${beneficiary.activeMobileNumber}</c:when><c:otherwise><span class="empty">Not provided</span></c:otherwise></c:choose></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Town</div>
                    <div class="info-value"><c:choose><c:when test="${not empty beneficiary.town.townName}">${beneficiary.town.townName}</c:when><c:otherwise><span class="empty">Not specified</span></c:otherwise></c:choose></div>
                </div>
            </div>
        </div>
    </div>

    <%-- Account Details Card --%>
    <c:if test="${isRegisteredWithBank}">
        <div class="card">
            <div class="card-header">
                SMEDS Fin Account Details
                <c:if test="${not empty account.accountNo}">
                    <span class="badge badge-success" style="float: right;">Active</span>
                </c:if>
                <c:if test="${empty account.accountNo}">
                    <span class="badge badge-warning" style="float: right;">Pending</span>
                </c:if>
            </div>
            <div class="card-body">
                <c:choose>
                    <c:when test="${not empty account.accountNo}">
                        <div class="info-grid">
                            <div class="info-item">
                                <div class="info-label">Account Number</div>
                                <div class="info-value">${account.accountNo}</div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Date Activated</div>
                                <div class="info-value">${account.timeline.activatedOnDate}</div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Account Balance</div>
                                <div class="info-value">ZMW ${account.summary.accountBalance}</div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Transaction Count</div>
                                <div class="info-value">${transactionTotal}</div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Total Deposits</div>
                                <div class="info-value">ZMW ${account.summary.totalDeposits}</div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Total Withdrawals</div>
                                <div class="info-value">ZMW ${account.summary.totalWithdrawals}</div>
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="empty-state">
                            <div class="empty-state-icon">&#128179;</div>
                            <div class="empty-state-text">Account details are not available</div>
                            <div class="empty-state-subtext">See notice above for more information</div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <%-- Transaction History Card --%>
        <div class="card">
            <div class="card-header">
                Transaction History
                <c:if test="${transactionTotal > 0}">
                    <span style="float: right; font-weight: normal; font-size: 14px; color: #6c757d;">${transactionTotal} transactions</span>
                </c:if>
            </div>
            <div class="card-body" style="padding: 0;">
                <c:choose>
                    <c:when test="${transactionTotal > 0}">
                        <ul class="transaction-list">
                            <c:forEach items="${transactions}" var="transaction">
                                <li class="transaction-item">
                                    <div class="transaction-details">
                                        <div class="transaction-date">${transaction.date}</div>
                                        <div class="transaction-description">${transaction.transactionType.value} - ${transaction.transfer.transferDescription}</div>
                                    </div>
                                    <div class="transaction-amount">ZMW ${transaction.amount}</div>
                                </li>
                            </c:forEach>
                        </ul>
                    </c:when>
                    <c:otherwise>
                        <div class="empty-state">
                            <div class="empty-state-icon">&#128202;</div>
                            <div class="empty-state-text">No transactions yet</div>
                            <div class="empty-state-subtext">Transaction history will appear here once available</div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </c:if>
</div>

<%-- Legacy table for compatibility (hidden) --%>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0" style="display: none;">
    <tr><td><table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
        <tr><td></td></tr>
    </table></td></tr>
</table>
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

        }else if (buttonId == 'btnRegister') {
            registerBankAccount()
        } else if (buttonId == 'btnCancel') {
            parent.closeWindow();
        }
    }

    function registerBankAccount(){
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
                    if(code==0) {
                        messageBoard.style.color = "green";
                    }else{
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
